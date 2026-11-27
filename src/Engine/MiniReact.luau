--!strict
--[=[
	Engine/MiniReact.luau
	Engine React-Lua / Roact Reconciler tự nhúng với Hooks & Batched In-place Diffing.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CyberXFolder = ReplicatedStorage:WaitForChild("CyberX")
local SharedFolder = CyberXFolder:WaitForChild("Shared")
local Types = require(SharedFolder:WaitForChild("Types"))

export type PropsTable = Types.PropsTable
export type RefObject<T> = Types.RefObject<T>
export type RefCallback = Types.RefCallback
export type RefValue = Types.RefValue
export type CleanupFn = Types.CleanupFn
export type EffectCallback = Types.EffectCallback
export type EventMarker = Types.EventMarker
export type ChangeMarker = Types.ChangeMarker
export type FragmentSymbol = Types.FragmentSymbol
export type RefSymbol = Types.RefSymbol
export type ReactElement = Types.ReactElement
export type MountHandle = Types.MountHandle
export type MiniReactAPI = Types.MiniReactAPI

export type ThemeId = Types.ThemeId
export type KeybindMode = Types.KeybindMode
export type ToastKind = Types.ToastKind
export type TabId = Types.TabId
export type ProfileName = Types.ProfileName
export type FOVPositionMode = Types.FOVPositionMode
export type TargetPartMode = Types.TargetPartMode
export type TargetPriorityMode = Types.TargetPriorityMode
export type HitboxPartMode = Types.HitboxPartMode
export type TracerOriginMode = Types.TracerOriginMode
export type ChamsDepthMode = Types.ChamsDepthMode
export type KeybindSetting = Types.KeybindSetting
export type ThemePalette = Types.ThemePalette
export type EngineConfig = Types.EngineConfig
export type ToastItem = Types.ToastItem
export type PerformanceMetrics = Types.PerformanceMetrics
export type FastConnection = Types.FastConnection
export type FastSignal<T...> = Types.FastSignal<T...>
export type EventBus = Types.EventBus
export type ConfigManager = Types.ConfigManager
export type PerformanceMonitor = Types.PerformanceMonitor
export type CoreEngine = Types.CoreEngine
export type LockedTargetSnapshot = Types.LockedTargetSnapshot
export type CombatState = Types.CombatState
export type CombatEngine = Types.CombatEngine
export type TelemetryEngine = Types.TelemetryEngine


local MiniReact: MiniReactAPI = (function(): MiniReactAPI
	type StateQueueItem = {
		isUpdater: boolean,
		payload: any,
	}

	type HookSlot = {
		kind: "state" | "effect" | "memo" | "ref",
		value: any,
		deps: { any }?,
		queue: { StateQueueItem }?,
		dispatch: ((action: any) -> ())?,
		cleanup: CleanupFn?,
		pendingCreate: EffectCallback?,
	}

	type EventWrapper = {
		handler: ((...any) -> ())?,
		conn: RBXScriptConnection,
	}

	type ChangeWrapper = {
		handler: ((Instance) -> ())?,
		conn: RBXScriptConnection,
	}

	type NormalizedChild = {
		key: string | number,
		vnode: ReactElement,
		implicitName: string?,
	}

	type MountedNode = {
		kind: "host" | "component" | "fragment",
		vnode: ReactElement,
		parentInstance: Instance,
		key: string | number,
		implicitName: string?,
		depth: number,
		mounted: boolean,
		needsUpdate: boolean,
		-- Dành riêng cho node "host"
		hostInstance: Instance?,
		appliedProps: { [string]: any }?,
		eventWrappers: { [string]: EventWrapper }?,
		changeWrappers: { [string]: ChangeWrapper }?,
		suppressChange: boolean?,
		attachedRef: RefValue?,
		-- Dành riêng cho node "host" và "fragment"
		children: { MountedNode }?,
		childrenByKey: { [string | number]: MountedNode }?,
		-- Dành riêng cho node "component"
		hooks: { HookSlot }?,
		hookIndex: number?,
		child: MountedNode?,
	}

	type PendingEffect = {
		fiber: MountedNode,
		hook: HookSlot,
		create: EffectCallback,
	}

	local task_defer = task.defer
	local table_insert = table.insert
	local table_clear = table.clear
	local table_sort = table.sort
	local table_freeze = table.freeze
	local string_format = string.format
	local select = select
	local pairs = pairs
	local ipairs = ipairs
	local type = type
	local typeof = typeof
	local tostring = tostring
	local pcall = pcall
	local xpcall = xpcall
	local error = error
	local warn = warn
	local setmetatable = setmetatable
	local next = next
	local debug_traceback = debug.traceback

	local function errorWithTraceback(err: any): string
		return debug_traceback(tostring(err), 2)
	end

	local MAX_RENDER_PASSES = 50
	local EMPTY_PROPS: PropsTable = table_freeze({}) :: PropsTable
	local ELEMENT_MARKER: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
	local NULL_SENTINEL: any = table_freeze({})
	local UNREADABLE_SENTINEL: any = table_freeze({})

	-- Biểu tượng đặc biệt Fragment & Ref
	local FragmentSymbolObj: FragmentSymbol = setmetatable({
		__kind = "Fragment" :: "Fragment",
	}, {
		__tostring = function(): string
			return "React.Fragment"
		end,
	}) :: any
	table_freeze(FragmentSymbolObj)

	local RefSymbolObj: RefSymbol = setmetatable({
		__kind = "Ref" :: "Ref",
	}, {
		__tostring = function(): string
			return "React.Ref"
		end,
	}) :: any
	table_freeze(RefSymbolObj)

	-- Bộ nhớ đệm cho Event và Change marker giữ nguyên tham chiếu key
	local eventMarkerCache: { [string]: EventMarker } = {}
	local validEventKeys: { [any]: string } = {}
	local changeMarkerCache: { [string]: ChangeMarker } = {}
	local validChangeKeys: { [any]: string } = {}

	local EventProxy: { [string]: EventMarker } = (setmetatable({}, {
		__index = function(_self: any, eventName: string): EventMarker
			if type(eventName) ~= "string" or eventName == "" then
				error("[MiniReact] Tên sự kiện trong React.Event phải là chuỗi khác rỗng.", 2)
			end
			local cached = eventMarkerCache[eventName]
			if cached ~= nil then
				return cached
			end
			local marker: EventMarker = setmetatable({
				__kind = "Event" :: "Event",
				name = eventName,
			}, {
				__tostring = function(): string
					return "React.Event." .. eventName
				end,
			}) :: any
			table_freeze(marker)
			eventMarkerCache[eventName] = marker
			validEventKeys[marker] = eventName
			return marker
		end,
		__newindex = function()
			error("[MiniReact] Không thể ghi đè trường trong React.Event (bảng chỉ đọc).", 2)
		end,
	}) :: any) :: { [string]: EventMarker }

	local ChangeProxy: { [string]: ChangeMarker } = (setmetatable({}, {
		__index = function(_self: any, propName: string): ChangeMarker
			if type(propName) ~= "string" or propName == "" then
				error("[MiniReact] Tên thuộc tính trong React.Change phải là chuỗi khác rỗng.", 2)
			end
			local cached = changeMarkerCache[propName]
			if cached ~= nil then
				return cached
			end
			local marker: ChangeMarker = setmetatable({
				__kind = "Change" :: "Change",
				name = propName,
			}, {
				__tostring = function(): string
					return "React.Change." .. propName
				end,
			}) :: any
			table_freeze(marker)
			changeMarkerCache[propName] = marker
			validChangeKeys[marker] = propName
			return marker
		end,
		__newindex = function()
			error("[MiniReact] Không thể ghi đè trường trong React.Change (bảng chỉ đọc).", 2)
		end,
	}) :: any) :: { [string]: ChangeMarker }

	-- So sánh giá trị theo chuẩn Object.is (xử lý chính xác NaN)
	local function isSameValue(a: any, b: any): boolean
		if a == b then
			return true
		end
		return a ~= a and b ~= b
	end

	local function areDepsEqual(prevDeps: { any }?, nextDeps: { any }?): boolean
		if prevDeps == nil or nextDeps == nil then
			return false
		end
		local prevLen = #prevDeps
		if prevLen ~= #nextDeps then
			return false
		end
		for i = 1, prevLen do
			if not isSameValue(prevDeps[i], nextDeps[i]) then
				return false
			end
		end
		return true
	end

	local function isValidElement(value: any): boolean
		return type(value) == "table" and ELEMENT_MARKER[value] == true
	end

	local function compareKeysDeterministic(a: any, b: any): boolean
		return tostring(a) < tostring(b)
	end

	local normalizeChildren: (rawChildren: any, outList: { NormalizedChild }, keyPrefix: string?) -> ()

	local function processChildEntry(
		rawKey: any,
		val: any,
		outList: { NormalizedChild },
		keyPrefix: string?
	)
		if val == nil or type(val) == "boolean" then
			return
		end

		if isValidElement(val) then
			local element: ReactElement = val
			local baseKey: any = if element.key ~= nil then element.key else rawKey
			local finalKey: string | number
			if keyPrefix ~= nil then
				finalKey = keyPrefix .. "\0" .. tostring(baseKey)
			elseif type(baseKey) == "string" or type(baseKey) == "number" then
				finalKey = baseKey
			else
				finalKey = tostring(baseKey)
			end

			local implicitName: string? = if type(rawKey) == "string" then rawKey else nil
			table_insert(outList, {
				key = finalKey,
				vnode = element,
				implicitName = implicitName,
			})
			return
		end

		if type(val) == "table" then
			local nextPrefix = if keyPrefix ~= nil
				then (keyPrefix .. "\0" .. tostring(rawKey))
				else tostring(rawKey)
			normalizeChildren(val, outList, nextPrefix)
			return
		end

		error(
			string_format(
				"[MiniReact] Phần tử con không hợp lệ tại key '%s' (kiểu '%s').",
				tostring(rawKey),
				typeof(val)
			),
			2
		)
	end

	normalizeChildren = function(rawChildren: any, outList: { NormalizedChild }, keyPrefix: string?)
		if rawChildren == nil or type(rawChildren) == "boolean" then
			return
		end

		if isValidElement(rawChildren) then
			processChildEntry(1, rawChildren, outList, keyPrefix)
			return
		end

		if type(rawChildren) ~= "table" then
			error(string_format("[MiniReact] Tham số children không hợp lệ (kiểu '%s').", typeof(rawChildren)), 2)
		end

		local intCount = 0
		local maxIntKey = 0
		local otherCount = 0
		local singleOtherKey: any = nil

		for k, _ in pairs(rawChildren) do
			if type(k) == "number" and k >= 1 and k % 1 == 0 then
				intCount += 1
				if k > maxIntKey then
					maxIntKey = k
				end
			else
				otherCount += 1
				singleOtherKey = k
			end
		end

		if intCount == 0 and otherCount == 0 then
			return
		end

		if otherCount == 0 and intCount == maxIntKey then
			for i = 1, maxIntKey do
				processChildEntry(i, rawChildren[i], outList, keyPrefix)
			end
			return
		end

		if intCount > 0 then
			if intCount == maxIntKey then
				for i = 1, maxIntKey do
					processChildEntry(i, rawChildren[i], outList, keyPrefix)
				end
			else
				local intKeys: { number } = {}
				for k, _ in pairs(rawChildren) do
					if type(k) == "number" and k >= 1 and k % 1 == 0 then
						table_insert(intKeys, k)
					end
				end
				table_sort(intKeys)
				for _, k in ipairs(intKeys) do
					processChildEntry(k, rawChildren[k], outList, keyPrefix)
				end
			end
		end

		if otherCount == 1 then
			processChildEntry(singleOtherKey, rawChildren[singleOtherKey], outList, keyPrefix)
		elseif otherCount > 1 then
			local otherKeys: { any } = {}
			for k, _ in pairs(rawChildren) do
				if not (type(k) == "number" and k >= 1 and k % 1 == 0) then
					table_insert(otherKeys, k)
				end
			end
			table_sort(otherKeys, compareKeysDeterministic)
			for _, k in ipairs(otherKeys) do
				processChildEntry(k, rawChildren[k], outList, keyPrefix)
			end
		end
	end

	-- Bộ đệm thuộc tính mặc định của mỗi ClassName để hoàn tác prop bị xóa
	local defaultInstanceCache: { [string]: Instance } = {}
	local defaultPropValueCache: { [string]: { [string]: any } } = {}

	local function getDefaultPropertyValue(className: string, propName: string): (boolean, any)
		local classPropCache = defaultPropValueCache[className]
		if classPropCache ~= nil then
			local cached = classPropCache[propName]
			if cached ~= nil then
				if cached == UNREADABLE_SENTINEL then
					return false, nil
				elseif cached == NULL_SENTINEL then
					return true, nil
				end
				return true, cached
			end
		else
			classPropCache = {}
			defaultPropValueCache[className] = classPropCache
		end

		local defaultInst = defaultInstanceCache[className]
		if defaultInst == nil then
			local okCreate, created = pcall(function(): Instance
				return (Instance.new :: any)(className)
			end)
			if not okCreate or created == nil then
				classPropCache[propName] = UNREADABLE_SENTINEL
				return false, nil
			end
			defaultInst = created
			defaultInstanceCache[className] = created
		end

		local defaultInstAny: any = defaultInst
		local okRead, val = pcall(function(): any
			return defaultInstAny[propName]
		end)
		if not okRead then
			classPropCache[propName] = UNREADABLE_SENTINEL
			return false, nil
		end

		classPropCache[propName] = if val == nil then NULL_SENTINEL else val
		return true, val
	end

	local function setRefTarget(ref: RefValue?, target: Instance?)
		if ref == nil then
			return
		end
		if type(ref) == "function" then
			local refCallback: RefCallback = ref :: RefCallback
			refCallback(target)
		elseif type(ref) == "table" then
			local refObj: RefObject<any> = ref :: RefObject<any>
			refObj.current = target
		else
			error(string_format("[MiniReact] Giá trị React.Ref không hợp lệ (kiểu '%s').", typeof(ref)), 2)
		end
	end

	local function disconnectAllSignals(node: MountedNode)
		local eventWrappers = node.eventWrappers
		if eventWrappers ~= nil then
			for eventName, wrapper in pairs(eventWrappers) do
				wrapper.handler = nil
				if wrapper.conn.Connected then
					wrapper.conn:Disconnect()
				end
				eventWrappers[eventName] = nil
			end
		end

		local changeWrappers = node.changeWrappers
		if changeWrappers ~= nil then
			for propName, wrapper in pairs(changeWrappers) do
				wrapper.handler = nil
				if wrapper.conn.Connected then
					wrapper.conn:Disconnect()
				end
				changeWrappers[propName] = nil
			end
		end
	end

	-- Hoán đổi callback ngay trong wrapper hiện có để tránh ngắt/nối Signal liên tục
	local function syncHostEvent(
		node: MountedNode,
		instance: Instance,
		eventName: string,
		newHandler: ((...any) -> ())?
	)
		local eventWrappers = node.eventWrappers :: { [string]: EventWrapper }
		local existing = eventWrappers[eventName]

		if newHandler == nil then
			if existing ~= nil then
				existing.handler = nil
				if existing.conn.Connected then
					existing.conn:Disconnect()
				end
				eventWrappers[eventName] = nil
			end
			return
		end

		if existing ~= nil then
			existing.handler = newHandler
			return
		end

		local instAny: any = instance
		local signal = instAny[eventName]
		local isValidSignal = signal ~= nil
			and (
				typeof(signal) == "RBXScriptSignal"
				or (type(signal) == "table" and type((signal :: any).Connect) == "function")
			)
		if not isValidSignal then
			error(
				string_format(
					"[MiniReact] Sự kiện '%s' không phải RBXScriptSignal hợp lệ trên lớp '%s'.",
					eventName,
					instance.ClassName
				),
				2
			)
		end

		local wrapper: EventWrapper = {
			handler = newHandler,
			conn = nil :: any,
		}
		wrapper.conn = signal:Connect(function(...: any)
			local fn = wrapper.handler
			if fn ~= nil then
				fn(instance, ...)
			end
		end)
		eventWrappers[eventName] = wrapper
	end

	local function syncHostChange(
		node: MountedNode,
		instance: Instance,
		propName: string,
		newHandler: ((Instance) -> ())?
	)
		local changeWrappers = node.changeWrappers :: { [string]: ChangeWrapper }
		local existing = changeWrappers[propName]

		if newHandler == nil then
			if existing ~= nil then
				existing.handler = nil
				if existing.conn.Connected then
					existing.conn:Disconnect()
				end
				changeWrappers[propName] = nil
			end
			return
		end

		if existing ~= nil then
			existing.handler = newHandler
			return
		end

		local signal = instance:GetPropertyChangedSignal(propName)
		local wrapper: ChangeWrapper = {
			handler = newHandler,
			conn = nil :: any,
		}
		wrapper.conn = signal:Connect(function()
			if node.suppressChange then
				return
			end
			local fn = wrapper.handler
			if fn ~= nil then
				fn(instance)
			end
		end)
		changeWrappers[propName] = wrapper
	end

	local function applyHostProps(
		node: MountedNode,
		newProps: PropsTable,
		implicitName: string?,
		isInitialMount: boolean
	)
		local instance = node.hostInstance :: Instance
		local instAny: any = instance
		local appliedProps = node.appliedProps :: { [string]: any }
		local className = instance.ClassName

		node.suppressChange = true

		local okApply, applyErr = xpcall(function()
			for rawKey, rawVal in pairs(newProps) do
				if type(rawKey) == "string" then
					if
						rawKey ~= "key"
						and rawKey ~= "children"
						and rawKey ~= "ref"
						and rawKey ~= "Name"
						and rawKey ~= "Parent"
					then
						local prevVal = appliedProps[rawKey]
						if not isSameValue(prevVal, rawVal) or isInitialMount then
							if not isSameValue(instAny[rawKey], rawVal) then
								instAny[rawKey] = rawVal
							end
							appliedProps[rawKey] = rawVal
						end
					elseif rawKey == "Parent" then
						error("[MiniReact] Không được truyền thuộc tính 'Parent' trực tiếp vào props.", 2)
					end
				elseif
					rawKey ~= RefSymbolObj
					and validEventKeys[rawKey] == nil
					and validChangeKeys[rawKey] == nil
				then
					error(
						string_format(
							"[MiniReact] Khóa props không hợp lệ '%s' trên phần tử '%s'.",
							tostring(rawKey),
							className
						),
						2
					)
				end
			end

			local targetName: any = if newProps.Name ~= nil then newProps.Name else implicitName
			if targetName ~= nil then
				if not isSameValue(appliedProps["Name"], targetName) or isInitialMount then
					if instance.Name ~= targetName then
						instance.Name = targetName
					end
					appliedProps["Name"] = targetName
				end
			elseif appliedProps["Name"] ~= nil then
				local okDef, defaultName = getDefaultPropertyValue(className, "Name")
				if okDef and instance.Name ~= defaultName then
					instance.Name = defaultName
				end
				appliedProps["Name"] = nil
			end

			if not isInitialMount then
				for propName, _ in pairs(appliedProps) do
					if propName ~= "Name" and newProps[propName] == nil then
						local okDef, defaultVal = getDefaultPropertyValue(className, propName)
						if okDef then
							if not isSameValue(instAny[propName], defaultVal) then
								instAny[propName] = defaultVal
							end
						end
						appliedProps[propName] = nil
					end
				end
			end

			for rawKey, rawVal in pairs(newProps) do
				local eventName = validEventKeys[rawKey]
				if eventName ~= nil then
					if rawVal ~= nil and type(rawVal) ~= "function" then
						error(string_format("[MiniReact] Handler React.Event.%s phải là function.", eventName), 2)
					end
					syncHostEvent(node, instance, eventName, rawVal)
				else
					local changeProp = validChangeKeys[rawKey]
					if changeProp ~= nil then
						if rawVal ~= nil and type(rawVal) ~= "function" then
							error(string_format("[MiniReact] Handler React.Change.%s phải là function.", changeProp), 2)
						end
						syncHostChange(node, instance, changeProp, rawVal)
					end
				end
			end

			if not isInitialMount then
				local eventWrappers = node.eventWrappers :: { [string]: EventWrapper }
				for eventName, _ in pairs(eventWrappers) do
					local marker = eventMarkerCache[eventName]
					if marker == nil or newProps[marker] == nil then
						syncHostEvent(node, instance, eventName, nil)
					end
				end

				local changeWrappers = node.changeWrappers :: { [string]: ChangeWrapper }
				for propName, _ in pairs(changeWrappers) do
					local marker = changeMarkerCache[propName]
					if marker == nil or newProps[marker] == nil then
						syncHostChange(node, instance, propName, nil)
					end
				end
			end

			local newRef: RefValue? = if newProps[RefSymbolObj] ~= nil
				then newProps[RefSymbolObj]
				else newProps.ref
			local oldRef = node.attachedRef
			if oldRef ~= newRef then
				if oldRef ~= nil then
					setRefTarget(oldRef, nil)
				end
				node.attachedRef = newRef
				if newRef ~= nil then
					setRefTarget(newRef, instance)
				end
			elseif newRef ~= nil and isInitialMount then
				setRefTarget(newRef, instance)
			end
		end, errorWithTraceback)

		node.suppressChange = false

		if not okApply then
			error(applyErr, 0)
		end
	end

	-- Bộ lập lịch cập nhật bất đồng bộ (batched via task.defer)
	local dirtyQueue: { MountedNode } = {}
	local dirtySet: { [MountedNode]: boolean } = {}
	local isFlushScheduled = false
	local isFlushing = false
	local activeFiber: MountedNode? = nil

	local reconcileComponentUpdate: (fiber: MountedNode, pendingEffects: { PendingEffect }) -> ()
	local flushUpdates: () -> ()

	local function compareFiberDepth(a: MountedNode, b: MountedNode): boolean
		return a.depth < b.depth
	end

	local function flushPendingEffects(pendingEffects: { PendingEffect })
		if #pendingEffects == 0 then
			return
		end

		local firstError: any = nil

		for i = 1, #pendingEffects do
			local entry = pendingEffects[i]
			if entry.fiber.mounted then
				local cleanup = entry.hook.cleanup
				if cleanup ~= nil then
					entry.hook.cleanup = nil
					local ok, err = xpcall(cleanup, errorWithTraceback)
					if not ok and firstError == nil then
						firstError = err
					end
				end
			end
		end

		for i = 1, #pendingEffects do
			local entry = pendingEffects[i]
			if entry.fiber.mounted then
				local ok, result = xpcall(entry.create :: any, errorWithTraceback)
				if ok then
					if result ~= nil then
						if type(result) ~= "function" then
							if firstError == nil then
								firstError = "[MiniReact] Giá trị trả về từ useEffect phải là hàm cleanup hoặc nil."
							end
						else
							if entry.fiber.mounted then
								entry.hook.cleanup = result
							else
								local okImmediate, errImmediate = xpcall(result, errorWithTraceback)
								if not okImmediate and firstError == nil then
									firstError = errImmediate
								end
							end
						end
					end
				elseif firstError == nil then
					firstError = result
				end
			end
		end

		if firstError ~= nil then
			error(firstError, 0)
		end
	end

	local function scheduleFiberUpdate(fiber: MountedNode)
		if not fiber.mounted then
			return
		end
		fiber.needsUpdate = true
		if not dirtySet[fiber] then
			dirtySet[fiber] = true
			table_insert(dirtyQueue, fiber)
		end
		if not isFlushScheduled and not isFlushing then
			isFlushScheduled = true
			task_defer(flushUpdates)
		end
	end

	flushUpdates = function()
		if isFlushing then
			return
		end

		isFlushScheduled = false
		isFlushing = true

		local okFlush, flushErr = xpcall(function()
			local passes = 0
			while #dirtyQueue > 0 do
				passes += 1
				if passes > MAX_RENDER_PASSES then
					table_clear(dirtyQueue)
					table_clear(dirtySet)
					error(
						string_format(
							"[MiniReact] Phát hiện vòng lặp re-render vô hạn (vượt quá %d lượt trong cùng chu kỳ).",
							MAX_RENDER_PASSES
						),
						2
					)
				end

				local batch: { MountedNode } = {}
				for i = 1, #dirtyQueue do
					batch[i] = dirtyQueue[i]
				end
				table_clear(dirtyQueue)
				table_clear(dirtySet)

				if #batch > 1 then
					table_sort(batch, compareFiberDepth)
				end

				local pendingEffects: { PendingEffect } = {}
				for i = 1, #batch do
					local fiber = batch[i]
					if fiber.mounted and fiber.needsUpdate then
						reconcileComponentUpdate(fiber, pendingEffects)
					end
				end

				flushPendingEffects(pendingEffects)
			end
		end, errorWithTraceback)

		isFlushing = false
		isFlushScheduled = false
		if not okFlush then
			table_clear(dirtyQueue)
			table_clear(dirtySet)
			error(flushErr, 0)
		end
	end

	local function coerceComponentOutput(output: any): ReactElement?
		if output == nil or type(output) == "boolean" then
			return nil
		end
		if isValidElement(output) then
			return output
		end
		if type(output) == "table" then
			return {
				type = FragmentSymbolObj,
				props = EMPTY_PROPS,
				key = nil,
				children = output,
			}
		end
		error(string_format("[MiniReact] Component trả về kiểu không hợp lệ '%s'.", typeof(output)), 2)
	end

	local function canUpdateInPlace(oldVNode: ReactElement, newVNode: ReactElement): boolean
		return oldVNode.type == newVNode.type
	end

	local mountNode: (
		vnode: ReactElement,
		parentInstance: Instance,
		key: string | number,
		implicitName: string?,
		depth: number,
		pendingEffects: { PendingEffect },
		deferParenting: boolean
	) -> MountedNode

	local unmountNode: (node: MountedNode, shouldDestroyHost: boolean) -> ()

	local reconcileNode: (
		oldNode: MountedNode,
		newVNode: ReactElement,
		parentInstance: Instance,
		key: string | number,
		implicitName: string?,
		depth: number,
		pendingEffects: { PendingEffect }
	) -> MountedNode

	local reconcileChildren: (
		parentNode: MountedNode,
		targetParentInstance: Instance,
		rawNewChildren: any,
		depth: number,
		pendingEffects: { PendingEffect }
	) -> ()

	local function executeComponentRender(
		fiber: MountedNode,
		pendingEffects: { PendingEffect }
	): ReactElement?
		local componentFn = fiber.vnode.type :: (props: PropsTable) -> any
		local prevFiber = activeFiber

		fiber.needsUpdate = false
		fiber.hookIndex = 0
		activeFiber = fiber

		local localEffects: { PendingEffect } = {}
		local ok, output = xpcall(function(): any
			local rawOut = componentFn(fiber.vnode.props)
			return coerceComponentOutput(rawOut)
		end, errorWithTraceback)

		if ok then
			local hooks = fiber.hooks :: { HookSlot }
			local usedCount = fiber.hookIndex or 0
			for i = 1, #hooks do
				if i <= usedCount then
					local slot = hooks[i]
					local createFn = slot.pendingCreate
					if slot.kind == "effect" and createFn ~= nil then
						slot.pendingCreate = nil
						table_insert(localEffects, {
							fiber = fiber,
							hook = slot,
							create = createFn,
						})
					end
				end
			end
		else
			local hooks = fiber.hooks
			if hooks ~= nil then
				for i = 1, #hooks do
					hooks[i].pendingCreate = nil
				end
			end
		end

		activeFiber = prevFiber

		if not ok then
			error(output, 0)
		end

		for i = 1, #localEffects do
			table_insert(pendingEffects, localEffects[i])
		end

		return output
	end

	unmountNode = function(node: MountedNode, shouldDestroyHost: boolean)
		if not node.mounted then
			return
		end
		node.mounted = false
		node.needsUpdate = false
		if dirtySet[node] then
			dirtySet[node] = nil
		end

		if node.kind == "host" then
			local children = node.children
			if children ~= nil then
				for i = 1, #children do
					unmountNode(children[i], false)
				end
				table_clear(children)
			end
			if node.childrenByKey ~= nil then
				table_clear(node.childrenByKey)
			end

			disconnectAllSignals(node)

			if node.attachedRef ~= nil then
				setRefTarget(node.attachedRef, nil)
				node.attachedRef = nil
			end

			if shouldDestroyHost and node.hostInstance ~= nil then
				node.hostInstance:Destroy()
			end
			node.hostInstance = nil
			return
		end

		if node.kind == "fragment" then
			local children = node.children
			if children ~= nil then
				for i = 1, #children do
					unmountNode(children[i], shouldDestroyHost)
				end
				table_clear(children)
			end
			if node.childrenByKey ~= nil then
				table_clear(node.childrenByKey)
			end
			return
		end

		if node.child ~= nil then
			unmountNode(node.child, shouldDestroyHost)
			node.child = nil
		end

		local hooks = node.hooks
		if hooks ~= nil then
			local firstErr: any = nil
			for i = 1, #hooks do
				local slot = hooks[i]
				if slot.kind == "effect" and slot.cleanup ~= nil then
					local cleanupFn = slot.cleanup
					slot.cleanup = nil
					local ok, err = xpcall(cleanupFn, errorWithTraceback)
					if not ok and firstErr == nil then
						firstErr = err
					end
				end
			end
			table_clear(hooks)
			if firstErr ~= nil then
				error(firstErr, 0)
			end
		end
	end

	reconcileChildren = function(
		parentNode: MountedNode,
		targetParentInstance: Instance,
		rawNewChildren: any,
		depth: number,
		pendingEffects: { PendingEffect }
	)
		local oldChildrenByKey = parentNode.childrenByKey :: { [string | number]: MountedNode }
		if (rawNewChildren == nil or type(rawNewChildren) == "boolean") and next(oldChildrenByKey) == nil then
			return
		end

		local newChildrenList: { MountedNode } = {}
		local newChildrenByKey: { [string | number]: MountedNode } = {}

		if rawNewChildren ~= nil and type(rawNewChildren) ~= "boolean" then
			local normalized: { NormalizedChild } = {}
			normalizeChildren(rawNewChildren, normalized, nil)

			for i = 1, #normalized do
				local entry = normalized[i]
				local entryKey = entry.key

				if newChildrenByKey[entryKey] ~= nil then
					entryKey = tostring(entryKey) .. "__dup_" .. tostring(i)
				end

				local oldChild = oldChildrenByKey[entryKey]
				local nextChildNode: MountedNode
				if oldChild ~= nil then
					oldChildrenByKey[entryKey] = nil
					nextChildNode = reconcileNode(
						oldChild,
						entry.vnode,
						targetParentInstance,
						entryKey,
						entry.implicitName,
						depth,
						pendingEffects
					)
				else
					nextChildNode = mountNode(
						entry.vnode,
						targetParentInstance,
						entryKey,
						entry.implicitName,
						depth,
						pendingEffects,
						false
					)
				end

				table_insert(newChildrenList, nextChildNode)
				newChildrenByKey[entryKey] = nextChildNode
			end
		end

		if next(oldChildrenByKey) ~= nil then
			for _, unusedOldChild in pairs(oldChildrenByKey) do
				unmountNode(unusedOldChild, true)
			end
		end

		parentNode.children = newChildrenList
		parentNode.childrenByKey = newChildrenByKey
	end

	mountNode = function(
		vnode: ReactElement,
		parentInstance: Instance,
		key: string | number,
		implicitName: string?,
		depth: number,
		pendingEffects: { PendingEffect },
		deferParenting: boolean
	): MountedNode
		local nodeType = vnode.type

		if type(nodeType) == "string" then
			local okNew, createdInst = pcall(function(): Instance
				return (Instance.new :: any)(nodeType)
			end)
			if not okNew or createdInst == nil then
				error(string_format("[MiniReact] Không thể tạo Instance '%s': %s", nodeType, tostring(createdInst)), 2)
			end

			local node: MountedNode = {
				kind = "host",
				vnode = vnode,
				parentInstance = parentInstance,
				key = key,
				implicitName = implicitName,
				depth = depth,
				mounted = true,
				needsUpdate = false,
				hostInstance = createdInst,
				appliedProps = {},
				eventWrappers = {},
				changeWrappers = {},
				suppressChange = false,
				attachedRef = nil,
				children = {},
				childrenByKey = {},
			}

			applyHostProps(node, vnode.props, implicitName, true)
			if vnode.children ~= nil then
				reconcileChildren(node, createdInst, vnode.children, depth + 1, pendingEffects)
			end

			if not deferParenting then
				createdInst.Parent = parentInstance
			end

			return node
		end

		if nodeType == FragmentSymbolObj then
			local node: MountedNode = {
				kind = "fragment",
				vnode = vnode,
				parentInstance = parentInstance,
				key = key,
				implicitName = implicitName,
				depth = depth,
				mounted = true,
				needsUpdate = false,
				children = {},
				childrenByKey = {},
			}

			local fragChildren = if vnode.children ~= nil then vnode.children else vnode.props.children
			if fragChildren ~= nil then
				reconcileChildren(node, parentInstance, fragChildren, depth + 1, pendingEffects)
			end

			return node
		end

		if type(nodeType) == "function" then
			local fiber: MountedNode = {
				kind = "component",
				vnode = vnode,
				parentInstance = parentInstance,
				key = key,
				implicitName = implicitName,
				depth = depth,
				mounted = true,
				needsUpdate = false,
				hooks = {},
				hookIndex = 0,
				child = nil,
			}

			local renderedVNode = executeComponentRender(fiber, pendingEffects)
			if renderedVNode ~= nil then
				fiber.child = mountNode(
					renderedVNode,
					parentInstance,
					1,
					implicitName,
					depth + 1,
					pendingEffects,
					deferParenting
				)
			end

			return fiber
		end

		error(string_format("[MiniReact] Loại thành phần không hợp lệ: '%s'.", tostring(nodeType)), 2)
	end

	reconcileComponentUpdate = function(fiber: MountedNode, pendingEffects: { PendingEffect })
		local renderedVNode = executeComponentRender(fiber, pendingEffects)
		local oldChild = fiber.child

		if oldChild == nil and renderedVNode == nil then
			return
		elseif oldChild == nil and renderedVNode ~= nil then
			fiber.child = mountNode(
				renderedVNode,
				fiber.parentInstance,
				1,
				fiber.implicitName,
				fiber.depth + 1,
				pendingEffects,
				false
			)
		elseif oldChild ~= nil and renderedVNode == nil then
			unmountNode(oldChild, true)
			fiber.child = nil
		else
			fiber.child = reconcileNode(
				oldChild :: MountedNode,
				renderedVNode :: ReactElement,
				fiber.parentInstance,
				1,
				fiber.implicitName,
				fiber.depth + 1,
				pendingEffects
			)
		end
	end

	reconcileNode = function(
		oldNode: MountedNode,
		newVNode: ReactElement,
		parentInstance: Instance,
		key: string | number,
		implicitName: string?,
		depth: number,
		pendingEffects: { PendingEffect }
	): MountedNode
		if not canUpdateInPlace(oldNode.vnode, newVNode) then
			unmountNode(oldNode, true)
			return mountNode(newVNode, parentInstance, key, implicitName, depth, pendingEffects, false)
		end

		oldNode.vnode = newVNode
		oldNode.parentInstance = parentInstance
		oldNode.key = key
		oldNode.implicitName = implicitName
		oldNode.depth = depth

		if oldNode.kind == "host" then
			local instance = oldNode.hostInstance :: Instance
			applyHostProps(oldNode, newVNode.props, implicitName, false)
			reconcileChildren(oldNode, instance, newVNode.children, depth + 1, pendingEffects)
			return oldNode
		end

		if oldNode.kind == "fragment" then
			local fragChildren = if newVNode.children ~= nil
				then newVNode.children
				else newVNode.props.children
			reconcileChildren(oldNode, parentInstance, fragChildren, depth + 1, pendingEffects)
			return oldNode
		end

		reconcileComponentUpdate(oldNode, pendingEffects)
		return oldNode
	end

	local function acquireHookSlot(
		expectedKind: "state" | "effect" | "memo" | "ref",
		hookName: string
	): (MountedNode, HookSlot, boolean)
		local fiber = activeFiber
		if fiber == nil then
			error(string_format("[MiniReact] %s chỉ được gọi trong thân Function Component.", hookName), 3)
		end

		local hooks = fiber.hooks :: { HookSlot }
		local nextIdx = (fiber.hookIndex or 0) + 1
		fiber.hookIndex = nextIdx

		local existingSlot = hooks[nextIdx]
		if existingSlot == nil then
			local newSlot: HookSlot = {
				kind = expectedKind,
				value = nil,
				deps = nil,
				queue = nil,
				dispatch = nil,
				cleanup = nil,
				pendingCreate = nil,
			}
			hooks[nextIdx] = newSlot
			return fiber, newSlot, true
		end

		if existingSlot.kind ~= expectedKind then
			error(
				string_format(
					"[MiniReact] Vi phạm thứ tự Hooks tại #%d: cần '%s' nhưng nhận '%s'.",
					nextIdx,
					existingSlot.kind,
					expectedKind
				),
				3
			)
		end

		return fiber, existingSlot, false
	end

	local function useState<T>(
		initialState: T | (() -> T)
	): (T, (nextState: T | ((prevState: T) -> T)) -> ())
		local fiber, slot, isNew = acquireHookSlot("state", "React.useState")

		if isNew then
			local resolvedInitial: any = if type(initialState) == "function"
				then (initialState :: () -> T)()
				else initialState
			local queue: { StateQueueItem } = {}
			slot.value = resolvedInitial
			slot.queue = queue
			slot.dispatch = function(action: any)
				if not fiber.mounted then
					return
				end
				if #queue == 0 and type(action) ~= "function" and isSameValue(action, slot.value) then
					return
				end
				table_insert(queue, {
					isUpdater = type(action) == "function",
					payload = action,
				})
				scheduleFiberUpdate(fiber)
			end
		else
			local queue = slot.queue :: { StateQueueItem }
			if #queue > 0 then
				local nextVal = slot.value
				for i = 1, #queue do
					local item = queue[i]
					if item.isUpdater then
						nextVal = item.payload(nextVal)
					else
						nextVal = item.payload
					end
				end
				table_clear(queue)
				slot.value = nextVal
			end
		end

		return slot.value :: T, slot.dispatch :: (nextState: T | ((prevState: T) -> T)) -> ()
	end

	local function useEffect(effectFn: EffectCallback, deps: { any }?)
		if type(effectFn) ~= "function" then
			error("[MiniReact] Tham số đầu của React.useEffect phải là function.", 2)
		end

		local _fiber, slot, isNew = acquireHookSlot("effect", "React.useEffect")
		if isNew then
			slot.deps = deps
			slot.pendingCreate = effectFn
		else
			local shouldRun = if deps == nil then true else not areDepsEqual(slot.deps, deps)
			if shouldRun then
				slot.deps = deps
				slot.pendingCreate = effectFn
			end
		end
	end

	local function useMemo<T>(factory: () -> T, deps: { any }?): T
		if type(factory) ~= "function" then
			error("[MiniReact] Tham số đầu của React.useMemo phải là function.", 2)
		end

		local _fiber, slot, isNew = acquireHookSlot("memo", "React.useMemo")
		if isNew then
			slot.value = factory()
			slot.deps = deps
		elseif deps == nil or not areDepsEqual(slot.deps, deps) then
			slot.value = factory()
			slot.deps = deps
		end

		return slot.value :: T
	end

	local function useCallback<T>(callback: T, deps: { any }?): T
		return useMemo(function(): T
			return callback
		end, deps)
	end

	local function createRef<T>(initialValue: T): RefObject<T>
		return {
			current = initialValue,
		}
	end

	local function useRef<T>(initialValue: T): RefObject<T>
		local _fiber, slot, isNew = acquireHookSlot("ref", "React.useRef")
		if isNew then
			slot.value = {
				current = initialValue,
			}
		end
		return slot.value :: RefObject<T>
	end

	local function createElement(
		componentOrClass: string | ((props: any) -> any) | FragmentSymbol,
		props: PropsTable?,
		...: any
	): ReactElement
		local kindType = type(componentOrClass)
		if kindType ~= "string" and kindType ~= "function" and componentOrClass ~= FragmentSymbolObj then
			error(
				string_format("[MiniReact] Loại phần tử không hợp lệ '%s'.", typeof(componentOrClass)),
				2
			)
		end

		local rawProps: PropsTable = if props ~= nil then props else EMPTY_PROPS
		local childCount = select("#", ...)
		local rawChildren: any = nil

		if childCount == 0 then
			rawChildren = rawProps.children
		elseif childCount == 1 then
			rawChildren = ...
		else
			local packed: { [any]: any } = {}
			for i = 1, childCount do
				local item = select(i, ...)
				if item ~= nil and item ~= false then
					packed[i] = item
				end
			end
			rawChildren = packed
		end

		local finalProps: PropsTable = rawProps
		if kindType ~= "string" and childCount > 0 then
			local copiedProps: PropsTable = {}
			for k, v in pairs(rawProps) do
				copiedProps[k] = v
			end
			copiedProps.children = rawChildren
			finalProps = copiedProps
		end

		local elementKey: (string | number)? = nil
		if rawProps.key ~= nil then
			local keyType = type(rawProps.key)
			if keyType == "string" or keyType == "number" then
				elementKey = rawProps.key
			else
				elementKey = tostring(rawProps.key)
			end
		end

		local element: ReactElement = {
			type = componentOrClass,
			props = finalProps,
			key = elementKey,
			children = rawChildren,
		}
		ELEMENT_MARKER[element] = true
		return element
	end

	local handleToRootState: {
		[MountHandle]: {
			rootNode: MountedNode?,
			parentInstance: Instance,
			unmounted: boolean,
		},
	} = setmetatable({}, { __mode = "k" }) :: any

	local function updateTree(handle: MountHandle, newElement: ReactElement?)
		local state = handleToRootState[handle]
		if state == nil then
			error("[MiniReact] Handle truyền vào update không hợp lệ.", 2)
		end
		if state.unmounted then
			return
		end

		local pendingEffects: { PendingEffect } = {}
		local oldRoot = state.rootNode

		if newElement == nil then
			if oldRoot ~= nil then
				unmountNode(oldRoot, true)
				state.rootNode = nil
			end
		else
			if not isValidElement(newElement) then
				error("[MiniReact] Phần tử truyền vào update phải là ReactElement hợp lệ.", 2)
			end
			if oldRoot == nil then
				state.rootNode = mountNode(
					newElement,
					state.parentInstance,
					"__root__",
					nil,
					0,
					pendingEffects,
					false
				)
			else
				state.rootNode = reconcileNode(
					oldRoot,
					newElement,
					state.parentInstance,
					"__root__",
					nil,
					0,
					pendingEffects
				)
			end
		end

		flushPendingEffects(pendingEffects)
	end

	local function unmountTree(handle: MountHandle)
		local state = handleToRootState[handle]
		if state == nil or state.unmounted then
			return
		end
		state.unmounted = true
		if state.rootNode ~= nil then
			unmountNode(state.rootNode, true)
			state.rootNode = nil
		end
	end

	local function mount(element: ReactElement, parentInstance: Instance): MountHandle
		if not isValidElement(element) then
			error("[MiniReact] Tham số đầu của React.mount phải là ReactElement hợp lệ.", 2)
		end
		if parentInstance == nil or typeof(parentInstance) ~= "Instance" then
			error("[MiniReact] Tham số thứ hai của React.mount phải là Roblox Instance.", 2)
		end

		local pendingEffects: { PendingEffect } = {}
		local rootNode = mountNode(element, parentInstance, "__root__", nil, 0, pendingEffects, false)

		local handle: MountHandle
		handle = {
			update = function(selfOrElement: (MountHandle | ReactElement)?, maybeElement: ReactElement?)
				local nextElement: ReactElement?
				if selfOrElement == handle then
					nextElement = maybeElement
				else
					nextElement = selfOrElement :: ReactElement?
				end
				updateTree(handle, nextElement)
			end,
			unmount = function(_self: MountHandle?)
				unmountTree(handle)
			end,
		}

		handleToRootState[handle] = {
			rootNode = rootNode,
			parentInstance = parentInstance,
			unmounted = false,
		}

		flushPendingEffects(pendingEffects)
		return handle
	end

	return {
		Fragment = FragmentSymbolObj,
		Ref = RefSymbolObj,
		Event = EventProxy,
		Change = ChangeProxy,
		createElement = createElement,
		createRef = createRef,
		useRef = useRef,
		useState = useState,
		useEffect = useEffect,
		useMemo = useMemo,
		useCallback = useCallback,
		mount = mount,
		update = updateTree,
		unmount = unmountTree,
	}
end)()

return MiniReact

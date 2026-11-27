--!strict
-- CYBER X ENGINE MENU v4.0.0 — Single-File Bundle (auto-generated from src/)


export type ThemeId = "CyberRed" | "FluentViolet" | "SiriusEmerald" | "ArcticCyan"
export type KeybindMode = "Hold" | "Toggle"
export type ToastKind = "Info" | "Success" | "Warning" | "Error"
export type TabId = "Combat" | "Visuals" | "Defense" | "Movement" | "Config" | "Settings"
export type ProfileName = "Default" | "Legit" | "Rage" | "Custom"

export type FOVPositionMode = "Center" | "Mouse"
export type TargetPartMode = "Head" | "HumanoidRootPart" | "UpperTorso" | "Nearest" | "Random"
export type TargetPriorityMode = "Crosshair" | "Distance" | "LowestHP"
export type HitboxPartMode = "HumanoidRootPart" | "Head" | "UpperTorso"
export type TracerOriginMode = "Bottom" | "Center" | "Mouse"
export type ChamsDepthMode = "AlwaysOnTop" | "Occluded"

export type KeybindSetting = {
	Key: string,
	Mode: KeybindMode,
}

export type ThemePalette = {
	Id: ThemeId,
	Name: string,
	Accent: Color3,
	AccentSoft: Color3,
	BgBase: Color3,
	BgSidebar: Color3,
	BgSurface: Color3,
	BgControl: Color3,
	BgHover: Color3,
	BgInput: Color3,
	Border: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextMuted: Color3,
	Success: Color3,
	Warning: Color3,
	Danger: Color3,
}

export type EngineConfig = {
	Theme: ThemeId,
	RainbowBorderEnabled: boolean,
	RainbowSpeed: number,
	AcrylicTransparency: number,
	ShowTelemetryHud: boolean,
	MenuToggleKeybind: KeybindSetting,

	TargetLockEnabled: boolean,
	AimKeybind: KeybindSetting,
	StickyTarget: boolean,
	TargetPart: TargetPartMode,
	TargetPriority: TargetPriorityMode,
	Smoothness: number,
	AimDeadzone: number,
	PredictionEnabled: boolean,
	PredictionFactor: number,
	ProjectileSpeed: number,
	GravityDropEnabled: boolean,
	TeamCheck: boolean,
	WallCheck: boolean,
	AliveCheck: boolean,
	IgnoreForceField: boolean,
	TriggerbotEnabled: boolean,
	TriggerbotDelayMs: number,
	FovRadius: number,
	FovMode: FOVPositionMode,
	ShowFovCircle: boolean,

	EspEnabled: boolean,
	EspKeybind: KeybindSetting,
	EspTeamCheck: boolean,
	CornerBoxEnabled: boolean,
	ChamsEnabled: boolean,
	ChamsDepthMode: ChamsDepthMode,
	ShowNameAndStuds: boolean,
	HealthBarEnabled: boolean,
	WeaponDisplayEnabled: boolean,
	HeadDotEnabled: boolean,
	LookVectorEnabled: boolean,
	OffscreenArrowsEnabled: boolean,
	TargetHudEnabled: boolean,
	ActiveListEnabled: boolean,
	TracerEnabled: boolean,
	TracerOrigin: TracerOriginMode,
	TargetLockLineEnabled: boolean,
	MaxDistance: number,

	HitboxExpanderEnabled: boolean,
	HitboxScale: number,
	HitboxTransparency: number,
	HitboxPart: HitboxPartMode,

	AutoParryEnabled: boolean,
	ParryDistance: number,
	ParryReactionTime: number,
	AutoDodgeEnabled: boolean,
	PingCompensationEnabled: boolean,
	PingCompensationScale: number,

	SpeedEnabled: boolean,
	WalkSpeed: number,
	JumpPowerEnabled: boolean,
	JumpPower: number,
	FlyEnabled: boolean,
	FlySpeed: number,
	InfiniteJumpEnabled: boolean,
	NoclipEnabled: boolean,
	AntiAfkEnabled: boolean,
	FullBrightEnabled: boolean,

	StudioNpcTargets: boolean,
}

export type CombatEngine = {
	Start: () -> (),
	SyncConfig: (self: any, cfg: EngineConfig, theme: ThemePalette) -> (),
	GetLockedCharacter: () -> Model?,
	SetCallbacks: (self: any, onState: ((boolean, Model?) -> ())?, onParry: ((BasePart, number) -> ())?) -> (),
	Destroy: () -> (),
}

export type TelemetryEngine = {
	SyncConfig: (self: any, cfg: EngineConfig, theme: ThemePalette) -> (),
	SetLockedCharacter: (self: any, char: Model?) -> (),
	SetActiveLabels: (self: any, labels: { string }) -> (),
	Destroy: () -> (),
}

export type MovementEngine = {
	Start: () -> (),
	SyncConfig: (self: any, cfg: EngineConfig) -> (),
	Destroy: () -> (),
}

export type ToastItem = {
	Id: number,
	Title: string,
	Message: string,
	Kind: ToastKind,
	Duration: number,
}

export type PerformanceMetrics = {
	FPS: number,
	FrameLatencyMs: number,
	PingMs: number,
	MemoryMB: number,
}

export type PropsTable = { [any]: any }
export type RefObject<T> = { current: T }
export type ReactElement = {
	type: any,
	props: PropsTable,
	key: (string | number)?,
	children: any,
}


local __M: { [string]: any } = {}

__M["Shared/Types"] = {}

__M["Shared/Utils"] = (function()

	local Players = game:GetService("Players")
	local GuiService = game:GetService("GuiService")
	local UserInputService = game:GetService("UserInputService")

	local Utils = {}

	function Utils.GetLocalPlayer(): Player
		local lp = Players.LocalPlayer
		while lp == nil do
			Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
			lp = Players.LocalPlayer
		end
		return lp :: Player
	end

	function Utils.GetSafeGuiParent(localPlayer: Player): Instance
		local ok, coreGui = pcall(function()
			local cg = game:GetService("CoreGui")
			local _ = cg.Name
			return cg
		end)
		if ok and coreGui ~= nil then
			return coreGui
		end
		return localPlayer:WaitForChild("PlayerGui")
	end

	function Utils.GetGlobalFn(name: string): ((...any) -> ...any)?
		local okEnv, env = pcall(getfenv, 0)
		if okEnv and type(env) == "table" then
			local fn = (env :: any)[name]
			if type(fn) == "function" then
				return fn
			end
		end
		if type(_G) == "table" then
			local fn = (_G :: any)[name]
			if type(fn) == "function" then
				return fn
			end
		end
		local getgenvFn = (if okEnv and type(env) == "table" then (env :: any).getgenv else nil)
			or (if type(_G) == "table" then (_G :: any).getgenv else nil)
		if type(getgenvFn) == "function" then
			local okG, genv = pcall(getgenvFn)
			if okG and type(genv) == "table" and type((genv :: any)[name]) == "function" then
				return (genv :: any)[name]
			end
		end
		return nil
	end

	function Utils.GetSafeService(name: string): any?
		local ok, svc = pcall(function()
			return (game :: any):GetService(name)
		end)
		return if ok then svc else nil
	end

	function Utils.TryClipboard(text: string): boolean
		local fn = Utils.GetGlobalFn("setclipboard") or Utils.GetGlobalFn("toclipboard")
		if fn == nil then
			return false
		end
		local ok = pcall(fn, text)
		return ok
	end

	function Utils.TryReadFile(path: string): string?
		local readFn = Utils.GetGlobalFn("readfile")
		if readFn == nil then
			return nil
		end
		local isFileFn = Utils.GetGlobalFn("isfile")
		if isFileFn ~= nil then
			local okExists, exists = pcall(isFileFn, path)
			if not okExists or not exists then
				return nil
			end
		end
		local okRead, raw = pcall(readFn, path)
		return if okRead and type(raw) == "string" then raw else nil
	end

	function Utils.TryWriteFile(path: string, content: string): boolean
		local writeFn = Utils.GetGlobalFn("writefile")
		if writeFn == nil then
			return false
		end
		local ok = pcall(writeFn, path, content)
		return ok
	end

	function Utils.TrySendKey(keyCode: Enum.KeyCode, holdSec: number?): boolean
		local vim = Utils.GetSafeService("VirtualInputManager")
		if vim == nil then
			return false
		end
		local ok = pcall(function()
			vim:SendKeyEvent(true, keyCode, false, game)
			task.delay(holdSec or 0.04, function()
				pcall(function()
					vim:SendKeyEvent(false, keyCode, false, game)
				end)
			end)
		end)
		return ok
	end

	function Utils.TryMouseClick(x: number?, y: number?): boolean
		local vim = Utils.GetSafeService("VirtualInputManager")
		if vim ~= nil then
			local pos = UserInputService:GetMouseLocation()
			local cx, cy = x or pos.X, y or pos.Y
			local ok = pcall(function()
				vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
				task.delay(0.02, function()
					pcall(function()
						vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
					end)
				end)
			end)
			if ok then
				return true
			end
		end
		local clickFn = Utils.GetGlobalFn("mouse1click")
		if clickFn ~= nil then
			local ok = pcall(clickFn)
			return ok
		end
		return false
	end

	function Utils.TryAntiAfkPulse(): boolean
		local vu = Utils.GetSafeService("VirtualUser")
		if vu == nil then
			return false
		end
		local ok = pcall(function()
			vu:CaptureController()
			vu:ClickButton2(Vector2.zero)
		end)
		return ok
	end

	function Utils.FormatKey(keyName: string): string
		if keyName == "" or keyName == "None" then
			return "None"
		elseif keyName == "MouseButton1" then
			return "LMB"
		elseif keyName == "MouseButton2" then
			return "RMB"
		elseif keyName == "MouseButton3" then
			return "MMB"
		elseif keyName == "RightControl" then
			return "RCtrl"
		elseif keyName == "LeftControl" then
			return "LCtrl"
		elseif keyName == "RightShift" then
			return "RShift"
		elseif keyName == "LeftShift" then
			return "LShift"
		end
		return keyName
	end

	function Utils.MatchesInput(input: InputObject, keyName: string): boolean
		if keyName == "" or keyName == "None" then
			return false
		end
		if keyName == "MouseButton1" or keyName == "MouseButton2" or keyName == "MouseButton3" then
			return input.UserInputType.Name == keyName
		end
		return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == keyName
	end

	function Utils.IsInputActive(keyName: string): boolean
		if keyName == "" or keyName == "None" then
			return false
		end
		if keyName == "MouseButton1" or keyName == "MouseButton2" or keyName == "MouseButton3" then
			local ok, ut = pcall(function()
				return (Enum.UserInputType :: any)[keyName]
			end)
			return ok and ut ~= nil and UserInputService:IsMouseButtonPressed(ut)
		end
		local ok, kc = pcall(function()
			return (Enum.KeyCode :: any)[keyName]
		end)
		return ok and kc ~= nil and UserInputService:IsKeyDown(kc)
	end

	function Utils.ClampToScreen(pos: Vector2, size: Vector2, viewport: Vector2): Vector2
		local insetTop, _ = GuiService:GetGuiInset()
		local minY = insetTop.Y + 6
		local maxX = math.max(8, viewport.X - size.X - 8)
		local maxY = math.max(minY, viewport.Y - size.Y - 8)
		return Vector2.new(math.clamp(pos.X, 8, maxX), math.clamp(pos.Y, minY, maxY))
	end

	return Utils
end)()

__M["Engine/MiniReact"] = (function()



	local MiniReact = {}
	MiniReact.Fragment = { __kind = "Fragment" }

	local function makePropMarker(kind: string)
		return setmetatable({}, {
			__index = function(t, k: string)
				local m = { __kind = kind, name = k }
				rawset(t, k, m)
				return m
			end,
		})
	end

	MiniReact.Event = makePropMarker("Event")
	MiniReact.Change = makePropMarker("Change")

	local function depsChanged(prev: { any }?, nextDeps: { any }?): boolean
		if prev == nil or nextDeps == nil or #prev ~= #nextDeps then
			return true
		end
		for i = 1, #nextDeps do
			if prev[i] ~= nextDeps[i] then
				return true
			end
		end
		return false
	end

	local function normalizeChildren(raw: any, out: { { key: any, el: ReactElement } }, prefix: string?)
		if raw == nil or type(raw) ~= "table" then
			return
		end
		if raw.type ~= nil and raw.props ~= nil then
			table.insert(out, { key = if raw.key ~= nil then raw.key else (prefix or ("#" .. tostring(#out + 1))), el = raw })
			return
		end
		local len = if type(raw._len) == "number" then raw._len else #raw
		for idx = 1, len do
			local item = raw[idx]
			if item ~= nil then
				normalizeChildren(item, out, if prefix ~= nil then (prefix .. "." .. idx) else ("#" .. idx))
			end
		end
		for k, item in pairs(raw) do
			if type(k) == "string" and k ~= "_len" and type(item) == "table" and item.type ~= nil then
				table.insert(out, { key = if item.key ~= nil then item.key else k, el = item })
			end
		end
	end

	function MiniReact.createElement(compOrClass: any, props: PropsTable?, ...: any): ReactElement
		local cleanProps: PropsTable = {}
		local key: (string | number)? = nil
		if props ~= nil then
			for k, v in pairs(props) do
				if k == "key" then
					key = v
				else
					cleanProps[k] = v
				end
			end
		end
		local count = select("#", ...)
		local children: any = if count == 1 then ... elseif count > 1 then { _len = count, ... } else nil
		return { type = compOrClass, props = cleanProps, key = key, children = children }
	end

	function MiniReact.createRef<T>(init: T): RefObject<T>
		return { current = init }
	end

	local currentFiber: any = nil
	local hookIndex = 0
	local pendingEffects: { { fiber: any, hook: any } } = {}
	local dirtyRoots: { [any]: boolean } = {}
	local flushScheduled = false
	local reconcileNode: (oldNode: any, newEl: ReactElement?, parentInst: Instance, key: any, root: any) -> any

	local function scheduleDrain()
		if flushScheduled then
			return
		end
		flushScheduled = true
		task.defer(function()
			flushScheduled = false
			local queue = {}
			for r in pairs(dirtyRoots) do
				table.insert(queue, r)
			end
			table.clear(dirtyRoots)
			for _, r in ipairs(queue) do
				if r.mounted and r.rootEl ~= nil then
					r.tree = reconcileNode(r.tree, r.rootEl, r.container, "root", r)
				end
			end
			local effects = pendingEffects
			pendingEffects = {}
			for _, item in ipairs(effects) do
				local hook = item.hook
				hook.pending = false
				if item.fiber.mounted then
					if hook.cleanup ~= nil then
						pcall(hook.cleanup)
						hook.cleanup = nil
					end
					local ok, res = pcall(hook.create)
					if ok and type(res) == "function" then
						hook.cleanup = res
					end
				end
			end
		end)
	end

	local function scheduleFlush(root: any)
		dirtyRoots[root] = true
		scheduleDrain()
	end

	local function nextHook(kind: string): any
		local fiber = currentFiber
		assert(fiber ~= nil, "Hooks chỉ được gọi bên trong Function Component")
		hookIndex += 1
		local slot = fiber.hooks[hookIndex]
		if slot == nil then
			slot = { kind = kind }
			fiber.hooks[hookIndex] = slot
		end
		return slot
	end

	function MiniReact.useState<T>(init: T | (() -> T)): (T, (nextVal: T | ((prev: T) -> T)) -> ())
		local fiber = currentFiber
		local slot = nextHook("state")
		if not slot.initialized then
			slot.initialized = true
			slot.value = if type(init) == "function" then (init :: () -> T)() else init
			slot.dispatch = function(action: any)
				if not fiber.mounted or not fiber.root.mounted then
					return
				end
				local nextVal = if type(action) == "function" then action(slot.value) else action
				if nextVal ~= slot.value then
					slot.value = nextVal
					fiber.dirty = true
					scheduleFlush(fiber.root)
				end
			end
		end
		return slot.value, slot.dispatch
	end

	function MiniReact.useRef<T>(init: T): RefObject<T>
		local slot = nextHook("ref")
		if not slot.initialized then
			slot.initialized = true
			slot.value = { current = init }
		end
		return slot.value
	end

	function MiniReact.useMemo<T>(factory: () -> T, deps: { any }?): T
		local slot = nextHook("memo")
		if not slot.initialized or depsChanged(slot.deps, deps) then
			slot.initialized = true
			slot.deps = deps
			slot.value = factory()
		end
		return slot.value
	end

	function MiniReact.useCallback<T>(fn: T, deps: { any }?): T
		return MiniReact.useMemo(function()
			return fn
		end, deps)
	end

	function MiniReact.useEffect(effectFn: () -> (() -> ())?, deps: { any }?)
		local fiber = currentFiber
		local slot = nextHook("effect")
		if not slot.initialized or depsChanged(slot.deps, deps) then
			slot.initialized = true
			slot.deps = deps
			slot.create = effectFn
			if not slot.pending then
				slot.pending = true
				table.insert(pendingEffects, { fiber = fiber, hook = slot })
			end
		end
	end

	local function disconnectMap(conns: { [string]: RBXScriptConnection }?, fns: { [string]: any }?)
		if conns ~= nil then
			for _, conn in pairs(conns) do
				conn:Disconnect()
			end
			table.clear(conns)
		end
		if fns ~= nil then
			table.clear(fns)
		end
	end

	local function applyProps(inst: Instance, oldProps: PropsTable, newProps: PropsTable, node: any)
		for k in pairs(oldProps) do
			local nv = newProps[k]
			if type(k) == "table" and type(nv) ~= "function" then
				local isEv = k.__kind == "Event"
				local cMap = if isEv then node.events elseif k.__kind == "Change" then node.changes else nil
				local fMap = if isEv then node.eventFns else node.changeFns
				if cMap and cMap[k.name] ~= nil then
					cMap[k.name]:Disconnect()
					cMap[k.name] = nil
					fMap[k.name] = nil
				end
			elseif k == "ref" and nv ~= oldProps.ref and type(oldProps.ref) == "table" then
				oldProps.ref.current = nil
			end
		end

		-- Áp dụng property trước khi gắn Change; bảo vệ TextBox khi đang gõ
		node._applying = true
		local isTextBox = inst:IsA("TextBox")
		for k, v in pairs(newProps) do
			if type(k) == "string" and k ~= "ref" and k ~= "children" and oldProps[k] ~= v then
				if not (isTextBox and k == "Text" and ((inst :: TextBox):IsFocused() or (inst :: TextBox).Text == v)) then
					pcall(function()
						(inst :: any)[k] = v
					end)
				end
			end
		end
		node._applying = false

		for k, v in pairs(newProps) do
			if type(k) == "table" and type(v) == "function" then
				local isEv = k.__kind == "Event"
				if isEv or k.__kind == "Change" then
					local cMap = if isEv then node.events else node.changes
					local fMap = if isEv then node.eventFns else node.changeFns
					if cMap[k.name] == nil then
						local sig = if isEv then (inst :: any)[k.name] else inst:GetPropertyChangedSignal(k.name)
						cMap[k.name] = sig:Connect(function(...)
							local fn = if isEv or not node._applying then fMap[k.name] else nil
							if fn then
								if isEv then fn(...) else fn(inst) end
							end
						end)
					end
					fMap[k.name] = v
				end
			end
		end

		local refVal = newProps.ref
		if type(refVal) == "table" then
			refVal.current = inst
		elseif type(refVal) == "function" and oldProps.ref ~= refVal then
			refVal(inst)
		end
	end

	local function unmountNode(node: any)
		if node == nil then
			return
		end
		node.mounted = false
		if node.children ~= nil then
			for _, child in ipairs(node.children) do
				unmountNode(child)
			end
			node.children = nil
		end
		if node.child ~= nil then
			unmountNode(node.child)
			node.child = nil
		end
		if node.hooks ~= nil then
			for _, hook in ipairs(node.hooks) do
				if hook.kind == "effect" and hook.cleanup ~= nil then
					pcall(hook.cleanup)
					hook.cleanup = nil
				end
			end
			table.clear(node.hooks)
		end
		disconnectMap(node.events, node.eventFns)
		disconnectMap(node.changes, node.changeFns)
		if node.props ~= nil and type(node.props.ref) == "table" then
			node.props.ref.current = nil
		end
		if node.instance ~= nil then
			node.instance:Destroy()
			node.instance = nil
		end
		node.props = nil
		node.el = nil
	end

	local function reconcileChildren(oldChildren: { any }?, rawChildren: any, parentInst: Instance, root: any): { any }
		local nextList: { { key: any, el: ReactElement } } = {}
		normalizeChildren(rawChildren, nextList)
		local oldByKey: { [any]: any } = {}
		if oldChildren ~= nil then
			for _, child in ipairs(oldChildren) do
				oldByKey[child.key] = child
			end
		end
		local result: { any } = {}
		local used: { [any]: boolean } = {}
		for _, entry in ipairs(nextList) do
			used[entry.key] = true
			local mounted = reconcileNode(oldByKey[entry.key], entry.el, parentInst, entry.key, root)
			if mounted ~= nil then
				table.insert(result, mounted)
			end
		end
		if oldChildren ~= nil then
			for _, child in ipairs(oldChildren) do
				if not used[child.key] then
					unmountNode(child)
				end
			end
		end
		return result
	end

	reconcileNode = function(oldNode: any, newEl: ReactElement?, parentInst: Instance, key: any, root: any): any
		if newEl == nil then
			if oldNode ~= nil then
				unmountNode(oldNode)
			end
			return nil
		end
		if oldNode ~= nil and oldNode.el.type ~= newEl.type then
			unmountNode(oldNode)
			oldNode = nil
		end

		if newEl.type == MiniReact.Fragment then
			local node = oldNode or { kind = "fragment", key = key, mounted = true, children = {} }
			node.el = newEl
			node.children = reconcileChildren(node.children, newEl.children, parentInst, root)
			return node
		elseif type(newEl.type) == "function" then
			local node = oldNode or { kind = "component", key = key, mounted = true, hooks = {}, root = root, dirty = true }
			local prevFiber, prevIdx = currentFiber, hookIndex
			currentFiber, hookIndex = node, 0
			local ok, rendered = pcall(newEl.type, newEl.props)
			currentFiber, hookIndex = prevFiber, prevIdx
			if not ok then
				error(rendered, 0)
			end
			node.el = newEl
			node.dirty = false
			node.child = reconcileNode(node.child, rendered, parentInst, key, root)
			return node
		else
			local node = oldNode
			if node == nil then
				local inst = Instance.new(newEl.type :: string)
				if type(key) == "string" and string.sub(key, 1, 1) ~= "#" then
					inst.Name = key
				end
				node = {
					kind = "host", key = key, mounted = true, instance = inst,
					props = {}, events = {}, eventFns = {}, changes = {}, changeFns = {}, children = {},
				}
				applyProps(inst, {}, newEl.props, node)
				node.props = newEl.props
				node.children = reconcileChildren(nil, newEl.children, inst, root)
				inst.Parent = parentInst
			else
				applyProps(node.instance, node.props, newEl.props, node)
				node.props = newEl.props
				node.children = reconcileChildren(node.children, newEl.children, node.instance, root)
				if node.instance.Parent ~= parentInst then
					node.instance.Parent = parentInst
				end
			end
			node.el = newEl
			return node
		end
	end

	function MiniReact.mount(element: ReactElement, container: Instance)
		local root = { mounted = true, container = container, rootEl = element, tree = nil :: any }
		root.tree = reconcileNode(nil, element, container, "root", root)
		if #pendingEffects > 0 then
			scheduleDrain()
		end
		return {
			update = function(_self: any, nextEl: ReactElement)
				if root.mounted then
					root.rootEl = nextEl
					root.tree = reconcileNode(root.tree, nextEl, root.container, "root", root)
					if #pendingEffects > 0 then
						scheduleDrain()
					end
				end
			end,
			unmount = function()
				if not root.mounted then
					return
				end
				root.mounted = false
				dirtyRoots[root] = nil
				root.rootEl = nil :: any
				unmountNode(root.tree)
				root.tree = nil
			end,
		}
	end

	return MiniReact
end)()

__M["Engine/Core"] = (function()

	local RunService = game:GetService("RunService")
	local HttpService = game:GetService("HttpService")
	local StatsService = game:GetService("Stats")

	local Utils = __M["Shared/Utils"]


	local Core = {}

	local function makeTheme(id: ThemeId, name: string, accent: Color3, accentSoft: Color3): ThemePalette
		return {
			Id = id,
			Name = name,
			Accent = accent,
			AccentSoft = accentSoft,
			BgBase = Color3.fromRGB(12, 13, 18),
			BgSidebar = Color3.fromRGB(16, 18, 25),
			BgSurface = Color3.fromRGB(20, 23, 32),
			BgControl = Color3.fromRGB(25, 29, 40),
			BgHover = Color3.fromRGB(33, 38, 52),
			BgInput = Color3.fromRGB(13, 15, 22),
			Border = Color3.fromRGB(40, 46, 64),
			TextPrimary = Color3.fromRGB(240, 242, 248),
			TextSecondary = Color3.fromRGB(170, 178, 198),
			TextMuted = Color3.fromRGB(110, 118, 140),
			Success = Color3.fromRGB(16, 185, 129),
			Warning = Color3.fromRGB(245, 158, 11),
			Danger = Color3.fromRGB(239, 68, 68),
		}
	end

	Core.THEME_ORDER = { "CyberRed", "FluentViolet", "SiriusEmerald", "ArcticCyan" } :: { ThemeId }
	Core.THEME_PRESETS = {
		CyberRed = makeTheme("CyberRed", "Cyber Red", Color3.fromRGB(239, 68, 68), Color3.fromRGB(58, 22, 28)),
		FluentViolet = makeTheme("FluentViolet", "Fluent Violet", Color3.fromRGB(139, 92, 246), Color3.fromRGB(40, 28, 68)),
		SiriusEmerald = makeTheme("SiriusEmerald", "Sirius Emerald", Color3.fromRGB(16, 185, 129), Color3.fromRGB(18, 52, 42)),
		ArcticCyan = makeTheme("ArcticCyan", "Arctic Cyan", Color3.fromRGB(6, 182, 212), Color3.fromRGB(16, 48, 62)),
	} :: { [string]: ThemePalette }

	Core.RAINBOW_SEQUENCE = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(147, 51, 234)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(219, 39, 119)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(239, 68, 68)),
	})

	function Core.CreateDefaultConfig(): EngineConfig
		return {
			Theme = "CyberRed", RainbowBorderEnabled = true, RainbowSpeed = 45, AcrylicTransparency = 0.06,
			ShowTelemetryHud = true, MenuToggleKeybind = { Key = "RightControl", Mode = "Toggle" },
			TargetLockEnabled = false, AimKeybind = { Key = "MouseButton2", Mode = "Hold" },
			StickyTarget = true, TargetPart = "Head", TargetPriority = "Crosshair",
			Smoothness = 6, AimDeadzone = 2, PredictionEnabled = true, PredictionFactor = 0.14,
			ProjectileSpeed = 900, GravityDropEnabled = false, TeamCheck = true, WallCheck = true,
			AliveCheck = true, IgnoreForceField = true, TriggerbotEnabled = false, TriggerbotDelayMs = 50,
			FovRadius = 150, FovMode = "Center", ShowFovCircle = true,
			EspEnabled = false, EspKeybind = { Key = "None", Mode = "Toggle" }, EspTeamCheck = true,
			CornerBoxEnabled = true, ChamsEnabled = true, ChamsDepthMode = "AlwaysOnTop",
			ShowNameAndStuds = true, HealthBarEnabled = true, WeaponDisplayEnabled = true,
			HeadDotEnabled = false, LookVectorEnabled = false, OffscreenArrowsEnabled = false,
			TargetHudEnabled = true, ActiveListEnabled = true, TracerEnabled = false,
			TracerOrigin = "Bottom", TargetLockLineEnabled = true, MaxDistance = 1200,
			HitboxExpanderEnabled = false, HitboxScale = 5, HitboxTransparency = 0.7, HitboxPart = "HumanoidRootPart",
			AutoParryEnabled = false, ParryDistance = 15, ParryReactionTime = 0.2,
			AutoDodgeEnabled = false, PingCompensationEnabled = true, PingCompensationScale = 1.0,
			SpeedEnabled = false, WalkSpeed = 24, JumpPowerEnabled = false, JumpPower = 65,
			FlyEnabled = false, FlySpeed = 60, InfiniteJumpEnabled = false, NoclipEnabled = false,
			AntiAfkEnabled = false, FullBrightEnabled = false, StudioNpcTargets = false,
		}
	end

	function Core.CloneConfig(cfg: EngineConfig): EngineConfig
		local copy: any = {}
		for k, v in pairs(cfg :: any) do
			copy[k] = if type(v) == "table" then table.clone(v) else v
		end
		return copy :: EngineConfig
	end

	function Core.MergeConfig(raw: { [string]: any }): EngineConfig
		local base: any = Core.CreateDefaultConfig()
		for k, v in pairs(raw) do
			if base[k] ~= nil then
				if type(base[k]) == "table" and type(v) == "table" then
					base[k] = {
						Key = if type(v.Key) == "string" then v.Key else base[k].Key,
						Mode = if v.Mode == "Hold" or v.Mode == "Toggle" then v.Mode else base[k].Mode,
					}
				elseif typeof(base[k]) == typeof(v) then
					if (k == "Theme" and Core.THEME_PRESETS[v] == nil) or (type(v) == "number" and v ~= v) then
						continue
					end
					base[k] = v
				end
			end
		end
		return base :: EngineConfig
	end

	-- FastSignal gọn nhẹ, an toàn re-entrant
	local FastSignal = {}
	FastSignal.__index = FastSignal

	function Core.NewSignal()
		return setmetatable({ _listeners = {} :: { (...any) -> () } }, FastSignal)
	end

	function FastSignal:Connect(fn: (...any) -> ())
		table.insert(self._listeners, fn)
		local active = true
		return {
			Disconnect = function()
				if not active then
					return
				end
				active = false
				local idx = table.find(self._listeners, fn)
				if idx then
					table.remove(self._listeners, idx)
				end
			end,
		}
	end

	function FastSignal:Fire(...: any)
		local snapshot = table.clone(self._listeners)
		for _, fn in ipairs(snapshot) do
			task.spawn(fn, ...)
		end
	end

	function FastSignal:Destroy()
		table.clear(self._listeners)
	end

	-- ConfigManager
	local ConfigManager = {}
	ConfigManager.__index = ConfigManager

	local function patchConfig(base: EngineConfig, overrides: { [string]: any }): EngineConfig
		local out = Core.CloneConfig(base)
		local raw: any = out
		for k, v in pairs(overrides) do
			raw[k] = v
		end
		return out
	end

	local function buildPresets(): { [string]: EngineConfig }
		local def = Core.CreateDefaultConfig()
		local legit = patchConfig(def, {
			Smoothness = 11, AimDeadzone = 4, FovRadius = 95, StickyTarget = false,
			TriggerbotDelayMs = 90, HeadDotEnabled = true, ActiveListEnabled = false,
			WalkSpeed = 20, JumpPower = 55, FlySpeed = 45, AntiAfkEnabled = true,
		})
		local rage = patchConfig(def, {
			Smoothness = 1, AimDeadzone = 0, FovRadius = 320, WallCheck = false,
			TriggerbotEnabled = true, TriggerbotDelayMs = 15, HeadDotEnabled = true,
			LookVectorEnabled = true, OffscreenArrowsEnabled = true, HitboxExpanderEnabled = true,
			HitboxScale = 8, SpeedEnabled = true, WalkSpeed = 32, JumpPowerEnabled = true,
			JumpPower = 75, FlySpeed = 90, InfiniteJumpEnabled = true, AntiAfkEnabled = true,
			FullBrightEnabled = true,
		})
		return { Default = def, Legit = legit, Rage = rage, Custom = Core.CloneConfig(def) }
	end

	function Core.NewConfigManager()
		local localPlayer = Utils.GetLocalPlayer()
		local presets = buildPresets()
		local self = setmetatable({
			_lp = localPlayer,
			_presets = presets,
			_activeName = "Default" :: string,
			_config = Core.CloneConfig(presets.Default),
		}, ConfigManager)

		local saved = self:ReadStorage("Default")
		if saved ~= nil then
			self._config = saved
		end
		return self
	end

	function ConfigManager:GetConfig(): EngineConfig
		return self._config
	end

	function ConfigManager:SetConfig(cfg: EngineConfig)
		self._config = Core.CloneConfig(cfg)
	end

	function ConfigManager:GetActiveProfileName(): string
		return self._activeName
	end

	local function tryDecode(raw: any): EngineConfig?
		if type(raw) ~= "string" then
			return nil
		end
		local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		return if okDec and type(decoded) == "table" then Core.MergeConfig(decoded) else nil
	end

	function ConfigManager:ReadStorage(profileName: string): EngineConfig?
		return tryDecode(Utils.TryReadFile("CyberX_" .. profileName .. ".json"))
			or tryDecode(self._lp:GetAttribute("CyberX_Cfg_" .. profileName))
	end

	function ConfigManager:SaveProfile(profileName: string): (boolean, string)
		self._activeName = profileName
		local okEnc, json = pcall(HttpService.JSONEncode, HttpService, self._config)
		if not okEnc then
			return false, "Lỗi mã hóa JSON"
		end
		self._lp:SetAttribute("CyberX_Cfg_" .. profileName, json)
		Utils.TryWriteFile("CyberX_" .. profileName .. ".json", json)
		return true, "Đã lưu profile " .. profileName
	end

	function ConfigManager:LoadProfile(profileName: string): (EngineConfig, string)
		self._activeName = profileName
		local stored = self:ReadStorage(profileName)
		if stored ~= nil then
			self._config = stored
			return stored, "Đã nạp profile " .. profileName .. " đã lưu"
		end
		local preset = self._presets[profileName] or self._presets.Default
		self._config = Core.CloneConfig(preset)
		return self._config, "Đã nạp preset " .. profileName
	end

	function ConfigManager:ExportJson(): string
		local ok, json = pcall(HttpService.JSONEncode, HttpService, self._config)
		return if ok then json else "{}"
	end

	function ConfigManager:ImportJson(jsonStr: string): (boolean, EngineConfig?, string)
		local merged = tryDecode(jsonStr)
		if merged == nil then
			return false, nil, "JSON không hợp lệ"
		end
		self._config = merged
		return true, self._config, "Đã áp dụng cấu hình JSON"
	end

	local function resolvePingItem(): Instance?
		local net = StatsService:FindFirstChild("Network")
		local ss = if net then net:FindFirstChild("ServerStatsItem") else nil
		return if ss then ss:FindFirstChild("Data Ping") else nil
	end

	-- CoreEngine (PerformanceMonitor + ConfigManager)
	function Core.NewCoreEngine()
		local metrics: PerformanceMetrics = { FPS = 60, FrameLatencyMs = 16.6, PingMs = 0, MemoryMB = 0 }
		local emaDt = 1 / 60
		local pingItem = resolvePingItem()
		local lastProbe = 0
		local conn: RBXScriptConnection? = nil
		local engine = {
			ConfigManager = Core.NewConfigManager(),
			IsCapturingKeybind = false,
			GetMetrics = function(): PerformanceMetrics
				return metrics
			end,
			Start = function()
				if conn ~= nil then
					return
				end
				conn = RunService.RenderStepped:Connect(function(dt: number)
					emaDt = emaDt * 0.9 + math.clamp(dt, 0.001, 0.2) * 0.1
					metrics.FPS = math.round(1 / emaDt)
					metrics.FrameLatencyMs = emaDt * 1000
					metrics.MemoryMB = math.round(gcinfo() / 1024)
					if pingItem == nil then
						local now = os.clock()
						if now - lastProbe >= 1 then
							lastProbe = now
							pingItem = resolvePingItem()
						end
					end
					if pingItem ~= nil then
						local ok, val = pcall(function()
							return (pingItem :: any):GetValue()
						end)
						if ok and type(val) == "number" then
							metrics.PingMs = val
						end
					end
				end)
			end,
			Destroy = function()
				if conn ~= nil then
					conn:Disconnect()
					conn = nil
				end
			end,
		}
		return engine
	end

	return Core
end)()

__M["Engine/Combat"] = (function()

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Utils = __M["Shared/Utils"]

	type TargetEntry = { Player: Player?, Char: Model }
	type HitboxBackup = { Size: Vector3, Transparency: number, CanCollide: boolean }

	local Combat = {}

	local PROJECTILE_KEYWORDS = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" }
	local PARRY_REMOTE_NAMES = { "parryevent", "parry", "deflect", "blockevent", "block" }
	local RANDOM_PARTS = { "Head", "UpperTorso", "HumanoidRootPart" }

	function Combat.NewCombatEngine(coreEngine: any): CombatEngine
		local localPlayer = Utils.GetLocalPlayer()
		local rng = Random.new()
		local bindName = "CyberX_Combat_Step"

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.IgnoreWater = true
		rayParams.RespectCanCollide = false
		local rayFilter: { Instance } = {}

		local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
		local started = false
		local aimToggleActive = false
		local lockedChar: Model? = nil
		local lockedPart: BasePart? = nil
		local randomSlot = 1
		local lastRandomTick = os.clock()
		local lastParryTick = 0
		local lastDodgeTick = 0
		local lastTriggerTick = 0

		local expanded: { [BasePart]: HitboxBackup } = {}
		local projectileCache: { [BasePart]: boolean? } = {}
		local npcCache: { [Model]: boolean? } = {}
		local playerChars: { [Model]: boolean } = {}
		local targetBuf: { TargetEntry } = {}
		local conns: { RBXScriptConnection } = {}
		local stateCb: ((boolean, Model?) -> ())? = nil
		local parryCb: ((BasePart, number) -> ())? = nil

		local function isSameTeam(p: Player): boolean
			return localPlayer.Team ~= nil and p.Team ~= nil and localPlayer.Team == p.Team
		end

		local function isProjectile(part: BasePart): boolean
			local lower = string.lower(part.Name)
			for _, kw in ipairs(PROJECTILE_KEYWORDS) do
				if string.find(lower, kw, 1, true) then
					return true
				end
			end
			return false
		end

		local function updateCache(inst: Instance, add: boolean)
			if inst:IsA("BasePart") then
				if not add or isProjectile(inst) then
					projectileCache[inst] = if add then true else nil
				end
			elseif inst:IsA("Model") then
				if not add or inst:FindFirstChildOfClass("Humanoid") ~= nil then
					npcCache[inst] = if add then true else nil
				end
			elseif inst:IsA("Humanoid") then
				local parent = inst.Parent
				if parent and parent:IsA("Model") then
					npcCache[parent] = if add then true else nil
				end
			end
		end

		local function updateRayFilter(localChar: Model?)
			table.clear(rayFilter)
			if localChar ~= nil then
				table.insert(rayFilter, localChar)
			end
			rayParams.FilterDescendantsInstances = rayFilter
		end

		local function hasForceField(char: Model): boolean
			return cfg.IgnoreForceField and char:FindFirstChildOfClass("ForceField") ~= nil
		end

		local function isTargetValid(char: Model, checkAlive: boolean): boolean
			if hasForceField(char) then
				return false
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum == nil then
				return false
			end
			return not checkAlive or hum.Health > 0
		end

		local function resolveTargetPart(char: Model, mode: string, cam: Camera, refPoint: Vector2): BasePart?
			if mode == "Random" then
				local now = os.clock()
				if now - lastRandomTick > 0.4 then
					lastRandomTick = now
					randomSlot = rng:NextInteger(1, #RANDOM_PARTS)
				end
				mode = RANDOM_PARTS[randomSlot]
			elseif mode == "Nearest" then
				local best: BasePart? = nil
				local bestD = math.huge
				for _, name in ipairs(RANDOM_PARTS) do
					local part = char:FindFirstChild(name)
					if part and part:IsA("BasePart") then
						local sp, on = cam:WorldToViewportPoint(part.Position)
						if on and sp.Z > 0 then
							local d = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
							if d < bestD then
								bestD = d
								best = part
							end
						end
					end
				end
				if best then
					return best
				end
			end

			local found = char:FindFirstChild(mode)
			if found and found:IsA("BasePart") then
				return found
			end
			if mode == "UpperTorso" then
				local torso = char:FindFirstChild("Torso")
				if torso and torso:IsA("BasePart") then
					return torso
				end
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			return if hrp and hrp:IsA("BasePart") then hrp else nil
		end

		local function isVisible(camPos: Vector3, targetPart: BasePart, targetChar: Model): boolean
			if not cfg.WallCheck then
				return true
			end
			updateRayFilter(localPlayer.Character)
			local hit = Workspace:Raycast(camPos, targetPart.Position - camPos, rayParams)
			return hit == nil or hit.Instance:IsDescendantOf(targetChar)
		end

		local function restoreHitboxPart(part: BasePart, orig: HitboxBackup)
			if part.Parent ~= nil then
				part.Size = orig.Size
				part.Transparency = orig.Transparency
				part.CanCollide = orig.CanCollide
			end
			expanded[part] = nil
		end

		local function restoreAllHitboxes()
			for part, orig in pairs(expanded) do
				restoreHitboxPart(part, orig)
			end
		end

		local function collectTargets(out: { TargetEntry })
			table.clear(out)
			local needNpc = cfg.StudioNpcTargets
			if needNpc then
				table.clear(playerChars)
			end
			for _, p in ipairs(Players:GetPlayers()) do
				local char = p.Character
				if char ~= nil then
					if needNpc then
						playerChars[char] = true
					end
					if p ~= localPlayer and (not cfg.TeamCheck or not isSameTeam(p)) and not hasForceField(char) then
						table.insert(out, { Player = p, Char = char })
					end
				end
			end
			if needNpc then
				for m in pairs(npcCache) do
					if m.Parent == nil or not m:IsDescendantOf(Workspace) then
						npcCache[m] = nil
					elseif not playerChars[m] and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChildOfClass("Humanoid") and not hasForceField(m) then
						table.insert(out, { Player = nil, Char = m })
					end
				end
			end
		end

		local function updateHitboxes(targets: { TargetEntry }, cam: Camera)
			if not cfg.HitboxExpanderEnabled then
				if next(expanded) ~= nil then
					restoreAllHitboxes()
				end
				return
			end
			local wanted: { [BasePart]: boolean } = {}
			for _, item in ipairs(targets) do
				local hum = item.Char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local part = resolveTargetPart(item.Char, cfg.HitboxPart, cam, Vector2.zero)
					if part then
						wanted[part] = true
						if expanded[part] == nil then
							expanded[part] = {
								Size = part.Size,
								Transparency = part.Transparency,
								CanCollide = part.CanCollide,
							}
						end
						part.Size = expanded[part].Size * cfg.HitboxScale
						part.Transparency = cfg.HitboxTransparency
						part.CanCollide = false
					end
				end
			end
			for part, orig in pairs(expanded) do
				if not wanted[part] or part.Parent == nil then
					restoreHitboxPart(part, orig)
				end
			end
		end

		local function isAllowedOwner(owner: Player?): boolean
			if owner ~= nil then
				return owner ~= localPlayer and (not cfg.TeamCheck or not isSameTeam(owner))
			end
			return cfg.StudioNpcTargets
		end

		local function triggerParry(localChar: Model)
			for _, desc in ipairs(localChar:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					local low = string.lower(desc.Name)
					for _, name in ipairs(PARRY_REMOTE_NAMES) do
						if low == name then
							pcall(desc.FireServer, desc)
							return
						end
					end
				end
			end
			Utils.TrySendKey(Enum.KeyCode.F, 0.04)
			local tool = localChar:FindFirstChildOfClass("Tool")
			if tool ~= nil then
				pcall(tool.Activate, tool)
			end
		end

		local function stepAutoDefense(pingSec: number)
			if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
				return
			end
			local localChar = localPlayer.Character
			local root = if localChar then localChar:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			local hum = if localChar then localChar:FindFirstChildOfClass("Humanoid") else nil
			if localChar == nil or root == nil or hum == nil or hum.Health <= 0 then
				return
			end

			local now = os.clock()
			for obj in pairs(projectileCache) do
				if obj.Parent == nil or not obj:IsDescendantOf(Workspace) then
					projectileCache[obj] = nil
					continue
				end
				if obj:IsDescendantOf(localChar) then
					continue
				end
				local vel = obj.AssemblyLinearVelocity
				local speed = vel.Magnitude
				if speed <= 8 then
					continue
				end
				local toPlayer = root.Position - obj.Position
				local dist = toPlayer.Magnitude
				if dist >= 240 or (dist > 0.01 and vel.Unit:Dot(toPlayer.Unit) <= 0.72) then
					continue
				end
				local tti = (dist / speed) - (if cfg.PingCompensationEnabled then pingSec * cfg.PingCompensationScale else 0)
				if cfg.AutoParryEnabled and (now - lastParryTick >= 0.3) and (dist <= cfg.ParryDistance or tti <= cfg.ParryReactionTime) then
					lastParryTick = now
					triggerParry(localChar)
					if parryCb then
						parryCb(obj, math.max(tti, 0))
					end
					break
				elseif cfg.AutoDodgeEnabled and (now - lastDodgeTick >= 0.45) and tti <= 0.28 and hum.SeatPart == nil then
					lastDodgeTick = now
					local side = Vector3.new(-vel.Z, 0, vel.X)
					if side.Magnitude > 0.01 then
						hum:Move(side.Unit, true)
					end
				end
			end
		end

		local function resolveHitCharacter(inst: Instance): (Model?, Player?)
			local cur: Instance? = inst
			while cur ~= nil and cur ~= Workspace do
				if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") ~= nil then
					return cur, Players:GetPlayerFromCharacter(cur)
				end
				cur = cur.Parent
			end
			return nil, nil
		end

		local function stepTriggerbot(cam: Camera, refPoint: Vector2)
			if not cfg.TriggerbotEnabled or coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			local now = os.clock()
			if now - lastTriggerTick < math.max(cfg.TriggerbotDelayMs, 0) / 1000 then
				return
			end

			local localChar = localPlayer.Character
			local localHum = if localChar then localChar:FindFirstChildOfClass("Humanoid") else nil
			if localChar == nil or localHum == nil or localHum.Health <= 0 then
				return
			end
			updateRayFilter(localChar)
			local unitRay = cam:ViewportPointToRay(refPoint.X, refPoint.Y)
			local hit = Workspace:Raycast(unitRay.Origin, unitRay.Direction * math.max(cfg.MaxDistance, 1000), rayParams)
			if hit == nil then
				return
			end

			local hitChar, hitPlayer = resolveHitCharacter(hit.Instance)
			if hitChar == nil or hitChar == localChar or not isAllowedOwner(hitPlayer) or not isTargetValid(hitChar, cfg.AliveCheck) then
				return
			end

			lastTriggerTick = now
			local clicked = Utils.TryMouseClick(refPoint.X, refPoint.Y)
			local tool = localChar:FindFirstChildOfClass("Tool")
			if tool ~= nil and (not clicked or tool.ManualActivationOnly) then
				pcall(tool.Activate, tool)
			end
		end

		local function isAimingNow(): boolean
			if not cfg.TargetLockEnabled or coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
				return false
			end
			local key = cfg.AimKeybind.Key
			if key == "" or key == "None" then
				return true
			end
			if cfg.AimKeybind.Mode == "Toggle" then
				return aimToggleActive
			end
			return Utils.IsInputActive(key)
		end

		local function evalCandidate(char: Model, cam: Camera, refPoint: Vector2, fovLimit: number): (BasePart?, number)
			if not isTargetValid(char, cfg.AliveCheck) then
				return nil, math.huge
			end
			local part = resolveTargetPart(char, cfg.TargetPart, cam, refPoint)
			if not part or not isVisible(cam.CFrame.Position, part, char) then
				return nil, math.huge
			end
			local sp, on = cam:WorldToViewportPoint(part.Position)
			if not on or sp.Z <= 0 then
				return nil, math.huge
			end
			local fovDist = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
			if fovDist > fovLimit then
				return nil, math.huge
			end
			return part, fovDist
		end

		local function stepCombat(dt: number)
			local cam = Workspace.CurrentCamera
			if not cam then
				return
			end
			collectTargets(targetBuf)
			updateHitboxes(targetBuf, cam)

			local metrics = coreEngine.GetMetrics()
			local pingSec = math.clamp(metrics.PingMs / 1000, 0, 0.45)
			stepAutoDefense(pingSec)

			local camCenter = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
			local refPoint = if cfg.FovMode == "Mouse" then UserInputService:GetMouseLocation() else camCenter
			local aiming = isAimingNow()

			if not aiming then
				lockedChar = nil
				lockedPart = nil
			else
				if cfg.StickyTarget and lockedChar and lockedChar.Parent then
					local owner = Players:GetPlayerFromCharacter(lockedChar)
					local part = if isAllowedOwner(owner) then evalCandidate(lockedChar, cam, refPoint, cfg.FovRadius * 1.25) else nil
					if part then
						lockedPart = part
					else
						lockedChar, lockedPart = nil, nil
					end
				else
					lockedChar, lockedPart = nil, nil
				end

				if lockedPart == nil then
					local bestScore = math.huge
					for _, item in ipairs(targetBuf) do
						local part, fovDist = evalCandidate(item.Char, cam, refPoint, cfg.FovRadius)
						if part then
							local score = fovDist
							if cfg.TargetPriority == "Distance" then
								score = (part.Position - cam.CFrame.Position).Magnitude
							elseif cfg.TargetPriority == "LowestHP" then
								local hum = item.Char:FindFirstChildOfClass("Humanoid")
								score = if hum then hum.Health else math.huge
							end
							if score < bestScore then
								bestScore = score
								lockedChar = item.Char
								lockedPart = part
							end
						end
					end
				end

				if lockedPart then
					local aimPos = lockedPart.Position
					if cfg.PredictionEnabled then
						local vel = lockedPart.AssemblyLinearVelocity
						local travelTime = if cfg.ProjectileSpeed > 10
							then (aimPos - cam.CFrame.Position).Magnitude / cfg.ProjectileSpeed
							else 0
						aimPos += vel * (cfg.PredictionFactor + pingSec + travelTime)
						if cfg.GravityDropEnabled and travelTime > 0 then
							aimPos += Vector3.new(0, 0.5 * Workspace.Gravity * travelTime * travelTime, 0)
						end
					end

					local aimScreen, _ = cam:WorldToViewportPoint(aimPos)
					local inDeadzone = cfg.AimDeadzone > 0
						and aimScreen.Z > 0
						and (Vector2.new(aimScreen.X, aimScreen.Y) - camCenter).Magnitude <= cfg.AimDeadzone
					if not inDeadzone and (aimPos - cam.CFrame.Position).Magnitude > 0.01 then
						local targetCF = CFrame.lookAt(cam.CFrame.Position, aimPos)
						if cfg.Smoothness <= 1 then
							cam.CFrame = targetCF
						else
							local alpha = math.clamp(dt * math.max(22 - cfg.Smoothness, 1.5), 0, 1)
							cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
						end
					end
				end
			end

			if stateCb then
				stateCb(aiming, lockedChar)
			end

			stepTriggerbot(cam, refPoint)
		end

		return {
			Start = function()
				if started then
					return
				end
				started = true
				table.clear(projectileCache)
				table.clear(npcCache)
				for _, desc in ipairs(Workspace:GetDescendants()) do
					updateCache(desc, true)
				end
				table.insert(conns, Workspace.DescendantAdded:Connect(function(inst: Instance)
					updateCache(inst, true)
				end))
				table.insert(conns, Workspace.DescendantRemoving:Connect(function(inst: Instance)
					updateCache(inst, false)
				end))
				RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 5, stepCombat)
				table.insert(conns, UserInputService.InputBegan:Connect(function(input: InputObject, gp: boolean)
					if coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
						return
					end
					if gp and input.UserInputType == Enum.UserInputType.Keyboard then
						return
					end
					if cfg.TargetLockEnabled and cfg.AimKeybind.Mode == "Toggle" and Utils.MatchesInput(input, cfg.AimKeybind.Key) then
						aimToggleActive = not aimToggleActive
					end
				end))
			end,
			SyncConfig = function(_self: any, nextCfg: EngineConfig, _theme: ThemePalette)
				cfg = nextCfg
				if cfg.AimKeybind.Mode ~= "Toggle" or not cfg.TargetLockEnabled then
					aimToggleActive = false
				end
				if not cfg.HitboxExpanderEnabled and next(expanded) ~= nil then
					restoreAllHitboxes()
				end
			end,
			GetLockedCharacter = function(): Model?
				return lockedChar
			end,
			SetCallbacks = function(_self: any, onState: ((boolean, Model?) -> ())?, onParry: ((BasePart, number) -> ())?)
				stateCb = onState
				parryCb = onParry
			end,
			Destroy = function()
				started = false
				pcall(function()
					RunService:UnbindFromRenderStep(bindName)
				end)
				for _, c in ipairs(conns) do
					c:Disconnect()
				end
				table.clear(conns)
				lockedChar = nil
				lockedPart = nil
				if stateCb then
					pcall(stateCb, false, nil)
				end
				stateCb = nil
				parryCb = nil
				restoreAllHitboxes()
				table.clear(projectileCache)
				table.clear(npcCache)
				table.clear(playerChars)
				table.clear(targetBuf)
			end,
		}
	end

	return Combat
end)()

__M["Engine/Telemetry"] = (function()

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")
	local GuiService = game:GetService("GuiService")
	local TextService = game:GetService("TextService")

	local Utils = __M["Shared/Utils"]


	local Telemetry = {}
	local MAX_POOL, MAX_HIGHLIGHTS, MAX_WATERMARK = 48, 30, 24
	local LOCKED_COLOR = Color3.fromRGB(46, 255, 132)
	local LOOK_RAY_COLOR = Color3.fromRGB(240, 242, 248)
	local DARK_OUTLINE = Color3.fromRGB(10, 12, 16)

	type TargetEntry = { Name: string, Char: Model, Root: BasePart, Head: BasePart?, Hum: Humanoid, Dist: number }
	type WmRow = { Row: Frame, Accent: Frame, Text: TextLabel }
	type PoolItem = {
		Root: Frame, Corners: { Frame }, HpBg: Frame, HpFill: Frame,
		TopText: TextLabel, BotText: TextLabel, HeadDot: Frame, LookRay: Frame,
		Tracer: Frame, Arrow: Frame, ArrowTop: Frame, ArrowBot: Frame, Highlight: Highlight,
	}

	local function healthColor(ratio: number): Color3
		local r = math.clamp(ratio, 0, 1)
		if r >= 0.5 then
			local t = (r - 0.5) * 2
			return Color3.new(1 - 0.82 * t, 0.86 + 0.14 * t, 0.2 + 0.26 * t)
		end
		return Color3.new(1, 0.22 + 0.64 * (r * 2), 0.22)
	end

	local function setRect(frame: Frame, x: number, y: number, w: number, h: number, color: Color3)
		frame.BackgroundColor3, frame.Position, frame.Size, frame.Visible = color, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), true
	end

	local function setLine(frame: Frame, x1: number, y1: number, x2: number, y2: number, thick: number, color: Color3)
		local dx, dy = x2 - x1, y2 - y1
		local len = math.sqrt(dx * dx + dy * dy)
		if len < 2 then frame.Visible = false; return end
		frame.BackgroundColor3, frame.Position = color, UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
		frame.Size, frame.Rotation, frame.Visible = UDim2.fromOffset(len, thick), math.deg(math.atan2(dy, dx)), true
	end

	local function projectSegment(cam: Camera, p1: Vector3, sp1: Vector3, p2: Vector3, sp2: Vector3): (number, number, number, number, boolean)
		if sp1.Z <= 0.1 and sp2.Z <= 0.1 then return 0, 0, 0, 0, false end
		local a, b = sp1, sp2
		if sp1.Z <= 0.1 then a = cam:WorldToViewportPoint(p2:Lerp(p1, math.clamp((sp2.Z - 0.15) / (sp2.Z - sp1.Z), 0, 1)))
		elseif sp2.Z <= 0.1 then b = cam:WorldToViewportPoint(p1:Lerp(p2, math.clamp((sp1.Z - 0.15) / (sp1.Z - sp2.Z), 0, 1))) end
		return a.X, a.Y, b.X, b.Y, true
	end

	local function measureLabelWidth(label: string): number
		local ok, bounds = pcall(function() return TextService:GetTextSize(label, 11, Enum.Font.Code, Vector2.new(400, 20)) end)
		if ok and typeof(bounds) == "Vector2" then return math.max(math.ceil(bounds.X) + 16, 40) end
		return math.max(#label * 7 + 16, 40)
	end

	local function sortByDist(a: TargetEntry, b: TargetEntry): boolean return a.Dist < b.Dist end

	local function mkFrame(parent: Instance, size: UDim2, pos: UDim2?, bg: Color3?, trans: number?, anchor: Vector2?, vis: boolean?): Frame
		local f = Instance.new("Frame")
		f.Size, f.BorderSizePixel = size, 0
		if pos then f.Position = pos end
		if bg then f.BackgroundColor3 = bg end
		if trans ~= nil then f.BackgroundTransparency = trans end
		if anchor then f.AnchorPoint = anchor end
		if vis ~= nil then f.Visible = vis end
		f.Parent = parent
		return f
	end

	local function mkText(parent: Instance, font: Enum.Font, size: number, color: Color3, pos: UDim2?, boxSize: UDim2?, align: Enum.TextXAlignment?): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3 = 1, font, size, color
		if pos then l.Position = pos end
		if boxSize then l.Size = boxSize end
		if align then l.TextXAlignment = align end
		l.Parent = parent
		return l
	end

	local function mkStroke(parent: Instance, thick: number, color: Color3, trans: number?): UIStroke
		local s = Instance.new("UIStroke")
		s.Thickness, s.Color = thick, color
		if trans ~= nil then s.Transparency = trans end
		s.Parent = parent
		return s
	end

	local function mkCorner(parent: Instance, radius: UDim) Instance.new("UICorner", parent).CornerRadius = radius end

	local function mkWing(parent: Instance, y: number, w: number, h: number, rot: number, z: number, color: Color3): Frame
		local f = mkFrame(parent, UDim2.fromOffset(w, h), UDim2.fromOffset(8, y), color, nil, Vector2.new(0.5, 0.5))
		f.Rotation, f.ZIndex = rot, z
		return f
	end

	function Telemetry.NewTelemetryEngine(initialCfg: EngineConfig, initialTheme: ThemePalette): TelemetryEngine
		local localPlayer = Utils.GetLocalPlayer()
		local cfg, theme = initialCfg, initialTheme
		local lockedChar: Model? = nil
		local destroyed = false

		local gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "CyberX_Telemetry", false, true
		gui.ZIndexBehavior, gui.DisplayOrder = Enum.ZIndexBehavior.Sibling, 50
		gui.Parent = Utils.GetSafeGuiParent(localPlayer)

		local chamsFolder = Instance.new("Folder")
		chamsFolder.Name, chamsFolder.Parent = "CyberX_Chams", gui

		local fovFrame = mkFrame(gui, UDim2.new(), nil, nil, 1, Vector2.new(0.5, 0.5), false)
		mkCorner(fovFrame, UDim.new(1, 0))
		local fovStroke = mkStroke(fovFrame, 1.5, theme.Accent, 0.25)
		local lockLine = mkFrame(gui, UDim2.new(), nil, LOCKED_COLOR, nil, Vector2.new(0.5, 0.5), false)

		-- Target Info HUD (dưới-giữa phía trên hotbar)
		local targetHud = mkFrame(gui, UDim2.fromOffset(248, 54), UDim2.new(0.5, 0, 1, -92), theme.BgSurface, 0.08, Vector2.new(0.5, 1), false)
		targetHud.ClipsDescendants, targetHud.ZIndex = true, 10
		mkCorner(targetHud, UDim.new(0, 6))
		local hudStroke = mkStroke(targetHud, 1, theme.Border)
		local hudAccent = mkFrame(targetHud, UDim2.new(0, 2, 1, 0), UDim2.new(), theme.Accent)
		local hudName = mkText(targetHud, Enum.Font.GothamBold, 12, theme.TextPrimary, UDim2.fromOffset(12, 7), UDim2.new(1, -68, 0, 16), Enum.TextXAlignment.Left)
		hudName.TextTruncate = Enum.TextTruncate.AtEnd
		local hudDist = mkText(targetHud, Enum.Font.Code, 11, theme.TextSecondary, UDim2.new(1, -56, 0, 7), UDim2.fromOffset(46, 16), Enum.TextXAlignment.Right)
		local hudTool = mkText(targetHud, Enum.Font.Code, 10, theme.TextMuted, UDim2.fromOffset(12, 23), UDim2.new(1, -104, 0, 14), Enum.TextXAlignment.Left)
		hudTool.TextTruncate = Enum.TextTruncate.AtEnd
		local hudHpLabel = mkText(targetHud, Enum.Font.Code, 10, theme.TextSecondary, UDim2.new(1, -94, 0, 23), UDim2.fromOffset(84, 14), Enum.TextXAlignment.Right)
		local hudHpBg = mkFrame(targetHud, UDim2.new(1, -22, 0, 4), UDim2.new(0, 12, 1, -11), theme.BgInput)
		mkCorner(hudHpBg, UDim.new(1, 0))
		local hudHpFill = mkFrame(hudHpBg, UDim2.fromScale(1, 1))
		mkCorner(hudHpFill, UDim.new(1, 0))

		-- Active Modules Watermark (góc trên-phải)
		local topInsetY = 36
		pcall(function() topInsetY = GuiService:GetGuiInset().Y end)
		local wmContainer = mkFrame(gui, UDim2.fromOffset(260, 0), UDim2.new(1, -12, 0, topInsetY + 10), nil, 1, Vector2.new(1, 0), false)
		wmContainer.AutomaticSize, wmContainer.ZIndex = Enum.AutomaticSize.Y, 10
		local wmLayout = Instance.new("UIListLayout")
		wmLayout.HorizontalAlignment, wmLayout.SortOrder, wmLayout.Padding, wmLayout.Parent = Enum.HorizontalAlignment.Right, Enum.SortOrder.LayoutOrder, UDim.new(0, 2), wmContainer

		local wmRows: { WmRow } = {}
		local function createWmRow(): WmRow
			local row = mkFrame(wmContainer, UDim2.fromOffset(80, 20), nil, theme.BgSurface, 0.14, nil, false)
			return {
				Row = row,
				Accent = mkFrame(row, UDim2.fromOffset(2, 20), UDim2.new(1, -2, 0, 0), theme.Accent),
				Text = mkText(row, Enum.Font.Code, 11, theme.TextPrimary, UDim2.fromOffset(6, 0), UDim2.new(1, -14, 1, 0), Enum.TextXAlignment.Right),
			}
		end
		for i = 1, MAX_WATERMARK do wmRows[i] = createWmRow() end

		local activeLabels: { string } = {}
		local function refreshWatermark()
			if destroyed or not cfg.ActiveListEnabled or #activeLabels == 0 then
				wmContainer.Visible = false
				for i = 1, #wmRows do wmRows[i].Row.Visible = false end
				return
			end
			for i, lbl in ipairs(activeLabels) do
				local item = wmRows[i] or createWmRow()
				wmRows[i] = item
				item.Row.LayoutOrder, item.Row.Size = i, UDim2.fromOffset(measureLabelWidth(lbl), 20)
				item.Row.BackgroundColor3, item.Accent.BackgroundColor3 = theme.BgSurface, theme.Accent
				item.Text.TextColor3, item.Text.Text, item.Row.Visible = theme.TextPrimary, lbl, true
			end
			for i = #activeLabels + 1, #wmRows do wmRows[i].Row.Visible = false end
			wmContainer.Visible = true
		end

		local function applyTheme()
			targetHud.BackgroundColor3, hudStroke.Color, hudAccent.BackgroundColor3 = theme.BgSurface, theme.Border, theme.Accent
			hudName.TextColor3, hudDist.TextColor3, hudTool.TextColor3, hudHpBg.BackgroundColor3 = theme.TextPrimary, theme.TextSecondary, theme.TextMuted, theme.BgInput
			refreshWatermark()
		end
		applyTheme()

		-- Object Pool ESP
		local pool: { PoolItem } = {}
		for i = 1, MAX_POOL do
			local container = mkFrame(gui, UDim2.fromScale(1, 1), nil, nil, 1, nil, false)
			local corners: { Frame } = {}
			for k = 1, 8 do corners[k] = mkFrame(container, UDim2.new(), nil, nil, nil, nil, false) end
			local hpBg = mkFrame(container, UDim2.new(), nil, Color3.fromRGB(16, 18, 24), nil, nil, false)
			local hpFill = mkFrame(hpBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 1), nil, nil, Vector2.new(0, 1))
			local topText = mkText(container, Enum.Font.GothamBold, 11, Color3.fromRGB(245, 247, 252), nil, UDim2.fromOffset(180, 16))
			topText.TextStrokeTransparency, topText.AnchorPoint, topText.Visible = 0.35, Vector2.new(0.5, 1), false
			local botText = mkText(container, Enum.Font.Code, 10, Color3.fromRGB(190, 200, 220), nil, UDim2.fromOffset(160, 14))
			botText.TextStrokeTransparency, botText.AnchorPoint, botText.Visible = 0.4, Vector2.new(0.5, 0), false

			local headDot = mkFrame(container, UDim2.fromOffset(6, 6), nil, nil, nil, Vector2.new(0.5, 0.5), false)
			headDot.ZIndex = 2
			mkCorner(headDot, UDim.new(1, 0))
			mkStroke(headDot, 1, DARK_OUTLINE)

			local lookRay = mkFrame(container, UDim2.new(), nil, nil, nil, Vector2.new(0.5, 0.5), false)
			local tracer = mkFrame(gui, UDim2.new(), nil, nil, nil, Vector2.new(0.5, 0.5), false)
			local arrow = mkFrame(gui, UDim2.fromOffset(16, 16), nil, nil, 1, Vector2.new(0.5, 0.5), false)
			mkWing(arrow, 5, 12, 4, 38, 1, DARK_OUTLINE)
			mkWing(arrow, 11, 12, 4, -38, 1, DARK_OUTLINE)
			local arrowTop = mkWing(arrow, 5, 10, 2, 38, 2, theme.Accent)
			local arrowBot = mkWing(arrow, 11, 10, 2, -38, 2, theme.Accent)

			local hl = Instance.new("Highlight")
			hl.Enabled, hl.Parent = false, chamsFolder

			pool[i] = {
				Root = container, Corners = corners, HpBg = hpBg, HpFill = hpFill,
				TopText = topText, BotText = botText, HeadDot = headDot, LookRay = lookRay,
				Tracer = tracer, Arrow = arrow, ArrowTop = arrowTop, ArrowBot = arrowBot, Highlight = hl,
			}
		end

		local function hideItem(item: PoolItem)
			item.Root.Visible, item.Tracer.Visible, item.Arrow.Visible = false, false, false
			item.Highlight.Enabled, item.Highlight.Adornee = false, nil
		end

		local function hidePoolFrom(startIdx: number)
			for i = startIdx, MAX_POOL do
				local item = pool[i]
				if item.Root.Visible or item.Tracer.Visible or item.Arrow.Visible or item.Highlight.Enabled then hideItem(item) end
			end
		end

		local targets: { TargetEntry } = {}
		local targetPool: { TargetEntry } = {}
		local targetCount = 0
		local npcCache: { [Model]: boolean } = {}
		local npcConns: { RBXScriptConnection } = {}
		local npcSeeded = false
		local playerChars: { [Model]: boolean } = {}

		local function trackNpcInst(inst: Instance, add: boolean)
			if inst:IsA("Model") then
				if not add or inst:FindFirstChildOfClass("Humanoid") ~= nil then
					npcCache[inst] = if add then true else nil
				end
			elseif inst:IsA("Humanoid") then
				local parent = inst.Parent
				if parent and parent:IsA("Model") then
					npcCache[parent] = if add then true else nil
				end
			end
		end

		local function syncNpcTracking()
			if cfg.StudioNpcTargets then
				if not npcSeeded then
					npcSeeded = true
					for _, desc in ipairs(Workspace:GetDescendants()) do
						trackNpcInst(desc, true)
					end
					table.insert(npcConns, Workspace.DescendantAdded:Connect(function(inst: Instance)
						trackNpcInst(inst, true)
					end))
					table.insert(npcConns, Workspace.DescendantRemoving:Connect(function(inst: Instance)
						trackNpcInst(inst, false)
					end))
				end
			elseif npcSeeded then
				npcSeeded = false
				for _, c in ipairs(npcConns) do
					c:Disconnect()
				end
				table.clear(npcConns)
				table.clear(npcCache)
			end
		end
		syncNpcTracking()

		local function tryPushChar(name: string, char: Model, camPos: Vector3)
			local rootObj, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
			if not rootObj or not rootObj:IsA("BasePart") or not hum or hum.Health <= 0 then return end
			local dist = (rootObj.Position - camPos).Magnitude
			if dist > cfg.MaxDistance then return end
			targetCount += 1
			local headObj = char:FindFirstChild("Head")
			local head = if headObj and headObj:IsA("BasePart") then headObj else nil
			local existing: TargetEntry? = targetPool[targetCount]
			if existing == nil then
				local created: TargetEntry = { Name = name, Char = char, Root = rootObj, Head = head, Hum = hum, Dist = dist }
				targetPool[targetCount], targets[targetCount] = created, created
			else
				existing.Name, existing.Char, existing.Root, existing.Head, existing.Hum, existing.Dist = name, char, rootObj, head, hum, dist
				targets[targetCount] = existing
			end
		end

		local function collectTargets(camPos: Vector3)
			table.clear(targets)
			targetCount = 0
			if cfg.StudioNpcTargets then table.clear(playerChars) end
			for _, p in ipairs(Players:GetPlayers()) do
				local char = p.Character
				if char then
					if cfg.StudioNpcTargets then playerChars[char] = true end
					if p ~= localPlayer and not (cfg.EspTeamCheck and localPlayer.Team ~= nil and p.Team == localPlayer.Team) then
						tryPushChar(p.DisplayName, char, camPos)
					end
				end
			end
			if cfg.StudioNpcTargets then
				for m in pairs(npcCache) do
					if m.Parent == nil or not m:IsDescendantOf(Workspace) then
						npcCache[m] = nil
					elseif not playerChars[m] then
						tryPushChar(m.Name, m, camPos)
					end
				end
			end
		end

		local lastHudChar: Model? = nil
		local displayedHpRatio, lastHudDist, lastHudHp, lastHudMaxHp, lastHudTool = 1, -1, -1, -1, ""

		local function updateTargetHud(camPos: Vector3, dt: number)
			local char = lockedChar
			local hum = if char and char.Parent then char:FindFirstChildOfClass("Humanoid") else nil
			local rObj = if char and char.Parent then (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Head")) else nil
			local root = if rObj and rObj:IsA("BasePart") then rObj else nil
			if not cfg.TargetHudEnabled or char == nil or not hum or not root then
				targetHud.Visible, lastHudChar = false, nil
				return
			end

			local switched = (char ~= lastHudChar)
			if switched then
				lastHudChar = char
				local p = Players:GetPlayerFromCharacter(char)
				hudName.Text = if p then p.DisplayName else char.Name
				lastHudDist, lastHudHp, lastHudMaxHp, lastHudTool = -1, -1, -1, ""
			end

			local maxHp = math.max(hum.MaxHealth, 1)
			local targetRatio = math.clamp(hum.Health / maxHp, 0, 1)
			displayedHpRatio = if switched then targetRatio else displayedHpRatio + (targetRatio - displayedHpRatio) * math.min(dt * 14, 1)
			local hpCol = healthColor(displayedHpRatio)
			hudHpFill.Size, hudHpFill.BackgroundColor3 = UDim2.fromScale(math.clamp(displayedHpRatio, 0, 1), 1), hpCol

			local distInt = math.floor((root.Position - camPos).Magnitude)
			if distInt ~= lastHudDist then
				lastHudDist = distInt
				hudDist.Text = string.format("%dm", distInt)
			end

			local hpInt, maxHpInt = math.max(math.floor(hum.Health + 0.5), 0), math.max(math.floor(maxHp + 0.5), 1)
			if hpInt ~= lastHudHp or maxHpInt ~= lastHudMaxHp then
				lastHudHp, lastHudMaxHp = hpInt, maxHpInt
				hudHpLabel.Text, hudHpLabel.TextColor3 = string.format("%d / %d HP", hpInt, maxHpInt), hpCol
			end

			local tool = char:FindFirstChildOfClass("Tool")
			local toolName = if tool then tool.Name else "No Tool"
			if toolName ~= lastHudTool then
				lastHudTool, hudTool.Text = toolName, toolName
			end
			targetHud.Visible = true
		end

		local function renderStep(dt: number)
			local cam = Workspace.CurrentCamera
			if not cam then return end
			local vp, camPos = cam.ViewportSize, cam.CFrame.Position
			local fovCenter = if cfg.FovMode == "Mouse" then UserInputService:GetMouseLocation() else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

			fovFrame.Visible = cfg.ShowFovCircle and cfg.TargetLockEnabled
			if fovFrame.Visible then
				fovFrame.Position, fovFrame.Size = UDim2.fromOffset(fovCenter.X, fovCenter.Y), UDim2.fromOffset(cfg.FovRadius * 2, cfg.FovRadius * 2)
				fovStroke.Color = if lockedChar ~= nil then LOCKED_COLOR else theme.Accent
			end

			local showLock = false
			if cfg.TargetLockLineEnabled and lockedChar and lockedChar.Parent then
				local lObj = lockedChar:FindFirstChild("Head") or lockedChar:FindFirstChild("HumanoidRootPart")
				if lObj and lObj:IsA("BasePart") then
					local sp, on = cam:WorldToViewportPoint(lObj.Position)
					if on and sp.Z > 0 then
						setLine(lockLine, fovCenter.X, fovCenter.Y, sp.X, sp.Y, 1.5, LOCKED_COLOR)
						showLock = lockLine.Visible
					end
				end
			end
			if not showLock then lockLine.Visible = false end

			updateTargetHud(camPos, dt)

			if not cfg.EspEnabled then
				hidePoolFrom(1)
				return
			end

			collectTargets(camPos)
			table.sort(targets, sortByDist)

			local tracerOrigin = if cfg.TracerOrigin == "Bottom" then Vector2.new(vp.X * 0.5, vp.Y)
				elseif cfg.TracerOrigin == "Mouse" then UserInputService:GetMouseLocation()
				else Vector2.new(vp.X * 0.5, vp.Y * 0.5)
			local arrowRadius = math.min(220, math.min(vp.X, vp.Y) * 0.42)
			local count = math.min(#targets, MAX_POOL)
			hidePoolFrom(count + 1)

			for i = 1, count do
				local item = pool[i]

				local t = targets[i]
				local isLocked = (lockedChar == t.Char)
				local boxColor = if isLocked then LOCKED_COLOR else theme.Accent

				local showChams = cfg.ChamsEnabled and i <= MAX_HIGHLIGHTS
				item.Highlight.Enabled = showChams
				item.Highlight.Adornee = if showChams then t.Char else nil
				if showChams then
					item.Highlight.FillColor, item.Highlight.OutlineColor, item.Highlight.FillTransparency = boxColor, Color3.new(1, 1, 1), 0.68
					item.Highlight.DepthMode = if cfg.ChamsDepthMode == "AlwaysOnTop" then Enum.HighlightDepthMode.AlwaysOnTop else Enum.HighlightDepthMode.Occluded
				end

				local topPt, onTop = cam:WorldToViewportPoint(t.Root.Position + Vector3.new(0, 3.1, 0))
				local botPt, onBot = cam:WorldToViewportPoint(t.Root.Position - Vector3.new(0, 3.3, 0))
				if (not onTop and not onBot) or topPt.Z <= 0.1 or botPt.Z <= 0.1 then
					item.Root.Visible, item.Tracer.Visible = false, false
					item.Arrow.Visible = cfg.OffscreenArrowsEnabled
					if cfg.OffscreenArrowsEnabled then
						local rel = cam.CFrame:PointToObjectSpace(t.Root.Position)
						local dx, dy = rel.X, -rel.Y
						local mag = math.sqrt(dx * dx + dy * dy)
						if mag < 1e-4 then dx, dy = 0, 1 else dx /= mag; dy /= mag end
						item.Arrow.Position = UDim2.fromOffset(vp.X * 0.5 + dx * arrowRadius, vp.Y * 0.5 + dy * arrowRadius)
						item.Arrow.Rotation = math.deg(math.atan2(dy, dx))
						item.ArrowTop.BackgroundColor3, item.ArrowBot.BackgroundColor3 = boxColor, boxColor
					end
					continue
				end

				item.Arrow.Visible, item.Root.Visible = false, true
				local h = math.max(math.abs(botPt.Y - topPt.Y), 14)
				local w = h * 0.58
				local cx = (topPt.X + botPt.X) * 0.5
				local x1, y1 = cx - w * 0.5, math.min(topPt.Y, botPt.Y)
				local x2, y2 = x1 + w, y1 + h

				if cfg.CornerBoxEnabled then
					local s, th = math.max(w * 0.26, 4), 1.6
					setRect(item.Corners[1], x1, y1, s, th, boxColor)
					setRect(item.Corners[2], x1, y1, th, s, boxColor)
					setRect(item.Corners[3], x2 - s, y1, s, th, boxColor)
					setRect(item.Corners[4], x2 - th, y1, th, s, boxColor)
					setRect(item.Corners[5], x1, y2 - th, s, th, boxColor)
					setRect(item.Corners[6], x1, y2 - s, th, s, boxColor)
					setRect(item.Corners[7], x2 - s, y2 - th, s, th, boxColor)
					setRect(item.Corners[8], x2 - th, y2 - s, th, s, boxColor)
				else
					for k = 1, 8 do item.Corners[k].Visible = false end
				end

				item.HpBg.Visible = cfg.HealthBarEnabled
				if cfg.HealthBarEnabled then
					local ratio = math.clamp(t.Hum.Health / math.max(t.Hum.MaxHealth, 1), 0, 1)
					item.HpBg.Position, item.HpBg.Size = UDim2.fromOffset(x1 - 6, y1), UDim2.fromOffset(3, h)
					item.HpFill.Size, item.HpFill.BackgroundColor3 = UDim2.fromScale(1, ratio), healthColor(ratio)
				end

				item.TopText.Visible = cfg.ShowNameAndStuds
				if cfg.ShowNameAndStuds then
					item.TopText.Position, item.TopText.Text = UDim2.fromOffset(cx, y1 - 3), string.format("%s [%dm]", t.Name, math.floor(t.Dist))
				end

				local tool = if cfg.WeaponDisplayEnabled then t.Char:FindFirstChildOfClass("Tool") else nil
				item.BotText.Visible = (tool ~= nil)
				if tool then item.BotText.Position, item.BotText.Text = UDim2.fromOffset(cx, y2 + 2), tool.Name end

				local head = t.Head
				local showDot, showRay = false, false
				if head and head.Parent then
					local hPos = head.Position
					local hSp, hOn = cam:WorldToViewportPoint(hPos)
					if cfg.HeadDotEnabled and hOn and hSp.Z > 0.1 then
						item.HeadDot.BackgroundColor3, item.HeadDot.Position, showDot = boxColor, UDim2.fromOffset(hSp.X, hSp.Y), true
					end
					if cfg.LookVectorEnabled then
						local tipPos = hPos + head.CFrame.LookVector * 12
						local tSp, _ = cam:WorldToViewportPoint(tipPos)
						local lx1, ly1, lx2, ly2, okSeg = projectSegment(cam, hPos, hSp, tipPos, tSp)
						if okSeg then
							setLine(item.LookRay, lx1, ly1, lx2, ly2, 1.5, if isLocked then LOCKED_COLOR else LOOK_RAY_COLOR)
							showRay = item.LookRay.Visible
						end
					end
				end
				item.HeadDot.Visible = showDot
				if not showRay then item.LookRay.Visible = false end

				if cfg.TracerEnabled then setLine(item.Tracer, tracerOrigin.X, tracerOrigin.Y, cx, y2, 1.2, boxColor) else item.Tracer.Visible = false end
			end
		end

		local conn = RunService.RenderStepped:Connect(renderStep)

		return {
			SyncConfig = function(_self: any, nextCfg: EngineConfig, nextTheme: ThemePalette)
				if destroyed then return end
				cfg, theme = nextCfg, nextTheme
				syncNpcTracking()
				applyTheme()
			end,
			SetLockedCharacter = function(_self: any, char: Model?) if not destroyed then lockedChar = char end end,
			SetActiveLabels = function(_self: any, labels: { string })
				if destroyed then return end
				table.clear(activeLabels)
				if type(labels) == "table" then
					for _, lbl in ipairs(labels) do
						if type(lbl) == "string" and lbl ~= "" then table.insert(activeLabels, lbl) end
					end
				end
				table.sort(activeLabels, function(a: string, b: string): boolean return if #a ~= #b then #a > #b else a < b end)
				refreshWatermark()
			end,
			Destroy = function()
				if destroyed then return end
				destroyed = true
				conn:Disconnect()
				for _, c in ipairs(npcConns) do c:Disconnect() end
				table.clear(npcConns)
				npcSeeded = false
				lockedChar, lastHudChar = nil, nil
				table.clear(targets); table.clear(targetPool); table.clear(npcCache); table.clear(playerChars); table.clear(activeLabels)
				for i = 1, #pool do hideItem(pool[i]) end
				pcall(function() gui:Destroy() end)
			end,
		}
	end

	return Telemetry
end)()

__M["Engine/Movement"] = (function()

	local Lighting = game:GetService("Lighting")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Utils = __M["Shared/Utils"]

	type JumpBackup = { Power: number, UseJumpPower: boolean }
	type LightingBackup = {
		Brightness: number,
		ClockTime: number,
		FogEnd: number,
		GlobalShadows: boolean,
		Ambient: Color3,
	}

	local Movement = {}

	local FULLBRIGHT_AMBIENT = Color3.fromRGB(178, 178, 178)

	function Movement.NewMovementEngine(coreEngine: any): MovementEngine
		local localPlayer = Utils.GetLocalPlayer()
		local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
		local started = false
		local conns: { RBXScriptConnection } = {}

		local trackedHum: Humanoid? = nil
		local origWalkSpeed: number? = nil
		local origJump: JumpBackup? = nil

		local flyRoot: BasePart? = nil
		local flyHum: Humanoid? = nil
		local origPlatformStand = false
		local flyAtt: Attachment? = nil
		local flyVel: LinearVelocity? = nil
		local flyAlign: AlignOrientation? = nil

		local noclipOrig: { [BasePart]: boolean } = {}
		local origLighting: LightingBackup? = nil

		local function restoreSpeed()
			if origWalkSpeed ~= nil and trackedHum ~= nil and trackedHum.Parent ~= nil then
				trackedHum.WalkSpeed = origWalkSpeed
			end
			origWalkSpeed = nil
		end

		local function restoreJump()
			if origJump ~= nil and trackedHum ~= nil and trackedHum.Parent ~= nil then
				trackedHum.JumpPower = origJump.Power
				trackedHum.UseJumpPower = origJump.UseJumpPower
			end
			origJump = nil
		end

		local function syncHumanoidStats(hum: Humanoid?)
			if hum ~= trackedHum then
				restoreSpeed()
				restoreJump()
				trackedHum = hum
			end
			if hum == nil then
				return
			end

			if cfg.SpeedEnabled and hum.Health > 0 then
				if origWalkSpeed == nil then
					origWalkSpeed = hum.WalkSpeed
				end
				if hum.WalkSpeed ~= cfg.WalkSpeed then
					hum.WalkSpeed = cfg.WalkSpeed
				end
			elseif origWalkSpeed ~= nil then
				restoreSpeed()
			end

			if cfg.JumpPowerEnabled and hum.Health > 0 then
				if origJump == nil then
					origJump = {
						Power = hum.JumpPower,
						UseJumpPower = hum.UseJumpPower,
					}
				end
				if not hum.UseJumpPower then
					hum.UseJumpPower = true
				end
				if hum.JumpPower ~= cfg.JumpPower then
					hum.JumpPower = cfg.JumpPower
				end
			elseif origJump ~= nil then
				restoreJump()
			end
		end

		local function cleanupFly()
			if flyVel ~= nil then
				flyVel:Destroy()
				flyVel = nil
			end
			if flyAlign ~= nil then
				flyAlign:Destroy()
				flyAlign = nil
			end
			if flyAtt ~= nil then
				flyAtt:Destroy()
				flyAtt = nil
			end
			if flyHum ~= nil and flyHum.Parent ~= nil then
				flyHum.PlatformStand = origPlatformStand
				if not origPlatformStand and flyHum.Health > 0 and flyHum.SeatPart == nil then
					flyHum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
			flyHum = nil
			flyRoot = nil
		end

		local function ensureFlyRig(root: BasePart, hum: Humanoid, cam: Camera)
			local valid = flyRoot == root
				and flyHum == hum
				and flyAtt ~= nil and flyAtt.Parent == root
				and flyVel ~= nil and flyVel.Parent == root
				and flyAlign ~= nil and flyAlign.Parent == root
			if valid then
				return
			end

			cleanupFly()
			flyRoot = root
			flyHum = hum
			origPlatformStand = hum.PlatformStand
			hum.PlatformStand = true

			local att = Instance.new("Attachment")
			att.Name = "CyberX_FlyAttachment"
			att.Parent = root
			flyAtt = att

			local lv = Instance.new("LinearVelocity")
			lv.Name = "CyberX_FlyVelocity"
			lv.Attachment0 = att
			lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
			lv.RelativeTo = Enum.ActuatorRelativeTo.World
			lv.MaxForce = 1e6
			lv.VectorVelocity = Vector3.zero
			lv.Parent = root
			flyVel = lv

			local ao = Instance.new("AlignOrientation")
			ao.Name = "CyberX_FlyAlign"
			ao.Attachment0 = att
			ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
			ao.RigidityEnabled = false
			ao.MaxTorque = 1e6
			ao.Responsiveness = 45
			ao.CFrame = cam.CFrame.Rotation
			ao.Parent = root
			flyAlign = ao
		end

		local function resolveRoot(char: Model?): BasePart?
			if char == nil then
				return nil
			end
			local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
			return if hrp and hrp:IsA("BasePart") then hrp else nil
		end

		local function stepFly(char: Model?, hum: Humanoid?)
			local root = resolveRoot(char)
			local cam = Workspace.CurrentCamera
			if not cfg.FlyEnabled or char == nil or root == nil or hum == nil or hum.Health <= 0 or hum.SeatPart ~= nil or cam == nil then
				if flyRoot ~= nil or flyVel ~= nil or flyAlign ~= nil or flyAtt ~= nil then
					cleanupFly()
				end
				return
			end

			ensureFlyRig(root, hum, cam)
			if not hum.PlatformStand then
				hum.PlatformStand = true
			end

			local camCF = cam.CFrame
			local move = Vector3.zero
			if UserInputService:GetFocusedTextBox() == nil then
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then
					move += camCF.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then
					move -= camCF.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then
					move += camCF.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then
					move -= camCF.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
					move += Vector3.yAxis
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
					move -= Vector3.yAxis
				end
			end

			if flyVel ~= nil then
				flyVel.VectorVelocity = if move.Magnitude > 0.001 then move.Unit * cfg.FlySpeed else Vector3.zero
			end
			if flyAlign ~= nil then
				flyAlign.CFrame = camCF.Rotation
			end
		end

		local function restoreNoclip()
			for part, origCollide in pairs(noclipOrig) do
				if part.Parent ~= nil then
					part.CanCollide = origCollide
				end
				noclipOrig[part] = nil
			end
		end

		local function stepNoclip()
			if not cfg.NoclipEnabled then
				if next(noclipOrig) ~= nil then
					restoreNoclip()
				end
				return
			end
			local char = localPlayer.Character
			if char == nil then
				if next(noclipOrig) ~= nil then
					restoreNoclip()
				end
				return
			end

			for part, origCollide in pairs(noclipOrig) do
				if part.Parent == nil or not part:IsDescendantOf(char) then
					if part.Parent ~= nil then
						part.CanCollide = origCollide
					end
					noclipOrig[part] = nil
				end
			end

			for _, desc in ipairs(char:GetDescendants()) do
				if desc:IsA("BasePart") then
					if noclipOrig[desc] == nil then
						noclipOrig[desc] = desc.CanCollide
					end
					if desc.CanCollide then
						desc.CanCollide = false
					end
				end
			end
		end

		local function applyFullBright()
			if origLighting == nil then
				origLighting = {
					Brightness = Lighting.Brightness,
					ClockTime = Lighting.ClockTime,
					FogEnd = Lighting.FogEnd,
					GlobalShadows = Lighting.GlobalShadows,
					Ambient = Lighting.Ambient,
				}
			end
			if Lighting.Brightness ~= 2 then
				Lighting.Brightness = 2
			end
			if Lighting.ClockTime ~= 14 then
				Lighting.ClockTime = 14
			end
			if Lighting.FogEnd ~= 100000 then
				Lighting.FogEnd = 100000
			end
			if Lighting.GlobalShadows then
				Lighting.GlobalShadows = false
			end
			if Lighting.Ambient ~= FULLBRIGHT_AMBIENT then
				Lighting.Ambient = FULLBRIGHT_AMBIENT
			end
		end

		local function restoreFullBright()
			if origLighting == nil then
				return
			end
			Lighting.Brightness = origLighting.Brightness
			Lighting.ClockTime = origLighting.ClockTime
			Lighting.FogEnd = origLighting.FogEnd
			Lighting.GlobalShadows = origLighting.GlobalShadows
			Lighting.Ambient = origLighting.Ambient
			origLighting = nil
		end

		return {
			Start = function()
				if started then
					return
				end
				started = true

				table.insert(conns, RunService.Heartbeat:Connect(function()
					local char = localPlayer.Character
					local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
					syncHumanoidStats(hum)
					stepFly(char, hum)
					if cfg.FullBrightEnabled then
						applyFullBright()
					elseif origLighting ~= nil then
						restoreFullBright()
					end
				end))

				table.insert(conns, RunService.Stepped:Connect(stepNoclip))

				table.insert(conns, UserInputService.JumpRequest:Connect(function()
					if not cfg.InfiniteJumpEnabled or cfg.FlyEnabled or UserInputService:GetFocusedTextBox() ~= nil then
						return
					end
					local char = localPlayer.Character
					local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
					if hum and hum.Health > 0 then
						hum:ChangeState(Enum.HumanoidStateType.Jumping)
					end
				end))

				table.insert(conns, localPlayer.Idled:Connect(function()
					if cfg.AntiAfkEnabled then
						Utils.TryAntiAfkPulse()
					end
				end))

				if cfg.FullBrightEnabled then
					applyFullBright()
				end
			end,
			SyncConfig = function(_self: any, nextCfg: EngineConfig)
				cfg = nextCfg
				if not cfg.SpeedEnabled then
					restoreSpeed()
				end
				if not cfg.JumpPowerEnabled then
					restoreJump()
				end
				if not cfg.FlyEnabled then
					cleanupFly()
				end
				if not cfg.NoclipEnabled then
					restoreNoclip()
				end
				if cfg.FullBrightEnabled then
					if started then
						applyFullBright()
					end
				else
					restoreFullBright()
				end
			end,
			Destroy = function()
				started = false
				for _, c in ipairs(conns) do
					c:Disconnect()
				end
				table.clear(conns)
				cleanupFly()
				restoreNoclip()
				restoreSpeed()
				restoreJump()
				restoreFullBright()
				trackedHum = nil
			end,
		}
	end

	return Movement
end)()

__M["UI/FeatureCatalog"] = (function()



	type TabMeta = {
		id: TabId,
		label: string,
	}

	type ControlDef = {
		id: string,
		tab: TabId,
		section: string,
		kind: "Toggle" | "Slider" | "Dropdown" | "Keybind",
		label: string,
		key: string,
		keywords: string,
		min: number?,
		max: number?,
		step: number?,
		decimals: number?,
		suffix: string?,
		options: { string }?,
	}

	local Catalog = {}

	Catalog.TABS = {
		{ id = "Combat", label = "Combat & Aim" },
		{ id = "Visuals", label = "Visuals & ESP" },
		{ id = "Defense", label = "Hitbox & Defense" },
		{ id = "Movement", label = "Movement & Misc" },
		{ id = "Config", label = "Profiles & Config" },
		{ id = "Settings", label = "Settings & Theme" },
	} :: { TabMeta }

	Catalog.ITEMS = {
		-- TAB 1: COMBAT
		{ id = "c_lock", tab = "Combat", section = "Target Lock", kind = "Toggle", label = "Target Lock", key = "TargetLockEnabled", keywords = "aimbot lock target" },
		{ id = "c_key", tab = "Combat", section = "Target Lock", kind = "Keybind", label = "Aim Keybind", key = "AimKeybind", keywords = "keybind hold toggle" },
		{ id = "c_sticky", tab = "Combat", section = "Target Lock", kind = "Toggle", label = "Sticky Target", key = "StickyTarget", keywords = "sticky keep" },
		{ id = "c_part", tab = "Combat", section = "Targeting", kind = "Dropdown", label = "Target Part", key = "TargetPart", keywords = "head torso nearest random", options = { "Head", "UpperTorso", "HumanoidRootPart", "Nearest", "Random" } },
		{ id = "c_prio", tab = "Combat", section = "Targeting", kind = "Dropdown", label = "Priority", key = "TargetPriority", keywords = "crosshair distance hp", options = { "Crosshair", "Distance", "LowestHP" } },
		{ id = "c_smooth", tab = "Combat", section = "Targeting", kind = "Slider", label = "Smoothness", key = "Smoothness", keywords = "smooth lerp", min = 1, max = 20, step = 1, decimals = 0, suffix = "" },
		{ id = "c_deadzone", tab = "Combat", section = "Targeting", kind = "Slider", label = "Aim Deadzone", key = "AimDeadzone", keywords = "deadzone jitter pixel smooth", min = 0, max = 20, step = 1, decimals = 0, suffix = "px" },
		{ id = "c_pred", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Velocity Prediction", key = "PredictionEnabled", keywords = "prediction velocity" },
		{ id = "c_pred_f", tab = "Combat", section = "Prediction & Checks", kind = "Slider", label = "Prediction Factor", key = "PredictionFactor", keywords = "lead factor", min = 0, max = 0.4, step = 0.01, decimals = 2, suffix = "s" },
		{ id = "c_proj_spd", tab = "Combat", section = "Prediction & Checks", kind = "Slider", label = "Projectile Speed", key = "ProjectileSpeed", keywords = "ballistic speed", min = 100, max = 2500, step = 50, decimals = 0, suffix = "" },
		{ id = "c_grav", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Gravity Drop Compensation", key = "GravityDropEnabled", keywords = "gravity drop" },
		{ id = "c_team", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Team Check", key = "TeamCheck", keywords = "team check" },
		{ id = "c_wall", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Wall Check (Raycast)", key = "WallCheck", keywords = "wall visibility raycast" },
		{ id = "c_alive", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Alive Check", key = "AliveCheck", keywords = "alive health check dead" },
		{ id = "c_ff", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Ignore ForceField", key = "IgnoreForceField", keywords = "forcefield shield invulnerable" },
		{ id = "c_trig", tab = "Combat", section = "Triggerbot", kind = "Toggle", label = "Triggerbot", key = "TriggerbotEnabled", keywords = "triggerbot auto fire shoot click" },
		{ id = "c_trig_d", tab = "Combat", section = "Triggerbot", kind = "Slider", label = "Triggerbot Delay", key = "TriggerbotDelayMs", keywords = "triggerbot delay reaction ms", min = 0, max = 500, step = 5, decimals = 0, suffix = "ms" },
		{ id = "c_fov_show", tab = "Combat", section = "FOV Circle", kind = "Toggle", label = "Show FOV Circle", key = "ShowFovCircle", keywords = "fov circle" },
		{ id = "c_fov_r", tab = "Combat", section = "FOV Circle", kind = "Slider", label = "FOV Radius", key = "FovRadius", keywords = "fov radius", min = 30, max = 500, step = 5, decimals = 0, suffix = "px" },
		{ id = "c_fov_m", tab = "Combat", section = "FOV Circle", kind = "Dropdown", label = "FOV Anchor", key = "FovMode", keywords = "mouse center", options = { "Center", "Mouse" } },

		-- TAB 2: VISUALS
		{ id = "v_esp", tab = "Visuals", section = "ESP Master", kind = "Toggle", label = "Enable ESP", key = "EspEnabled", keywords = "esp visuals master" },
		{ id = "v_key", tab = "Visuals", section = "ESP Master", kind = "Keybind", label = "ESP Keybind", key = "EspKeybind", keywords = "esp keybind" },
		{ id = "v_team", tab = "Visuals", section = "ESP Master", kind = "Toggle", label = "Team Check", key = "EspTeamCheck", keywords = "esp team" },
		{ id = "v_box", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "2D Corner Box", key = "CornerBoxEnabled", keywords = "box 2d corner" },
		{ id = "v_chams", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Highlight Chams", key = "ChamsEnabled", keywords = "chams highlight" },
		{ id = "v_depth", tab = "Visuals", section = "Overlays", kind = "Dropdown", label = "Chams Depth", key = "ChamsDepthMode", keywords = "always occluded", options = { "AlwaysOnTop", "Occluded" } },
		{ id = "v_name", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Name & Studs", key = "ShowNameAndStuds", keywords = "name distance studs" },
		{ id = "v_hp", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Health Bar", key = "HealthBarEnabled", keywords = "hp health bar" },
		{ id = "v_wep", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Weapon Tag", key = "WeaponDisplayEnabled", keywords = "weapon tool" },
		{ id = "v_hdot", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Head Dot", key = "HeadDotEnabled", keywords = "head dot circle esp" },
		{ id = "v_look", tab = "Visuals", section = "Overlays", kind = "Toggle", label = "Look Vector", key = "LookVectorEnabled", keywords = "look vector direction ray esp" },
		{ id = "v_arrows", tab = "Visuals", section = "HUD & Indicators", kind = "Toggle", label = "Offscreen Arrows", key = "OffscreenArrowsEnabled", keywords = "offscreen arrows radar indicator edge" },
		{ id = "v_thud", tab = "Visuals", section = "HUD & Indicators", kind = "Toggle", label = "Target HUD", key = "TargetHudEnabled", keywords = "target hud card hp info" },
		{ id = "v_alist", tab = "Visuals", section = "HUD & Indicators", kind = "Toggle", label = "Active Feature List", key = "ActiveListEnabled", keywords = "active list watermark arraylist hud" },
		{ id = "v_tracer", tab = "Visuals", section = "Tracers & Distance", kind = "Toggle", label = "Tracers", key = "TracerEnabled", keywords = "tracer line" },
		{ id = "v_torig", tab = "Visuals", section = "Tracers & Distance", kind = "Dropdown", label = "Tracer Origin", key = "TracerOrigin", keywords = "bottom center mouse", options = { "Bottom", "Center", "Mouse" } },
		{ id = "v_lockl", tab = "Visuals", section = "Tracers & Distance", kind = "Toggle", label = "Target Lock Line", key = "TargetLockLineEnabled", keywords = "lock line" },
		{ id = "v_dist", tab = "Visuals", section = "Tracers & Distance", kind = "Slider", label = "Max Render Distance", key = "MaxDistance", keywords = "max distance", min = 100, max = 3000, step = 50, decimals = 0, suffix = "m" },

		-- TAB 3: DEFENSE
		{ id = "d_hb", tab = "Defense", section = "Hitbox Expander", kind = "Toggle", label = "Hitbox Expander", key = "HitboxExpanderEnabled", keywords = "hitbox expander" },
		{ id = "d_hbs", tab = "Defense", section = "Hitbox Expander", kind = "Slider", label = "Scale Multiplier", key = "HitboxScale", keywords = "scale size", min = 1, max = 10, step = 0.5, decimals = 1, suffix = "x" },
		{ id = "d_hbt", tab = "Defense", section = "Hitbox Expander", kind = "Slider", label = "Transparency", key = "HitboxTransparency", keywords = "transparency", min = 0, max = 1, step = 0.05, decimals = 2, suffix = "" },
		{ id = "d_hbp", tab = "Defense", section = "Hitbox Expander", kind = "Dropdown", label = "Hitbox Part", key = "HitboxPart", keywords = "root head", options = { "HumanoidRootPart", "Head", "UpperTorso" } },
		{ id = "d_parry", tab = "Defense", section = "Auto Defense", kind = "Toggle", label = "Auto Parry", key = "AutoParryEnabled", keywords = "parry deflect" },
		{ id = "d_pdist", tab = "Defense", section = "Auto Defense", kind = "Slider", label = "Parry Distance", key = "ParryDistance", keywords = "parry distance", min = 5, max = 40, step = 1, decimals = 0, suffix = "m" },
		{ id = "d_ptti", tab = "Defense", section = "Auto Defense", kind = "Slider", label = "Reaction Time (TTI)", key = "ParryReactionTime", keywords = "tti time", min = 0.05, max = 0.6, step = 0.02, decimals = 2, suffix = "s" },
		{ id = "d_dodge", tab = "Defense", section = "Auto Defense", kind = "Toggle", label = "Auto Dodge", key = "AutoDodgeEnabled", keywords = "dodge evade" },
		{ id = "d_ping", tab = "Defense", section = "Auto Defense", kind = "Toggle", label = "Ping Compensation", key = "PingCompensationEnabled", keywords = "ping compensation" },
		{ id = "d_pings", tab = "Defense", section = "Auto Defense", kind = "Slider", label = "Ping Scale", key = "PingCompensationScale", keywords = "ping compensation scale multiplier", min = 0, max = 2, step = 0.1, decimals = 1, suffix = "x" },

		-- TAB 4: MOVEMENT & MISC
		{ id = "m_spd_on", tab = "Movement", section = "Speed & Jump", kind = "Toggle", label = "Speed Boost", key = "SpeedEnabled", keywords = "speed walkspeed fast run movement" },
		{ id = "m_spd", tab = "Movement", section = "Speed & Jump", kind = "Slider", label = "Walk Speed", key = "WalkSpeed", keywords = "walkspeed speed velocity movement", min = 16, max = 200, step = 1, decimals = 0, suffix = "" },
		{ id = "m_jmp_on", tab = "Movement", section = "Speed & Jump", kind = "Toggle", label = "Jump Power", key = "JumpPowerEnabled", keywords = "jump power high boost movement" },
		{ id = "m_jmp", tab = "Movement", section = "Speed & Jump", kind = "Slider", label = "Jump Height", key = "JumpPower", keywords = "jumppower jump height power movement", min = 50, max = 250, step = 1, decimals = 0, suffix = "" },
		{ id = "m_fly_on", tab = "Movement", section = "Flight & Physics", kind = "Toggle", label = "Fly", key = "FlyEnabled", keywords = "fly flight hover air wasd movement" },
		{ id = "m_fly_spd", tab = "Movement", section = "Flight & Physics", kind = "Slider", label = "Fly Speed", key = "FlySpeed", keywords = "fly speed flight velocity movement", min = 20, max = 300, step = 5, decimals = 0, suffix = "" },
		{ id = "m_inf_jmp", tab = "Movement", section = "Flight & Physics", kind = "Toggle", label = "Infinite Jump", key = "InfiniteJumpEnabled", keywords = "infinite jump air double movement" },
		{ id = "m_noclip", tab = "Movement", section = "Flight & Physics", kind = "Toggle", label = "Noclip", key = "NoclipEnabled", keywords = "noclip wall phase collide movement" },
		{ id = "m_afk", tab = "Movement", section = "Misc & World", kind = "Toggle", label = "Anti-AFK", key = "AntiAfkEnabled", keywords = "anti afk idle kick pulse misc" },
		{ id = "m_fb", tab = "Movement", section = "Misc & World", kind = "Toggle", label = "FullBright", key = "FullBrightEnabled", keywords = "fullbright lighting bright night vision world misc" },

		-- TAB 6: SETTINGS
		{ id = "s_theme", tab = "Settings", section = "Appearance", kind = "Dropdown", label = "Theme Preset", key = "Theme", keywords = "theme color", options = { "CyberRed", "FluentViolet", "SiriusEmerald", "ArcticCyan" } },
		{ id = "s_rb", tab = "Settings", section = "Appearance", kind = "Toggle", label = "Rainbow Border", key = "RainbowBorderEnabled", keywords = "rainbow border" },
		{ id = "s_rbs", tab = "Settings", section = "Appearance", kind = "Slider", label = "Rainbow Speed", key = "RainbowSpeed", keywords = "rainbow speed", min = 10, max = 180, step = 5, decimals = 0, suffix = "" },
		{ id = "s_trans", tab = "Settings", section = "Appearance", kind = "Slider", label = "Window Transparency", key = "AcrylicTransparency", keywords = "glass transparency", min = 0, max = 0.4, step = 0.02, decimals = 2, suffix = "" },
		{ id = "s_hud", tab = "Settings", section = "System", kind = "Toggle", label = "Header Telemetry HUD", key = "ShowTelemetryHud", keywords = "fps ping hud" },
		{ id = "s_mkey", tab = "Settings", section = "System", kind = "Keybind", label = "Menu Toggle Key", key = "MenuToggleKeybind", keywords = "menu toggle key" },
		{ id = "s_npc", tab = "Settings", section = "System", kind = "Toggle", label = "Studio NPC Targets", key = "StudioNpcTargets", keywords = "npc studio test" },
	} :: { ControlDef }

	return Catalog
end)()

__M["UI/Components"] = (function()

	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")


	local Utils = __M["Shared/Utils"]
	local React = __M["Engine/MiniReact"]


	local e = React.createElement
	local useState = React.useState
	local useEffect = React.useEffect
	local useRef = React.useRef
	local Event = React.Event
	local Change = React.Change

	local Components = {}
	local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	function Components.SectionHeader(props: { title: string, theme: ThemePalette, layoutOrder: number })
		return e("Frame", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		},
			e("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = string.upper(props.title),
				TextSize = 10,
				TextColor3 = props.theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
		)
	end

	function Components.ToggleRow(props: { label: string, value: boolean, onChange: (boolean) -> (), theme: ThemePalette, layoutOrder: number })
		local trackRef = useRef(nil :: Frame?)
		local knobRef = useRef(nil :: Frame?)

		useEffect(function()
			if trackRef.current then
				TweenService:Create(trackRef.current, TWEEN_FAST, {
					BackgroundColor3 = if props.value then props.theme.Accent else props.theme.BgInput,
				}):Play()
			end
			if knobRef.current then
				TweenService:Create(knobRef.current, TWEEN_FAST, {
					Position = if props.value then UDim2.new(1, -15, 0.5, -6) else UDim2.fromOffset(3, 3),
				}):Play()
			end
			return nil
		end, { props.value, props.theme.Accent, props.theme.BgInput })

		return e("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = props.theme.BgControl,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = props.layoutOrder,
			[Event.Activated] = function()
				props.onChange(not props.value)
			end,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
			e("TextLabel", {
				Size = UDim2.new(1, -56, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			e("Frame", {
				ref = trackRef,
				Size = UDim2.fromOffset(36, 18),
				Position = UDim2.new(1, -46, 0.5, -9),
				BackgroundColor3 = if props.value then props.theme.Accent else props.theme.BgInput,
				BorderSizePixel = 0,
			},
				e("UICorner", { CornerRadius = UDim.new(1, 0) }),
				e("Frame", {
					ref = knobRef,
					Size = UDim2.fromOffset(12, 12),
					Position = if props.value then UDim2.new(1, -15, 0.5, -6) else UDim2.fromOffset(3, 3),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
				}, e("UICorner", { CornerRadius = UDim.new(1, 0) }))
			)
		)
	end

	function Components.SliderRow(props: {
		label: string,
		value: number,
		min: number,
		max: number,
		step: number,
		decimals: number,
		suffix: string,
		onChange: (number) -> (),
		theme: ThemePalette,
		layoutOrder: number,
	})
		local dragging, setDragging = useState(false)
		local trackRef = useRef(nil :: TextButton?)
		local boxRef = useRef(nil :: TextBox?)
		local fmt = "%." .. tostring(props.decimals) .. "f"
		local displayText = string.format(fmt, props.value) .. props.suffix
		local latestRef = useRef({ props = props, fmt = fmt })
		latestRef.current.props = props
		latestRef.current.fmt = fmt

		local function applyX(posX: number)
			local tr = trackRef.current
			if not tr or tr.AbsoluteSize.X <= 0 then
				return
			end
			local cur = latestRef.current
			local p = cur.props
			local ratio = math.clamp((posX - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
			local raw = p.min + (p.max - p.min) * ratio
			local snapped = math.round(raw / p.step) * p.step
			local clamped = math.clamp(tonumber(string.format(cur.fmt, snapped)) or p.min, p.min, p.max)
			if clamped == 0 then
				clamped = 0
			end
			if clamped ~= p.value then
				p.onChange(clamped)
			end
		end

		useEffect(function()
			if not dragging then
				return nil
			end
			local c1 = UserInputService.InputChanged:Connect(function(inp: InputObject)
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					applyX(inp.Position.X)
				end
			end)
			local c2 = UserInputService.InputEnded:Connect(function(inp: InputObject)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					setDragging(false)
				end
			end)
			return function()
				c1:Disconnect()
				c2:Disconnect()
			end
		end, { dragging })

		local ratio = math.clamp((props.value - props.min) / math.max(props.max - props.min, 0.0001), 0, 1)

		return e("Frame", {
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = props.theme.BgControl,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
			e("TextLabel", {
				Size = UDim2.new(1, -96, 0, 22),
				Position = UDim2.fromOffset(12, 4),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			e("TextBox", {
				ref = boxRef,
				Size = UDim2.fromOffset(70, 18),
				Position = UDim2.new(1, -80, 0, 6),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Code,
				Text = displayText,
				TextSize = 11,
				TextColor3 = props.theme.Accent,
				ClearTextOnFocus = true,
				[Event.FocusLost] = function()
					local box = boxRef.current
					if not box then
						return
					end
					local clean = string.gsub(box.Text, "[^%d%.%-]", "")
					local num = tonumber(clean)
					if num and num == num then
						local clamped = math.clamp(num, props.min, props.max)
						local rounded = math.clamp(tonumber(string.format(fmt, clamped)) or props.min, props.min, props.max)
						if rounded == 0 then
							rounded = 0
						end
						box.Text = string.format(fmt, rounded) .. props.suffix
						if rounded ~= props.value then
							props.onChange(rounded)
						end
					else
						box.Text = displayText
					end
				end,
			}, e("UICorner", { CornerRadius = UDim.new(0, 4) })),
			e("TextButton", {
				ref = trackRef,
				Size = UDim2.new(1, -24, 0, 6),
				Position = UDim2.fromOffset(12, 33),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				[Event.InputBegan] = function(a: any, b: any)
					local inp: InputObject? = if typeof(b) == "Instance" and (b :: Instance):IsA("InputObject")
						then (b :: InputObject)
						elseif typeof(a) == "Instance" and (a :: Instance):IsA("InputObject")
						then (a :: InputObject)
						else nil
					if inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
						setDragging(true)
						applyX(inp.Position.X)
					end
				end,
			},
				e("UICorner", { CornerRadius = UDim.new(1, 0) }),
				e("Frame", {
					Size = UDim2.fromScale(ratio, 1),
					BackgroundColor3 = props.theme.Accent,
					BorderSizePixel = 0,
				}, e("UICorner", { CornerRadius = UDim.new(1, 0) }))
			)
		)
	end

	function Components.DropdownRow(props: {
		label: string,
		value: string,
		options: { string },
		onChange: (string) -> (),
		theme: ThemePalette,
		layoutOrder: number,
	})
		local open, setOpen = useState(false)
		local children: { any } = {
			e("UICorner", { key = "cr", CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { key = "st", Color = props.theme.Border, Thickness = 1 }),
			e("TextButton", {
				key = "hdr",
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundTransparency = 1,
				Text = "",
				[Event.Activated] = function()
					setOpen(not open)
				end,
			},
				e("TextLabel", {
					Size = UDim2.new(0.55, 0, 1, 0),
					Position = UDim2.fromOffset(12, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = props.label,
					TextSize = 12,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				e("TextLabel", {
					Size = UDim2.new(0.4, -12, 1, 0),
					Position = UDim2.new(0.6, 0, 0, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.Code,
					Text = props.value .. (if open then "  [-]" else "  [+]"),
					TextSize = 11,
					TextColor3 = props.theme.Accent,
					TextXAlignment = Enum.TextXAlignment.Right,
				})
			),
		}

		if open then
			local optBtns: { any } = {
				e("UIListLayout", { key = "l", Padding = UDim.new(0, 3) }),
				e("UIPadding", { key = "p", PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
			}
			for idx, opt in ipairs(props.options) do
				local active = (opt == props.value)
				table.insert(optBtns, e("TextButton", {
					key = "opt_" .. opt,
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundColor3 = if active then props.theme.AccentSoft else props.theme.BgInput,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamMedium,
					Text = opt,
					TextSize = 11,
					TextColor3 = if active then props.theme.Accent else props.theme.TextSecondary,
					LayoutOrder = idx,
					[Event.Activated] = function()
						props.onChange(opt)
						setOpen(false)
					end,
				}, e("UICorner", { CornerRadius = UDim.new(0, 4) })))
			end
			table.insert(children, e("Frame", {
				key = "opts",
				Position = UDim2.fromOffset(0, 36),
				Size = UDim2.new(1, 0, 0, #props.options * 29 + 8),
				BackgroundTransparency = 1,
			}, optBtns))
		end

		return e("Frame", {
			Size = UDim2.new(1, 0, 0, if open then (36 + #props.options * 29 + 8) else 36),
			BackgroundColor3 = props.theme.BgControl,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = props.layoutOrder,
		}, children)
	end

	function Components.KeybindRow(props: {
		label: string,
		value: KeybindSetting,
		coreEngine: any,
		onChange: (KeybindSetting) -> (),
		theme: ThemePalette,
		layoutOrder: number,
	})
		local listening, setListening = useState(false)

		useEffect(function()
			props.coreEngine.IsCapturingKeybind = listening
			if not listening then
				return nil
			end
			local conn = UserInputService.InputBegan:Connect(function(inp: InputObject)
				local chosen: string? = nil
				if inp.UserInputType == Enum.UserInputType.Keyboard then
					if inp.KeyCode == Enum.KeyCode.Escape then
						setListening(false)
						return
					elseif inp.KeyCode == Enum.KeyCode.Backspace then
						chosen = "None"
					else
						chosen = inp.KeyCode.Name
					end
				elseif inp.UserInputType == Enum.UserInputType.MouseButton2 or inp.UserInputType == Enum.UserInputType.MouseButton3 then
					chosen = inp.UserInputType.Name
				end
				if chosen ~= nil then
					props.onChange({ Key = chosen, Mode = props.value.Mode })
					setListening(false)
				end
			end)
			return function()
				conn:Disconnect()
				props.coreEngine.IsCapturingKeybind = false
			end
		end, { listening, props.value.Mode })

		return e("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = props.theme.BgControl,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
			e("TextLabel", {
				Size = UDim2.new(1, -158, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			e("TextButton", {
				Size = UDim2.fromOffset(56, 22),
				Position = UDim2.new(1, -140, 0.5, -11),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Code,
				Text = props.value.Mode,
				TextSize = 10,
				TextColor3 = props.theme.TextSecondary,
				[Event.Activated] = function()
					local nextMode: KeybindMode = if props.value.Mode == "Hold" then "Toggle" else "Hold"
					props.onChange({ Key = props.value.Key, Mode = nextMode })
				end,
			}, e("UICorner", { CornerRadius = UDim.new(0, 4) })),
			e("TextButton", {
				Size = UDim2.fromOffset(70, 22),
				Position = UDim2.new(1, -78, 0.5, -11),
				BackgroundColor3 = if listening then props.theme.AccentSoft else props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Code,
				Text = if listening then "..." else Utils.FormatKey(props.value.Key),
				TextSize = 11,
				TextColor3 = props.theme.Accent,
				[Event.Activated] = function()
					setListening(not listening)
				end,
			}, e("UICorner", { CornerRadius = UDim.new(0, 4) }))
		)
	end

	function Components.ToastCenter(props: { toasts: { ToastItem }, theme: ThemePalette })
		local items: { any } = {
			e("UIListLayout", {
				key = "lay",
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				Padding = UDim.new(0, 6),
			}),
		}
		for _, t in ipairs(props.toasts) do
			local barColor = if t.Kind == "Success" then props.theme.Success
				elseif t.Kind == "Warning" then props.theme.Warning
				elseif t.Kind == "Error" then props.theme.Danger
				else props.theme.Accent
			table.insert(items, e("Frame", {
				key = "toast_" .. tostring(t.Id),
				Size = UDim2.fromOffset(270, 48),
				BackgroundColor3 = props.theme.BgSurface,
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 6) }),
				e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
				e("Frame", {
					Size = UDim2.new(0, 3, 1, -12),
					Position = UDim2.fromOffset(6, 6),
					BackgroundColor3 = barColor,
					BorderSizePixel = 0,
				}, e("UICorner", { CornerRadius = UDim.new(1, 0) })),
				e("TextLabel", {
					Size = UDim2.new(1, -24, 0, 18),
					Position = UDim2.fromOffset(16, 6),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.Title,
					TextSize = 11,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				e("TextLabel", {
					Size = UDim2.new(1, -24, 0, 16),
					Position = UDim2.fromOffset(16, 24),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = t.Message,
					TextSize = 10,
					TextColor3 = props.theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			))
		end
		return e("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.fromOffset(280, 300),
			BackgroundTransparency = 1,
			ZIndex = 60,
		}, items)
	end

	function Components.ActionButton(props: {
		label: string,
		onClick: () -> (),
		theme: ThemePalette,
		tone: ("Default" | "Accent" | "Danger")?,
		size: UDim2?,
		layoutOrder: number?,
	})
		local hovered, setHovered = useState(false)
		local tone = props.tone or "Default"
		local bg = if tone == "Accent" then props.theme.Accent
			elseif tone == "Danger" then (if hovered then props.theme.Danger else Color3.fromRGB(36, 18, 22))
			elseif hovered then props.theme.BgHover
			else props.theme.BgControl
		local border = if tone == "Accent" then props.theme.Accent
			elseif tone == "Danger" then props.theme.Danger
			else props.theme.Border
		local textColor = if tone == "Accent" or (tone == "Danger" and hovered) then Color3.new(1, 1, 1)
			elseif tone == "Danger" then props.theme.Danger
			else props.theme.TextPrimary

		return e("TextButton", {
			Size = props.size or UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = bg,
			BackgroundTransparency = if tone == "Accent" and hovered then 0.12 else 0,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			Text = props.label,
			TextSize = 11,
			TextColor3 = textColor,
			LayoutOrder = props.layoutOrder or 1,
			[Event.MouseEnter] = function() setHovered(true) end,
			[Event.MouseLeave] = function() setHovered(false) end,
			[Event.Activated] = props.onClick,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = border, Thickness = 1, Transparency = if tone == "Danger" and not hovered then 0.45 else 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		)
	end

	function Components.ConfigPanel(props: {
		coreEngine: any,
		config: EngineConfig,
		onApplyConfig: (EngineConfig) -> (),
		onNotify: (string, string, ToastKind) -> (),
		onUnload: (() -> ())?,
		theme: ThemePalette,
	})
		local selected, setSelected = useState(props.coreEngine.ConfigManager:GetActiveProfileName())
		local jsonText, setJsonText = useState(function()
			return props.coreEngine.ConfigManager:ExportJson()
		end)

		local function profileBtn(label: string, order: number, tone: ("Default" | "Accent")?, onClick: () -> ())
			return e(Components.ActionButton, {
				key = "btn_" .. label, label = label, tone = tone, size = UDim2.new(0.25, -5, 0, 30), layoutOrder = order, theme = props.theme, onClick = onClick,
			})
		end

		return e("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 },
			e("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			e(Components.SectionHeader, { title = "Profile Management", theme = props.theme, layoutOrder = 1 }),
			e(Components.DropdownRow, {
				label = "Active Profile", value = selected, options = { "Default", "Legit", "Rage", "Custom" },
				onChange = function(v: string) setSelected(v) end, theme = props.theme, layoutOrder = 2,
			}),
			e("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3 },
				e("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
				profileBtn("Save", 1, "Accent", function()
					props.coreEngine.ConfigManager:SetConfig(props.config)
					local ok, msg = props.coreEngine.ConfigManager:SaveProfile(selected)
					props.onNotify("Config", msg, if ok then "Success" else "Error")
				end),
				profileBtn("Load", 2, nil, function()
					local loaded, msg = props.coreEngine.ConfigManager:LoadProfile(selected)
					props.onApplyConfig(loaded)
					setJsonText(props.coreEngine.ConfigManager:ExportJson())
					props.onNotify("Config", msg, "Info")
				end),
				profileBtn("Export", 3, nil, function()
					props.coreEngine.ConfigManager:SetConfig(props.config)
					local out = props.coreEngine.ConfigManager:ExportJson()
					setJsonText(out)
					local copied = Utils.TryClipboard(out)
					props.onNotify("Export", if copied then "Đã copy JSON vào Clipboard" else "Đã xuất JSON vào ô bên dưới", "Success")
				end),
				profileBtn("Import", 4, nil, function()
					local ok, nextCfg, msg = props.coreEngine.ConfigManager:ImportJson(jsonText)
					if ok and nextCfg then
						props.onApplyConfig(nextCfg)
						props.onNotify("Import", msg, "Success")
					else
						props.onNotify("Import", msg, "Error")
					end
				end)
			),
			e(Components.SectionHeader, { title = "JSON Data", theme = props.theme, layoutOrder = 4 }),
			e("TextBox", {
				Size = UDim2.new(1, 0, 0, 110), BackgroundColor3 = props.theme.BgInput, BorderSizePixel = 0,
				Font = Enum.Font.Code, Text = jsonText, TextSize = 10, TextColor3 = props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true, MultiLine = true, ClearTextOnFocus = false, LayoutOrder = 5,
				[Change.Text] = function(box: TextBox) setJsonText(box.Text) end,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 6) }),
				e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
				e("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) })
			),
			if props.onUnload then e(Components.ActionButton, {
				key = "btn_Unload", label = "Unload Script (Dọn sạch)", tone = "Danger", onClick = props.onUnload, theme = props.theme, layoutOrder = 6,
			}) else nil
		)
	end

	return Components
end)()

__M["UI/App"] = (function()

	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")


	local Utils = __M["Shared/Utils"]
	local React = __M["Engine/MiniReact"]
	local Core = __M["Engine/Core"]
	local Combat = __M["Engine/Combat"]
	local Telemetry = __M["Engine/Telemetry"]
	local Movement = __M["Engine/Movement"]
	local Catalog = __M["UI/FeatureCatalog"]
	local Components = __M["UI/Components"]


	local e = React.createElement
	local useState = React.useState
	local useEffect = React.useEffect
	local useRef = React.useRef
	local useMemo = React.useMemo
	local useCallback = React.useCallback
	local Event = React.Event
	local Change = React.Change

	local ACTIVE_FEATURES: { { key: string, label: string } } = {
		{ key = "TargetLockEnabled", label = "Target Lock" },
		{ key = "TriggerbotEnabled", label = "Triggerbot" },
		{ key = "EspEnabled", label = "ESP" },
		{ key = "HitboxExpanderEnabled", label = "Hitbox" },
		{ key = "AutoParryEnabled", label = "Auto Parry" },
		{ key = "AutoDodgeEnabled", label = "Auto Dodge" },
		{ key = "SpeedEnabled", label = "Speed" },
		{ key = "JumpPowerEnabled", label = "Jump Power" },
		{ key = "FlyEnabled", label = "Fly" },
		{ key = "InfiniteJumpEnabled", label = "Inf Jump" },
		{ key = "NoclipEnabled", label = "Noclip" },
		{ key = "AntiAfkEnabled", label = "Anti-AFK" },
		{ key = "FullBrightEnabled", label = "FullBright" },
	}

	local function collectActiveLabels(cfg: EngineConfig): { string }
		local labels: { string } = {}
		local raw = cfg :: any
		for _, entry in ipairs(ACTIVE_FEATURES) do
			if raw[entry.key] == true then
				table.insert(labels, entry.label)
			end
		end
		return labels
	end

	local App = {}

	local function CyberXApp(props: {
		core: any,
		combat: CombatEngine,
		telemetry: TelemetryEngine,
		movement: MovementEngine,
		onUnload: () -> (),
	})
		local config, setConfig = useState(function(): EngineConfig
			return Core.CloneConfig(props.core.ConfigManager:GetConfig())
		end)
		local activeTab, setActiveTab = useState("Combat" :: TabId)
		local query, setQuery = useState("")
		local visible, setVisible = useState(true)
		local minimized, setMinimized = useState(false)
		local toasts, setToasts = useState({} :: { ToastItem })

		local theme = Core.THEME_PRESETS[config.Theme] or Core.THEME_PRESETS.CyberRed
		local winRef = useRef(nil :: Frame?)
		local gradRef = useRef(nil :: UIGradient?)
		local fpsRef = useRef(nil :: TextLabel?)
		local dragRef = useRef({ active = false, startInput = Vector2.zero, startWin = Vector2.zero })
		local runtimeRef = useRef({ config = config, visible = visible })
		runtimeRef.current.config = config
		runtimeRef.current.visible = visible

		local toastIdRef = useRef(0)
		local pushToast = useCallback(function(title: string, msg: string, kind: ToastKind)
			toastIdRef.current += 1
			local id = toastIdRef.current
			setToasts(function(prev: { ToastItem })
				local nextList = table.clone(prev)
				table.insert(nextList, { Id = id, Title = title, Message = msg, Kind = kind, Duration = 2.8 })
				if #nextList > 4 then
					table.remove(nextList, 1)
				end
				return nextList
			end)
			task.delay(2.8, function()
				setToasts(function(prev: { ToastItem })
					local filtered = {}
					for _, item in ipairs(prev) do
						if item.Id ~= id then
							table.insert(filtered, item)
						end
					end
					return filtered
				end)
			end)
		end, {})

		local updateField = useCallback(function(key: string, val: any)
			setConfig(function(prev: EngineConfig)
				if (prev :: any)[key] == val then
					return prev
				end
				local nextCfg = Core.CloneConfig(prev) :: any
				nextCfg[key] = val
				return nextCfg :: EngineConfig
			end)
		end, {})

		-- Đồng bộ config & danh sách tính năng đang bật sang các Engine
		useEffect(function()
			local t = Core.THEME_PRESETS[config.Theme] or Core.THEME_PRESETS.CyberRed
			props.core.ConfigManager:SetConfig(config)
			props.combat:SyncConfig(config, t)
			props.telemetry:SyncConfig(config, t)
			props.movement:SyncConfig(config)
			props.telemetry:SetActiveLabels(collectActiveLabels(config))
			return nil
		end, { config })

		useEffect(function()
			props.combat:SetCallbacks(function(_aiming: boolean, locked: Model?)
				props.telemetry:SetLockedCharacter(locked)
			end, function(proj: BasePart, tti: number)
				pushToast("Auto Parry", string.format("%s (TTI %.2fs)", proj.Name, tti), "Info")
			end)
			pushToast("Cyber X v4.0", "Nhấn " .. Utils.FormatKey(config.MenuToggleKeybind.Key) .. " để ẩn/hiện menu", "Success")
			return function()
				props.combat:SetCallbacks(nil, nil)
			end
		end, {})

		-- Kéo thả cửa sổ & RenderStepped HUD
		useEffect(function()
			local c1 = UserInputService.InputChanged:Connect(function(inp: InputObject)
				if not dragRef.current.active then
					return
				end
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					local win = winRef.current
					if win then
						local cam = Workspace.CurrentCamera
						local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
						local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragRef.current.startInput
						local clamped = Utils.ClampToScreen(dragRef.current.startWin + delta, win.AbsoluteSize, vp)
						win.Position = UDim2.fromOffset(clamped.X, clamped.Y)
					end
				end
			end)
			local c2 = UserInputService.InputEnded:Connect(function(inp: InputObject)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					dragRef.current.active = false
				end
				local cfg = runtimeRef.current.config
				if not props.core.IsCapturingKeybind then
					if cfg.MenuToggleKeybind.Mode == "Hold" and Utils.MatchesInput(inp, cfg.MenuToggleKeybind.Key) then
						setVisible(false)
					end
					if cfg.EspKeybind.Mode == "Hold" and Utils.MatchesInput(inp, cfg.EspKeybind.Key) then
						updateField("EspEnabled", false)
					end
				end
			end)
			local c3 = UserInputService.InputBegan:Connect(function(inp: InputObject, gp: boolean)
				if props.core.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				local cfg = runtimeRef.current.config
				if Utils.MatchesInput(inp, cfg.MenuToggleKeybind.Key) then
					if cfg.MenuToggleKeybind.Mode == "Hold" then
						setVisible(true)
					else
						setVisible(function(v)
							return not v
						end)
					end
					return
				end
				if not gp and Utils.MatchesInput(inp, cfg.EspKeybind.Key) then
					if cfg.EspKeybind.Mode == "Hold" then
						updateField("EspEnabled", true)
					else
						updateField("EspEnabled", not cfg.EspEnabled)
					end
				end
			end)

			local accum = 0
			local angle = 0
			local c4 = RunService.RenderStepped:Connect(function(dt: number)
				local rt = runtimeRef.current
				if rt.visible and rt.config.RainbowBorderEnabled and gradRef.current then
					angle = (angle + dt * rt.config.RainbowSpeed) % 360
					gradRef.current.Rotation = angle
				end
				accum += dt
				if accum >= 0.4 then
					accum = 0
					if rt.visible and rt.config.ShowTelemetryHud and fpsRef.current then
						local m = props.core.GetMetrics()
						fpsRef.current.Text = string.format("%d FPS  ·  %.1fms  ·  %dms  ·  %dMB", m.FPS, m.FrameLatencyMs, math.round(m.PingMs), m.MemoryMB)
					end
				end
			end)

			return function()
				c1:Disconnect()
				c2:Disconnect()
				c3:Disconnect()
				c4:Disconnect()
			end
		end, {})

		-- Lọc danh sách tính năng theo Tab hoặc Search Bar
		local visibleControls = useMemo(function()
			local q = string.lower(string.gsub(query, "^%s*(.-)%s*$", "%1"))
			local out = {}
			for _, item in ipairs(Catalog.ITEMS) do
				if q == "" then
					if item.tab == activeTab then
						table.insert(out, item)
					end
				else
					local hay = string.lower(item.label .. " " .. item.keywords .. " " .. item.section)
					if string.find(hay, q, 1, true) then
						table.insert(out, item)
					end
				end
			end
			return out
		end, { activeTab, query })

		local pageChildren: { any } = {
			e("UIListLayout", { key = "lay", Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			e("UIPadding", { key = "pad", PaddingBottom = UDim.new(0, 8) }),
		}

		if activeTab == "Config" and query == "" then
			table.insert(pageChildren, e(Components.ConfigPanel, {
				key = "cfg_panel",
				coreEngine = props.core,
				config = config,
				onApplyConfig = setConfig,
				onNotify = pushToast,
				theme = theme,
			}))
		else
			local lastSec = ""
			local order = 0
			for _, item in ipairs(visibleControls) do
				if item.section ~= lastSec then
					lastSec = item.section
					order += 1
					table.insert(pageChildren, e(Components.SectionHeader, {
						key = "sec_" .. item.section .. "_" .. tostring(order),
						title = item.section,
						theme = theme,
						layoutOrder = order,
					}))
				end
				order += 1
				local val = (config :: any)[item.key]
				if item.kind == "Toggle" then
					table.insert(pageChildren, e(Components.ToggleRow, {
						key = item.id,
						label = item.label,
						value = val == true,
						onChange = function(v: boolean)
							updateField(item.key, v)
						end,
						theme = theme,
						layoutOrder = order,
					}))
				elseif item.kind == "Slider" then
					table.insert(pageChildren, e(Components.SliderRow, {
						key = item.id,
						label = item.label,
						value = tonumber(val) or (item.min or 0),
						min = item.min or 0,
						max = item.max or 100,
						step = item.step or 1,
						decimals = item.decimals or 0,
						suffix = item.suffix or "",
						onChange = function(v: number)
							updateField(item.key, v)
						end,
						theme = theme,
						layoutOrder = order,
					}))
				elseif item.kind == "Dropdown" then
					table.insert(pageChildren, e(Components.DropdownRow, {
						key = item.id,
						label = item.label,
						value = tostring(val),
						options = item.options or {},
						onChange = function(v: string)
							updateField(item.key, v)
						end,
						theme = theme,
						layoutOrder = order,
					}))
				elseif item.kind == "Keybind" then
					table.insert(pageChildren, e(Components.KeybindRow, {
						key = item.id,
						label = item.label,
						value = val,
						coreEngine = props.core,
						onChange = function(v)
							updateField(item.key, v)
						end,
						theme = theme,
						layoutOrder = order,
					}))
				end
			end
			if activeTab == "Settings" and query == "" then
				order += 1
				table.insert(pageChildren, e(Components.SectionHeader, {
					key = "sec_session",
					title = "Session",
					theme = theme,
					layoutOrder = order,
				}))
				order += 1
				table.insert(pageChildren, e("Frame", {
					key = "settings_actions",
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundTransparency = 1,
					LayoutOrder = order,
				},
					e("UIListLayout", {
						key = "lay",
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					e(Components.ActionButton, {
						key = "reset_default_btn",
						label = "Reset Default",
						size = UDim2.new(0.5, -4, 1, 0),
						layoutOrder = 1,
						theme = theme,
						onClick = function()
							setConfig(Core.CreateDefaultConfig())
							pushToast("Settings", "Đã khôi phục cấu hình mặc định", "Info")
						end,
					}),
					e(Components.ActionButton, {
						key = "unload_btn",
						label = "Unload Script",
						tone = "Danger",
						size = UDim2.new(0.5, -4, 1, 0),
						layoutOrder = 2,
						theme = theme,
						onClick = props.onUnload,
					})
				))
			end
		end

		-- Sidebar Tabs
		local sidebarTabs: { any } = {
			e("UIListLayout", { key = "slay", Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		}
		for idx, tab in ipairs(Catalog.TABS) do
			local selected = (tab.id == activeTab and query == "")
			table.insert(sidebarTabs, e("TextButton", {
				key = "tab_" .. tab.id,
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = if selected then theme.BgControl else theme.BgSidebar,
				BackgroundTransparency = if selected then 0 else 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = idx,
				[Event.Activated] = function()
					setQuery("")
					setActiveTab(tab.id)
				end,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 5) }),
				e("Frame", {
					Size = UDim2.fromOffset(3, 16),
					Position = UDim2.new(0, 4, 0.5, -8),
					BackgroundColor3 = theme.Accent,
					BorderSizePixel = 0,
					Visible = selected,
				}, e("UICorner", { CornerRadius = UDim.new(1, 0) })),
				e("TextLabel", {
					Size = UDim2.new(1, -18, 1, 0),
					Position = UDim2.fromOffset(14, 0),
					BackgroundTransparency = 1,
					Font = if selected then Enum.Font.GothamBold else Enum.Font.GothamMedium,
					Text = tab.label,
					TextSize = 12,
					TextColor3 = if selected then theme.TextPrimary else theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
			))
		end

		return e(React.Fragment, nil,
			e("Frame", {
				key = "main_win",
				ref = winRef,
				Position = UDim2.new(0.5, -310, 0.5, -210),
				Size = UDim2.fromOffset(620, if minimized then 42 else 420),
				BackgroundColor3 = theme.BgBase,
				BackgroundTransparency = config.AcrylicTransparency,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = visible,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 8) }),
				e("UIStroke", {
					Color = if config.RainbowBorderEnabled then Color3.new(1, 1, 1) else theme.Border,
					Thickness = 1.5,
				}, if config.RainbowBorderEnabled then e("UIGradient", { ref = gradRef, Color = Core.RAINBOW_SEQUENCE }) else nil),

				-- Top Header (kéo thả)
				e("Frame", {
					key = "header",
					Size = UDim2.new(1, 0, 0, 42),
					BackgroundColor3 = theme.BgSurface,
					BorderSizePixel = 0,
					[Event.InputBegan] = function(inp: InputObject)
						if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
							local win = winRef.current
							if win then
								dragRef.current.active = true
								dragRef.current.startInput = Vector2.new(inp.Position.X, inp.Position.Y)
								dragRef.current.startWin = win.AbsolutePosition
							end
						end
					end,
				},
					e("TextLabel", {
						Size = UDim2.fromOffset(150, 42),
						Position = UDim2.fromOffset(14, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBlack,
						Text = "CYBER X  v4.0",
						TextSize = 13,
						TextColor3 = theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					e("TextLabel", {
						ref = fpsRef,
						Size = UDim2.new(1, -240, 1, 0),
						Position = UDim2.fromOffset(155, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "60 FPS  ·  16.6ms",
						TextSize = 11,
						TextColor3 = theme.TextMuted,
						TextXAlignment = Enum.TextXAlignment.Left,
						Visible = config.ShowTelemetryHud,
					}),
					e("TextButton", {
						Size = UDim2.fromOffset(26, 24),
						Position = UDim2.new(1, -62, 0.5, -12),
						BackgroundColor3 = theme.BgControl,
						BorderSizePixel = 0,
						Font = Enum.Font.Code,
						Text = if minimized then "+" else "-",
						TextSize = 14,
						TextColor3 = theme.TextSecondary,
						[Event.Activated] = function()
							setMinimized(not minimized)
						end,
					}, e("UICorner", { CornerRadius = UDim.new(0, 5) })),
					e("TextButton", {
						Size = UDim2.fromOffset(26, 24),
						Position = UDim2.new(1, -32, 0.5, -12),
						BackgroundColor3 = theme.BgControl,
						BorderSizePixel = 0,
						Font = Enum.Font.Code,
						Text = "x",
						TextSize = 12,
						TextColor3 = theme.Danger,
						[Event.Activated] = function()
							setVisible(false)
						end,
					}, e("UICorner", { CornerRadius = UDim.new(0, 5) }))
				),

				-- Body
				if not minimized then e("Frame", {
					key = "body",
					Position = UDim2.fromOffset(0, 42),
					Size = UDim2.new(1, 0, 1, -42),
					BackgroundTransparency = 1,
				},
					-- Sidebar
					e("Frame", {
						Size = UDim2.new(0, 162, 1, 0),
						BackgroundColor3 = theme.BgSidebar,
						BorderSizePixel = 0,
					},
						e("TextBox", {
							Position = UDim2.fromOffset(10, 10),
							Size = UDim2.new(1, -20, 0, 28),
							BackgroundColor3 = theme.BgInput,
							BorderSizePixel = 0,
							Font = Enum.Font.Gotham,
							PlaceholderText = "Tìm tính năng...",
							PlaceholderColor3 = theme.TextMuted,
							Text = query,
							TextSize = 11,
							TextColor3 = theme.TextPrimary,
							ClearTextOnFocus = false,
							[Change.Text] = function(box: TextBox)
								setQuery(box.Text)
							end,
						},
							e("UICorner", { CornerRadius = UDim.new(0, 5) }),
							e("UIStroke", { Color = theme.Border, Thickness = 1 }),
							e("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
						),
						e("Frame", {
							Position = UDim2.fromOffset(10, 46),
							Size = UDim2.new(1, -20, 1, -56),
							BackgroundTransparency = 1,
						}, sidebarTabs)
					),

					-- Content Area
					e("ScrollingFrame", {
						Position = UDim2.fromOffset(162, 0),
						Size = UDim2.new(1, -162, 1, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = theme.Border,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(0, 0),
					},
						e("UIPadding", {
							PaddingLeft = UDim.new(0, 12),
							PaddingRight = UDim.new(0, 12),
							PaddingTop = UDim.new(0, 10),
						}),
						pageChildren
					)
				) else nil
			),

			-- Nút nổi mở lại khi ẩn
			if not visible then e("TextButton", {
				key = "reopen_pill",
				Position = UDim2.fromOffset(18, 18),
				Size = UDim2.fromOffset(110, 30),
				BackgroundColor3 = theme.BgSurface,
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = "CYBER X",
				TextSize = 11,
				TextColor3 = theme.TextPrimary,
				ZIndex = 40,
				[Event.Activated] = function()
					setVisible(true)
				end,
			},
				e("UICorner", { CornerRadius = UDim.new(1, 0) }),
				e("UIStroke", { Color = theme.Accent, Thickness = 1.5 })
			) else nil,

			e(Components.ToastCenter, { key = "toasts", toasts = toasts, theme = theme })
		)
	end

	function App.Bootstrap()
		local localPlayer = Utils.GetLocalPlayer()
		local parentGui = Utils.GetSafeGuiParent(localPlayer)
		for _, name in ipairs({ "CyberX_Menu_v4", "CyberX_Telemetry" }) do
			local oldGui = parentGui:FindFirstChild(name)
			if oldGui then
				oldGui:Destroy()
			end
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "CyberX_Menu_v4"
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = true
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.DisplayOrder = 100
		screenGui.Parent = parentGui

		local core = Core.NewCoreEngine()
		local initialCfg = core.ConfigManager:GetConfig()
		local initialTheme = Core.THEME_PRESETS[initialCfg.Theme] or Core.THEME_PRESETS.CyberRed
		local combat = Combat.NewCombatEngine(core)
		local telemetry = Telemetry.NewTelemetryEngine(initialCfg, initialTheme)
		local movement = Movement.NewMovementEngine(core)

		core.Start()
		combat.Start()
		movement.Start()

		local cleaned = false
		local mountHandle: any = nil
		local guiConn: RBXScriptConnection? = nil
		local scriptConn: RBXScriptConnection? = nil

		local function teardown()
			if cleaned then
				return
			end
			cleaned = true
			if guiConn ~= nil then
				guiConn:Disconnect()
				guiConn = nil
			end
			if scriptConn ~= nil then
				scriptConn:Disconnect()
				scriptConn = nil
			end
			if mountHandle ~= nil then
				pcall(function()
					mountHandle:unmount()
				end)
				mountHandle = nil
			end
			pcall(combat.Destroy)
			pcall(movement.Destroy)
			pcall(telemetry.Destroy)
			pcall(core.Destroy)
			if screenGui.Parent ~= nil then
				pcall(function()
					screenGui:Destroy()
				end)
			end
		end

		mountHandle = React.mount(e(CyberXApp, {
			core = core,
			combat = combat,
			telemetry = telemetry,
			movement = movement,
			onUnload = teardown,
		}), screenGui)

		guiConn = screenGui.Destroying:Connect(teardown)
		local okScript, selfScript = pcall(function()
			return script
		end)
		if okScript and typeof(selfScript) == "Instance" then
			scriptConn = (selfScript :: Instance).Destroying:Connect(teardown)
		end
	end

	return App
end)()

__M["UI/App"].Bootstrap()

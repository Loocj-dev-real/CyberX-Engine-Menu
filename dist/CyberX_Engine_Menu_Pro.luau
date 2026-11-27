--!strict
-- CYBER X ENGINE MENU v4.0.0 — Single-File Bundle (auto-generated from src/)


export type ThemeId = "CyberRed" | "FluentViolet" | "SiriusEmerald" | "ArcticCyan"
export type KeybindMode = "Hold" | "Toggle"
export type ToastKind = "Info" | "Success" | "Warning" | "Error"
export type TabId = "Combat" | "Visuals" | "Defense" | "Config" | "Settings"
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
	PredictionEnabled: boolean,
	PredictionFactor: number,
	ProjectileSpeed: number,
	GravityDropEnabled: boolean,
	TeamCheck: boolean,
	WallCheck: boolean,
	AliveCheck: boolean,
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

	StudioNpcTargets: boolean,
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
		local getgenvFn = if okEnv and type(env) == "table" then (env :: any).getgenv else nil
		if type(getgenvFn) == "function" then
			local okG, genv = pcall(getgenvFn)
			if okG and type(genv) == "table" and type((genv :: any)[name]) == "function" then
				return (genv :: any)[name]
			end
		end
		return nil
	end

	function Utils.TryClipboard(text: string): boolean
		local fn = Utils.GetGlobalFn("setclipboard") or Utils.GetGlobalFn("toclipboard")
		if fn == nil then
			return false
		end
		return pcall(fn, text)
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
			local ut = (Enum.UserInputType :: any)[keyName]
			return ut ~= nil and UserInputService:IsMouseButtonPressed(ut)
		end
		local kc = (Enum.KeyCode :: any)[keyName]
		return kc ~= nil and UserInputService:IsKeyDown(kc)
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


	type PropsTable = Types.PropsTable
	type ReactElement = Types.ReactElement
	type RefObject<T> = Types.RefObject<T>

	local MiniReact = {}
	MiniReact.Fragment = { __kind = "Fragment" }
	MiniReact.Event = setmetatable({}, {
		__index = function(t, k: string)
			local m = { __kind = "Event", name = k }
			rawset(t, k, m)
			return m
		end,
	})
	MiniReact.Change = setmetatable({}, {
		__index = function(t, k: string)
			local m = { __kind = "Change", name = k }
			rawset(t, k, m)
			return m
		end,
	})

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

	local function normalizeChildren(raw: any, out: { { key: any, el: ReactElement } })
		if raw == nil or type(raw) ~= "table" then
			return
		end
		if raw.type ~= nil and raw.props ~= nil then
			local k = if raw.key ~= nil then raw.key else (#out + 1)
			table.insert(out, { key = k, el = raw })
			return
		end
		for idx = 1, #raw do
			local item = raw[idx]
			if item ~= nil then
				normalizeChildren(item, out)
			end
		end
		for k, item in pairs(raw) do
			if type(k) == "string" and type(item) == "table" and item.type ~= nil then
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
		local children: any = nil
		if count == 1 then
			children = ...
		elseif count > 1 then
			children = { ... }
		end
		return { type = compOrClass, props = cleanProps, key = key, children = children }
	end

	function MiniReact.createRef<T>(init: T): RefObject<T>
		return { current = init }
	end

	-- Trạng thái Hooks hiện hành
	local currentFiber: any = nil
	local hookIndex = 0
	local pendingEffects: { { fiber: any, hook: any } } = {}
	local dirtyRoots: { [any]: boolean } = {}
	local flushScheduled = false

	local reconcileNode: (oldNode: any, newEl: ReactElement?, parentInst: Instance, key: any, root: any) -> any

	local function scheduleFlush(root: any)
		dirtyRoots[root] = true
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
				if item.fiber.mounted then
					if item.hook.cleanup ~= nil then
						pcall(item.hook.cleanup)
						item.hook.cleanup = nil
					end
					local ok, res = pcall(item.hook.create)
					if ok and type(res) == "function" then
						item.hook.cleanup = res
					end
				end
			end
		end)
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
			table.insert(pendingEffects, { fiber = fiber, hook = slot })
		end
	end

	local function applyProps(inst: Instance, oldProps: PropsTable, newProps: PropsTable, node: any)
		for k in pairs(oldProps) do
			if newProps[k] == nil and type(k) == "table" then
				if k.__kind == "Event" and node.events[k.name] ~= nil then
					node.events[k.name]:Disconnect()
					node.events[k.name] = nil
				elseif k.__kind == "Change" and node.changes[k.name] ~= nil then
					node.changes[k.name]:Disconnect()
					node.changes[k.name] = nil
				end
			elseif k == "ref" and newProps.ref == nil and oldProps.ref ~= nil then
				if type(oldProps.ref) == "table" then
					oldProps.ref.current = nil
				end
			end
		end

		for k, v in pairs(newProps) do
			if k == "ref" then
				if type(v) == "table" then
					v.current = inst
				elseif type(v) == "function" then
					v(inst)
				end
			elseif type(k) == "table" then
				if k.__kind == "Event" then
					if node.events[k.name] == nil then
						node.events[k.name] = (inst :: any)[k.name]:Connect(function(...)
							local fn = node.eventFns[k.name]
							if fn ~= nil then
								fn(...)
							end
						end)
					end
					node.eventFns[k.name] = v
				elseif k.__kind == "Change" then
					if node.changes[k.name] == nil then
						node.changes[k.name] = inst:GetPropertyChangedSignal(k.name):Connect(function()
							local fn = node.changeFns[k.name]
							if fn ~= nil then
								fn(inst)
							end
						end)
					end
					node.changeFns[k.name] = v
				end
			elseif type(k) == "string" and oldProps[k] ~= v then
				pcall(function()
					(inst :: any)[k] = v
				end)
			end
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
		end
		if node.child ~= nil then
			unmountNode(node.child)
		end
		if node.hooks ~= nil then
			for _, hook in ipairs(node.hooks) do
				if hook.kind == "effect" and hook.cleanup ~= nil then
					pcall(hook.cleanup)
					hook.cleanup = nil
				end
			end
		end
		if node.events ~= nil then
			for _, conn in pairs(node.events) do
				conn:Disconnect()
			end
		end
		if node.changes ~= nil then
			for _, conn in pairs(node.changes) do
				conn:Disconnect()
			end
		end
		if node.props ~= nil and type(node.props.ref) == "table" then
			node.props.ref.current = nil
		end
		if node.instance ~= nil then
			node.instance:Destroy()
		end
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
			local prevChild = oldByKey[entry.key]
			used[entry.key] = true
			local mounted = reconcileNode(prevChild, entry.el, parentInst, entry.key, root)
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
			local node = oldNode or {
				kind = "component",
				key = key,
				mounted = true,
				hooks = {},
				root = root,
				dirty = true,
			}
			local prevFiber, prevIdx = currentFiber, hookIndex
			currentFiber = node
			hookIndex = 0
			local rendered = newEl.type(newEl.props)
			currentFiber, hookIndex = prevFiber, prevIdx
			node.el = newEl
			node.dirty = false
			node.child = reconcileNode(node.child, rendered, parentInst, key, root)
			return node
		else
			local node = oldNode
			if node == nil then
				local inst = Instance.new(newEl.type :: string)
				if type(key) == "string" then
					inst.Name = key
				end
				node = {
					kind = "host",
					key = key,
					mounted = true,
					instance = inst,
					props = {},
					events = {},
					eventFns = {},
					changes = {},
					changeFns = {},
					children = {},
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
		scheduleFlush(root)
		return {
			update = function(_self: any, nextEl: ReactElement)
				if root.mounted then
					root.rootEl = nextEl
					root.tree = reconcileNode(root.tree, nextEl, root.container, "root", root)
				end
			end,
			unmount = function()
				if not root.mounted then
					return
				end
				root.mounted = false
				unmountNode(root.tree)
				root.tree = nil
			end,
		}
	end

	return MiniReact
end)()

__M["Engine/Core"] = (function()

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local HttpService = game:GetService("HttpService")
	local StatsService = game:GetService("Stats")

	local Types = __M["Shared/Types"]
	local Utils = __M["Shared/Utils"]

	type ThemeId = Types.ThemeId
	type ThemePalette = Types.ThemePalette
	type EngineConfig = Types.EngineConfig
	type ProfileName = Types.ProfileName
	type PerformanceMetrics = Types.PerformanceMetrics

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
			Theme = "CyberRed",
			RainbowBorderEnabled = true,
			RainbowSpeed = 45,
			AcrylicTransparency = 0.06,
			ShowTelemetryHud = true,
			MenuToggleKeybind = { Key = "RightControl", Mode = "Toggle" },

			TargetLockEnabled = false,
			AimKeybind = { Key = "MouseButton2", Mode = "Hold" },
			StickyTarget = true,
			TargetPart = "Head",
			TargetPriority = "Crosshair",
			Smoothness = 6,
			PredictionEnabled = true,
			PredictionFactor = 0.14,
			ProjectileSpeed = 900,
			GravityDropEnabled = false,
			TeamCheck = true,
			WallCheck = true,
			AliveCheck = true,
			FovRadius = 150,
			FovMode = "Center",
			ShowFovCircle = true,

			EspEnabled = false,
			EspKeybind = { Key = "None", Mode = "Toggle" },
			EspTeamCheck = true,
			CornerBoxEnabled = true,
			ChamsEnabled = true,
			ChamsDepthMode = "AlwaysOnTop",
			ShowNameAndStuds = true,
			HealthBarEnabled = true,
			WeaponDisplayEnabled = true,
			TracerEnabled = false,
			TracerOrigin = "Bottom",
			TargetLockLineEnabled = true,
			MaxDistance = 1200,

			HitboxExpanderEnabled = false,
			HitboxScale = 5,
			HitboxTransparency = 0.7,
			HitboxPart = "HumanoidRootPart",

			AutoParryEnabled = false,
			ParryDistance = 15,
			ParryReactionTime = 0.2,
			AutoDodgeEnabled = false,
			PingCompensationEnabled = true,
			PingCompensationScale = 1.0,

			StudioNpcTargets = false,
		}
	end

	function Core.CloneConfig(cfg: EngineConfig): EngineConfig
		local copy: any = {}
		for k, v in pairs(cfg :: any) do
			if type(v) == "table" then
				copy[k] = table.clone(v)
			else
				copy[k] = v
			end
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

	local function buildPresets(): { [string]: EngineConfig }
		local def = Core.CreateDefaultConfig()
		local legit = Core.CloneConfig(def)
		legit.Smoothness = 11
		legit.FovRadius = 95
		legit.StickyTarget = false
		legit.HitboxExpanderEnabled = false

		local rage = Core.CloneConfig(def)
		rage.Smoothness = 1
		rage.FovRadius = 320
		rage.WallCheck = false
		rage.HitboxExpanderEnabled = true
		rage.HitboxScale = 8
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

	function ConfigManager:ReadStorage(profileName: string): EngineConfig?
		local readFile = Utils.GetGlobalFn("readfile")
		local isFile = Utils.GetGlobalFn("isfile")
		local fileName = "CyberX_" .. profileName .. ".json"
		if readFile and isFile then
			local okExists, exists = pcall(isFile, fileName)
			if okExists and exists then
				local okRead, raw = pcall(readFile, fileName)
				if okRead and type(raw) == "string" then
					local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
					if okDec and type(decoded) == "table" then
						return Core.MergeConfig(decoded)
					end
				end
			end
		end
		local attr = self._lp:GetAttribute("CyberX_Cfg_" .. profileName)
		if type(attr) == "string" then
			local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, attr)
			if okDec and type(decoded) == "table" then
				return Core.MergeConfig(decoded)
			end
		end
		return nil
	end

	function ConfigManager:SaveProfile(profileName: string): (boolean, string)
		self._activeName = profileName
		local okEnc, json = pcall(HttpService.JSONEncode, HttpService, self._config)
		if not okEnc then
			return false, "Lỗi mã hóa JSON"
		end
		self._lp:SetAttribute("CyberX_Cfg_" .. profileName, json)
		local writeFile = Utils.GetGlobalFn("writefile")
		if writeFile then
			pcall(writeFile, "CyberX_" .. profileName .. ".json", json)
		end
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
		local ok, decoded = pcall(HttpService.JSONDecode, HttpService, jsonStr)
		if not ok or type(decoded) ~= "table" then
			return false, nil, "JSON không hợp lệ"
		end
		self._config = Core.MergeConfig(decoded)
		return true, self._config, "Đã áp dụng cấu hình JSON"
	end

	-- CoreEngine (PerformanceMonitor + ConfigManager)
	function Core.NewCoreEngine()
		local metrics: PerformanceMetrics = { FPS = 60, FrameLatencyMs = 16.6, PingMs = 0, MemoryMB = 0 }
		local emaDt = 1 / 60
		local pingItem: Instance? = nil
		local network = StatsService:FindFirstChild("Network")
		if network then
			local serverStats = network:FindFirstChild("ServerStatsItem")
			if serverStats then
				pingItem = serverStats:FindFirstChild("Data Ping")
			end
		end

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

	local Types = __M["Shared/Types"]
	local Utils = __M["Shared/Utils"]

	type EngineConfig = Types.EngineConfig
	type ThemePalette = Types.ThemePalette

	local Combat = {}

	local PROJECTILE_KEYWORDS = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" }
	local PARRY_REMOTE_NAMES = { "parryevent", "parry", "deflect", "blockevent", "block" }
	local RANDOM_PARTS = { "Head", "UpperTorso", "HumanoidRootPart" }

	function Combat.NewCombatEngine(coreEngine: any)
		local localPlayer = Utils.GetLocalPlayer()
		local rng = Random.new()
		local bindName = "CyberX_Combat_Step"

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.IgnoreWater = true
		rayParams.RespectCanCollide = false

		local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
		local aimToggleActive = false
		local lockedChar: Model? = nil
		local lockedPart: BasePart? = nil
		local randomSlot = 1
		local lastRandomTick = os.clock()
		local lastParryTick = 0
		local lastDodgeTick = 0

		local expanded: { [BasePart]: { Size: Vector3, Transparency: number, CanCollide: boolean } } = {}
		local conns: { RBXScriptConnection } = {}
		local stateCb: ((boolean, Model?) -> ())? = nil
		local parryCb: ((BasePart, number) -> ())? = nil

		local vimService: any = nil
		pcall(function()
			vimService = (game :: any):GetService("VirtualInputManager")
		end)

		local function isSameTeam(p: Player): boolean
			if localPlayer.Team ~= nil and p.Team ~= nil then
				return localPlayer.Team == p.Team
			end
			return false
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
						if on then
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
			local filter = {}
			if localPlayer.Character then
				table.insert(filter, localPlayer.Character)
			end
			rayParams.FilterDescendantsInstances = filter
			local dir = targetPart.Position - camPos
			local hit = Workspace:Raycast(camPos, dir, rayParams)
			return hit == nil or hit.Instance:IsDescendantOf(targetChar)
		end

		local function restoreAllHitboxes()
			for part, orig in pairs(expanded) do
				if part.Parent ~= nil then
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.CanCollide = orig.CanCollide
				end
				expanded[part] = nil
			end
		end

		local function collectTargets(out: { { Player: Player?, Char: Model } })
			table.clear(out)
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= localPlayer and p.Character ~= nil then
					if not cfg.TeamCheck or not isSameTeam(p) then
						table.insert(out, { Player = p, Char = p.Character })
					end
				end
			end
			if cfg.StudioNpcTargets then
				local playerChars: { [Model]: boolean } = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p.Character then
						playerChars[p.Character] = true
					end
				end
				for _, desc in ipairs(Workspace:GetDescendants()) do
					if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
						local m = desc.Parent :: Model
						if not playerChars[m] and m:FindFirstChild("HumanoidRootPart") then
							table.insert(out, { Player = nil, Char = m })
						end
					end
				end
			end
		end

		local function updateHitboxes(targets: { { Player: Player?, Char: Model } })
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
					local part = resolveTargetPart(item.Char, cfg.HitboxPart, Workspace.CurrentCamera :: Camera, Vector2.zero)
					if part then
						wanted[part] = true
						if expanded[part] == nil then
							expanded[part] = {
								Size = part.Size,
								Transparency = part.Transparency,
								CanCollide = part.CanCollide,
							}
						end
						local base = expanded[part].Size
						part.Size = base * cfg.HitboxScale
						part.Transparency = cfg.HitboxTransparency
						part.CanCollide = false
					end
				end
			end
			for part, orig in pairs(expanded) do
				if not wanted[part] or part.Parent == nil then
					if part.Parent ~= nil then
						part.Size = orig.Size
						part.Transparency = orig.Transparency
						part.CanCollide = orig.CanCollide
					end
					expanded[part] = nil
				end
			end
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

		local function triggerParry(localChar: Model)
			for _, desc in ipairs(localChar:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					local low = string.lower(desc.Name)
					for _, name in ipairs(PARRY_REMOTE_NAMES) do
						if low == name then
							pcall(function()
								desc:FireServer()
							end)
							return
						end
					end
				end
			end
			if vimService ~= nil then
				pcall(function()
					vimService:SendKeyEvent(true, Enum.KeyCode.F, false, game)
					task.delay(0.04, function()
						pcall(function()
							vimService:SendKeyEvent(false, Enum.KeyCode.F, false, game)
						end)
					end)
				end)
			end
			local tool = localChar:FindFirstChildOfClass("Tool")
			if tool then
				pcall(function()
					tool:Activate()
				end)
			end
		end

		local function stepAutoDefense(pingSec: number)
			if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
				return
			end
			local localChar = localPlayer.Character
			local root = localChar and localChar:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = localChar and localChar:FindFirstChildOfClass("Humanoid")
			if not localChar or not root or not hum or hum.Health <= 0 then
				return
			end

			local now = os.clock()
			for _, obj in ipairs(Workspace:GetDescendants()) do
				if obj:IsA("BasePart") and not obj:IsDescendantOf(localChar) and isProjectile(obj) then
					local vel = obj.AssemblyLinearVelocity
					local speed = vel.Magnitude
					if speed > 8 then
						local toPlayer = root.Position - obj.Position
						local dist = toPlayer.Magnitude
						if dist < 240 and vel.Unit:Dot(toPlayer.Unit) > 0.72 then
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
				end
			end
		end

		local targetBuf: { { Player: Player?, Char: Model } } = {}

		local function isAimingNow(): boolean
			if not cfg.TargetLockEnabled then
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

		local function stepCombat(dt: number)
			local cam = Workspace.CurrentCamera
			if not cam then
				return
			end
			collectTargets(targetBuf)
			updateHitboxes(targetBuf)

			local metrics = coreEngine.GetMetrics()
			local pingSec = math.clamp(metrics.PingMs / 1000, 0, 0.45)
			stepAutoDefense(pingSec)

			local aiming = isAimingNow()
			if not aiming then
				lockedChar = nil
				lockedPart = nil
				if stateCb then
					stateCb(false, nil)
				end
				return
			end

			local refPoint = if cfg.FovMode == "Mouse"
				then UserInputService:GetMouseLocation()
				else Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

			-- Giữ mục tiêu cũ nếu bật StickyTarget
			if cfg.StickyTarget and lockedChar and lockedChar.Parent then
				local hum = lockedChar:FindFirstChildOfClass("Humanoid")
				local part = resolveTargetPart(lockedChar, cfg.TargetPart, cam, refPoint)
				if hum and hum.Health > 0 and part and isVisible(cam.CFrame.Position, part, lockedChar) then
					local sp, on = cam:WorldToViewportPoint(part.Position)
					if on and (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude <= cfg.FovRadius * 1.25 then
						lockedPart = part
					else
						lockedChar, lockedPart = nil, nil
					end
				else
					lockedChar, lockedPart = nil, nil
				end
			else
				lockedChar, lockedPart = nil, nil
			end

			if lockedPart == nil then
				local bestScore = math.huge
				for _, item in ipairs(targetBuf) do
					local hum = item.Char:FindFirstChildOfClass("Humanoid")
					if hum and (not cfg.AliveCheck or hum.Health > 0) then
						local part = resolveTargetPart(item.Char, cfg.TargetPart, cam, refPoint)
						if part and isVisible(cam.CFrame.Position, part, item.Char) then
							local sp, on = cam:WorldToViewportPoint(part.Position)
							if on then
								local fovDist = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
								if fovDist <= cfg.FovRadius then
									local score = fovDist
									if cfg.TargetPriority == "Distance" then
										score = (part.Position - cam.CFrame.Position).Magnitude
									elseif cfg.TargetPriority == "LowestHP" then
										score = hum.Health
									end
									if score < bestScore then
										bestScore = score
										lockedChar = item.Char
										lockedPart = part
									end
								end
							end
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
					local totalLead = cfg.PredictionFactor + pingSec + travelTime
					aimPos += vel * totalLead
					if cfg.GravityDropEnabled and travelTime > 0 then
						aimPos += Vector3.new(0, 0.5 * Workspace.Gravity * travelTime * travelTime, 0)
					end
				end
				local targetCF = CFrame.lookAt(cam.CFrame.Position, aimPos)
				if cfg.Smoothness <= 1 then
					cam.CFrame = targetCF
				else
					local alpha = math.clamp(dt * math.max(22 - cfg.Smoothness, 1.5), 0, 1)
					cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
				end
			end

			if stateCb then
				stateCb(aiming, lockedChar)
			end
		end

		return {
			Start = function()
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
			end,
			GetLockedCharacter = function(): Model?
				return lockedChar
			end,
			SetCallbacks = function(_self: any, onState: ((boolean, Model?) -> ())?, onParry: ((BasePart, number) -> ())?)
				stateCb = onState
				parryCb = onParry
			end,
			Destroy = function()
				pcall(function()
					RunService:UnbindFromRenderStep(bindName)
				end)
				for _, c in ipairs(conns) do
					c:Disconnect()
				end
				table.clear(conns)
				restoreAllHitboxes()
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

	local Types = __M["Shared/Types"]
	local Utils = __M["Shared/Utils"]

	type EngineConfig = Types.EngineConfig
	type ThemePalette = Types.ThemePalette

	local Telemetry = {}

	local MAX_POOL = 48
	local MAX_HIGHLIGHTS = 30

	local function healthColor(ratio: number): Color3
		local r = math.clamp(ratio, 0, 1)
		if r >= 0.5 then
			local t = (r - 0.5) * 2
			return Color3.new(1 - 0.82 * t, 0.86 + 0.14 * t, 0.2 + 0.26 * t)
		end
		local t = r * 2
		return Color3.new(1, 0.22 + 0.64 * t, 0.22)
	end

	local function setLine(frame: Frame, x1: number, y1: number, x2: number, y2: number, thick: number, color: Color3)
		local dx, dy = x2 - x1, y2 - y1
		local len = math.sqrt(dx * dx + dy * dy)
		if len < 2 then
			frame.Visible = false
			return
		end
		frame.BackgroundColor3 = color
		frame.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
		frame.Size = UDim2.fromOffset(len, thick)
		frame.Rotation = math.deg(math.atan2(dy, dx))
		frame.Visible = true
	end

	function Telemetry.NewTelemetryEngine(initialCfg: EngineConfig, initialTheme: ThemePalette)
		local localPlayer = Utils.GetLocalPlayer()
		local cfg = initialCfg
		local theme = initialTheme
		local lockedChar: Model? = nil

		local gui = Instance.new("ScreenGui")
		gui.Name = "CyberX_Telemetry"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.DisplayOrder = 50
		gui.Parent = Utils.GetSafeGuiParent(localPlayer)

		local chamsFolder = Instance.new("Folder")
		chamsFolder.Name = "CyberX_Chams"
		chamsFolder.Parent = gui

		-- Vòng tròn FOV động
		local fovFrame = Instance.new("Frame")
		fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		fovFrame.BackgroundTransparency = 1
		fovFrame.Visible = false
		fovFrame.Parent = gui
		Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
		local fovStroke = Instance.new("UIStroke")
		fovStroke.Thickness = 1.5
		fovStroke.Transparency = 0.25
		fovStroke.Parent = fovFrame

		-- Đường khóa mục tiêu
		local lockLine = Instance.new("Frame")
		lockLine.AnchorPoint = Vector2.new(0.5, 0.5)
		lockLine.BorderSizePixel = 0
		lockLine.Visible = false
		lockLine.Parent = gui

		-- Object Pool các thành phần ESP
		type PoolItem = {
			Root: Frame,
			Corners: { Frame },
			HpBg: Frame,
			HpFill: Frame,
			TopText: TextLabel,
			BotText: TextLabel,
			Tracer: Frame,
			Highlight: Highlight,
		}

		local pool: { PoolItem } = {}
		for i = 1, MAX_POOL do
			local container = Instance.new("Frame")
			container.BackgroundTransparency = 1
			container.Size = UDim2.fromScale(1, 1)
			container.Visible = false
			container.Parent = gui

			local corners: { Frame } = {}
			for _ = 1, 8 do
				local seg = Instance.new("Frame")
				seg.BorderSizePixel = 0
				seg.Visible = false
				seg.Parent = container
				table.insert(corners, seg)
			end

			local hpBg = Instance.new("Frame")
			hpBg.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
			hpBg.BorderSizePixel = 0
			hpBg.Visible = false
			hpBg.Parent = container

			local hpFill = Instance.new("Frame")
			hpFill.BorderSizePixel = 0
			hpFill.AnchorPoint = Vector2.new(0, 1)
			hpFill.Position = UDim2.fromScale(0, 1)
			hpFill.Parent = hpBg

			local topText = Instance.new("TextLabel")
			topText.BackgroundTransparency = 1
			topText.Font = Enum.Font.GothamBold
			topText.TextSize = 11
			topText.TextColor3 = Color3.fromRGB(245, 247, 252)
			topText.TextStrokeTransparency = 0.35
			topText.Size = UDim2.fromOffset(180, 16)
			topText.AnchorPoint = Vector2.new(0.5, 1)
			topText.Visible = false
			topText.Parent = container

			local botText = Instance.new("TextLabel")
			botText.BackgroundTransparency = 1
			botText.Font = Enum.Font.Code
			botText.TextSize = 10
			botText.TextColor3 = Color3.fromRGB(190, 200, 220)
			botText.TextStrokeTransparency = 0.4
			botText.Size = UDim2.fromOffset(160, 14)
			botText.AnchorPoint = Vector2.new(0.5, 0)
			botText.Visible = false
			botText.Parent = container

			local tracer = Instance.new("Frame")
			tracer.AnchorPoint = Vector2.new(0.5, 0.5)
			tracer.BorderSizePixel = 0
			tracer.Visible = false
			tracer.Parent = gui

			local hl = Instance.new("Highlight")
			hl.Enabled = false
			hl.Parent = chamsFolder

			pool[i] = {
				Root = container,
				Corners = corners,
				HpBg = hpBg,
				HpFill = hpFill,
				TopText = topText,
				BotText = botText,
				Tracer = tracer,
				Highlight = hl,
			}
		end

		local function hideItem(item: PoolItem)
			item.Root.Visible = false
			item.Tracer.Visible = false
			item.Highlight.Enabled = false
			item.Highlight.Adornee = nil
		end

		local targets: { { Name: string, Char: Model, Root: BasePart, Hum: Humanoid, Dist: number } } = {}

		local function renderStep()
			local cam = Workspace.CurrentCamera
			if not cam then
				return
			end
			local vp = cam.ViewportSize
			local fovCenter = if cfg.FovMode == "Mouse"
				then UserInputService:GetMouseLocation()
				else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

			-- Cập nhật vòng FOV
			fovFrame.Visible = cfg.ShowFovCircle and cfg.TargetLockEnabled
			if fovFrame.Visible then
				fovFrame.Position = UDim2.fromOffset(fovCenter.X, fovCenter.Y)
				fovFrame.Size = UDim2.fromOffset(cfg.FovRadius * 2, cfg.FovRadius * 2)
				fovStroke.Color = if lockedChar ~= nil then Color3.fromRGB(46, 255, 132) else theme.Accent
			end

			-- Đường khóa mục tiêu
			if cfg.TargetLockLineEnabled and lockedChar and lockedChar.Parent then
				local lRoot = (lockedChar:FindFirstChild("Head") or lockedChar:FindFirstChild("HumanoidRootPart")) :: BasePart?
				if lRoot then
					local sp, on = cam:WorldToViewportPoint(lRoot.Position)
					if on and sp.Z > 0 then
						setLine(lockLine, fovCenter.X, fovCenter.Y, sp.X, sp.Y, 1.5, Color3.fromRGB(46, 255, 132))
					else
						lockLine.Visible = false
					end
				else
					lockLine.Visible = false
				end
			else
				lockLine.Visible = false
			end

			if not cfg.EspEnabled then
				for i = 1, MAX_POOL do
					if pool[i].Root.Visible or pool[i].Tracer.Visible or pool[i].Highlight.Enabled then
						hideItem(pool[i])
					end
				end
				return
			end

			table.clear(targets)
			local camPos = cam.CFrame.Position
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= localPlayer and p.Character then
					local sameTeam = cfg.EspTeamCheck and localPlayer.Team ~= nil and p.Team == localPlayer.Team
					if not sameTeam then
						local root = p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
						local hum = p.Character:FindFirstChildOfClass("Humanoid")
						if root and hum and hum.Health > 0 then
							local d = (root.Position - camPos).Magnitude
							if d <= cfg.MaxDistance then
								table.insert(targets, {
									Name = p.DisplayName,
									Char = p.Character,
									Root = root,
									Hum = hum,
									Dist = d,
								})
							end
						end
					end
				end
			end

			table.sort(targets, function(a, b)
				return a.Dist < b.Dist
			end)

			local tracerOrigin = if cfg.TracerOrigin == "Bottom"
				then Vector2.new(vp.X * 0.5, vp.Y)
				elseif cfg.TracerOrigin == "Mouse" then UserInputService:GetMouseLocation()
				else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

			local count = math.min(#targets, MAX_POOL)
			for i = 1, MAX_POOL do
				local item = pool[i]
				if i > count then
					if item.Root.Visible or item.Tracer.Visible or item.Highlight.Enabled then
						hideItem(item)
					end
					continue
				end

				local t = targets[i]
				local isLocked = (lockedChar == t.Char)
				local boxColor = if isLocked then Color3.fromRGB(46, 255, 132) else theme.Accent

				-- Highlight Chams
				if cfg.ChamsEnabled and i <= MAX_HIGHLIGHTS then
					item.Highlight.Adornee = t.Char
					item.Highlight.FillColor = boxColor
					item.Highlight.OutlineColor = Color3.new(1, 1, 1)
					item.Highlight.FillTransparency = 0.68
					item.Highlight.DepthMode = if cfg.ChamsDepthMode == "AlwaysOnTop"
						then Enum.HighlightDepthMode.AlwaysOnTop
						else Enum.HighlightDepthMode.Occluded
					item.Highlight.Enabled = true
				else
					item.Highlight.Enabled = false
					item.Highlight.Adornee = nil
				end

				local topPt, onTop = cam:WorldToViewportPoint(t.Root.Position + Vector3.new(0, 3.1, 0))
				local botPt, onBot = cam:WorldToViewportPoint(t.Root.Position - Vector3.new(0, 3.3, 0))
				if (not onTop and not onBot) or topPt.Z <= 0.1 or botPt.Z <= 0.1 then
					item.Root.Visible = false
					item.Tracer.Visible = false
					continue
				end

				item.Root.Visible = true
				local h = math.max(math.abs(botPt.Y - topPt.Y), 14)
				local w = h * 0.58
				local cx = (topPt.X + botPt.X) * 0.5
				local x1, y1 = cx - w * 0.5, math.min(topPt.Y, botPt.Y)
				local x2, y2 = x1 + w, y1 + h

				-- 2D Corner Box (8 đoạn góc)
				if cfg.CornerBoxEnabled then
					local segLen = math.max(w * 0.26, 4)
					local th = 1.6
					local coords = {
						{ x1, y1, segLen, th },
						{ x1, y1, th, segLen },
						{ x2 - segLen, y1, segLen, th },
						{ x2 - th, y1, th, segLen },
						{ x1, y2 - th, segLen, th },
						{ x1, y2 - segLen, th, segLen },
						{ x2 - segLen, y2 - th, segLen, th },
						{ x2 - th, y2 - segLen, th, segLen },
					}
					for k = 1, 8 do
						local seg = item.Corners[k]
						local c = coords[k]
						seg.BackgroundColor3 = boxColor
						seg.Position = UDim2.fromOffset(c[1], c[2])
						seg.Size = UDim2.fromOffset(c[3], c[4])
						seg.Visible = true
					end
				else
					for k = 1, 8 do
						item.Corners[k].Visible = false
					end
				end

				-- Thanh máu
				if cfg.HealthBarEnabled then
					local ratio = math.clamp(t.Hum.Health / math.max(t.Hum.MaxHealth, 1), 0, 1)
					item.HpBg.Position = UDim2.fromOffset(x1 - 6, y1)
					item.HpBg.Size = UDim2.fromOffset(3, h)
					item.HpBg.Visible = true
					item.HpFill.Size = UDim2.fromScale(1, ratio)
					item.HpFill.BackgroundColor3 = healthColor(ratio)
				else
					item.HpBg.Visible = false
				end

				-- Tên + Khoảng cách
				if cfg.ShowNameAndStuds then
					item.TopText.Position = UDim2.fromOffset(cx, y1 - 3)
					item.TopText.Text = string.format("%s [%dm]", t.Name, math.floor(t.Dist))
					item.TopText.Visible = true
				else
					item.TopText.Visible = false
				end

				-- Vũ khí đang cầm
				if cfg.WeaponDisplayEnabled then
					local tool = t.Char:FindFirstChildOfClass("Tool")
					if tool then
						item.BotText.Position = UDim2.fromOffset(cx, y2 + 2)
						item.BotText.Text = tool.Name
						item.BotText.Visible = true
					else
						item.BotText.Visible = false
					end
				else
					item.BotText.Visible = false
				end

				-- Tracer
				if cfg.TracerEnabled then
					setLine(item.Tracer, tracerOrigin.X, tracerOrigin.Y, cx, y2, 1.2, boxColor)
				else
					item.Tracer.Visible = false
				end
			end
		end

		local conn = RunService.RenderStepped:Connect(renderStep)

		return {
			SyncConfig = function(_self: any, nextCfg: EngineConfig, nextTheme: ThemePalette)
				cfg = nextCfg
				theme = nextTheme
			end,
			SetLockedCharacter = function(_self: any, char: Model?)
				lockedChar = char
			end,
			Destroy = function()
				conn:Disconnect()
				gui:Destroy()
			end,
		}
	end

	return Telemetry
end)()

__M["UI/FeatureCatalog"] = (function()


	type TabId = Types.TabId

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
		{ id = "c_pred", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Velocity Prediction", key = "PredictionEnabled", keywords = "prediction velocity" },
		{ id = "c_pred_f", tab = "Combat", section = "Prediction & Checks", kind = "Slider", label = "Prediction Factor", key = "PredictionFactor", keywords = "lead factor", min = 0, max = 0.4, step = 0.01, decimals = 2, suffix = "s" },
		{ id = "c_proj_spd", tab = "Combat", section = "Prediction & Checks", kind = "Slider", label = "Projectile Speed", key = "ProjectileSpeed", keywords = "ballistic speed", min = 100, max = 2500, step = 50, decimals = 0, suffix = "" },
		{ id = "c_grav", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Gravity Drop Compensation", key = "GravityDropEnabled", keywords = "gravity drop" },
		{ id = "c_team", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Team Check", key = "TeamCheck", keywords = "team check" },
		{ id = "c_wall", tab = "Combat", section = "Prediction & Checks", kind = "Toggle", label = "Wall Check (Raycast)", key = "WallCheck", keywords = "wall visibility raycast" },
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

		-- TAB 5: SETTINGS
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


	local Types = __M["Shared/Types"]
	local Utils = __M["Shared/Utils"]
	local React = __M["Engine/MiniReact"]
	local Catalog = __M["UI/FeatureCatalog"]

	type ThemePalette = Types.ThemePalette
	type KeybindSetting = Types.KeybindSetting
	type ToastItem = Types.ToastItem
	type ToastKind = Types.ToastKind
	type EngineConfig = Types.EngineConfig
	type TabId = Types.TabId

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
					Position = if props.value then UDim2.new(1, -16, 0.5, -6) else UDim2.fromOffset(3, 3),
				}):Play()
			end
			return nil
		end, { props.value, props.theme.Accent })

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
		local trackRef = useRef(nil :: Frame?)
		local fmt = "%." .. tostring(props.decimals) .. "f"

		local function applyX(posX: number)
			local tr = trackRef.current
			if not tr or tr.AbsoluteSize.X <= 0 then
				return
			end
			local ratio = math.clamp((posX - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
			local raw = props.min + (props.max - props.min) * ratio
			local snapped = math.round(raw / props.step) * props.step
			local clamped = math.clamp(tonumber(string.format(fmt, snapped)) or props.min, props.min, props.max)
			if clamped ~= props.value then
				props.onChange(clamped)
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
		end, { dragging, props.min, props.max, props.step })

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
				Size = UDim2.new(0.65, 0, 0, 22),
				Position = UDim2.fromOffset(12, 4),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			e("TextBox", {
				Size = UDim2.fromOffset(70, 18),
				Position = UDim2.new(1, -80, 0, 6),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Code,
				Text = string.format(fmt, props.value) .. props.suffix,
				TextSize = 11,
				TextColor3 = props.theme.Accent,
				ClearTextOnFocus = true,
				[Event.FocusLost] = function(box: TextBox)
					local clean = string.gsub(box.Text, "[^%d%.%-]", "")
					local num = tonumber(clean)
					if num then
						props.onChange(math.clamp(num, props.min, props.max))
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
				[Event.InputBegan] = function(_rbx: Instance, inp: InputObject)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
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
				Size = UDim2.new(0.5, 0, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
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
					local nextMode: Types.KeybindMode = if props.value.Mode == "Hold" then "Toggle" else "Hold"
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

	function Components.ConfigPanel(props: {
		coreEngine: any,
		config: EngineConfig,
		onApplyConfig: (EngineConfig) -> (),
		onNotify: (string, string, ToastKind) -> (),
		theme: ThemePalette,
	})
		local selected, setSelected = useState(props.coreEngine.ConfigManager:GetActiveProfileName())
		local jsonText, setJsonText = useState(function()
			return props.coreEngine.ConfigManager:ExportJson()
		end)

		local function btn(text: string, order: number, accent: boolean, fn: () -> ())
			return e("TextButton", {
				key = "btn_" .. text,
				Size = UDim2.new(0.24, -4, 0, 30),
				BackgroundColor3 = if accent then props.theme.Accent else props.theme.BgControl,
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = text,
				TextSize = 11,
				TextColor3 = if accent then Color3.new(1, 1, 1) else props.theme.TextPrimary,
				LayoutOrder = order,
				[Event.Activated] = fn,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 6) }),
				e("UIStroke", { Color = props.theme.Border, Thickness = 1 })
			)
		end

		return e("Frame", { Size = UDim2.new(1, 0, 0, 260), BackgroundTransparency = 1 },
			e("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			e(Components.SectionHeader, { title = "Profile Management", theme = props.theme, layoutOrder = 1 }),
			e(Components.DropdownRow, {
				label = "Active Profile",
				value = selected,
				options = { "Default", "Legit", "Rage", "Custom" },
				onChange = function(v: string)
					setSelected(v)
				end,
				theme = props.theme,
				layoutOrder = 2,
			}),
			e("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3 },
				e("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
				btn("Save", 1, true, function()
					props.coreEngine.ConfigManager:SetConfig(props.config)
					local ok, msg = props.coreEngine.ConfigManager:SaveProfile(selected)
					props.onNotify("Config", msg, if ok then "Success" else "Error")
				end),
				btn("Load", 2, false, function()
					local loaded, msg = props.coreEngine.ConfigManager:LoadProfile(selected)
					props.onApplyConfig(loaded)
					setJsonText(props.coreEngine.ConfigManager:ExportJson())
					props.onNotify("Config", msg, "Info")
				end),
				btn("Export", 3, false, function()
					props.coreEngine.ConfigManager:SetConfig(props.config)
					local out = props.coreEngine.ConfigManager:ExportJson()
					setJsonText(out)
					local copied = Utils.TryClipboard(out)
					props.onNotify("Export", if copied then "Đã copy JSON vào Clipboard" else "Đã xuất JSON vào ô bên dưới", "Success")
				end),
				btn("Import", 4, false, function()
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
				Size = UDim2.new(1, 0, 0, 110),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Code,
				Text = jsonText,
				TextSize = 10,
				TextColor3 = props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				MultiLine = true,
				ClearTextOnFocus = false,
				LayoutOrder = 5,
				[Change.Text] = function(box: TextBox)
					setJsonText(box.Text)
				end,
			},
				e("UICorner", { CornerRadius = UDim.new(0, 6) }),
				e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
				e("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) })
			)
		)
	end

	return Components
end)()

__M["UI/App"] = (function()

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")


	local Types = __M["Shared/Types"]
	local Utils = __M["Shared/Utils"]
	local React = __M["Engine/MiniReact"]
	local Core = __M["Engine/Core"]
	local Combat = __M["Engine/Combat"]
	local Telemetry = __M["Engine/Telemetry"]
	local Catalog = __M["UI/FeatureCatalog"]
	local Components = __M["UI/Components"]

	type EngineConfig = Types.EngineConfig
	type TabId = Types.TabId
	type ToastItem = Types.ToastItem
	type ToastKind = Types.ToastKind

	local e = React.createElement
	local useState = React.useState
	local useEffect = React.useEffect
	local useRef = React.useRef
	local useMemo = React.useMemo
	local useCallback = React.useCallback
	local Event = React.Event
	local Change = React.Change

	local App = {}

	local function CyberXApp(props: { core: any, combat: any, telemetry: any })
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
				local nextCfg = Core.CloneConfig(prev) :: any
				nextCfg[key] = val
				return nextCfg :: EngineConfig
			end)
		end, {})

		-- Đồng bộ config sang các Engine
		useEffect(function()
			local t = Core.THEME_PRESETS[config.Theme] or Core.THEME_PRESETS.CyberRed
			props.core.ConfigManager:SetConfig(config)
			props.combat:SyncConfig(config, t)
			props.telemetry:SyncConfig(config, t)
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
			end)
			local c3 = UserInputService.InputBegan:Connect(function(inp: InputObject, gp: boolean)
				if props.core.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				local cfg = runtimeRef.current.config
				if Utils.MatchesInput(inp, cfg.MenuToggleKeybind.Key) then
					setVisible(function(v)
						return not v
					end)
					return
				end
				if not gp and Utils.MatchesInput(inp, cfg.EspKeybind.Key) and cfg.EspKeybind.Mode == "Toggle" then
					updateField("EspEnabled", not cfg.EspEnabled)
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
					[Event.InputBegan] = function(_rbx: Instance, inp: InputObject)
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
		local existing = parentGui:FindFirstChild("CyberX_Menu_v4")
		if existing then
			existing:Destroy()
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

		core.Start()
		combat.Start()

		local mountHandle = React.mount(e(CyberXApp, {
			core = core,
			combat = combat,
			telemetry = telemetry,
		}), screenGui)

		local cleaned = false
		local function teardown()
			if cleaned then
				return
			end
			cleaned = true
			pcall(function()
				mountHandle:unmount()
			end)
			combat.Destroy()
			telemetry.Destroy()
			core.Destroy()
		end

		screenGui.Destroying:Connect(teardown)
		local okScript, selfScript = pcall(function()
			return script
		end)
		if okScript and typeof(selfScript) == "Instance" then
			(selfScript :: Instance).Destroying:Connect(teardown)
		end
	end

	return App
end)()

__M["UI/App"].Bootstrap()

--!strict
--[=[
================================================================================
  CYBER X ENGINE MENU v4.0.0 ULTRA PRO (Nâng cấp từ v3.5.0 Pro)
================================================================================
  Môi trường chạy : Single-File LocalScript trong Roblox Studio
                    (Gắn trực tiếp vào StarterPlayerScripts hoặc StarterGui)
  Ngôn ngữ        : Luau (--!strict), tối ưu Local Caching & GC-Free RenderStepped
  Kiến trúc       : Hợp nhất hoàn chỉnh 5 phân hệ trong 1 file duy nhất:
                    1. MiniReact (React-Lua Reconciler + Hooks + Batched Diffing)
                    2. Core (FastSignal, EventBus, ConfigManager, PerformanceMonitor)
                    3. Combat (CombatEngine: Aimbot, Prediction, Hitbox, AutoDefense)
                    4. Telemetry (TelemetryEngine: FOV, Chams, 2D Corner Box, ESP)
                    5. UI (Rayfield / Fluent / Orion / Sirius Sense 5 Tab Pro Hub)
================================================================================
]=]

--==============================================================================
-- 0. BỘ NHỚ ĐỆM DỊCH VỤ ROBLOX CỤC BỘ (LOCAL CACHING)
--==============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer: Player = (function(): Player
	local resolved = Players.LocalPlayer
	while resolved == nil do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		resolved = Players.LocalPlayer
	end
	return resolved :: Player
end)()

--==============================================================================
-- ĐỊNH NGHĨA KIỂU DỮ LIỆU STRICT LUAU TOÀN HỆ THỐNG
--==============================================================================

-- --- Kiểu dữ liệu MiniReact ---
export type PropsTable = { [any]: any }

export type RefObject<T> = {
	current: T,
}

export type RefCallback = (instance: Instance?) -> ()
export type RefValue = RefObject<any> | RefCallback
export type CleanupFn = () -> ()
export type EffectCallback = (() -> ()) | (() -> CleanupFn) | (() -> CleanupFn?)

export type EventMarker = {
	__kind: "Event",
	name: string,
}

export type ChangeMarker = {
	__kind: "Change",
	name: string,
}

export type FragmentSymbol = {
	__kind: "Fragment",
}

export type RefSymbol = {
	__kind: "Ref",
}

export type ReactElement = {
	type: any,
	props: PropsTable,
	key: (string | number)?,
	children: any,
}

export type MountHandle = {
	update: (selfOrElement: (MountHandle | ReactElement)?, maybeElement: ReactElement?) -> (),
	unmount: (self: MountHandle?) -> (),
}

export type MiniReactAPI = {
	Fragment: FragmentSymbol,
	Ref: RefSymbol,
	Event: { [string]: EventMarker },
	Change: { [string]: ChangeMarker },
	createElement: (
		componentOrClass: string | ((props: any) -> any) | FragmentSymbol,
		props: PropsTable?,
		...any
	) -> ReactElement,
	createRef: <T>(initialValue: T) -> RefObject<T>,
	useRef: <T>(initialValue: T) -> RefObject<T>,
	useState: <T>(initialState: T | (() -> T)) -> (T, (nextState: T | ((prevState: T) -> T)) -> ()),
	useEffect: (effectFn: EffectCallback, deps: { any }?) -> (),
	useMemo: <T>(factory: () -> T, deps: { any }?) -> T,
	useCallback: <T>(callback: T, deps: { any }?) -> T,
	mount: (element: ReactElement, parentInstance: Instance) -> MountHandle,
	update: (handle: MountHandle, newElement: ReactElement?) -> (),
	unmount: (handle: MountHandle) -> (),
}

-- --- Kiểu dữ liệu Core, Cấu hình & Giao diện ---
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
export type AimKeybind = Enum.UserInputType | Enum.KeyCode

export type ThemePalette = {
	Id: ThemeId,
	Name: string,
	Accent: Color3,
	AccentHover: Color3,
	AccentSoft: Color3,
	BgBase: Color3,
	BgSidebar: Color3,
	BgSurface: Color3,
	BgCard: Color3,
	BgCardHover: Color3,
	BgInput: Color3,
	Border: Color3,
	BorderSubtle: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextMuted: Color3,
	Success: Color3,
	Warning: Color3,
	Danger: Color3,
}

export type KeybindConfig = {
	Key: string,
	Mode: KeybindMode,
}

export type EngineConfig = {
	Version: string,
	-- Tab 1: Combat & Aim
	TargetLockEnabled: boolean,
	AimKeybind: KeybindConfig,
	Smoothness: number,
	PredictionEnabled: boolean,
	PredictionFactor: number,
	ProjectileSpeed: number,
	GravityDropEnabled: boolean,
	TeamCheck: boolean,
	WallCheck: boolean,
	TargetPart: TargetPartMode,
	TargetPriority: TargetPriorityMode,
	StickyTarget: boolean,
	FovRadius: number,
	FovMode: FOVPositionMode,
	ShowFovCircle: boolean,
	FovGlowEnabled: boolean,
	FovOpacity: number,
	-- Tab 2: Visuals & ESP
	EspEnabled: boolean,
	EspKeybind: KeybindConfig,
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
	-- Tab 3: Hitbox & Defense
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
	-- Tab 5: Settings & Theme
	Theme: ThemeId,
	RainbowBorderEnabled: boolean,
	RainbowSpeed: number,
	MenuToggleKeybind: KeybindConfig,
	AcrylicTransparency: number,
	ShowTelemetryHud: boolean,
	StudioNpcTargets: boolean,
}

export type ProfileRecord = {
	name: string,
	builtIn: boolean,
	updatedAt: string,
	config: EngineConfig,
}

export type ToastItem = {
	id: string,
	title: string,
	message: string,
	kind: ToastKind,
	duration: number,
}

export type FeatureDef = {
	id: string,
	tabId: TabId,
	section: string,
	kind: "Toggle" | "Slider" | "Dropdown" | "Keybind",
	label: string,
	description: string,
	keywords: string,
	badge: string?,
	configKey: string,
	min: number?,
	max: number?,
	step: number?,
	decimals: number?,
	suffix: string?,
	options: { string }?,
}

export type PerformanceMetrics = {
	FPS: number,
	RawFPS: number,
	FrameLatencyMs: number,
	RawFrameLatencyMs: number,
	PingMs: number,
	MemoryMB: number,
	TotalMemoryMB: number,
}

export type FastConnection = {
	Connected: boolean,
	Disconnect: (self: FastConnection) -> (),
}

export type FastSignal<T...> = {
	Connect: (self: FastSignal<T...>, fn: (T...) -> ()) -> FastConnection,
	Once: (self: FastSignal<T...>, fn: (T...) -> ()) -> FastConnection,
	Fire: (self: FastSignal<T...>, T...) -> (),
	Wait: (self: FastSignal<T...>) -> T...,
	DisconnectAll: (self: FastSignal<T...>) -> (),
	Destroy: (self: FastSignal<T...>) -> (),
}

export type EventBus = {
	GetChannel: (self: EventBus, channelName: string) -> FastSignal<...any>,
	On: (self: EventBus, channelName: string, fn: (...any) -> ()) -> FastConnection,
	Once: (self: EventBus, channelName: string, fn: (...any) -> ()) -> FastConnection,
	Emit: (self: EventBus, channelName: string, ...any) -> (),
	ClearChannel: (self: EventBus, channelName: string) -> (),
	Destroy: (self: EventBus) -> (),
}

export type ConfigManager = {
	OnConfigChanged: FastSignal<string, any>,
	OnProfileSwitched: FastSignal<string>,
	IsFileSystemAvailable: (self: ConfigManager) -> boolean,
	GetActiveProfileName: (self: ConfigManager) -> string,
	GetConfig: (self: ConfigManager) -> EngineConfig,
	ApplyConfig: (self: ConfigManager, nextCfg: EngineConfig) -> (),
	SetField: (self: ConfigManager, key: string, value: any) -> boolean,
	SwitchProfile: (self: ConfigManager, profileName: ProfileName, loadFromDisk: boolean?) -> boolean,
	SaveProfile: (self: ConfigManager, profileName: string?, customConfig: EngineConfig?) -> boolean,
	LoadProfile: (self: ConfigManager, profileName: string?) -> (boolean, EngineConfig?),
	DeleteCustomProfile: (self: ConfigManager, profileName: string) -> boolean,
	ListProfiles: (self: ConfigManager) -> { ProfileRecord },
	ResetDefault: (self: ConfigManager) -> EngineConfig,
	ExportJSON: (self: ConfigManager, cfg: EngineConfig?) -> (boolean, string),
	ImportJSON: (self: ConfigManager, jsonText: string) -> (boolean, EngineConfig?, string?),
	Destroy: (self: ConfigManager) -> (),
}

export type PerformanceMonitor = {
	OnMetricsUpdated: FastSignal<PerformanceMetrics>,
	Start: (self: PerformanceMonitor) -> (),
	Stop: (self: PerformanceMonitor) -> (),
	Update: (self: PerformanceMonitor, deltaTime: number) -> (),
	GetMetrics: (self: PerformanceMonitor) -> PerformanceMetrics,
	Destroy: (self: PerformanceMonitor) -> (),
}

export type CoreEngine = {
	FastSignal: { new: <T...>() -> FastSignal<T...> },
	EventBus: EventBus,
	ConfigManager: ConfigManager,
	PerformanceMonitor: PerformanceMonitor,
	IsCapturingKeybind: boolean,
	Start: (self: CoreEngine) -> (),
	Stop: (self: CoreEngine) -> (),
	Destroy: (self: CoreEngine) -> (),
}

export type CombatConfig = {
	AimEnabled: boolean,
	AimMode: KeybindMode,
	AimKeyName: string,
	Smoothness: number,
	FovRadius: number,
	FovOrigin: FOVPositionMode,
	StickyTarget: boolean,
	StickyFovMultiplier: number,
	TeamCheck: boolean,
	WallCheck: boolean,
	WallCheckIgnoreTransparent: boolean,
	TargetPart: TargetPartMode,
	TargetPriority: TargetPriorityMode,
	RandomPartInterval: number,
	PredictionEnabled: boolean,
	UsePingCompensation: boolean,
	PingCompensationScale: number,
	PredictionFactor: number,
	ProjectileSpeed: number,
	MaxPredictionOffset: number,
	GravityDropCompensation: boolean,
	ProjectileGravity: number,
	FallbackBallisticSpeed: number,
	GravityDropScale: number,
	HitboxExpanderEnabled: boolean,
	HitboxPart: HitboxPartMode,
	HitboxScale: number,
	HitboxTransparency: number,
	HitboxMaterial: Enum.Material,
	HitboxColor: Color3,
	HitboxDisableCollision: boolean,
	AutoParryEnabled: boolean,
	ParryReactionTime: number,
	ParryDistanceThreshold: number,
	ParryPingScale: number,
	ParryCooldown: number,
	PerProjectileParryCooldown: number,
	ParryApproachRadius: number,
	RequireIncomingTrajectory: boolean,
	MinProjectileSpeed: number,
	MaxProjectileScanDistance: number,
	CharacterHitRadius: number,
	ParryKeybind: AimKeybind,
	ParryEvent: RemoteEvent?,
	ParryEventNames: { string },
	UseVirtualInputFallback: boolean,
	UseToolActivateFallback: boolean,
	ProjectileFolderNames: { string },
	ProjectileNameKeywords: { string },
	AutoDodgeEnabled: boolean,
	DodgeReactionTime: number,
	DodgeCooldown: number,
	AutoDodgeDashSpeed: number,
	StudioNpcTargets: boolean,
	IgnoreInstances: { Instance },
}

export type TargetSnapshot = {
	Name: string,
	Health: number,
	MaxHealth: number,
	Distance: number,
	PartName: string,
	OwnerPlayer: Player?,
	Character: Model?,
}

export type CombatState = {
	IsAiming: boolean,
	HasLockedTarget: boolean,
	CurrentPingMs: number,
	TrackedProjectileCount: number,
	ExpandedHitboxCount: number,
	LastParryTime: number,
	LockedTarget: TargetSnapshot?,
}

export type CombatEngine = {
	Config: CombatConfig,
	OnStateChanged: ((CombatState) -> ())?,
	OnParryTriggered: ((BasePart, number) -> ())?,
	Start: (self: CombatEngine) -> (),
	Stop: (self: CombatEngine) -> (),
	SyncFromEngineConfig: (self: CombatEngine, cfg: EngineConfig, theme: ThemePalette) -> (),
	GetState: (self: CombatEngine) -> CombatState,
	GetLockedCharacter: (self: CombatEngine) -> Model?,
	ResetAimLock: (self: CombatEngine) -> (),
	Destroy: (self: CombatEngine) -> (),
}

export type TelemetryConfig = {
	Enabled: boolean,
	TeamCheck: boolean,
	AliveCheck: boolean,
	MaxDistance: number,
	FOVEnabled: boolean,
	FOVRadius: number,
	FOVPositionMode: FOVPositionMode,
	FOVThickness: number,
	FOVOpacity: number,
	FOVColor: Color3,
	FOVLockedColor: Color3,
	FOVGlowEnabled: boolean,
	TargetLockMode: TargetPriorityMode,
	ChamsEnabled: boolean,
	ChamsFillColor: Color3,
	ChamsOutlineColor: Color3,
	ChamsFillTransparency: number,
	ChamsOutlineTransparency: number,
	ChamsDepthMode: ChamsDepthMode,
	CornerBoxEnabled: boolean,
	CornerBoxColor: Color3,
	CornerBoxThickness: number,
	CornerBoxLengthRatio: number,
	NameTagEnabled: boolean,
	DistanceEnabled: boolean,
	WeaponTagEnabled: boolean,
	HealthBarEnabled: boolean,
	TracerEnabled: boolean,
	TracerOrigin: TracerOriginMode,
	TracerColor: Color3,
	TracerThickness: number,
	TargetLockLineEnabled: boolean,
	TargetLockLineColor: Color3,
	TargetLockLineThickness: number,
	StudioNpcTargets: boolean,
}

export type TelemetryEngine = {
	OnTargetLockChanged: FastSignal<Model?>,
	Start: (self: TelemetryEngine) -> (),
	Stop: (self: TelemetryEngine) -> (),
	SyncFromEngineConfig: (self: TelemetryEngine, cfg: EngineConfig, theme: ThemePalette) -> (),
	SetExternalLockedCharacter: (self: TelemetryEngine, char: Model?) -> (),
	GetLockedCharacter: (self: TelemetryEngine) -> Model?,
	Update: (self: TelemetryEngine, deltaTime: number) -> (),
	Destroy: (self: TelemetryEngine) -> (),
}

--==============================================================================
-- 1. PHÂN HỆ MINI REACT (REACT-LUA / ROACT RECONCILER TỰ NHÚNG)
--==============================================================================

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

local React = MiniReact

--==============================================================================
-- 2. PHÂN HỆ CORE ENGINE (THEME, FASTSIGNAL, EVENTBUS, CONFIG, TELEMETRY PERF)
--==============================================================================

local Core = (function()
	local math_clamp = math.clamp
	local math_floor = math.floor
	local math_max = math.max
	local math_round = math.round
	local string_lower = string.lower
	local table_insert = table.insert
	local table_clear = table.clear
	local table_clone = table.clone
	local gcinfo_fn = gcinfo
	local os_date = os.date
	local pcall = pcall
	local type = type
	local typeof = typeof
	local tostring = tostring
	local pairs = pairs
	local ipairs = ipairs

	-- Bảng màu Acrylic Glassmorphism nền tối dùng chung cho 4 Theme Presets
	local DARK_BASE = {
		BgBase = Color3.fromRGB(11, 13, 20),       -- #0b0d14
		BgSidebar = Color3.fromRGB(15, 18, 28),    -- #0f121c
		BgSurface = Color3.fromRGB(20, 24, 37),    -- #141825
		BgCard = Color3.fromRGB(25, 30, 46),       -- #191e2e
		BgCardHover = Color3.fromRGB(33, 39, 58),  -- #21273a
		BgInput = Color3.fromRGB(14, 17, 26),      -- #0e111a
		Border = Color3.fromRGB(54, 62, 88),       -- #363e58
		BorderSubtle = Color3.fromRGB(38, 44, 64), -- #262c40
		TextPrimary = Color3.fromRGB(244, 246, 251),
		TextSecondary = Color3.fromRGB(178, 186, 208),
		TextMuted = Color3.fromRGB(118, 127, 152),
		Success = Color3.fromRGB(16, 185, 129),    -- #10b981
		Warning = Color3.fromRGB(245, 158, 11),    -- #f59e0b
		Danger = Color3.fromRGB(239, 68, 68),      -- #ef4444
	}

	local THEME_ORDER: { ThemeId } = { "CyberRed", "FluentViolet", "SiriusEmerald", "ArcticCyan" }

	local THEME_PRESETS: { [string]: ThemePalette } = {
		CyberRed = {
			Id = "CyberRed",
			Name = "Cyber Red",
			Accent = Color3.fromRGB(239, 68, 68),       -- #ef4444
			AccentHover = Color3.fromRGB(248, 113, 113),
			AccentSoft = Color3.fromRGB(64, 24, 30),
			BgBase = DARK_BASE.BgBase,
			BgSidebar = DARK_BASE.BgSidebar,
			BgSurface = DARK_BASE.BgSurface,
			BgCard = DARK_BASE.BgCard,
			BgCardHover = DARK_BASE.BgCardHover,
			BgInput = DARK_BASE.BgInput,
			Border = DARK_BASE.Border,
			BorderSubtle = DARK_BASE.BorderSubtle,
			TextPrimary = DARK_BASE.TextPrimary,
			TextSecondary = DARK_BASE.TextSecondary,
			TextMuted = DARK_BASE.TextMuted,
			Success = DARK_BASE.Success,
			Warning = DARK_BASE.Warning,
			Danger = DARK_BASE.Danger,
		},
		FluentViolet = {
			Id = "FluentViolet",
			Name = "Fluent Violet",
			Accent = Color3.fromRGB(139, 92, 246),      -- #8b5cf6
			AccentHover = Color3.fromRGB(167, 139, 250),
			AccentSoft = Color3.fromRGB(43, 30, 74),
			BgBase = DARK_BASE.BgBase,
			BgSidebar = DARK_BASE.BgSidebar,
			BgSurface = DARK_BASE.BgSurface,
			BgCard = DARK_BASE.BgCard,
			BgCardHover = DARK_BASE.BgCardHover,
			BgInput = DARK_BASE.BgInput,
			Border = DARK_BASE.Border,
			BorderSubtle = DARK_BASE.BorderSubtle,
			TextPrimary = DARK_BASE.TextPrimary,
			TextSecondary = DARK_BASE.TextSecondary,
			TextMuted = DARK_BASE.TextMuted,
			Success = DARK_BASE.Success,
			Warning = DARK_BASE.Warning,
			Danger = DARK_BASE.Danger,
		},
		SiriusEmerald = {
			Id = "SiriusEmerald",
			Name = "Sirius Emerald",
			Accent = Color3.fromRGB(16, 185, 129),      -- #10b981
			AccentHover = Color3.fromRGB(52, 211, 153),
			AccentSoft = Color3.fromRGB(17, 54, 44),
			BgBase = DARK_BASE.BgBase,
			BgSidebar = DARK_BASE.BgSidebar,
			BgSurface = DARK_BASE.BgSurface,
			BgCard = DARK_BASE.BgCard,
			BgCardHover = DARK_BASE.BgCardHover,
			BgInput = DARK_BASE.BgInput,
			Border = DARK_BASE.Border,
			BorderSubtle = DARK_BASE.BorderSubtle,
			TextPrimary = DARK_BASE.TextPrimary,
			TextSecondary = DARK_BASE.TextSecondary,
			TextMuted = DARK_BASE.TextMuted,
			Success = DARK_BASE.Success,
			Warning = DARK_BASE.Warning,
			Danger = DARK_BASE.Danger,
		},
		ArcticCyan = {
			Id = "ArcticCyan",
			Name = "Arctic Cyan",
			Accent = Color3.fromRGB(6, 182, 212),       -- #06b6d4
			AccentHover = Color3.fromRGB(34, 211, 238),
			AccentSoft = Color3.fromRGB(16, 52, 66),
			BgBase = DARK_BASE.BgBase,
			BgSidebar = DARK_BASE.BgSidebar,
			BgSurface = DARK_BASE.BgSurface,
			BgCard = DARK_BASE.BgCard,
			BgCardHover = DARK_BASE.BgCardHover,
			BgInput = DARK_BASE.BgInput,
			Border = DARK_BASE.Border,
			BorderSubtle = DARK_BASE.BorderSubtle,
			TextPrimary = DARK_BASE.TextPrimary,
			TextSecondary = DARK_BASE.TextSecondary,
			TextMuted = DARK_BASE.TextMuted,
			Success = DARK_BASE.Success,
			Warning = DARK_BASE.Warning,
			Danger = DARK_BASE.Danger,
		},
	}

	local THEME_NAME_TO_ID: { [string]: ThemeId } = {
		["Cyber Red"] = "CyberRed",
		["Fluent Violet"] = "FluentViolet",
		["Sirius Emerald"] = "SiriusEmerald",
		["Arctic Cyan"] = "ArcticCyan",
	}

	local RAINBOW_BORDER_SEQUENCE = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(147, 51, 234)), -- #9333ea
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(219, 39, 119)), -- #db2777
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(239, 68, 68)),  -- #ef4444
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(147, 51, 234)),
	})

	local ACRYLIC_SHEEN_SEQUENCE = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.90),
		NumberSequenceKeypoint.new(0.5, 0.96),
		NumberSequenceKeypoint.new(1.0, 0.92),
	})

	-- Cấu hình mặc định chuẩn v4.0.0 ULTRA PRO
	local function createDefaultConfig(): EngineConfig
		return {
			Version = "4.0.0",
			-- Tab 1: Combat & Aim
			TargetLockEnabled = false,
			AimKeybind = { Key = "MouseButton2", Mode = "Hold" },
			Smoothness = 6,
			PredictionEnabled = true,
			PredictionFactor = 0.04,
			ProjectileSpeed = 0,
			GravityDropEnabled = false,
			TeamCheck = true,
			WallCheck = true,
			TargetPart = "Head",
			TargetPriority = "Crosshair",
			StickyTarget = true,
			FovRadius = 150,
			FovMode = "Center",
			ShowFovCircle = true,
			FovGlowEnabled = true,
			FovOpacity = 0.72,
			-- Tab 2: Visuals & ESP
			EspEnabled = false,
			EspKeybind = { Key = "F1", Mode = "Toggle" },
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
			-- Tab 3: Hitbox & Defense
			HitboxExpanderEnabled = false,
			HitboxScale = 2,
			HitboxTransparency = 0.65,
			HitboxPart = "HumanoidRootPart",
			AutoParryEnabled = false,
			ParryDistance = 14,
			ParryReactionTime = 0.24,
			AutoDodgeEnabled = false,
			PingCompensationEnabled = true,
			PingCompensationScale = 1.0,
			-- Tab 5: Settings & Theme
			Theme = "FluentViolet",
			RainbowBorderEnabled = true,
			RainbowSpeed = 60,
			MenuToggleKeybind = { Key = "RightShift", Mode = "Toggle" },
			AcrylicTransparency = 0.08,
			ShowTelemetryHud = true,
			StudioNpcTargets = false,
		}
	end

	local function cloneKeybind(kb: KeybindConfig): KeybindConfig
		return {
			Key = kb.Key,
			Mode = kb.Mode,
		}
	end

	local function cloneConfig(src: EngineConfig): EngineConfig
		local copy = table_clone(src) :: EngineConfig
		copy.AimKeybind = cloneKeybind(src.AimKeybind)
		copy.EspKeybind = cloneKeybind(src.EspKeybind)
		copy.MenuToggleKeybind = cloneKeybind(src.MenuToggleKeybind)
		return copy
	end

	local VALID_TARGET_PARTS: { [string]: boolean } = {
		Head = true,
		HumanoidRootPart = true,
		UpperTorso = true,
		Nearest = true,
		Random = true,
	}
	local VALID_PRIORITIES: { [string]: boolean } = {
		Crosshair = true,
		Distance = true,
		LowestHP = true,
	}
	local VALID_FOV_MODES: { [string]: boolean } = {
		Center = true,
		Mouse = true,
	}
	local VALID_HITBOX_PARTS: { [string]: boolean } = {
		HumanoidRootPart = true,
		Head = true,
		UpperTorso = true,
	}
	local VALID_TRACER_ORIGINS: { [string]: boolean } = {
		Bottom = true,
		Center = true,
		Mouse = true,
	}
	local VALID_CHAMS_MODES: { [string]: boolean } = {
		AlwaysOnTop = true,
		Occluded = true,
	}

	local function mergeConfigWithDefaults(raw: { [string]: any }): EngineConfig
		local base = createDefaultConfig() :: { [string]: any }
		for k, defaultVal in pairs(base) do
			local incoming = raw[k]
			if incoming ~= nil then
				if type(defaultVal) == "table" and type(incoming) == "table" then
					local kb = incoming :: { [string]: any }
					if type(kb.Key) == "string" and (kb.Mode == "Hold" or kb.Mode == "Toggle") then
						base[k] = {
							Key = kb.Key,
							Mode = kb.Mode,
						}
					end
				elseif type(defaultVal) == type(incoming) then
					if k == "Theme" then
						if THEME_PRESETS[incoming :: string] ~= nil then
							base[k] = incoming
						end
					elseif k == "TargetPart" then
						if VALID_TARGET_PARTS[incoming :: string] then
							base[k] = incoming
						end
					elseif k == "TargetPriority" then
						if VALID_PRIORITIES[incoming :: string] then
							base[k] = incoming
						end
					elseif k == "FovMode" then
						if VALID_FOV_MODES[incoming :: string] then
							base[k] = incoming
						end
					elseif k == "HitboxPart" then
						if VALID_HITBOX_PARTS[incoming :: string] then
							base[k] = incoming
						end
					elseif k == "TracerOrigin" then
						if VALID_TRACER_ORIGINS[incoming :: string] then
							base[k] = incoming
						end
					elseif k == "ChamsDepthMode" then
						if VALID_CHAMS_MODES[incoming :: string] then
							base[k] = incoming
						end
					else
						base[k] = incoming
					end
				end
			end
		end
		return base :: EngineConfig
	end

	local function formatKeyDisplay(keyName: string): string
		if keyName == "MouseButton2" then
			return "RMB (Chuột Phải)"
		elseif keyName == "MouseButton3" then
			return "MMB (Chuột Giữa)"
		elseif keyName == "RightShift" then
			return "RShift"
		elseif keyName == "LeftShift" then
			return "LShift"
		elseif keyName == "RightControl" then
			return "RCtrl"
		elseif keyName == "LeftControl" then
			return "LCtrl"
		elseif keyName == "None" or keyName == "" then
			return "Luôn bật / Trống"
		end
		return keyName
	end

	local function doesInputMatchKey(input: InputObject, keyName: string): boolean
		if keyName == "" or keyName == "None" then
			return false
		end
		if keyName == "MouseButton2" then
			return input.UserInputType == Enum.UserInputType.MouseButton2
		elseif keyName == "MouseButton3" then
			return input.UserInputType == Enum.UserInputType.MouseButton3
		elseif input.UserInputType == Enum.UserInputType.Keyboard then
			return input.KeyCode.Name == keyName
		end
		return false
	end

	local function tryCopyToClipboard(text: string): boolean
		local scopes: { { [string]: any } } = {}
		if typeof(_G) == "table" then
			table_insert(scopes, _G :: { [string]: any })
		end
		local okEnv, env = pcall(getfenv, 0)
		if okEnv and type(env) == "table" then
			local envTable = env :: { [string]: any }
			table_insert(scopes, envTable)
			local getGenvFn = envTable["getgenv"]
			if type(getGenvFn) == "function" then
				local okGenv, genvTable = pcall(getGenvFn :: () -> { [string]: any })
				if okGenv and type(genvTable) == "table" then
					table_insert(scopes, genvTable)
				end
			end
		end
		for i = 1, #scopes do
			local scope = scopes[i]
			local clipFn = scope["setclipboard"] or scope["toclipboard"]
			if type(clipFn) == "function" then
				local okCopy = pcall(clipFn, text)
				if okCopy then
					return true
				end
			end
		end
		return false
	end

	local function encodeConfigJson(config: EngineConfig): (boolean, string)
		local payload = {
			engine = "CYBER X ENGINE",
			version = "4.0.0-ULTRA-PRO",
			config = config,
		}
		local ok, result = pcall(function()
			return HttpService:JSONEncode(payload)
		end)
		if ok and type(result) == "string" then
			return true, result
		end
		return false, "{}"
	end

	local function decodeConfigJson(jsonText: string): (boolean, EngineConfig?, string?)
		local ok, parsed = pcall(function()
			return HttpService:JSONDecode(jsonText)
		end)
		if not ok or type(parsed) ~= "table" then
			return false, nil, "Chuỗi JSON không hợp lệ, vui lòng kiểm tra lại cú pháp."
		end
		local tbl = parsed :: { [string]: any }
		local rawCfg = if type(tbl.config) == "table" then (tbl.config :: { [string]: any }) else tbl
		local merged = mergeConfigWithDefaults(rawCfg)
		return true, merged, nil
	end

	-- ========================================================================
	-- FASTSIGNAL (DANH SÁCH LIÊN KẾT ĐÔI + COROUTINE POOL + AN TOÀN RE-ENTRANT)
	-- ========================================================================

	type ConnectionNodeInternal = {
		Connected: boolean,
		_signal: FastSignalInternal?,
		_fn: ((...any) -> ())?,
		_next: ConnectionNodeInternal?,
		_prev: ConnectionNodeInternal?,
		_once: boolean,
		Disconnect: (self: ConnectionNodeInternal) -> (),
	}

	type FastSignalInternal = {
		_head: ConnectionNodeInternal?,
		_firingDepth: number,
		_pendingCleanup: boolean,
	}

	local freeRunnerThread: thread? = nil

	local function acquireRunnerThreadAndCall(fn: (...any) -> (), ...: any): boolean
		local acquired = freeRunnerThread
		freeRunnerThread = nil

		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[CYBER X][FastSignal] Lỗi thực thi callback:", err)
		end

		if freeRunnerThread == nil then
			freeRunnerThread = acquired
			return true
		end
		return false
	end

	local function runEventHandlerInFreeThread(...: any)
		local keepAlive = acquireRunnerThreadAndCall(...)
		while keepAlive do
			keepAlive = acquireRunnerThreadAndCall(coroutine.yield())
		end
	end

	local ConnectionImpl = {}
	ConnectionImpl.__index = ConnectionImpl

	local function unlinkNodeImmediately(sig: FastSignalInternal, node: ConnectionNodeInternal)
		local prevNode = node._prev
		local nextNode = node._next
		if prevNode ~= nil then
			prevNode._next = nextNode
		else
			sig._head = nextNode
		end
		if nextNode ~= nil then
			nextNode._prev = prevNode
		end
		node._prev = nil
		node._next = nil
		node._signal = nil
	end

	local function sweepDisconnectedNodes(sig: FastSignalInternal)
		local curr = sig._head
		while curr ~= nil do
			local nextNode = curr._next
			if not curr.Connected then
				unlinkNodeImmediately(sig, curr)
			end
			curr = nextNode
		end
		sig._pendingCleanup = false
	end

	function ConnectionImpl.Disconnect(self: ConnectionNodeInternal)
		if not self.Connected then
			return
		end
		self.Connected = false
		self._fn = nil

		local sig = self._signal
		if sig == nil then
			return
		end

		if sig._firingDepth == 0 then
			unlinkNodeImmediately(sig, self)
		else
			sig._pendingCleanup = true
		end
	end

	local FastSignalImpl = {}
	FastSignalImpl.__index = FastSignalImpl

	function FastSignalImpl.new<T...>(): FastSignal<T...>
		local self = setmetatable({
			_head = nil :: ConnectionNodeInternal?,
			_firingDepth = 0,
			_pendingCleanup = false,
		}, FastSignalImpl)
		return (self :: any) :: FastSignal<T...>
	end

	function FastSignalImpl.Connect(self: FastSignalInternal, fn: (...any) -> ()): FastConnection
		local node: ConnectionNodeInternal = (setmetatable({
			Connected = true,
			_signal = self,
			_fn = fn,
			_next = self._head,
			_prev = nil :: ConnectionNodeInternal?,
			_once = false,
		}, ConnectionImpl) :: any) :: ConnectionNodeInternal

		if self._head ~= nil then
			self._head._prev = node
		end
		self._head = node

		return (node :: any) :: FastConnection
	end

	function FastSignalImpl.Once(self: FastSignalInternal, fn: (...any) -> ()): FastConnection
		local node = (FastSignalImpl.Connect(self, fn) :: any) :: ConnectionNodeInternal
		node._once = true
		return (node :: any) :: FastConnection
	end

	function FastSignalImpl.Fire(self: FastSignalInternal, ...: any)
		local node = self._head
		if node == nil then
			return
		end

		self._firingDepth += 1
		while node ~= nil do
			local nextNode = node._next
			if node.Connected then
				local fn = node._fn
				if fn ~= nil then
					if node._once then
						node:Disconnect()
					end
					if freeRunnerThread == nil then
						freeRunnerThread = coroutine.create(runEventHandlerInFreeThread)
					end
					local runner = freeRunnerThread :: thread
					local okResume, errResume = coroutine.resume(runner, fn, ...)
					if not okResume then
						warn("[CYBER X][FastSignal] Lỗi khôi phục luồng coroutine:", errResume)
						freeRunnerThread = nil
					end
				end
			end
			node = nextNode
		end
		self._firingDepth -= 1

		if self._firingDepth == 0 and self._pendingCleanup then
			sweepDisconnectedNodes(self)
		end
	end

	function FastSignalImpl.Wait(self: FastSignalInternal): ...any
		local waitingThread = coroutine.running()
		local _conn = FastSignalImpl.Once(self, function(...: any)
			task.spawn(waitingThread, ...)
		end)
		return coroutine.yield()
	end

	function FastSignalImpl.DisconnectAll(self: FastSignalInternal)
		local curr = self._head
		if self._firingDepth > 0 then
			while curr ~= nil do
				curr.Connected = false
				curr._fn = nil
				curr = curr._next
			end
			self._pendingCleanup = true
			return
		end

		while curr ~= nil do
			local nextNode = curr._next
			curr.Connected = false
			curr._fn = nil
			curr._prev = nil
			curr._next = nil
			curr._signal = nil
			curr = nextNode
		end
		self._head = nil
		self._pendingCleanup = false
	end

	function FastSignalImpl.Destroy(self: FastSignalInternal)
		FastSignalImpl.DisconnectAll(self)
	end

	-- ========================================================================
	-- EVENT BUS TẬP TRUNG
	-- ========================================================================

	local EventBusImpl = {}
	EventBusImpl.__index = EventBusImpl

	function EventBusImpl.new(): EventBus
		local self = setmetatable({
			_channels = {} :: { [string]: FastSignal<...any> },
		}, EventBusImpl)
		return (self :: any) :: EventBus
	end

	function EventBusImpl.GetChannel(self: any, channelName: string): FastSignal<...any>
		local sig = self._channels[channelName]
		if sig == nil then
			sig = FastSignalImpl.new()
			self._channels[channelName] = sig
		end
		return sig
	end

	function EventBusImpl.On(self: any, channelName: string, fn: (...any) -> ()): FastConnection
		return self:GetChannel(channelName):Connect(fn)
	end

	function EventBusImpl.Once(self: any, channelName: string, fn: (...any) -> ()): FastConnection
		return self:GetChannel(channelName):Once(fn)
	end

	function EventBusImpl.Emit(self: any, channelName: string, ...: any)
		local sig = self._channels[channelName]
		if sig ~= nil then
			sig:Fire(...)
		end
	end

	function EventBusImpl.ClearChannel(self: any, channelName: string)
		local sig = self._channels[channelName]
		if sig ~= nil then
			sig:Destroy()
			self._channels[channelName] = nil
		end
	end

	function EventBusImpl.Destroy(self: any)
		for _, sig in self._channels do
			sig:Destroy()
		end
		table_clear(self._channels)
	end

	-- ========================================================================
	-- CONFIG MANAGER (MULTI-PROFILE: DEFAULT / LEGIT / RAGE + JSON + STUDIO)
	-- ========================================================================

	type FileSystemBridge = {
		Available: boolean,
		IsFile: ((path: string) -> boolean)?,
		ReadFile: ((path: string) -> string)?,
		WriteFile: ((path: string, content: string) -> ())?,
		IsFolder: ((path: string) -> boolean)?,
		MakeFolder: ((path: string) -> ())?,
	}

	local CONFIG_FOLDER = "CyberXEngine_v4"
	local PROFILE_FOLDER = "CyberXEngine_v4/Profiles"
	local ACTIVE_PROFILE_FILE = "CyberXEngine_v4/ActiveProfile.json"
	local STUDIO_ATTR_PREFIX = "CYBERX_V4_CFG_"

	local function createBuiltinPresets(): { [string]: EngineConfig }
		local def = createDefaultConfig()

		local legit = createDefaultConfig()
		legit.Theme = "ArcticCyan"
		legit.TargetLockEnabled = true
		legit.AimKeybind = { Key = "MouseButton2", Mode = "Hold" }
		legit.Smoothness = 12
		legit.PredictionEnabled = true
		legit.PredictionFactor = 0.03
		legit.GravityDropEnabled = false
		legit.TeamCheck = true
		legit.WallCheck = true
		legit.TargetPart = "Nearest"
		legit.TargetPriority = "Crosshair"
		legit.StickyTarget = true
		legit.FovRadius = 95
		legit.FovMode = "Mouse"
		legit.ShowFovCircle = true
		legit.FovOpacity = 0.48
		legit.EspEnabled = true
		legit.CornerBoxEnabled = true
		legit.ChamsEnabled = false
		legit.ShowNameAndStuds = true
		legit.HealthBarEnabled = true
		legit.WeaponDisplayEnabled = false
		legit.TracerEnabled = false
		legit.TargetLockLineEnabled = false
		legit.MaxDistance = 850
		legit.HitboxExpanderEnabled = false
		legit.AutoParryEnabled = false
		legit.RainbowSpeed = 45

		local rage = createDefaultConfig()
		rage.Theme = "CyberRed"
		rage.TargetLockEnabled = true
		rage.AimKeybind = { Key = "MouseButton2", Mode = "Toggle" }
		rage.Smoothness = 2
		rage.PredictionEnabled = true
		rage.PredictionFactor = 0.06
		rage.GravityDropEnabled = true
		rage.TeamCheck = true
		rage.WallCheck = false
		rage.TargetPart = "Head"
		rage.TargetPriority = "LowestHP"
		rage.StickyTarget = true
		rage.FovRadius = 320
		rage.FovMode = "Center"
		rage.ShowFovCircle = true
		rage.FovGlowEnabled = true
		rage.FovOpacity = 0.86
		rage.EspEnabled = true
		rage.CornerBoxEnabled = true
		rage.ChamsEnabled = true
		rage.ChamsDepthMode = "AlwaysOnTop"
		rage.ShowNameAndStuds = true
		rage.HealthBarEnabled = true
		rage.WeaponDisplayEnabled = true
		rage.TracerEnabled = true
		rage.TracerOrigin = "Center"
		rage.TargetLockLineEnabled = true
		rage.MaxDistance = 2500
		rage.HitboxExpanderEnabled = true
		rage.HitboxScale = 4
		rage.HitboxTransparency = 0.65
		rage.AutoParryEnabled = true
		rage.ParryDistance = 18
		rage.ParryReactionTime = 0.28
		rage.AutoDodgeEnabled = true
		rage.PingCompensationEnabled = true
		rage.PingCompensationScale = 1.1
		rage.RainbowSpeed = 110

		return {
			Default = def,
			Legit = legit,
			Rage = rage,
		}
	end

	local function resolveFileSystemBridge(): FileSystemBridge
		local bridge: FileSystemBridge = {
			Available = false,
			IsFile = nil,
			ReadFile = nil,
			WriteFile = nil,
			IsFolder = nil,
			MakeFolder = nil,
		}

		local candidates: { { [string]: any } } = {}
		if typeof(_G) == "table" then
			table_insert(candidates, _G :: { [string]: any })
		end

		local okEnv, scriptEnv = pcall(getfenv, 0)
		if okEnv and typeof(scriptEnv) == "table" then
			local envTable = scriptEnv :: { [string]: any }
			table_insert(candidates, envTable)
			local getGenvFn = envTable["getgenv"]
			if typeof(getGenvFn) == "function" then
				local okGenv, genvTable = pcall(getGenvFn :: () -> { [string]: any })
				if okGenv and typeof(genvTable) == "table" then
					table_insert(candidates, genvTable)
				end
			end
		end

		for i = 1, #candidates do
			local scope = candidates[i]
			local fnIsFile = scope["isfile"]
			local fnReadFile = scope["readfile"]
			local fnWriteFile = scope["writefile"]
			local fnIsFolder = scope["isfolder"]
			local fnMakeFolder = scope["makefolder"]

			if typeof(fnIsFile) == "function"
				and typeof(fnReadFile) == "function"
				and typeof(fnWriteFile) == "function"
			then
				bridge.Available = true
				bridge.IsFile = fnIsFile :: (string) -> boolean
				bridge.ReadFile = fnReadFile :: (string) -> string
				bridge.WriteFile = fnWriteFile :: (string, string) -> ()
				if typeof(fnIsFolder) == "function" then
					bridge.IsFolder = fnIsFolder :: (string) -> boolean
				end
				if typeof(fnMakeFolder) == "function" then
					bridge.MakeFolder = fnMakeFolder :: (string) -> ()
				end
				break
			end
		end

		return bridge
	end

	local function sanitizeProfileFileKey(name: string): string
		local cleaned = string.gsub(name, "[^%w_%-]", "_")
		if cleaned == "" then
			return "Custom"
		end
		return cleaned
	end

	local function ensureStorageFolders(bridge: FileSystemBridge)
		if not bridge.Available then
			return
		end
		local isFolderFn = bridge.IsFolder
		local makeFolderFn = bridge.MakeFolder
		if isFolderFn == nil or makeFolderFn == nil then
			return
		end
		local okRoot, hasRoot = pcall(isFolderFn, CONFIG_FOLDER)
		if okRoot and not hasRoot then
			pcall(makeFolderFn, CONFIG_FOLDER)
		end
		local okProfiles, hasProfiles = pcall(isFolderFn, PROFILE_FOLDER)
		if okProfiles and not hasProfiles then
			pcall(makeFolderFn, PROFILE_FOLDER)
		end
	end

	local ConfigManagerImpl = {}
	ConfigManagerImpl.__index = ConfigManagerImpl

	function ConfigManagerImpl.new(initialProfile: ProfileName?): ConfigManager
		local presets = createBuiltinPresets()
		local bridge = resolveFileSystemBridge()
		ensureStorageFolders(bridge)

		local startName: string = if initialProfile ~= nil then initialProfile else "Default"

		local isFileFn = bridge.IsFile
		local readFileFn = bridge.ReadFile
		if initialProfile == nil and bridge.Available and isFileFn ~= nil and readFileFn ~= nil then
			local okCheck, exists = pcall(isFileFn, ACTIVE_PROFILE_FILE)
			if okCheck and exists then
				local okRead, rawMeta = pcall(readFileFn, ACTIVE_PROFILE_FILE)
				if okRead and typeof(rawMeta) == "string" then
					local okDec, decodedMeta = pcall(HttpService.JSONDecode, HttpService, rawMeta)
					if okDec and typeof(decodedMeta) == "table" then
						local savedName = (decodedMeta :: { [string]: any })["ActiveProfile"]
						if typeof(savedName) == "string" and savedName ~= "" then
							startName = savedName
						end
					end
				end
			end
		end

		local profilesList: { ProfileRecord } = {
			{ name = "Default", builtIn = true, updatedAt = "Preset", config = cloneConfig(presets.Default) },
			{ name = "Legit", builtIn = true, updatedAt = "Preset", config = cloneConfig(presets.Legit) },
			{ name = "Rage", builtIn = true, updatedAt = "Preset", config = cloneConfig(presets.Rage) },
		}

		local profilesByName: { [string]: ProfileRecord } = {}
		for _, rec in ipairs(profilesList) do
			profilesByName[rec.name] = rec
		end

		local self = setmetatable({
			OnConfigChanged = FastSignalImpl.new() :: FastSignal<string, any>,
			OnProfileSwitched = FastSignalImpl.new() :: FastSignal<string>,
			_bridge = bridge,
			_presets = presets,
			_profilesList = profilesList,
			_profilesByName = profilesByName,
			_activeProfile = startName,
			_currentConfig = cloneConfig(presets.Default),
		}, ConfigManagerImpl)

		-- Nạp sẵn bản lưu cho các profile mặc định (và profile custom đang active nếu có)
		for _, rec in ipairs(profilesList) do
			self:_loadIntoRecord(rec.name)
		end
		if profilesByName[startName] == nil then
			self:_loadIntoRecord(startName)
		end

		local activeRec = profilesByName[startName]
		if activeRec ~= nil then
			self._currentConfig = cloneConfig(activeRec.config)
		else
			self._activeProfile = "Default"
			self._currentConfig = cloneConfig(presets.Default)
		end

		return (self :: any) :: ConfigManager
	end

	function ConfigManagerImpl._readStoredJson(self: any, profileName: string): string?
		local safeKey = sanitizeProfileFileKey(profileName)
		local bridge: FileSystemBridge = self._bridge
		local isFileFn = bridge.IsFile
		local readFileFn = bridge.ReadFile
		if bridge.Available and isFileFn ~= nil and readFileFn ~= nil then
			local path = PROFILE_FOLDER .. "/" .. safeKey .. ".json"
			local okExists, exists = pcall(isFileFn, path)
			if okExists and exists then
				local okRead, content = pcall(readFileFn, path)
				if okRead and typeof(content) == "string" then
					return content
				end
			end
		end

		local okAttr, attrVal = pcall(LocalPlayer.GetAttribute, LocalPlayer, STUDIO_ATTR_PREFIX .. safeKey)
		if okAttr and typeof(attrVal) == "string" then
			return attrVal
		end
		return nil
	end

	function ConfigManagerImpl._writeStoredJson(self: any, profileName: string, jsonText: string): boolean
		local safeKey = sanitizeProfileFileKey(profileName)
		pcall(LocalPlayer.SetAttribute, LocalPlayer, STUDIO_ATTR_PREFIX .. safeKey, jsonText)

		local bridge: FileSystemBridge = self._bridge
		local writeFileFn = bridge.WriteFile
		if bridge.Available and writeFileFn ~= nil then
			ensureStorageFolders(bridge)
			local path = PROFILE_FOLDER .. "/" .. safeKey .. ".json"
			local okWrite = pcall(writeFileFn, path, jsonText)
			local okMeta, metaJson = pcall(HttpService.JSONEncode, HttpService, {
				ActiveProfile = self._activeProfile,
			})
			if okMeta and typeof(metaJson) == "string" then
				pcall(writeFileFn, ACTIVE_PROFILE_FILE, metaJson)
			end
			return okWrite
		end
		return true
	end

	function ConfigManagerImpl._loadIntoRecord(self: any, profileName: string): boolean
		local stored = self:_readStoredJson(profileName)
		if stored == nil then
			return false
		end
		local ok, decodedCfg = decodeConfigJson(stored)
		if not ok or decodedCfg == nil then
			return false
		end
		local rec = self._profilesByName[profileName] :: ProfileRecord?
		if rec ~= nil then
			rec.config = decodedCfg
			rec.updatedAt = "Đã lưu"
		else
			local newRec: ProfileRecord = {
				name = profileName,
				builtIn = false,
				updatedAt = "Đã lưu",
				config = decodedCfg,
			}
			self._profilesByName[profileName] = newRec
			table_insert(self._profilesList, newRec)
		end
		return true
	end

	function ConfigManagerImpl.IsFileSystemAvailable(self: any): boolean
		return (self._bridge :: FileSystemBridge).Available
	end

	function ConfigManagerImpl.GetActiveProfileName(self: any): string
		return self._activeProfile
	end

	function ConfigManagerImpl.GetConfig(self: any): EngineConfig
		return self._currentConfig
	end

	function ConfigManagerImpl.ApplyConfig(self: any, nextCfg: EngineConfig)
		self._currentConfig = cloneConfig(nextCfg)
		self.OnConfigChanged:Fire("*", self._currentConfig)
	end

	function ConfigManagerImpl.SetField(self: any, key: string, value: any): boolean
		local cfgAny = self._currentConfig :: { [string]: any }
		if cfgAny[key] == nil then
			return false
		end
		cfgAny[key] = value
		self.OnConfigChanged:Fire(key, value)
		return true
	end

	function ConfigManagerImpl.ListProfiles(self: any): { ProfileRecord }
		local list: { ProfileRecord } = {}
		for _, rec in ipairs(self._profilesList) do
			table_insert(list, {
				name = rec.name,
				builtIn = rec.builtIn,
				updatedAt = rec.updatedAt,
				config = cloneConfig(rec.config),
			})
		end
		return list
	end

	function ConfigManagerImpl.SaveProfile(self: any, profileName: string?, customConfig: EngineConfig?): boolean
		local targetName = if profileName ~= nil and profileName ~= "" then profileName else self._activeProfile
		local cfgToSave = if customConfig ~= nil then cloneConfig(customConfig) else cloneConfig(self._currentConfig)
		local savedTime = tostring(os_date("%H:%M:%S"))

		local existing = self._profilesByName[targetName] :: ProfileRecord?
		if existing ~= nil then
			existing.config = cloneConfig(cfgToSave)
			existing.updatedAt = savedTime
		else
			local newRec: ProfileRecord = {
				name = targetName,
				builtIn = false,
				updatedAt = savedTime,
				config = cloneConfig(cfgToSave),
			}
			self._profilesByName[targetName] = newRec
			table_insert(self._profilesList, newRec)
		end

		self._activeProfile = targetName
		self._currentConfig = cloneConfig(cfgToSave)
		local okJson, encoded = encodeConfigJson(cfgToSave)
		if okJson then
			self:_writeStoredJson(targetName, encoded)
		end
		self.OnProfileSwitched:Fire(targetName)
		return okJson
	end

	function ConfigManagerImpl.LoadProfile(self: any, profileName: string?): (boolean, EngineConfig?)
		local targetName = if profileName ~= nil and profileName ~= "" then profileName else self._activeProfile
		self:_loadIntoRecord(targetName)

		local rec = self._profilesByName[targetName] :: ProfileRecord?
		if rec == nil then
			local preset = self._presets[targetName] :: EngineConfig?
			if preset == nil then
				return false, nil
			end
			self._activeProfile = targetName
			self._currentConfig = cloneConfig(preset)
		else
			self._activeProfile = targetName
			self._currentConfig = cloneConfig(rec.config)
		end

		self.OnProfileSwitched:Fire(self._activeProfile)
		self.OnConfigChanged:Fire("*", self._currentConfig)
		return true, cloneConfig(self._currentConfig)
	end

	function ConfigManagerImpl.SwitchProfile(self: any, profileName: ProfileName, loadFromDisk: boolean?): boolean
		if loadFromDisk ~= false then
			local ok = self:LoadProfile(profileName)
			return ok
		end
		local rec = self._profilesByName[profileName] :: ProfileRecord?
		if rec == nil then
			return false
		end
		self._activeProfile = profileName
		self._currentConfig = cloneConfig(rec.config)
		self.OnProfileSwitched:Fire(profileName)
		self.OnConfigChanged:Fire("*", self._currentConfig)
		return true
	end

	function ConfigManagerImpl.DeleteCustomProfile(self: any, profileName: string): boolean
		local rec = self._profilesByName[profileName] :: ProfileRecord?
		if rec == nil or rec.builtIn then
			return false
		end
		self._profilesByName[profileName] = nil
		local safeKey = sanitizeProfileFileKey(profileName)
		pcall(LocalPlayer.SetAttribute, LocalPlayer, STUDIO_ATTR_PREFIX .. safeKey, nil)
		for i = #self._profilesList, 1, -1 do
			if self._profilesList[i].name == profileName then
				table.remove(self._profilesList, i)
				break
			end
		end
		if self._activeProfile == profileName then
			self._activeProfile = "Default"
		end
		return true
	end

	function ConfigManagerImpl.ResetDefault(self: any): EngineConfig
		local freshPresets = createBuiltinPresets()
		self._presets = freshPresets
		for name, presetCfg in pairs(freshPresets) do
			local rec = self._profilesByName[name] :: ProfileRecord?
			if rec ~= nil then
				rec.config = cloneConfig(presetCfg)
				rec.updatedAt = "Preset"
			end
			local safeKey = sanitizeProfileFileKey(name)
			pcall(LocalPlayer.SetAttribute, LocalPlayer, STUDIO_ATTR_PREFIX .. safeKey, nil)
		end
		self._activeProfile = "Default"
		self._currentConfig = cloneConfig(freshPresets.Default)
		self.OnProfileSwitched:Fire("Default")
		self.OnConfigChanged:Fire("*", self._currentConfig)
		return cloneConfig(self._currentConfig)
	end

	function ConfigManagerImpl.ExportJSON(self: any, cfg: EngineConfig?): (boolean, string)
		return encodeConfigJson(if cfg ~= nil then cfg else self._currentConfig)
	end

	function ConfigManagerImpl.ImportJSON(self: any, jsonText: string): (boolean, EngineConfig?, string?)
		local ok, decoded, err = decodeConfigJson(jsonText)
		if ok and decoded ~= nil then
			self._currentConfig = cloneConfig(decoded)
			self.OnConfigChanged:Fire("*", self._currentConfig)
		end
		return ok, decoded, err
	end

	function ConfigManagerImpl.Destroy(self: any)
		self.OnConfigChanged:Destroy()
		self.OnProfileSwitched:Destroy()
		table_clear(self._profilesList)
		table_clear(self._profilesByName)
	end

	-- ========================================================================
	-- PERFORMANCE MONITOR (EMA FPS, FRAME MS, REAL PING, MEMORY)
	-- ========================================================================

	local PerformanceMonitorImpl = {}
	PerformanceMonitorImpl.__index = PerformanceMonitorImpl

	local function readPingItemSafe(item: Instance): number
		return (item :: any):GetValue()
	end

	local function sampleRealPingMs(self: any): number
		local pingItem = self._cachedDataPingItem :: Instance?
		if pingItem == nil or pingItem.Parent == nil then
			local networkFolder = StatsService:FindFirstChild("Network")
			if networkFolder ~= nil then
				local serverStats = networkFolder:FindFirstChild("ServerStatsItem")
				if serverStats ~= nil then
					pingItem = serverStats:FindFirstChild("Data Ping")
					self._cachedDataPingItem = pingItem
				end
			end
		end

		if pingItem ~= nil then
			local okVal, val = pcall(readPingItemSafe, pingItem)
			if okVal and typeof(val) == "number" and val >= 0 then
				return val
			end
		end

		local okNet, netPing = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
		if okNet and typeof(netPing) == "number" and netPing >= 0 then
			return netPing * 1000
		end
		return 0
	end

	function PerformanceMonitorImpl.new(): PerformanceMonitor
		local self = setmetatable({
			OnMetricsUpdated = FastSignalImpl.new() :: FastSignal<PerformanceMetrics>,
			_emaFactor = 0.12,
			_pingInterval = 0.25,
			_memInterval = 0.50,
			_notifyInterval = 0.20,
			_initializedSample = false,
			_pingTimer = 0,
			_memTimer = 0,
			_notifyTimer = 0,
			_cachedDataPingItem = nil :: Instance?,
			_renderConn = nil :: RBXScriptConnection?,
			_metrics = {
				FPS = 60,
				RawFPS = 60,
				FrameLatencyMs = 16.67,
				RawFrameLatencyMs = 16.67,
				PingMs = 0,
				MemoryMB = gcinfo_fn() / 1024,
				TotalMemoryMB = 0,
			} :: PerformanceMetrics,
		}, PerformanceMonitorImpl)
		return (self :: any) :: PerformanceMonitor
	end

	function PerformanceMonitorImpl.Update(self: any, deltaTime: number)
		local safeDt = math_clamp(deltaTime, 0.0001, 0.5)
		local instantFPS = 1 / safeDt
		local instantLatency = safeDt * 1000
		local metrics: PerformanceMetrics = self._metrics

		metrics.RawFPS = instantFPS
		metrics.RawFrameLatencyMs = instantLatency

		if not self._initializedSample then
			metrics.FPS = instantFPS
			metrics.FrameLatencyMs = instantLatency
			self._initializedSample = true
		else
			local alpha = self._emaFactor
			metrics.FPS = metrics.FPS + alpha * (instantFPS - metrics.FPS)
			metrics.FrameLatencyMs = metrics.FrameLatencyMs + alpha * (instantLatency - metrics.FrameLatencyMs)
		end

		self._pingTimer += safeDt
		if self._pingTimer >= self._pingInterval then
			self._pingTimer = 0
			metrics.PingMs = sampleRealPingMs(self)
		end

		self._memTimer += safeDt
		if self._memTimer >= self._memInterval then
			self._memTimer = 0
			metrics.MemoryMB = gcinfo_fn() / 1024
			local okTotal, totalMb = pcall(StatsService.GetTotalMemoryUsageMb, StatsService)
			if okTotal and typeof(totalMb) == "number" then
				metrics.TotalMemoryMB = math_round(totalMb)
			else
				metrics.TotalMemoryMB = math_round(metrics.MemoryMB)
			end
		end

		self._notifyTimer += safeDt
		if self._notifyTimer >= self._notifyInterval then
			self._notifyTimer = 0
			self.OnMetricsUpdated:Fire(metrics)
		end
	end

	function PerformanceMonitorImpl.Start(self: any)
		if self._renderConn ~= nil then
			return
		end
		self._renderConn = RunService.RenderStepped:Connect(function(dt: number)
			self:Update(dt)
		end)
	end

	function PerformanceMonitorImpl.Stop(self: any)
		if self._renderConn ~= nil then
			self._renderConn:Disconnect()
			self._renderConn = nil
		end
	end

	function PerformanceMonitorImpl.GetMetrics(self: any): PerformanceMetrics
		return self._metrics
	end

	function PerformanceMonitorImpl.Destroy(self: any)
		self:Stop()
		self.OnMetricsUpdated:Destroy()
		self._cachedDataPingItem = nil
	end

	-- ========================================================================
	-- CORE ENGINE ORCHESTRATOR
	-- ========================================================================

	local CoreEngineImpl = {}
	CoreEngineImpl.__index = CoreEngineImpl

	function CoreEngineImpl.new(initialProfile: ProfileName?): CoreEngine
		local bus = EventBusImpl.new()
		local cfgMgr = ConfigManagerImpl.new(initialProfile)
		local perfMon = PerformanceMonitorImpl.new()

		local cfgConn = cfgMgr.OnConfigChanged:Connect(function(path: string, value: any)
			bus:Emit("ConfigChanged", path, value, cfgMgr:GetConfig())
		end)

		local profConn = cfgMgr.OnProfileSwitched:Connect(function(profileName: string)
			bus:Emit("ProfileSwitched", profileName, cfgMgr:GetConfig())
		end)

		local perfConn = perfMon.OnMetricsUpdated:Connect(function(metrics: PerformanceMetrics)
			bus:Emit("PerformanceUpdated", metrics)
		end)

		local self = setmetatable({
			FastSignal = { new = FastSignalImpl.new },
			EventBus = bus,
			ConfigManager = cfgMgr,
			PerformanceMonitor = perfMon,
			IsCapturingKeybind = false,
			_connections = { cfgConn, profConn, perfConn } :: { FastConnection },
		}, CoreEngineImpl)

		return (self :: any) :: CoreEngine
	end

	function CoreEngineImpl.Start(self: any)
		self.PerformanceMonitor:Start()
	end

	function CoreEngineImpl.Stop(self: any)
		self.PerformanceMonitor:Stop()
	end

	function CoreEngineImpl.Destroy(self: any)
		self:Stop()
		local conns: { FastConnection } = self._connections
		for i = 1, #conns do
			conns[i]:Disconnect()
		end
		table_clear(conns)
		self.PerformanceMonitor:Destroy()
		self.ConfigManager:Destroy()
		self.EventBus:Destroy()
	end

	return {
		THEME_ORDER = THEME_ORDER,
		THEME_PRESETS = THEME_PRESETS,
		THEME_NAME_TO_ID = THEME_NAME_TO_ID,
		RAINBOW_BORDER_SEQUENCE = RAINBOW_BORDER_SEQUENCE,
		ACRYLIC_SHEEN_SEQUENCE = ACRYLIC_SHEEN_SEQUENCE,
		CreateDefaultConfig = createDefaultConfig,
		CloneConfig = cloneConfig,
		MergeConfigWithDefaults = mergeConfigWithDefaults,
		FormatKeyDisplay = formatKeyDisplay,
		DoesInputMatchKey = doesInputMatchKey,
		TryCopyToClipboard = tryCopyToClipboard,
		EncodeConfigJson = encodeConfigJson,
		DecodeConfigJson = decodeConfigJson,
		FastSignal = FastSignalImpl,
		EventBus = EventBusImpl,
		ConfigManager = ConfigManagerImpl,
		PerformanceMonitor = PerformanceMonitorImpl,
		CoreEngine = CoreEngineImpl,
	}
end)()

--==============================================================================
-- 3. PHÂN HỆ COMBAT ENGINE (AIMBOT, PREDICTION, HITBOX EXPANDER, AUTO PARRY)
--==============================================================================

local Combat = (function()
	local math_clamp = math.clamp
	local math_sqrt = math.sqrt
	local math_max = math.max
	local os_clock = os.clock
	local table_clear = table.clear
	local table_insert = table.insert
	local string_lower = string.lower
	local string_find = string.find
	local pcall = pcall
	local type = type

	local VECTOR3_ZERO = Vector3.zero
	local CFRAME_LOOK_AT = CFrame.lookAt

	type PlayerCacheEntry = {
		Owner: Player?,
		Character: Model,
		Humanoid: Humanoid?,
		RootPart: BasePart?,
		Head: BasePart?,
		UpperTorso: BasePart?,
		Connections: { RBXScriptConnection },
	}

	type ExpandedPartState = {
		Part: BasePart,
		OwnerEntry: PlayerCacheEntry,
		OriginalSize: Vector3,
		OriginalTransparency: number,
		OriginalMaterial: Enum.Material,
		OriginalColor: Color3,
		OriginalCanCollide: boolean,
		OriginalMassless: boolean,
	}

	local sharedRng = Random.new()
	local COMBAT_BIND_NAME = "CyberX_CombatEngine_v4_RenderStep"

	local function readStatsItemSafe(item: Instance): number
		return (item :: any):GetValue()
	end

	local function getServiceSafe(serviceName: string): Instance
		return (game :: any):GetService(serviceName)
	end

	local function fireParryRemoteSafe(remote: RemoteEvent)
		remote:FireServer()
	end

	local function sendVimKeySafe(vim: any, keyCode: Enum.KeyCode, isDown: boolean)
		vim:SendKeyEvent(isDown, keyCode, false, game)
	end

	local function releaseVimKeySafe(vim: any, keyCode: Enum.KeyCode)
		pcall(sendVimKeySafe, vim, keyCode, false)
	end

	local function sendVimMouseSafe(vim: any, x: number, y: number, buttonCode: number, isDown: boolean)
		vim:SendMouseButtonEvent(x, y, buttonCode, isDown, game, 0)
	end

	local function releaseVimMouseSafe(vim: any, x: number, y: number, buttonCode: number)
		pcall(sendVimMouseSafe, vim, x, y, buttonCode, false)
	end

	local function activateToolSafe(tool: Tool)
		tool:Activate()
	end

	local function buildLowercaseSet(list: { string }): { [string]: boolean }
		local set: { [string]: boolean } = {}
		for _, value in list do
			set[string_lower(value)] = true
		end
		return set
	end

	local function buildLowercaseArray(list: { string }): { string }
		local arr: { string } = table.create(#list)
		for index, value in list do
			arr[index] = string_lower(value)
		end
		return arr
	end

	local function createDefaultCombatConfig(): CombatConfig
		return {
			AimEnabled = false,
			AimMode = "Hold",
			AimKeyName = "MouseButton2",
			Smoothness = 6,
			FovRadius = 150,
			FovOrigin = "Center",
			StickyTarget = true,
			StickyFovMultiplier = 1.4,

			TeamCheck = true,
			WallCheck = true,
			WallCheckIgnoreTransparent = true,

			TargetPart = "Head",
			TargetPriority = "Crosshair",
			RandomPartInterval = 0.4,

			PredictionEnabled = true,
			UsePingCompensation = true,
			PingCompensationScale = 1.0,
			PredictionFactor = 0.04,
			ProjectileSpeed = 0,
			MaxPredictionOffset = 45,
			GravityDropCompensation = false,
			ProjectileGravity = 0,
			FallbackBallisticSpeed = 350,
			GravityDropScale = 1.0,

			HitboxExpanderEnabled = false,
			HitboxPart = "HumanoidRootPart",
			HitboxScale = 2,
			HitboxTransparency = 0.65,
			HitboxMaterial = Enum.Material.ForceField,
			HitboxColor = Color3.fromRGB(139, 92, 246),
			HitboxDisableCollision = true,

			AutoParryEnabled = false,
			ParryReactionTime = 0.24,
			ParryDistanceThreshold = 14,
			ParryPingScale = 1.0,
			ParryCooldown = 0.18,
			PerProjectileParryCooldown = 0.35,
			ParryApproachRadius = 11,
			RequireIncomingTrajectory = true,
			MinProjectileSpeed = 8,
			MaxProjectileScanDistance = 260,
			CharacterHitRadius = 3.0,
			ParryKeybind = Enum.KeyCode.F,
			ParryEvent = nil,
			ParryEventNames = { "ParryEvent", "Parry", "Deflect", "BlockEvent", "Block" },
			UseVirtualInputFallback = true,
			UseToolActivateFallback = true,
			ProjectileFolderNames = { "Balls", "Projectiles", "ProjectileFolder", "Bullets", "Abilities" },
			ProjectileNameKeywords = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" },

			AutoDodgeEnabled = false,
			DodgeReactionTime = 0.28,
			DodgeCooldown = 0.45,
			AutoDodgeDashSpeed = 0,

			StudioNpcTargets = false,
			IgnoreInstances = {},
		}
	end

	local CombatEngineImpl = {}
	CombatEngineImpl.__index = CombatEngineImpl

	function CombatEngineImpl.new(coreRef: CoreEngine?): CombatEngine
		local config = createDefaultCombatConfig()

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.IgnoreWater = true
		raycastParams.RespectCanCollide = false

		local targetSnapshot: TargetSnapshot = {
			Name = "",
			Health = 0,
			MaxHealth = 100,
			Distance = 0,
			PartName = "",
			OwnerPlayer = nil,
			Character = nil,
		}

		local stateSnapshot: CombatState = {
			IsAiming = false,
			HasLockedTarget = false,
			CurrentPingMs = 0,
			TrackedProjectileCount = 0,
			ExpandedHitboxCount = 0,
			LastParryTime = 0,
			LockedTarget = nil,
		}

		local self = setmetatable({
			Config = config,
			OnStateChanged = nil :: ((CombatState) -> ())?,
			OnParryTriggered = nil :: ((BasePart, number) -> ())?,

			_coreRef = coreRef,
			_bindName = COMBAT_BIND_NAME,
			_destroyed = false,
			_running = false,

			_camera = Workspace.CurrentCamera :: Camera?,
			_localEntry = nil :: PlayerCacheEntry?,
			_localSeatVehicle = nil :: Model?,

			_raycastParams = raycastParams,
			_raycastFilterList = {} :: { Instance },

			_entries = {} :: { PlayerCacheEntry },
			_entryIndexMap = {} :: { [PlayerCacheEntry]: number },
			_playerToEntry = {} :: { [Player]: PlayerCacheEntry },
			_npcToEntry = {} :: { [Model]: PlayerCacheEntry },

			_isAiming = false,
			_lockedEntry = nil :: PlayerCacheEntry?,
			_lockedPart = nil :: BasePart?,
			_randomPartSlot = 1,
			_lastRandomSwitchTime = os_clock(),

			_pingStatsItem = nil :: Instance?,
			_cachedPingSeconds = 0,
			_lastPingUpdateTime = 0,

			_expandedParts = {} :: { [BasePart]: ExpandedPartState },
			_expandedCount = 0,

			_trackedProjectiles = {} :: { BasePart },
			_projectileIndexMap = {} :: { [BasePart]: number },
			_projectileFolderSet = buildLowercaseSet(config.ProjectileFolderNames),
			_projectileKeywordsLower = buildLowercaseArray(config.ProjectileNameKeywords),
			_parryEventNameSet = buildLowercaseSet(config.ParryEventNames),
			_cachedParryRemote = nil :: RemoteEvent?,
			_vimService = nil :: any,
			_vimAvailable = false,
			_lastParryTime = 0,
			_lastDodgeTime = 0,
			_projectileParryTimestamps = {} :: { [BasePart]: number },

			_stateSnapshot = stateSnapshot,
			_targetSnapshot = targetSnapshot,
			_lastNotifyAiming = false,
			_lastNotifyLocked = false,
			_lastNotifyTime = 0,

			_connections = {} :: { RBXScriptConnection },
			_npcConnections = {} :: { RBXScriptConnection },
		}, CombatEngineImpl)

		self:_initializeServicesCache()
		self:_bindEvents()
		self:_scanInitialProjectiles()
		self:_resolveParryRemote()
		self:Start()

		return (self :: any) :: CombatEngine
	end

	function CombatEngineImpl.Start(self: any)
		if self._destroyed or self._running then
			return
		end
		self._running = true
		pcall(function()
			RunService:UnbindFromRenderStep(self._bindName)
		end)
		RunService:BindToRenderStep(
			self._bindName,
			Enum.RenderPriority.Camera.Value + 5,
			function(dt: number)
				self:_stepRender(dt)
			end
		)
	end

	function CombatEngineImpl.Stop(self: any)
		if not self._running then
			return
		end
		self._running = false
		pcall(function()
			RunService:UnbindFromRenderStep(self._bindName)
		end)
		self._isAiming = false
		self._lockedEntry = nil
		self._lockedPart = nil
		self:_restoreAllHitboxes()
	end

	function CombatEngineImpl.Destroy(self: any)
		if self._destroyed then
			return
		end
		self:Stop()
		self._destroyed = true

		for _, conn in self._connections do
			conn:Disconnect()
		end
		table_clear(self._connections)

		for _, conn in self._npcConnections do
			conn:Disconnect()
		end
		table_clear(self._npcConnections)

		for _, entry in self._entries do
			for _, conn in entry.Connections do
				conn:Disconnect()
			end
			table_clear(entry.Connections)
		end

		if self._localEntry ~= nil then
			for _, conn in self._localEntry.Connections do
				conn:Disconnect()
			end
			table_clear(self._localEntry.Connections)
			self._localEntry = nil
		end

		table_clear(self._entries)
		table_clear(self._entryIndexMap)
		table_clear(self._playerToEntry)
		table_clear(self._npcToEntry)
		table_clear(self._trackedProjectiles)
		table_clear(self._projectileIndexMap)
		table_clear(self._projectileParryTimestamps)
		table_clear(self._raycastFilterList)
	end

	function CombatEngineImpl.SyncFromEngineConfig(self: any, cfg: EngineConfig, theme: ThemePalette)
		if self._destroyed then
			return
		end

		local c = self.Config :: CombatConfig
		local prevAimEnabled = c.AimEnabled
		local prevAimMode = c.AimMode
		local prevAimKey = c.AimKeyName
		local prevNpc = c.StudioNpcTargets

		c.AimEnabled = cfg.TargetLockEnabled
		c.AimMode = cfg.AimKeybind.Mode
		c.AimKeyName = cfg.AimKeybind.Key
		c.Smoothness = math_clamp(cfg.Smoothness, 1, 20)
		c.FovRadius = math_max(20, cfg.FovRadius)
		c.FovOrigin = cfg.FovMode
		c.StickyTarget = cfg.StickyTarget
		c.TeamCheck = cfg.TeamCheck
		c.WallCheck = cfg.WallCheck
		c.TargetPart = cfg.TargetPart
		c.TargetPriority = cfg.TargetPriority
		c.PredictionEnabled = cfg.PredictionEnabled
		c.PredictionFactor = cfg.PredictionFactor
		c.ProjectileSpeed = math_max(0, cfg.ProjectileSpeed)
		c.GravityDropCompensation = cfg.GravityDropEnabled
		c.UsePingCompensation = cfg.PingCompensationEnabled
		c.PingCompensationScale = math_max(0, cfg.PingCompensationScale)

		c.HitboxExpanderEnabled = cfg.HitboxExpanderEnabled
		c.HitboxScale = math_clamp(cfg.HitboxScale, 1, 10)
		c.HitboxTransparency = math_clamp(cfg.HitboxTransparency, 0, 1)
		c.HitboxPart = cfg.HitboxPart
		c.HitboxColor = theme.Accent

		c.AutoParryEnabled = cfg.AutoParryEnabled
		c.ParryDistanceThreshold = math_max(0, cfg.ParryDistance)
		c.ParryReactionTime = math_clamp(cfg.ParryReactionTime, 0.03, 1.0)
		c.ParryPingScale = if cfg.PingCompensationEnabled then math_max(0, cfg.PingCompensationScale) else 0
		c.AutoDodgeEnabled = cfg.AutoDodgeEnabled
		c.StudioNpcTargets = cfg.StudioNpcTargets

		if not c.AimEnabled then
			self._isAiming = false
			self._lockedEntry = nil
			self._lockedPart = nil
		elseif c.AimKeyName == "None" or c.AimKeyName == "" then
			self._isAiming = true
		elseif prevAimMode ~= c.AimMode or prevAimKey ~= c.AimKeyName or (not prevAimEnabled and c.AimEnabled) then
			if c.AimMode == "Hold" or prevAimKey ~= c.AimKeyName then
				self._isAiming = false
			end
		end

		if not c.HitboxExpanderEnabled or c.HitboxScale <= 1 then
			self:_restoreAllHitboxes()
		end

		if prevNpc ~= c.StudioNpcTargets then
			self:_rebuildStudioNpcRegistry()
		end
	end

	function CombatEngineImpl.GetState(self: any): CombatState
		return self._stateSnapshot
	end

	function CombatEngineImpl.GetLockedCharacter(self: any): Model?
		if self._lockedEntry ~= nil and self._lockedPart ~= nil then
			return self._lockedEntry.Character
		end
		return nil
	end

	function CombatEngineImpl.ResetAimLock(self: any)
		self._isAiming = false
		self._lockedEntry = nil
		self._lockedPart = nil
	end

	function CombatEngineImpl._initializeServicesCache(self: any)
		local networkStats = StatsService:FindFirstChild("Network")
		if networkStats ~= nil then
			local serverStatsItem = networkStats:FindFirstChild("ServerStatsItem")
			if serverStatsItem ~= nil then
				self._pingStatsItem = serverStatsItem:FindFirstChild("Data Ping")
			end
		end

		local ok, vim = pcall(getServiceSafe, "VirtualInputManager")
		if ok and vim ~= nil then
			self._vimService = vim
			self._vimAvailable = true
		else
			self._vimService = nil
			self._vimAvailable = false
		end
	end

	function CombatEngineImpl._bindEvents(self: any)
		table_insert(self._connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self._camera = Workspace.CurrentCamera
		end))

		table_insert(self._connections, UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if not self.Config.AimEnabled then
				return
			end
			if self._coreRef ~= nil and self._coreRef.IsCapturingKeybind then
				return
			end
			if UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			if gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
				return
			end
			local keyName = self.Config.AimKeyName
			if keyName == "" or keyName == "None" then
				return
			end
			if Core.DoesInputMatchKey(input, keyName) then
				if self.Config.AimMode == "Hold" then
					self._isAiming = true
				else
					self._isAiming = not self._isAiming
					if not self._isAiming then
						self._lockedEntry = nil
						self._lockedPart = nil
					end
				end
			end
		end))

		table_insert(self._connections, UserInputService.InputEnded:Connect(function(input: InputObject)
			if self.Config.AimMode == "Hold" and Core.DoesInputMatchKey(input, self.Config.AimKeyName) then
				self._isAiming = false
				self._lockedEntry = nil
				self._lockedPart = nil
			end
		end))

		table_insert(self._connections, UserInputService.WindowFocusReleased:Connect(function()
			if self.Config.AimMode == "Hold" then
				self._isAiming = false
				self._lockedEntry = nil
				self._lockedPart = nil
			end
		end))

		if LocalPlayer.Character ~= nil then
			self:_setupLocalCharacter(LocalPlayer.Character)
		end
		table_insert(self._connections, LocalPlayer.CharacterAdded:Connect(function(character: Model)
			self:_setupLocalCharacter(character)
		end))
		table_insert(self._connections, LocalPlayer.CharacterRemoving:Connect(function()
			self:_clearLocalCharacter()
		end))

		for _, player in Players:GetPlayers() do
			if player ~= LocalPlayer then
				self:_registerPlayer(player)
			end
		end
		table_insert(self._connections, Players.PlayerAdded:Connect(function(player: Player)
			if player ~= LocalPlayer then
				self:_registerPlayer(player)
			end
		end))
		table_insert(self._connections, Players.PlayerRemoving:Connect(function(player: Player)
			self:_unregisterPlayer(player)
		end))

		table_insert(self._connections, Workspace.DescendantAdded:Connect(function(descendant: Instance)
			self:_tryRegisterProjectile(descendant)
		end))
		table_insert(self._connections, Workspace.DescendantRemoving:Connect(function(descendant: Instance)
			if descendant:IsA("BasePart") then
				self:_unregisterProjectile(descendant)
			end
		end))

		table_insert(self._connections, ReplicatedStorage.DescendantAdded:Connect(function(descendant: Instance)
			if not self.Config.ParryEvent and not self._cachedParryRemote and descendant:IsA("RemoteEvent") then
				if self._parryEventNameSet[string_lower(descendant.Name)] then
					self._cachedParryRemote = descendant
				end
			end
		end))
		table_insert(self._connections, ReplicatedStorage.DescendantRemoving:Connect(function(descendant: Instance)
			if descendant == self._cachedParryRemote and not self.Config.ParryEvent then
				self._cachedParryRemote = nil
			end
		end))
	end

	function CombatEngineImpl._populateCharacterEntry(entry: PlayerCacheEntry, character: Model)
		local function bindPart(inst: Instance)
			if inst:IsA("Humanoid") then
				entry.Humanoid = inst
			elseif inst:IsA("BasePart") then
				local name = inst.Name
				if name == "HumanoidRootPart" then
					entry.RootPart = inst
				elseif name == "Head" then
					entry.Head = inst
				elseif name == "UpperTorso" then
					entry.UpperTorso = inst
				elseif name == "Torso" and entry.UpperTorso == nil then
					entry.UpperTorso = inst
				end
			end
		end

		for _, child in character:GetChildren() do
			bindPart(child)
		end

		table_insert(entry.Connections, character.ChildAdded:Connect(bindPart))
		table_insert(entry.Connections, character.ChildRemoved:Connect(function(inst: Instance)
			if inst == entry.Humanoid then
				entry.Humanoid = nil
			elseif inst == entry.RootPart then
				entry.RootPart = nil
			elseif inst == entry.Head then
				entry.Head = nil
			elseif inst == entry.UpperTorso then
				local nextTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
				entry.UpperTorso = if nextTorso ~= nil and nextTorso:IsA("BasePart") then nextTorso else nil
			end
		end))
	end

	function CombatEngineImpl._setupLocalCharacter(self: any, character: Model)
		self:_clearLocalCharacter()

		local entry: PlayerCacheEntry = {
			Owner = LocalPlayer,
			Character = character,
			Humanoid = nil,
			RootPart = nil,
			Head = nil,
			UpperTorso = nil,
			Connections = {},
		}
		CombatEngineImpl._populateCharacterEntry(entry, character)

		local function hookSeatMonitor(hum: Humanoid)
			local function updateSeatVehicle()
				local seat = hum.SeatPart
				if seat ~= nil then
					local model = seat:FindFirstAncestorOfClass("Model")
					if model ~= nil and model ~= character then
						self._localSeatVehicle = model
					else
						self._localSeatVehicle = nil
					end
				else
					self._localSeatVehicle = nil
				end
				self:_rebuildRaycastFilter()
			end
			updateSeatVehicle()
			table_insert(entry.Connections, hum:GetPropertyChangedSignal("SeatPart"):Connect(updateSeatVehicle))
		end

		if entry.Humanoid ~= nil then
			hookSeatMonitor(entry.Humanoid)
		else
			table_insert(entry.Connections, character.ChildAdded:Connect(function(child: Instance)
				if child:IsA("Humanoid") then
					hookSeatMonitor(child)
				end
			end))
		end

		self._localEntry = entry
		self:_rebuildRaycastFilter()
	end

	function CombatEngineImpl._clearLocalCharacter(self: any)
		local entry = self._localEntry
		if entry ~= nil then
			for _, conn in entry.Connections do
				conn:Disconnect()
			end
			table_clear(entry.Connections)
			self._localEntry = nil
		end
		self._localSeatVehicle = nil
		self:_rebuildRaycastFilter()
	end

	function CombatEngineImpl._rebuildRaycastFilter(self: any)
		local filter = self._raycastFilterList
		table_clear(filter)

		if self._localEntry ~= nil and self._localEntry.Character.Parent ~= nil then
			table_insert(filter, self._localEntry.Character)
		end
		if self._localSeatVehicle ~= nil and self._localSeatVehicle.Parent ~= nil then
			table_insert(filter, self._localSeatVehicle)
		end
		for _, extra in self.Config.IgnoreInstances do
			if extra.Parent ~= nil then
				table_insert(filter, extra)
			end
		end

		self._raycastParams.FilterDescendantsInstances = filter
	end

	function CombatEngineImpl._addTargetModelEntry(self: any, owner: Player?, character: Model): PlayerCacheEntry
		local entry: PlayerCacheEntry = {
			Owner = owner,
			Character = character,
			Humanoid = nil,
			RootPart = nil,
			Head = nil,
			UpperTorso = nil,
			Connections = {},
		}
		CombatEngineImpl._populateCharacterEntry(entry, character)

		local idx = #self._entries + 1
		self._entries[idx] = entry
		self._entryIndexMap[entry] = idx

		if owner ~= nil then
			self._playerToEntry[owner] = entry
		else
			self._npcToEntry[character] = entry
		end

		return entry
	end

	function CombatEngineImpl._removeTargetEntry(self: any, entry: PlayerCacheEntry)
		if self._lockedEntry == entry then
			self._lockedEntry = nil
			self._lockedPart = nil
		end

		self:_restoreEntryHitboxes(entry)

		for _, conn in entry.Connections do
			conn:Disconnect()
		end
		table_clear(entry.Connections)

		if entry.Owner ~= nil then
			if self._playerToEntry[entry.Owner] == entry then
				self._playerToEntry[entry.Owner] = nil
			end
		else
			if self._npcToEntry[entry.Character] == entry then
				self._npcToEntry[entry.Character] = nil
			end
		end

		local idx = self._entryIndexMap[entry]
		if idx ~= nil then
			local lastIdx = #self._entries
			if idx ~= lastIdx then
				local lastEntry = self._entries[lastIdx]
				self._entries[idx] = lastEntry
				self._entryIndexMap[lastEntry] = idx
			end
			self._entries[lastIdx] = nil
			self._entryIndexMap[entry] = nil
		end
	end

	function CombatEngineImpl._registerPlayer(self: any, player: Player)
		if player.Character ~= nil then
			self:_addTargetModelEntry(player, player.Character)
		end

		table_insert(self._connections, player.CharacterAdded:Connect(function(character: Model)
			local existing = self._playerToEntry[player]
			if existing ~= nil then
				self:_removeTargetEntry(existing)
			end
			self:_addTargetModelEntry(player, character)
		end))

		table_insert(self._connections, player.CharacterRemoving:Connect(function(character: Model)
			local existing = self._playerToEntry[player]
			if existing ~= nil and existing.Character == character then
				self:_removeTargetEntry(existing)
			end
		end))
	end

	function CombatEngineImpl._unregisterPlayer(self: any, player: Player)
		local existing = self._playerToEntry[player]
		if existing ~= nil then
			self:_removeTargetEntry(existing)
		end
	end

	function CombatEngineImpl._tryRegisterStudioNpc(self: any, model: Instance)
		if not model:IsA("Model") or self._npcToEntry[model] ~= nil then
			return
		end
		if Players:GetPlayerFromCharacter(model) ~= nil then
			return
		end
		if self._localEntry ~= nil and self._localEntry.Character == model then
			return
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		if hum ~= nil and root ~= nil and root:IsA("BasePart") then
			self:_addTargetModelEntry(nil, model)
		end
	end

	function CombatEngineImpl._rebuildStudioNpcRegistry(self: any)
		for _, conn in self._npcConnections do
			conn:Disconnect()
		end
		table_clear(self._npcConnections)

		for i = #self._entries, 1, -1 do
			local entry = self._entries[i]
			if entry.Owner == nil then
				self:_removeTargetEntry(entry)
			end
		end

		if not self.Config.StudioNpcTargets then
			return
		end

		for _, desc in Workspace:GetDescendants() do
			if desc:IsA("Model") then
				self:_tryRegisterStudioNpc(desc)
			end
		end

		table_insert(self._npcConnections, Workspace.DescendantAdded:Connect(function(desc: Instance)
			if not self.Config.StudioNpcTargets then
				return
			end
			if desc:IsA("Model") then
				self:_tryRegisterStudioNpc(desc)
			elseif (desc:IsA("Humanoid") or (desc:IsA("BasePart") and desc.Name == "HumanoidRootPart"))
				and desc.Parent ~= nil
				and desc.Parent:IsA("Model")
			then
				self:_tryRegisterStudioNpc(desc.Parent)
			end
		end))

		table_insert(self._npcConnections, Workspace.DescendantRemoving:Connect(function(desc: Instance)
			if desc:IsA("Model") then
				local existing = self._npcToEntry[desc]
				if existing ~= nil then
					self:_removeTargetEntry(existing)
				end
			end
		end))
	end

	function CombatEngineImpl._isSameTeam(_self: any, targetPlayer: Player?): boolean
		if targetPlayer == nil then
			return false
		end
		local localTeam = LocalPlayer.Team
		local targetTeam = targetPlayer.Team

		if localTeam ~= nil and targetTeam ~= nil then
			if localTeam == targetTeam then
				return true
			end
			if localTeam.TeamColor == targetTeam.TeamColor then
				return true
			end
			return false
		end

		if not LocalPlayer.Neutral and not targetPlayer.Neutral then
			return LocalPlayer.TeamColor == targetPlayer.TeamColor
		end
		return false
	end

	function CombatEngineImpl._isEntryAlive(entry: PlayerCacheEntry): boolean
		if entry.Character.Parent == nil then
			return false
		end
		local hum = entry.Humanoid
		if hum == nil or hum.Parent == nil or hum.Health <= 0 then
			return false
		end
		return true
	end

	function CombatEngineImpl._isLineOfSightClear(
		self: any,
		origin: Vector3,
		targetPos: Vector3,
		targetChar: Model,
		targetPart: BasePart
	): boolean
		local offset = targetPos - origin
		local totalDistance = offset.Magnitude
		if totalDistance < 1e-4 then
			return true
		end

		local unitDirection = offset / totalDistance
		local currentOrigin = origin
		local remainingDistance = totalDistance
		local rayParams = self._raycastParams
		local ignoreTransparent = self.Config.WallCheckIgnoreTransparent

		for _ = 1, 3 do
			local hitResult = Workspace:Raycast(currentOrigin, unitDirection * remainingDistance, rayParams)
			if hitResult == nil then
				return true
			end

			local hitInst = hitResult.Instance
			if hitInst == targetPart or hitInst:IsDescendantOf(targetChar) then
				return true
			end

			if ignoreTransparent and hitInst:IsA("BasePart") and not hitInst.CanCollide and hitInst.Transparency >= 0.9 then
				local step = hitResult.Distance + 0.05
				if step >= remainingDistance then
					return true
				end
				remainingDistance -= step
				currentOrigin = hitResult.Position + unitDirection * 0.05
			else
				return false
			end
		end

		return false
	end

	function CombatEngineImpl._resolveTargetPart(
		self: any,
		entry: PlayerCacheEntry,
		camera: Camera,
		crosshairX: number,
		crosshairY: number
	): BasePart?
		local mode = self.Config.TargetPart

		if mode == "Head" then
			local part = entry.Head or entry.RootPart or entry.UpperTorso
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "HumanoidRootPart" then
			local part = entry.RootPart or entry.UpperTorso or entry.Head
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "UpperTorso" then
			local part = entry.UpperTorso or entry.RootPart or entry.Head
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "Random" then
			local slot = self._randomPartSlot
			local selected: BasePart? = nil
			if slot == 1 then
				selected = entry.Head or entry.UpperTorso or entry.RootPart
			elseif slot == 2 then
				selected = entry.UpperTorso or entry.RootPart or entry.Head
			else
				selected = entry.RootPart or entry.Head or entry.UpperTorso
			end
			return if selected ~= nil and selected.Parent ~= nil then selected else nil
		end

		-- Chế độ Nearest: chọn bộ phận gần tâm ngắm nhất mà không cấp phát bảng
		local bestPart: BasePart? = nil
		local bestDistSq = math.huge

		local head = entry.Head
		if head ~= nil and head.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(head.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = head
				end
			end
		end

		local torso = entry.UpperTorso
		if torso ~= nil and torso.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(torso.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = torso
				end
			end
		end

		local root = entry.RootPart
		if root ~= nil and root.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(root.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = root
				end
			end
		end

		if bestPart ~= nil then
			return bestPart
		end
		local fallback = root or head or torso
		return if fallback ~= nil and fallback.Parent ~= nil then fallback else nil
	end

	function CombatEngineImpl._isLockedTargetStillValid(
		self: any,
		entry: PlayerCacheEntry,
		camera: Camera,
		cameraPos: Vector3,
		crosshairX: number,
		crosshairY: number
	): BasePart?
		if not CombatEngineImpl._isEntryAlive(entry) then
			return nil
		end
		if self.Config.TeamCheck and self:_isSameTeam(entry.Owner) then
			return nil
		end

		local part = self:_resolveTargetPart(entry, camera, crosshairX, crosshairY)
		if part == nil then
			return nil
		end

		local vp = camera:WorldToViewportPoint(part.Position)
		if vp.Z <= 0 then
			return nil
		end

		local stickyFov = self.Config.FovRadius * self.Config.StickyFovMultiplier
		local dx = vp.X - crosshairX
		local dy = vp.Y - crosshairY
		if (dx * dx + dy * dy) > (stickyFov * stickyFov) then
			return nil
		end

		if self.Config.WallCheck and not self:_isLineOfSightClear(cameraPos, part.Position, entry.Character, part) then
			return nil
		end

		return part
	end

	function CombatEngineImpl._acquireBestTarget(
		self: any,
		camera: Camera,
		cameraPos: Vector3,
		localOriginPos: Vector3,
		crosshairX: number,
		crosshairY: number
	): (PlayerCacheEntry?, BasePart?)
		local cfg = self.Config
		local fovSq = cfg.FovRadius * cfg.FovRadius
		local priority = cfg.TargetPriority
		local teamCheck = cfg.TeamCheck
		local wallCheck = cfg.WallCheck

		local bestEntry: PlayerCacheEntry? = nil
		local bestPart: BasePart? = nil
		local bestMetric = math.huge
		local bestTieBreak = math.huge

		local entries = self._entries
		for i = 1, #entries do
			local entry = entries[i]
			if not CombatEngineImpl._isEntryAlive(entry) then
				continue
			end
			if teamCheck and self:_isSameTeam(entry.Owner) then
				continue
			end

			local part = self:_resolveTargetPart(entry, camera, crosshairX, crosshairY)
			if part == nil then
				continue
			end

			local vp = camera:WorldToViewportPoint(part.Position)
			if vp.Z <= 0 then
				continue
			end

			local dx = vp.X - crosshairX
			local dy = vp.Y - crosshairY
			local screenDistSq = dx * dx + dy * dy
			if screenDistSq > fovSq then
				continue
			end

			if wallCheck and not self:_isLineOfSightClear(cameraPos, part.Position, entry.Character, part) then
				continue
			end

			local metric: number
			if priority == "Crosshair" then
				metric = screenDistSq
			elseif priority == "Distance" then
				local delta = part.Position - localOriginPos
				metric = delta:Dot(delta)
			else
				local hum = entry.Humanoid :: Humanoid
				metric = hum.Health
			end

			if metric < bestMetric or (metric == bestMetric and screenDistSq < bestTieBreak) then
				bestMetric = metric
				bestTieBreak = screenDistSq
				bestEntry = entry
				bestPart = part
			end
		end

		return bestEntry, bestPart
	end

	function CombatEngineImpl._computePredictedPosition(self: any, targetPart: BasePart, originPos: Vector3): Vector3
		local cfg = self.Config
		local rawPos = targetPart.Position

		if not cfg.PredictionEnabled and not cfg.GravityDropCompensation then
			return rawPos
		end

		local velocity = targetPart.AssemblyLinearVelocity
		if velocity:Dot(velocity) < 0.0025 then
			velocity = VECTOR3_ZERO
		end

		local pingLead = if cfg.UsePingCompensation then self._cachedPingSeconds * cfg.PingCompensationScale else 0
		local delta = rawPos - originPos
		local distance = delta.Magnitude

		local flightTime = 0
		if cfg.ProjectileSpeed > 0 then
			flightTime = distance / cfg.ProjectileSpeed
			local estimatedPos = rawPos + velocity * (flightTime + pingLead + cfg.PredictionFactor)
			flightTime = (estimatedPos - originPos).Magnitude / cfg.ProjectileSpeed
		end

		local predictedPos = rawPos
		if cfg.PredictionEnabled then
			local totalLeadTime = flightTime + pingLead + cfg.PredictionFactor
			local offset = velocity * totalLeadTime
			local maxOffset = cfg.MaxPredictionOffset
			if offset:Dot(offset) > (maxOffset * maxOffset) then
				offset = offset.Unit * maxOffset
			end
			predictedPos += offset
		end

		if cfg.GravityDropCompensation then
			local gravity = if cfg.ProjectileGravity > 0 then cfg.ProjectileGravity else Workspace.Gravity
			local dropTime = if cfg.ProjectileSpeed > 0 then flightTime else (distance / cfg.FallbackBallisticSpeed)
			local dropHeight = 0.5 * gravity * dropTime * dropTime * cfg.GravityDropScale
			predictedPos += Vector3.new(0, dropHeight, 0)
		end

		return predictedPos
	end

	function CombatEngineImpl._restorePartState(self: any, state: ExpandedPartState)
		local part = state.Part
		if part.Parent ~= nil then
			part.Size = state.OriginalSize
			part.Transparency = state.OriginalTransparency
			part.Material = state.OriginalMaterial
			part.Color = state.OriginalColor
			part.CanCollide = state.OriginalCanCollide
			part.Massless = state.OriginalMassless
		end
		if self._expandedParts[part] ~= nil then
			self._expandedParts[part] = nil
			self._expandedCount = math_max(0, self._expandedCount - 1)
		end
	end

	function CombatEngineImpl._restoreEntryHitboxes(self: any, entry: PlayerCacheEntry)
		for _, state in self._expandedParts do
			if state.OwnerEntry == entry then
				self:_restorePartState(state)
			end
		end
	end

	function CombatEngineImpl._restoreAllHitboxes(self: any)
		if self._expandedCount == 0 then
			return
		end
		for _, state in self._expandedParts do
			self:_restorePartState(state)
		end
		self._expandedCount = 0
	end

	function CombatEngineImpl._resolveHitboxPartForEntry(entry: PlayerCacheEntry, mode: HitboxPartMode): BasePart?
		if mode == "Head" then
			return if entry.Head ~= nil and entry.Head.Parent ~= nil then entry.Head else nil
		elseif mode == "UpperTorso" then
			return if entry.UpperTorso ~= nil and entry.UpperTorso.Parent ~= nil then entry.UpperTorso else nil
		end
		return if entry.RootPart ~= nil and entry.RootPart.Parent ~= nil then entry.RootPart else nil
	end

	function CombatEngineImpl._stepHitboxExpander(self: any)
		local cfg = self.Config
		if not cfg.HitboxExpanderEnabled or cfg.HitboxScale <= 1 then
			self:_restoreAllHitboxes()
			return
		end

		local scale = cfg.HitboxScale
		local targetTransparency = cfg.HitboxTransparency
		local targetMaterial = cfg.HitboxMaterial
		local targetColor = cfg.HitboxColor
		local disableCollision = cfg.HitboxDisableCollision
		local teamCheck = cfg.TeamCheck
		local partMode = cfg.HitboxPart

		for part, state in self._expandedParts do
			local entry = state.OwnerEntry
			local validEntry = self._entryIndexMap[entry] ~= nil and CombatEngineImpl._isEntryAlive(entry)
			local isEnemy = validEntry and (not teamCheck or not self:_isSameTeam(entry.Owner))
			local expectedPart = if isEnemy then CombatEngineImpl._resolveHitboxPartForEntry(entry, partMode) else nil
			if part.Parent == nil or not isEnemy or part ~= expectedPart then
				self:_restorePartState(state)
			end
		end

		local entries = self._entries
		for i = 1, #entries do
			local entry = entries[i]
			if not CombatEngineImpl._isEntryAlive(entry) then
				continue
			end
			if teamCheck and self:_isSameTeam(entry.Owner) then
				continue
			end

			local part = CombatEngineImpl._resolveHitboxPartForEntry(entry, partMode)
			if part == nil then
				continue
			end

			local state = self._expandedParts[part]
			if state == nil then
				state = {
					Part = part,
					OwnerEntry = entry,
					OriginalSize = part.Size,
					OriginalTransparency = part.Transparency,
					OriginalMaterial = part.Material,
					OriginalColor = part.Color,
					OriginalCanCollide = part.CanCollide,
					OriginalMassless = part.Massless,
				}
				self._expandedParts[part] = state
				self._expandedCount += 1
			end

			local desiredSize = state.OriginalSize * scale
			if part.Size ~= desiredSize then
				part.Size = desiredSize
			end
			if part.Transparency ~= targetTransparency then
				part.Transparency = targetTransparency
			end
			if part.Material ~= targetMaterial then
				part.Material = targetMaterial
			end
			if part.Color ~= targetColor then
				part.Color = targetColor
			end
			if disableCollision then
				if part.CanCollide then
					part.CanCollide = false
				end
				if not part.Massless then
					part.Massless = true
				end
			end
		end
	end

	function CombatEngineImpl._resolveParryRemote(self: any)
		if self.Config.ParryEvent ~= nil and self.Config.ParryEvent.Parent ~= nil then
			self._cachedParryRemote = self.Config.ParryEvent
			return
		end
		for _, desc in ReplicatedStorage:GetDescendants() do
			if desc:IsA("RemoteEvent") and self._parryEventNameSet[string_lower(desc.Name)] then
				self._cachedParryRemote = desc
				return
			end
		end
	end

	function CombatEngineImpl._isMatchingProjectile(self: any, part: BasePart): boolean
		if part:IsA("Terrain") then
			return false
		end
		if part:GetAttribute("Parryable") == true or part:GetAttribute("realBall") == true then
			return true
		end
		if self._localEntry ~= nil and part:IsDescendantOf(self._localEntry.Character) then
			return false
		end
		for i = 1, #self._entries do
			if part:IsDescendantOf(self._entries[i].Character) then
				return false
			end
		end

		local parent = part.Parent
		while parent ~= nil and parent ~= Workspace do
			if self._projectileFolderSet[string_lower(parent.Name)] then
				return true
			end
			parent = parent.Parent
		end

		local lowerName = string_lower(part.Name)
		local keywords = self._projectileKeywordsLower
		for i = 1, #keywords do
			if string_find(lowerName, keywords[i], 1, true) then
				return true
			end
		end

		return false
	end

	function CombatEngineImpl._tryRegisterProjectile(self: any, instance: Instance)
		if not instance:IsA("BasePart") then
			return
		end
		if self._projectileIndexMap[instance] ~= nil then
			return
		end
		if not self:_isMatchingProjectile(instance) then
			return
		end

		local idx = #self._trackedProjectiles + 1
		self._trackedProjectiles[idx] = instance
		self._projectileIndexMap[instance] = idx
	end

	function CombatEngineImpl._unregisterProjectile(self: any, part: BasePart)
		self._projectileParryTimestamps[part] = nil

		local idx = self._projectileIndexMap[part]
		if idx == nil then
			return
		end

		local lastIdx = #self._trackedProjectiles
		if idx ~= lastIdx then
			local lastPart = self._trackedProjectiles[lastIdx]
			self._trackedProjectiles[idx] = lastPart
			self._projectileIndexMap[lastPart] = idx
		end
		self._trackedProjectiles[lastIdx] = nil
		self._projectileIndexMap[part] = nil
	end

	function CombatEngineImpl._scanInitialProjectiles(self: any)
		table_clear(self._trackedProjectiles)
		table_clear(self._projectileIndexMap)
		table_clear(self._projectileParryTimestamps)

		for _, desc in Workspace:GetDescendants() do
			self:_tryRegisterProjectile(desc)
		end
	end

	function CombatEngineImpl._triggerParryAction(self: any, projectile: BasePart, timeToImpact: number): boolean
		local cfg = self.Config
		local triggered = false

		local remote = cfg.ParryEvent or self._cachedParryRemote
		if remote ~= nil and remote.Parent ~= nil then
			local ok = pcall(fireParryRemoteSafe, remote)
			if ok then
				triggered = true
			end
		end

		if not triggered and cfg.UseVirtualInputFallback and self._vimAvailable and self._vimService ~= nil then
			local keybind = cfg.ParryKeybind
			if keybind.EnumType == Enum.KeyCode then
				local key = keybind :: Enum.KeyCode
				local ok = pcall(sendVimKeySafe, self._vimService, key, true)
				if ok then
					task.delay(0.03, releaseVimKeySafe, self._vimService, key)
					triggered = true
				else
					self._vimAvailable = false
				end
			elseif keybind.EnumType == Enum.UserInputType then
				local mouseBtn = if keybind == Enum.UserInputType.MouseButton2 then 1 else 0
				local mouseLoc = UserInputService:GetMouseLocation()
				local ok = pcall(sendVimMouseSafe, self._vimService, mouseLoc.X, mouseLoc.Y, mouseBtn, true)
				if ok then
					task.delay(0.03, releaseVimMouseSafe, self._vimService, mouseLoc.X, mouseLoc.Y, mouseBtn)
					triggered = true
				else
					self._vimAvailable = false
				end
			end
		end

		if not triggered and cfg.UseToolActivateFallback and self._localEntry ~= nil then
			local localChar = self._localEntry.Character
			for _, child in localChar:GetChildren() do
				if child:IsA("Tool") then
					local ok = pcall(activateToolSafe, child)
					if ok then
						triggered = true
						break
					end
				end
			end
		end

		if triggered and self.OnParryTriggered ~= nil then
			self.OnParryTriggered(projectile, timeToImpact)
		end

		return triggered
	end

	function CombatEngineImpl._performSmartDodge(
		self: any,
		localRoot: BasePart,
		localHum: Humanoid,
		projectileVelocity: Vector3
	)
		if localHum.SeatPart ~= nil then
			return
		end

		local localPos = localRoot.Position
		local sideVec = Vector3.new(-projectileVelocity.Z, 0, projectileVelocity.X)
		if sideVec:Dot(sideVec) < 0.001 then
			local right = localRoot.CFrame.RightVector
			sideVec = Vector3.new(right.X, 0, right.Z)
			if sideVec:Dot(sideVec) < 0.001 then
				sideVec = Vector3.new(1, 0, 0)
			end
		end
		local sideDir = sideVec.Unit

		local rightWall = Workspace:Raycast(localPos, sideDir * 6, self._raycastParams)
		local leftWall = Workspace:Raycast(localPos, -sideDir * 6, self._raycastParams)

		local chosenDir = sideDir
		if rightWall ~= nil and leftWall == nil then
			chosenDir = -sideDir
		elseif rightWall ~= nil and leftWall ~= nil then
			chosenDir = if leftWall.Distance > rightWall.Distance then -sideDir else sideDir
		else
			local groundCheck = Workspace:Raycast(localPos + sideDir * 4, Vector3.new(0, -14, 0), self._raycastParams)
			if groundCheck == nil then
				chosenDir = -sideDir
			end
		end

		localHum:Move(chosenDir, false)
		if self.Config.AutoDodgeDashSpeed > 0 then
			local currentVel = localRoot.AssemblyLinearVelocity
			localRoot.AssemblyLinearVelocity = Vector3.new(
				chosenDir.X * self.Config.AutoDodgeDashSpeed,
				currentVel.Y,
				chosenDir.Z * self.Config.AutoDodgeDashSpeed
			)
		end
	end

	function CombatEngineImpl._stepAutoDefense(self: any, now: number)
		local cfg = self.Config
		if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
			return
		end

		local localEntry = self._localEntry
		if localEntry == nil or not CombatEngineImpl._isEntryAlive(localEntry) then
			return
		end

		local localRoot = localEntry.RootPart
		local localHum = localEntry.Humanoid
		if localRoot == nil or localRoot.Parent == nil or localHum == nil then
			return
		end

		local localPos = localRoot.Position
		local minSpeedSq = cfg.MinProjectileSpeed * cfg.MinProjectileSpeed
		local maxScanSq = cfg.MaxProjectileScanDistance * cfg.MaxProjectileScanDistance
		local pingOffset = self._cachedPingSeconds * cfg.ParryPingScale

		local projectiles = self._trackedProjectiles
		for i = #projectiles, 1, -1 do
			local part = projectiles[i]
			if part.Parent == nil then
				self:_unregisterProjectile(part)
				continue
			end

			local vel = part.AssemblyLinearVelocity
			local speedSq = vel:Dot(vel)
			if speedSq < minSpeedSq then
				continue
			end

			local toPlayer = localPos - part.Position
			local dot = vel:Dot(toPlayer)
			if dot <= 0 then
				continue
			end

			local distSq = toPlayer:Dot(toPlayer)
			if distSq > maxScanSq then
				continue
			end

			local partRadius = part.Size.Magnitude * 0.5
			if cfg.RequireIncomingTrajectory then
				local tClosest = dot / speedSq
				local closestPoint = part.Position + vel * tClosest
				local missVec = closestPoint - localPos
				local approachRadius = cfg.ParryApproachRadius + partRadius
				if missVec:Dot(missVec) > (approachRadius * approachRadius) then
					continue
				end
			end

			local dist = math_sqrt(distSq)
			local closingSpeed = dot / math_max(dist, 0.001)
			local surfaceDist = math_max(0, dist - (partRadius + cfg.CharacterHitRadius))
			local rawTimeToImpact = surfaceDist / math_max(closingSpeed, 0.001)
			local adjustedTimeToImpact = rawTimeToImpact - pingOffset

			if cfg.AutoParryEnabled and (adjustedTimeToImpact <= cfg.ParryReactionTime or surfaceDist <= cfg.ParryDistanceThreshold) then
				if (now - self._lastParryTime) >= cfg.ParryCooldown then
					local lastPartTime = self._projectileParryTimestamps[part]
					if lastPartTime == nil or (now - lastPartTime) >= cfg.PerProjectileParryCooldown then
						if self:_triggerParryAction(part, adjustedTimeToImpact) then
							self._lastParryTime = now
							self._projectileParryTimestamps[part] = now
						end
					end
				end
			end

			if cfg.AutoDodgeEnabled and adjustedTimeToImpact <= cfg.DodgeReactionTime then
				if (now - self._lastDodgeTime) >= cfg.DodgeCooldown then
					self:_performSmartDodge(localRoot, localHum, vel)
					self._lastDodgeTime = now
				end
			end
		end
	end

	function CombatEngineImpl._updatePingCache(self: any, now: number)
		if (now - self._lastPingUpdateTime) < 0.15 then
			return
		end
		self._lastPingUpdateTime = now

		local pingItem = self._pingStatsItem
		if pingItem == nil or pingItem.Parent == nil then
			local networkStats = StatsService:FindFirstChild("Network")
			if networkStats ~= nil then
				local serverStats = networkStats:FindFirstChild("ServerStatsItem")
				if serverStats ~= nil then
					pingItem = serverStats:FindFirstChild("Data Ping")
					self._pingStatsItem = pingItem
				end
			end
		end

		if pingItem ~= nil then
			local ok, pingMs = pcall(readStatsItemSafe, pingItem)
			if ok and type(pingMs) == "number" and pingMs >= 0 then
				self._cachedPingSeconds = pingMs / 1000
				self._stateSnapshot.CurrentPingMs = pingMs
				return
			end
		end

		local okNet, netSec = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
		if okNet and type(netSec) == "number" and netSec >= 0 then
			self._cachedPingSeconds = netSec
			self._stateSnapshot.CurrentPingMs = netSec * 1000
			return
		end

		self._cachedPingSeconds = 0
		self._stateSnapshot.CurrentPingMs = 0
	end

	function CombatEngineImpl._stepRender(self: any, dt: number)
		if self._destroyed then
			return
		end

		local now = os_clock()
		local cfg = self.Config

		self:_updatePingCache(now)

		if cfg.TargetPart == "Random" and (now - self._lastRandomSwitchTime) >= cfg.RandomPartInterval then
			self._lastRandomSwitchTime = now
			local step = sharedRng:NextInteger(1, 2)
			self._randomPartSlot = ((self._randomPartSlot + step - 1) % 3) + 1
		end

		self:_stepHitboxExpander()
		self:_stepAutoDefense(now)

		local camera = self._camera
		if camera == nil then
			camera = Workspace.CurrentCamera
			self._camera = camera
		end

		local crosshairX = 0
		local crosshairY = 0
		if camera ~= nil then
			if cfg.FovOrigin == "Mouse" then
				local mousePos = UserInputService:GetMouseLocation()
				crosshairX = mousePos.X
				crosshairY = mousePos.Y
			else
				local viewport = camera.ViewportSize
				crosshairX = viewport.X * 0.5
				crosshairY = viewport.Y * 0.5
			end
		end

		local shouldAim = cfg.AimEnabled and (self._isAiming or cfg.AimKeyName == "None" or cfg.AimKeyName == "")
		if shouldAim and camera ~= nil then
			local cameraPos = camera.CFrame.Position
			local localOriginPos = if self._localEntry ~= nil and self._localEntry.RootPart ~= nil
				then self._localEntry.RootPart.Position
				else cameraPos

			local activeEntry: PlayerCacheEntry? = nil
			local activePart: BasePart? = nil

			if cfg.StickyTarget and self._lockedEntry ~= nil then
				local validPart = self:_isLockedTargetStillValid(
					self._lockedEntry,
					camera,
					cameraPos,
					crosshairX,
					crosshairY
				)
				if validPart ~= nil then
					activeEntry = self._lockedEntry
					activePart = validPart
				end
			end

			if activeEntry == nil or activePart == nil then
				activeEntry, activePart = self:_acquireBestTarget(
					camera,
					cameraPos,
					localOriginPos,
					crosshairX,
					crosshairY
				)
			end

			self._lockedEntry = activeEntry
			self._lockedPart = activePart

			if activeEntry ~= nil and activePart ~= nil then
				local aimPosition = self:_computePredictedPosition(activePart, cameraPos)
				if (aimPosition - cameraPos):Dot(aimPosition - cameraPos) > 1e-6 then
					local targetCFrame = CFRAME_LOOK_AT(cameraPos, aimPosition)
					local smoothness = math_clamp(cfg.Smoothness, 1, 20)
					if smoothness <= 1 then
						camera.CFrame = targetCFrame
					else
						local alpha = math_clamp(dt * (22 - smoothness), 0, 1)
						camera.CFrame = camera.CFrame:Lerp(targetCFrame, alpha)
					end
				end
			end
		else
			self._lockedEntry = nil
			self._lockedPart = nil
		end

		local state = self._stateSnapshot
		local hasLocked = self._lockedEntry ~= nil and self._lockedPart ~= nil
		state.IsAiming = shouldAim
		state.HasLockedTarget = hasLocked
		state.TrackedProjectileCount = #self._trackedProjectiles
		state.ExpandedHitboxCount = self._expandedCount
		state.LastParryTime = self._lastParryTime

		if hasLocked and self._lockedEntry ~= nil and self._lockedPart ~= nil then
			local snap = self._targetSnapshot
			local hum = self._lockedEntry.Humanoid
			snap.Name = if self._lockedEntry.Owner ~= nil
				then self._lockedEntry.Owner.DisplayName
				else self._lockedEntry.Character.Name
			snap.Health = if hum ~= nil then hum.Health else 0
			snap.MaxHealth = if hum ~= nil then hum.MaxHealth else 100
			snap.PartName = self._lockedPart.Name
			snap.OwnerPlayer = self._lockedEntry.Owner
			snap.Character = self._lockedEntry.Character
			if camera ~= nil then
				snap.Distance = (self._lockedPart.Position - camera.CFrame.Position).Magnitude
			else
				snap.Distance = 0
			end
			state.LockedTarget = snap
		else
			state.LockedTarget = nil
		end

		if self.OnStateChanged ~= nil then
			local stateChanged = (shouldAim ~= self._lastNotifyAiming) or (hasLocked ~= self._lastNotifyLocked)
			if stateChanged or (hasLocked and (now - self._lastNotifyTime) >= 0.1) then
				self._lastNotifyAiming = shouldAim
				self._lastNotifyLocked = hasLocked
				self._lastNotifyTime = now
				self.OnStateChanged(state)
			end
		end
	end

	return {
		CombatEngine = CombatEngineImpl,
	}
end)()

--==============================================================================
-- 4. PHÂN HỆ TELEMETRY ENGINE (DYNAMIC FOV, CHAMS, 2D CORNER BOX, ESP)
--==============================================================================

local Telemetry = (function()
	local math_clamp = math.clamp
	local math_floor = math.floor
	local math_round = math.round
	local math_max = math.max
	local math_min = math.min
	local math_sqrt = math.sqrt
	local math_atan2 = math.atan2
	local math_deg = math.deg
	local math_exp = math.exp
	local math_huge = math.huge
	local string_format = string.format
	local table_insert = table.insert
	local table_clear = table.clear
	local table_sort = table.sort
	local pcall = pcall

	local Vector2_new = Vector2.new
	local Vector3_new = Vector3.new
	local UDim2_fromOffset = UDim2.fromOffset
	local UDim2_fromScale = UDim2.fromScale
	local Color3_fromRGB = Color3.fromRGB
	local Color3_new = Color3.new
	local Instance_new = Instance.new

	local MAX_VISUAL_POOL_SIZE = 64
	local MAX_ACTIVE_HIGHLIGHTS = 30
	local CORNERS_INDICES_COUNT = 8

	local CORE_LIMB_NAMES: { [string]: boolean } = {
		Head = true,
		Torso = true,
		UpperTorso = true,
		LowerTorso = true,
		HumanoidRootPart = true,
		["Left Arm"] = true,
		["Right Arm"] = true,
		["Left Leg"] = true,
		["Right Leg"] = true,
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
		LeftUpperLeg = true,
		LeftLowerLeg = true,
		LeftFoot = true,
		RightUpperLeg = true,
		RightLowerLeg = true,
		RightFoot = true,
	}

	type TargetVisualEntry = {
		Player: Player?,
		DisplayName: string,
		Character: Model?,
		RootPart: BasePart?,
		Head: BasePart?,
		Humanoid: Humanoid?,
		EquippedToolName: string,
		ExtMinX: number,
		ExtMinY: number,
		ExtMinZ: number,
		ExtMaxX: number,
		ExtMaxY: number,
		ExtMaxZ: number,
		SmoothedHealthRatio: number,
		LastDistanceInt: number,
		LastShowFlagsMask: number,
		LastFormattedTop: string,
		LastFormattedBottom: string,
		LastDistSqToCam: number,
		IsOverlayVisible: boolean,
		IsBoxVisible: boolean,
		IsHealthVisible: boolean,
		IsTopLabelVisible: boolean,
		IsBottomLabelVisible: boolean,
		IsTracerVisible: boolean,
		IsHighlightActive: boolean,
		CharAddedConn: RBXScriptConnection?,
		CharRemovingConn: RBXScriptConnection?,
		CharChildAddedConn: RBXScriptConnection?,
		CharChildRemovedConn: RBXScriptConnection?,
		HumanoidDiedConn: RBXScriptConnection?,
		Container: Frame,
		CornerSegments: { Frame },
		HealthBg: Frame,
		HealthFill: Frame,
		TopLabel: TextLabel,
		BottomLabel: TextLabel,
		TracerLine: Frame,
		Highlight: Highlight,
	}

	local function createDefaultTelemetryConfig(): TelemetryConfig
		return {
			Enabled = false,
			TeamCheck = true,
			AliveCheck = true,
			MaxDistance = 1200,
			FOVEnabled = true,
			FOVRadius = 150,
			FOVPositionMode = "Center",
			FOVThickness = 1.6,
			FOVOpacity = 0.72,
			FOVColor = Color3_fromRGB(139, 92, 246),
			FOVLockedColor = Color3_fromRGB(46, 255, 132),
			FOVGlowEnabled = true,
			TargetLockMode = "Crosshair",
			ChamsEnabled = true,
			ChamsFillColor = Color3_fromRGB(139, 92, 246),
			ChamsOutlineColor = Color3_fromRGB(220, 240, 255),
			ChamsFillTransparency = 0.65,
			ChamsOutlineTransparency = 0.15,
			ChamsDepthMode = "AlwaysOnTop",
			CornerBoxEnabled = true,
			CornerBoxColor = Color3_fromRGB(167, 139, 250),
			CornerBoxThickness = 2,
			CornerBoxLengthRatio = 0.24,
			NameTagEnabled = true,
			DistanceEnabled = true,
			WeaponTagEnabled = true,
			HealthBarEnabled = true,
			TracerEnabled = false,
			TracerOrigin = "Bottom",
			TracerColor = Color3_fromRGB(139, 92, 246),
			TracerThickness = 1.2,
			TargetLockLineEnabled = true,
			TargetLockLineColor = Color3_fromRGB(46, 255, 132),
			TargetLockLineThickness = 1.6,
			StudioNpcTargets = false,
		}
	end

	local function computeHealthRGB(ratio: number): (number, number, number)
		local r = math_clamp(ratio, 0, 1)
		if r >= 0.5 then
			local t = (r - 0.5) * 2
			return 1.0 + (0.18 - 1.0) * t, 0.86 + (1.0 - 0.86) * t, 0.16 + (0.46 - 0.16) * t
		else
			local t = r * 2
			return 1.0, 0.22 + (0.86 - 0.22) * t, 0.25 + (0.16 - 0.25) * t
		end
	end

	local function updateLineFrame(
		frame: Frame,
		x1: number,
		y1: number,
		x2: number,
		y2: number,
		thickness: number
	)
		local dx = x2 - x1
		local dy = y2 - y1
		local len = math_sqrt(dx * dx + dy * dy)
		if len < 1 then
			if frame.Visible then
				frame.Visible = false
			end
			return
		end

		frame.Position = UDim2_fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
		frame.Size = UDim2_fromOffset(len, thickness)
		frame.Rotation = math_deg(math_atan2(dy, dx))
		if not frame.Visible then
			frame.Visible = true
		end
	end

	local function measureCharacterExtents(entry: TargetVisualEntry, character: Model, rootPart: BasePart)
		local rootCF = rootPart.CFrame
		local minX, minY, minZ = math_huge, math_huge, math_huge
		local maxX, maxY, maxZ = -math_huge, -math_huge, -math_huge
		local measured = 0

		for _, child in character:GetChildren() do
			if child:IsA("BasePart") and (CORE_LIMB_NAMES[child.Name] or (child.Transparency < 1 and child.Size.Magnitude <= 10)) then
				local partCF = child.CFrame
				local half = child.Size * 0.5
				for ix = -1, 1, 2 do
					for iy = -1, 1, 2 do
						for iz = -1, 1, 2 do
							local worldCorner = partCF:PointToWorldSpace(Vector3_new(half.X * ix, half.Y * iy, half.Z * iz))
							local localCorner = rootCF:PointToObjectSpace(worldCorner)
							if localCorner.X < minX then minX = localCorner.X end
							if localCorner.X > maxX then maxX = localCorner.X end
							if localCorner.Y < minY then minY = localCorner.Y end
							if localCorner.Y > maxY then maxY = localCorner.Y end
							if localCorner.Z < minZ then minZ = localCorner.Z end
							if localCorner.Z > maxZ then maxZ = localCorner.Z end
						end
					end
				end
				measured += 1
			end
		end

		if measured == 0 then
			entry.ExtMinX, entry.ExtMinY, entry.ExtMinZ = -2.0, -3.0, -1.2
			entry.ExtMaxX, entry.ExtMaxY, entry.ExtMaxZ = 2.0, 2.7, 1.2
		else
			entry.ExtMinX = math_min(minX, -1.45)
			entry.ExtMinY = math_min(minY, -2.55)
			entry.ExtMinZ = math_min(minZ, -0.95)
			entry.ExtMaxX = math_max(maxX, 1.45)
			entry.ExtMaxY = math_max(maxY, 2.35)
			entry.ExtMaxZ = math_max(maxZ, 0.95)
		end
	end

	local function createCornerSegment(parent: Frame, color: Color3): Frame
		local seg = Instance_new("Frame")
		seg.Name = "CornerSeg"
		seg.BackgroundColor3 = color
		seg.BorderSizePixel = 0
		seg.Active = false
		seg.Visible = false
		seg.ZIndex = 6

		local stroke = Instance_new("UIStroke")
		stroke.Thickness = 1
		stroke.Color = Color3_new(0, 0, 0)
		stroke.Transparency = 0.35
		stroke.LineJoinMode = Enum.LineJoinMode.Miter
		stroke.Parent = seg

		seg.Parent = parent
		return seg
	end

	local function createVisualEntry(hudRoot: ScreenGui, chamsFolder: Folder, cfg: TelemetryConfig): TargetVisualEntry
		local container = Instance_new("Frame")
		container.Name = "TargetTelemetryContainer"
		container.BackgroundTransparency = 1
		container.Size = UDim2_fromScale(1, 1)
		container.Active = false
		container.Visible = false
		container.ZIndex = 5
		container.Parent = hudRoot

		local corners: { Frame } = table.create(CORNERS_INDICES_COUNT)
		for i = 1, CORNERS_INDICES_COUNT do
			corners[i] = createCornerSegment(container, cfg.CornerBoxColor)
		end

		local healthBg = Instance_new("Frame")
		healthBg.Name = "HealthBarBg"
		healthBg.BackgroundColor3 = Color3_fromRGB(12, 14, 20)
		healthBg.BackgroundTransparency = 0.25
		healthBg.BorderSizePixel = 0
		healthBg.Active = false
		healthBg.Visible = false
		healthBg.ZIndex = 6
		local hbStroke = Instance_new("UIStroke")
		hbStroke.Thickness = 1
		hbStroke.Color = Color3_new(0, 0, 0)
		hbStroke.Transparency = 0.3
		hbStroke.Parent = healthBg
		healthBg.Parent = container

		local healthFill = Instance_new("Frame")
		healthFill.Name = "HealthBarFill"
		healthFill.AnchorPoint = Vector2_new(0, 1)
		healthFill.Position = UDim2_fromScale(0, 1)
		healthFill.Size = UDim2_fromScale(1, 1)
		healthFill.BackgroundColor3 = Color3_fromRGB(46, 255, 118)
		healthFill.BorderSizePixel = 0
		healthFill.Active = false
		healthFill.ZIndex = 7
		healthFill.Parent = healthBg

		local topLabel = Instance_new("TextLabel")
		topLabel.Name = "TelemetryTopLabel"
		topLabel.AnchorPoint = Vector2_new(0.5, 1)
		topLabel.BackgroundTransparency = 1
		topLabel.Size = UDim2_fromOffset(220, 18)
		topLabel.Font = Enum.Font.GothamBold
		topLabel.TextSize = 12
		topLabel.TextColor3 = Color3_fromRGB(242, 246, 255)
		topLabel.TextStrokeColor3 = Color3_new(0, 0, 0)
		topLabel.TextStrokeTransparency = 0.25
		topLabel.Text = ""
		topLabel.Active = false
		topLabel.Visible = false
		topLabel.ZIndex = 8
		topLabel.Parent = container

		local bottomLabel = Instance_new("TextLabel")
		bottomLabel.Name = "TelemetryWeaponLabel"
		bottomLabel.AnchorPoint = Vector2_new(0.5, 0)
		bottomLabel.BackgroundTransparency = 1
		bottomLabel.Size = UDim2_fromOffset(220, 16)
		bottomLabel.Font = Enum.Font.RobotoMono
		bottomLabel.TextSize = 11
		bottomLabel.TextColor3 = Color3_fromRGB(185, 225, 255)
		bottomLabel.TextStrokeColor3 = Color3_new(0, 0, 0)
		bottomLabel.TextStrokeTransparency = 0.3
		bottomLabel.Text = ""
		bottomLabel.Active = false
		bottomLabel.Visible = false
		bottomLabel.ZIndex = 8
		bottomLabel.Parent = container

		local tracerLine = Instance_new("Frame")
		tracerLine.Name = "TracerLine"
		tracerLine.AnchorPoint = Vector2_new(0.5, 0.5)
		tracerLine.BackgroundColor3 = cfg.TracerColor
		tracerLine.BackgroundTransparency = 0.22
		tracerLine.BorderSizePixel = 0
		tracerLine.Active = false
		tracerLine.Visible = false
		tracerLine.ZIndex = 4
		tracerLine.Parent = container

		local highlight = Instance_new("Highlight")
		highlight.Name = "ChamsHighlight"
		highlight.FillColor = cfg.ChamsFillColor
		highlight.OutlineColor = cfg.ChamsOutlineColor
		highlight.FillTransparency = cfg.ChamsFillTransparency
		highlight.OutlineTransparency = cfg.ChamsOutlineTransparency
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Enabled = false
		highlight.Adornee = nil
		highlight.Parent = chamsFolder

		return {
			Player = nil,
			DisplayName = "",
			Character = nil,
			RootPart = nil,
			Head = nil,
			Humanoid = nil,
			EquippedToolName = "",
			ExtMinX = -2.0,
			ExtMinY = -3.0,
			ExtMinZ = -1.2,
			ExtMaxX = 2.0,
			ExtMaxY = 2.7,
			ExtMaxZ = 1.2,
			SmoothedHealthRatio = 1,
			LastDistanceInt = -1,
			LastShowFlagsMask = -1,
			LastFormattedTop = "",
			LastFormattedBottom = "",
			LastDistSqToCam = math_huge,
			IsOverlayVisible = false,
			IsBoxVisible = false,
			IsHealthVisible = false,
			IsTopLabelVisible = false,
			IsBottomLabelVisible = false,
			IsTracerVisible = false,
			IsHighlightActive = false,
			CharAddedConn = nil,
			CharRemovingConn = nil,
			CharChildAddedConn = nil,
			CharChildRemovedConn = nil,
			HumanoidDiedConn = nil,
			Container = container,
			CornerSegments = corners,
			HealthBg = healthBg,
			HealthFill = healthFill,
			TopLabel = topLabel,
			BottomLabel = bottomLabel,
			TracerLine = tracerLine,
			Highlight = highlight,
		}
	end

	local function hideEntryVisuals(entry: TargetVisualEntry)
		if entry.IsOverlayVisible then
			entry.Container.Visible = false
			entry.IsOverlayVisible = false
		end
		if entry.IsHighlightActive or entry.Highlight.Enabled or entry.Highlight.Adornee ~= nil then
			entry.Highlight.Enabled = false
			entry.Highlight.Adornee = nil
			entry.IsHighlightActive = false
		end
	end

	local function unbindCharacter(entry: TargetVisualEntry)
		if entry.CharChildAddedConn ~= nil then
			entry.CharChildAddedConn:Disconnect()
			entry.CharChildAddedConn = nil
		end
		if entry.CharChildRemovedConn ~= nil then
			entry.CharChildRemovedConn:Disconnect()
			entry.CharChildRemovedConn = nil
		end
		if entry.HumanoidDiedConn ~= nil then
			entry.HumanoidDiedConn:Disconnect()
			entry.HumanoidDiedConn = nil
		end

		entry.Character = nil
		entry.RootPart = nil
		entry.Head = nil
		entry.Humanoid = nil
		entry.EquippedToolName = ""
		entry.LastDistanceInt = -1
		entry.LastShowFlagsMask = -1
		entry.LastFormattedTop = ""
		entry.LastFormattedBottom = ""
		hideEntryVisuals(entry)
	end

	local function refreshEquippedTool(entry: TargetVisualEntry, character: Model)
		local toolName = ""
		for _, child in character:GetChildren() do
			if child:IsA("Tool") then
				toolName = child.Name
				break
			end
		end
		entry.EquippedToolName = toolName
	end

	local function bindCharacter(entry: TargetVisualEntry, character: Model)
		unbindCharacter(entry)
		entry.Character = character

		local function resolveRigReferences()
			local root = character:FindFirstChild("HumanoidRootPart")
			if root ~= nil and root:IsA("BasePart") then
				entry.RootPart = root
			elseif character.PrimaryPart ~= nil then
				entry.RootPart = character.PrimaryPart
			end

			local head = character:FindFirstChild("Head")
			if head ~= nil and head:IsA("BasePart") then
				entry.Head = head
			end

			local hum = character:FindFirstChildOfClass("Humanoid")
			if hum ~= nil and entry.Humanoid ~= hum then
				entry.Humanoid = hum
				entry.SmoothedHealthRatio = math_clamp(hum.Health / math_max(hum.MaxHealth, 1), 0, 1)
				if entry.HumanoidDiedConn ~= nil then
					entry.HumanoidDiedConn:Disconnect()
				end
				entry.HumanoidDiedConn = hum.Died:Connect(function()
					hideEntryVisuals(entry)
				end)
			end

			if entry.RootPart ~= nil then
				measureCharacterExtents(entry, character, entry.RootPart)
			end
		end

		resolveRigReferences()
		refreshEquippedTool(entry, character)

		entry.CharChildAddedConn = character.ChildAdded:Connect(function(child: Instance)
			if child:IsA("Tool") then
				entry.EquippedToolName = child.Name
			elseif child:IsA("Humanoid") or child.Name == "HumanoidRootPart" or child.Name == "Head" then
				resolveRigReferences()
			end
		end)

		entry.CharChildRemovedConn = character.ChildRemoved:Connect(function(child: Instance)
			if child:IsA("Tool") then
				refreshEquippedTool(entry, character)
			elseif child == entry.RootPart then
				entry.RootPart = nil
				hideEntryVisuals(entry)
			elseif child == entry.Head then
				entry.Head = nil
			elseif child == entry.Humanoid then
				entry.Humanoid = nil
				hideEntryVisuals(entry)
			end
		end)
	end

	local TelemetryEngineImpl = {}
	TelemetryEngineImpl.__index = TelemetryEngineImpl

	local function mountHudSafely(screenGui: ScreenGui)
		local guiName = screenGui.Name
		local playerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
		local oldInPg = playerGui:FindFirstChild(guiName)
		if oldInPg ~= nil then
			oldInPg:Destroy()
		end

		local mountedCore = pcall(function()
			local coreGui = game:GetService("CoreGui")
			local oldCore = coreGui:FindFirstChild(guiName)
			if oldCore ~= nil then
				oldCore:Destroy()
			end
			screenGui.Parent = coreGui
		end)

		if not mountedCore or screenGui.Parent == nil then
			screenGui.Parent = playerGui
		end
	end

	function TelemetryEngineImpl.new(): TelemetryEngine
		local cfg = createDefaultTelemetryConfig()

		local hudGui = Instance_new("ScreenGui")
		hudGui.Name = "CyberX_TelemetryHUD"
		hudGui.IgnoreGuiInset = true
		hudGui.ResetOnSpawn = false
		hudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		hudGui.DisplayOrder = 40
		mountHudSafely(hudGui)

		local oldChams = Workspace:FindFirstChild("CyberX_ChamsPool")
		if oldChams ~= nil then
			oldChams:Destroy()
		end
		local chamsFolder = Instance_new("Folder")
		chamsFolder.Name = "CyberX_ChamsPool"
		chamsFolder.Parent = Workspace

		-- Vòng tròn FOV động + viền phát sáng ngoài
		local fovFrame = Instance_new("Frame")
		fovFrame.Name = "DynamicFovCircle"
		fovFrame.AnchorPoint = Vector2_new(0.5, 0.5)
		fovFrame.Position = UDim2_fromScale(0.5, 0.5)
		fovFrame.Size = UDim2_fromOffset(cfg.FOVRadius * 2, cfg.FOVRadius * 2)
		fovFrame.BackgroundTransparency = 1
		fovFrame.BorderSizePixel = 0
		fovFrame.Active = false
		fovFrame.Visible = false
		fovFrame.ZIndex = 12
		fovFrame.Parent = hudGui

		local fovCorner = Instance_new("UICorner")
		fovCorner.CornerRadius = UDim.new(1, 0)
		fovCorner.Parent = fovFrame

		local fovStroke = Instance_new("UIStroke")
		fovStroke.Thickness = cfg.FOVThickness
		fovStroke.Color = cfg.FOVColor
		fovStroke.Transparency = 1 - cfg.FOVOpacity
		fovStroke.Parent = fovFrame

		local fovGlowFrame = Instance_new("Frame")
		fovGlowFrame.Name = "DynamicFovGlow"
		fovGlowFrame.AnchorPoint = Vector2_new(0.5, 0.5)
		fovGlowFrame.Position = UDim2_fromScale(0.5, 0.5)
		fovGlowFrame.Size = UDim2_fromScale(1, 1)
		fovGlowFrame.BackgroundTransparency = 1
		fovGlowFrame.BorderSizePixel = 0
		fovGlowFrame.Active = false
		fovGlowFrame.Visible = true
		fovGlowFrame.ZIndex = 11
		fovGlowFrame.Parent = fovFrame

		local glowCorner = Instance_new("UICorner")
		glowCorner.CornerRadius = UDim.new(1, 0)
		glowCorner.Parent = fovGlowFrame

		local fovGlowStroke = Instance_new("UIStroke")
		fovGlowStroke.Thickness = 4.5
		fovGlowStroke.Color = cfg.FOVColor
		fovGlowStroke.Transparency = 0.78
		fovGlowStroke.Parent = fovGlowFrame

		-- Đường kẻ khóa mục tiêu từ tâm FOV tới mục tiêu ưu tiên
		local lockLine = Instance_new("Frame")
		lockLine.Name = "TargetLockLine"
		lockLine.AnchorPoint = Vector2_new(0.5, 0.5)
		lockLine.BackgroundColor3 = cfg.TargetLockLineColor
		lockLine.BackgroundTransparency = 0.15
		lockLine.BorderSizePixel = 0
		lockLine.Active = false
		lockLine.Visible = false
		lockLine.ZIndex = 10
		lockLine.Parent = hudGui

		local self = setmetatable({
			OnTargetLockChanged = Core.FastSignal.new() :: FastSignal<Model?>,
			Config = cfg,
			_destroyed = false,
			_running = false,
			_renderConn = nil :: RBXScriptConnection?,
			_camera = Workspace.CurrentCamera :: Camera?,
			_hudGui = hudGui,
			_chamsFolder = chamsFolder,
			_fovFrame = fovFrame,
			_fovStroke = fovStroke,
			_fovGlowFrame = fovGlowFrame,
			_fovGlowStroke = fovGlowStroke,
			_lockLine = lockLine,

			_activeEntries = {} :: { TargetVisualEntry },
			_playerToEntry = {} :: { [Player]: TargetVisualEntry },
			_npcToEntry = {} :: { [Model]: TargetVisualEntry },
			_visualPool = {} :: { TargetVisualEntry },
			_chamsList = {} :: { TargetVisualEntry },

			_externalLockedCharacter = nil :: Model?,
			_currentLockedCharacter = nil :: Model?,
			_lastFovDiameter = -1,
			_lastFovX = -1,
			_lastFovY = -1,
			_lastFovVisible = false,
			_lastFovLocked = false,
			_lastColorSyncVersion = 0,

			_connections = {} :: { RBXScriptConnection },
			_npcConnections = {} :: { RBXScriptConnection },
		}, TelemetryEngineImpl)

		self:_bindEvents()
		return (self :: any) :: TelemetryEngine
	end

	function TelemetryEngineImpl._acquireEntry(self: any): TargetVisualEntry
		local pool: { TargetVisualEntry } = self._visualPool
		local n = #pool
		if n > 0 then
			local entry = pool[n]
			pool[n] = nil
			return entry
		end
		return createVisualEntry(self._hudGui, self._chamsFolder, self.Config)
	end

	function TelemetryEngineImpl._releaseEntry(self: any, entry: TargetVisualEntry)
		if entry.CharAddedConn ~= nil then
			entry.CharAddedConn:Disconnect()
			entry.CharAddedConn = nil
		end
		if entry.CharRemovingConn ~= nil then
			entry.CharRemovingConn:Disconnect()
			entry.CharRemovingConn = nil
		end
		unbindCharacter(entry)
		entry.Player = nil
		entry.DisplayName = ""

		local pool: { TargetVisualEntry } = self._visualPool
		if #pool < MAX_VISUAL_POOL_SIZE then
			table_insert(pool, entry)
		else
			entry.Container:Destroy()
			entry.Highlight:Destroy()
		end
	end

	function TelemetryEngineImpl._registerPlayer(self: any, player: Player)
		if player == LocalPlayer or self._playerToEntry[player] ~= nil then
			return
		end

		local entry = self:_acquireEntry()
		entry.Player = player
		entry.DisplayName = player.DisplayName

		self._playerToEntry[player] = entry
		table_insert(self._activeEntries, entry)

		if player.Character ~= nil then
			bindCharacter(entry, player.Character)
		end

		entry.CharAddedConn = player.CharacterAdded:Connect(function(char: Model)
			bindCharacter(entry, char)
		end)
		entry.CharRemovingConn = player.CharacterRemoving:Connect(function()
			unbindCharacter(entry)
		end)
	end

	function TelemetryEngineImpl._unregisterPlayer(self: any, player: Player)
		local entry = self._playerToEntry[player]
		if entry == nil then
			return
		end
		self._playerToEntry[player] = nil
		for i = #self._activeEntries, 1, -1 do
			if self._activeEntries[i] == entry then
				table.remove(self._activeEntries, i)
				break
			end
		end
		self:_releaseEntry(entry)
	end

	function TelemetryEngineImpl._tryRegisterNpc(self: any, model: Instance)
		if not model:IsA("Model") or self._npcToEntry[model] ~= nil then
			return
		end
		if Players:GetPlayerFromCharacter(model) ~= nil then
			return
		end
		if LocalPlayer.Character == model then
			return
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		if hum == nil or root == nil or not root:IsA("BasePart") then
			return
		end

		local entry = self:_acquireEntry()
		entry.Player = nil
		entry.DisplayName = model.Name
		self._npcToEntry[model] = entry
		table_insert(self._activeEntries, entry)
		bindCharacter(entry, model)
	end

	function TelemetryEngineImpl._unregisterNpc(self: any, model: Model)
		local entry = self._npcToEntry[model]
		if entry == nil then
			return
		end
		self._npcToEntry[model] = nil
		for i = #self._activeEntries, 1, -1 do
			if self._activeEntries[i] == entry then
				table.remove(self._activeEntries, i)
				break
			end
		end
		self:_releaseEntry(entry)
	end

	function TelemetryEngineImpl._rebuildStudioNpcRegistry(self: any)
		for _, conn in self._npcConnections do
			conn:Disconnect()
		end
		table_clear(self._npcConnections)

		for i = #self._activeEntries, 1, -1 do
			local entry = self._activeEntries[i]
			if entry.Player == nil and entry.Character ~= nil then
				self._npcToEntry[entry.Character] = nil
				table.remove(self._activeEntries, i)
				self:_releaseEntry(entry)
			end
		end

		if not self.Config.StudioNpcTargets then
			return
		end

		for _, desc in Workspace:GetDescendants() do
			if desc:IsA("Model") then
				self:_tryRegisterNpc(desc)
			end
		end

		table_insert(self._npcConnections, Workspace.DescendantAdded:Connect(function(desc: Instance)
			if not self.Config.StudioNpcTargets then
				return
			end
			if desc:IsA("Model") then
				self:_tryRegisterNpc(desc)
			elseif (desc:IsA("Humanoid") or (desc:IsA("BasePart") and desc.Name == "HumanoidRootPart"))
				and desc.Parent ~= nil
				and desc.Parent:IsA("Model")
			then
				self:_tryRegisterNpc(desc.Parent)
			end
		end))

		table_insert(self._npcConnections, Workspace.DescendantRemoving:Connect(function(desc: Instance)
			if desc:IsA("Model") and self._npcToEntry[desc] ~= nil then
				self:_unregisterNpc(desc)
			end
		end))
	end

	function TelemetryEngineImpl._bindEvents(self: any)
		table_insert(self._connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self._camera = Workspace.CurrentCamera
		end))

		for _, player in Players:GetPlayers() do
			if player ~= LocalPlayer then
				self:_registerPlayer(player)
			end
		end
		table_insert(self._connections, Players.PlayerAdded:Connect(function(player: Player)
			self:_registerPlayer(player)
		end))
		table_insert(self._connections, Players.PlayerRemoving:Connect(function(player: Player)
			self:_unregisterPlayer(player)
		end))
	end

	function TelemetryEngineImpl._applyStyleToAllPooled(self: any)
		local cfg: TelemetryConfig = self.Config
		local depthEnum = if cfg.ChamsDepthMode == "Occluded"
			then Enum.HighlightDepthMode.Occluded
			else Enum.HighlightDepthMode.AlwaysOnTop

		local function syncEntryStyle(entry: TargetVisualEntry)
			for i = 1, CORNERS_INDICES_COUNT do
				entry.CornerSegments[i].BackgroundColor3 = cfg.CornerBoxColor
			end
			entry.TracerLine.BackgroundColor3 = cfg.TracerColor
			entry.Highlight.FillColor = cfg.ChamsFillColor
			entry.Highlight.OutlineColor = cfg.ChamsOutlineColor
			entry.Highlight.FillTransparency = cfg.ChamsFillTransparency
			entry.Highlight.OutlineTransparency = cfg.ChamsOutlineTransparency
			entry.Highlight.DepthMode = depthEnum
		end

		for _, entry in self._activeEntries do
			syncEntryStyle(entry)
		end
		for _, entry in self._visualPool do
			syncEntryStyle(entry)
		end

		self._lockLine.BackgroundColor3 = cfg.TargetLockLineColor
		self._fovStroke.Thickness = cfg.FOVThickness
		self._fovStroke.Transparency = 1 - math_clamp(cfg.FOVOpacity, 0.05, 1)
		self._fovGlowFrame.Visible = cfg.FOVGlowEnabled
	end

	function TelemetryEngineImpl.SyncFromEngineConfig(self: any, cfg: EngineConfig, theme: ThemePalette)
		if self._destroyed then
			return
		end
		local t: TelemetryConfig = self.Config
		local prevNpc = t.StudioNpcTargets

		t.Enabled = cfg.EspEnabled
		t.TeamCheck = cfg.EspTeamCheck
		t.MaxDistance = math_max(50, cfg.MaxDistance)

		t.FOVEnabled = cfg.ShowFovCircle
		t.FOVRadius = math_max(20, cfg.FovRadius)
		t.FOVPositionMode = cfg.FovMode
		t.FOVOpacity = math_clamp(cfg.FovOpacity, 0.05, 1)
		t.FOVGlowEnabled = cfg.FovGlowEnabled
		t.FOVColor = theme.Accent
		t.FOVLockedColor = theme.Success
		t.TargetLockMode = cfg.TargetPriority

		t.CornerBoxEnabled = cfg.CornerBoxEnabled
		t.CornerBoxColor = theme.AccentHover
		t.ChamsEnabled = cfg.ChamsEnabled
		t.ChamsDepthMode = cfg.ChamsDepthMode
		t.ChamsFillColor = theme.Accent
		t.ChamsOutlineColor = theme.AccentHover

		t.NameTagEnabled = cfg.ShowNameAndStuds
		t.DistanceEnabled = cfg.ShowNameAndStuds
		t.HealthBarEnabled = cfg.HealthBarEnabled
		t.WeaponTagEnabled = cfg.WeaponDisplayEnabled
		t.TracerEnabled = cfg.TracerEnabled
		t.TracerOrigin = cfg.TracerOrigin
		t.TracerColor = theme.Accent
		t.TargetLockLineEnabled = cfg.TargetLockLineEnabled
		t.TargetLockLineColor = theme.Success
		t.StudioNpcTargets = cfg.StudioNpcTargets

		self:_applyStyleToAllPooled()

		if not t.Enabled then
			for _, entry in self._activeEntries do
				hideEntryVisuals(entry)
			end
			if self._lockLine.Visible then
				self._lockLine.Visible = false
			end
		end

		if prevNpc ~= t.StudioNpcTargets then
			self:_rebuildStudioNpcRegistry()
		end
	end

	function TelemetryEngineImpl.SetExternalLockedCharacter(self: any, char: Model?)
		self._externalLockedCharacter = char
	end

	function TelemetryEngineImpl.GetLockedCharacter(self: any): Model?
		return self._currentLockedCharacter
	end

	local function isSameTeamEsp(player: Player?): boolean
		if player == nil then
			return false
		end
		local localTeam = LocalPlayer.Team
		local targetTeam = player.Team
		if localTeam ~= nil and targetTeam ~= nil then
			if localTeam == targetTeam or localTeam.TeamColor == targetTeam.TeamColor then
				return true
			end
			return false
		end
		if not LocalPlayer.Neutral and not player.Neutral then
			return LocalPlayer.TeamColor == player.TeamColor
		end
		return false
	end

	local function compareChamsDistance(a: TargetVisualEntry, b: TargetVisualEntry): boolean
		return a.LastDistSqToCam < b.LastDistSqToCam
	end

	function TelemetryEngineImpl.Update(self: any, dt: number)
		if self._destroyed then
			return
		end

		local camera = self._camera
		if camera == nil then
			camera = Workspace.CurrentCamera
			self._camera = camera
			if camera == nil then
				return
			end
		end

		local cfg: TelemetryConfig = self.Config
		local viewport = camera.ViewportSize
		local vpX = viewport.X
		local vpY = viewport.Y
		local camCF = camera.CFrame
		local camPos = camCF.Position

		-- 1. Tính tâm vòng FOV động (Mouse hoặc Center)
		local fovX = vpX * 0.5
		local fovY = vpY * 0.5
		local mousePos = UserInputService:GetMouseLocation()
		if cfg.FOVPositionMode == "Mouse" then
			fovX = mousePos.X
			fovY = mousePos.Y
		end

		-- 2. Xác định điểm xuất phát Tracer Line
		local tracerOriginX = vpX * 0.5
		local tracerOriginY = vpY
		if cfg.TracerOrigin == "Center" then
			tracerOriginX = vpX * 0.5
			tracerOriginY = vpY * 0.5
		elseif cfg.TracerOrigin == "Mouse" then
			tracerOriginX = mousePos.X
			tracerOriginY = mousePos.Y
		end

		local safeDt = math_clamp(dt, 0.0001, 0.25)
		local hpLerpAlpha = 1 - math_exp(-14 * safeDt)
		local maxDistSq = cfg.MaxDistance * cfg.MaxDistance
		local fovSq = cfg.FOVRadius * cfg.FOVRadius

		local bestFovEntry: TargetVisualEntry? = nil
		local bestFovMetric = math_huge
		local bestFovScreenX = fovX
		local bestFovScreenY = fovY

		local extLockedChar = self._externalLockedCharacter
		local extLockedScreenX = 0
		local extLockedScreenY = 0
		local extLockedFound = false

		local chamsList: { TargetVisualEntry } = self._chamsList
		table_clear(chamsList)

		local entries: { TargetVisualEntry } = self._activeEntries
		local espEnabled = cfg.Enabled

		-- 3. Duyệt toàn bộ mục tiêu theo mô hình 0 cấp phát (GC-Free)
		for i = 1, #entries do
			local entry = entries[i]
			local character = entry.Character
			local root = entry.RootPart
			local hum = entry.Humanoid

			local isValid = espEnabled
				and character ~= nil
				and character.Parent ~= nil
				and root ~= nil
				and root.Parent ~= nil
				and (not cfg.AliveCheck or (hum ~= nil and hum.Parent ~= nil and hum.Health > 0))
				and (not cfg.TeamCheck or not isSameTeamEsp(entry.Player))

			if not isValid then
				hideEntryVisuals(entry)
				continue
			end

			local rootPos = (root :: BasePart).Position
			local deltaCam = rootPos - camPos
			local distSq = deltaCam:Dot(deltaCam)
			if distSq > maxDistSq then
				hideEntryVisuals(entry)
				continue
			end

			entry.LastDistSqToCam = distSq

			-- Gom danh sách ứng viên Chams (sẽ giới hạn tối đa 30 Highlight)
			if cfg.ChamsEnabled then
				table_insert(chamsList, entry)
			elseif entry.IsHighlightActive then
				entry.Highlight.Enabled = false
				entry.Highlight.Adornee = nil
				entry.IsHighlightActive = false
			end

			-- Chiếu 8 góc hộp giới hạn 3D -> 2D với chống lật mặt phẳng gần (Near-Plane Z Clipping)
			local rootCF = (root :: BasePart).CFrame
			local minLX, minLY, minLZ = entry.ExtMinX, entry.ExtMinY, entry.ExtMinZ
			local maxLX, maxLY, maxLZ = entry.ExtMaxX, entry.ExtMaxY, entry.ExtMaxZ

			local minSX, minSY = math_huge, math_huge
			local maxSX, maxSY = -math_huge, -math_huge
			local anyCornerInFront = false

			for ix = 0, 1 do
				local lx = if ix == 0 then minLX else maxLX
				for iy = 0, 1 do
					local ly = if iy == 0 then minLY else maxLY
					for iz = 0, 1 do
						local lz = if iz == 0 then minLZ else maxLZ
						local worldCorner = rootCF:PointToWorldSpace(Vector3_new(lx, ly, lz))
						local camSpace = camCF:PointToObjectSpace(worldCorner)
						if camSpace.Z < -0.05 then
							anyCornerInFront = true
						end
						local safeZ = math_min(camSpace.Z, -0.15)
						local safeWorld = camCF:PointToWorldSpace(Vector3_new(camSpace.X, camSpace.Y, safeZ))
						local vp = camera:WorldToViewportPoint(safeWorld)
						if vp.X < minSX then minSX = vp.X end
						if vp.X > maxSX then maxSX = vp.X end
						if vp.Y < minSY then minSY = vp.Y end
						if vp.Y > maxSY then maxSY = vp.Y end
					end
				end
			end

			-- Nếu hoàn toàn sau lưng camera hoặc nằm quá xa khỏi khung hình
			if not anyCornerInFront or maxSX < -60 or minSX > vpX + 60 or maxSY < -60 or minSY > vpY + 60 then
				if entry.IsOverlayVisible then
					entry.Container.Visible = false
					entry.IsOverlayVisible = false
				end
				continue
			end

			-- Giới hạn hộp 2D trong vùng hiển thị hợp lý khi mục tiêu áp sát mặt phẳng gần Camera
			minSX = math_clamp(minSX, -12, vpX + 12)
			maxSX = math_clamp(maxSX, -12, vpX + 12)
			minSY = math_clamp(minSY, 4, vpY + 12)
			maxSY = math_clamp(maxSY, 4, vpY + 12)

			local boxW = math_max(maxSX - minSX, 8)
			local boxH = math_max(maxSY - minSY, 12)
			maxSX = minSX + boxW
			maxSY = minSY + boxH
			local centerSX = (minSX + maxSX) * 0.5

			if not entry.IsOverlayVisible then
				entry.Container.Visible = true
				entry.IsOverlayVisible = true
			end

			-- 3A. 2D Corner Box (8 đoạn góc)
			if cfg.CornerBoxEnabled then
				local segs = entry.CornerSegments
				local thick = cfg.CornerBoxThickness
				local cLen = math_clamp(math_min(boxW, boxH) * cfg.CornerBoxLengthRatio, 4, 28)

				-- Top-Left
				segs[1].Position = UDim2_fromOffset(minSX, minSY)
				segs[1].Size = UDim2_fromOffset(cLen, thick)
				segs[2].Position = UDim2_fromOffset(minSX, minSY)
				segs[2].Size = UDim2_fromOffset(thick, cLen)
				-- Top-Right
				segs[3].Position = UDim2_fromOffset(maxSX - cLen, minSY)
				segs[3].Size = UDim2_fromOffset(cLen, thick)
				segs[4].Position = UDim2_fromOffset(maxSX - thick, minSY)
				segs[4].Size = UDim2_fromOffset(thick, cLen)
				-- Bottom-Left
				segs[5].Position = UDim2_fromOffset(minSX, maxSY - thick)
				segs[5].Size = UDim2_fromOffset(cLen, thick)
				segs[6].Position = UDim2_fromOffset(minSX, maxSY - cLen)
				segs[6].Size = UDim2_fromOffset(thick, cLen)
				-- Bottom-Right
				segs[7].Position = UDim2_fromOffset(maxSX - cLen, maxSY - thick)
				segs[7].Size = UDim2_fromOffset(cLen, thick)
				segs[8].Position = UDim2_fromOffset(maxSX - thick, maxSY - cLen)
				segs[8].Size = UDim2_fromOffset(thick, cLen)

				if not entry.IsBoxVisible then
					for s = 1, CORNERS_INDICES_COUNT do
						segs[s].Visible = true
					end
					entry.IsBoxVisible = true
				end
			elseif entry.IsBoxVisible then
				for s = 1, CORNERS_INDICES_COUNT do
					entry.CornerSegments[s].Visible = false
				end
				entry.IsBoxVisible = false
			end

			-- 3B. Thanh máu dọc (HP Bar mượt Xanh -> Vàng -> Đỏ)
			if cfg.HealthBarEnabled and hum ~= nil then
				local targetRatio = math_clamp(hum.Health / math_max(hum.MaxHealth, 1), 0, 1)
				entry.SmoothedHealthRatio += (targetRatio - entry.SmoothedHealthRatio) * hpLerpAlpha
				local r, g, b = computeHealthRGB(entry.SmoothedHealthRatio)

				entry.HealthBg.Position = UDim2_fromOffset(minSX - 6, minSY)
				entry.HealthBg.Size = UDim2_fromOffset(3, boxH)
				entry.HealthFill.Size = UDim2_fromScale(1, math_clamp(entry.SmoothedHealthRatio, 0, 1))
				entry.HealthFill.BackgroundColor3 = Color3_new(r, g, b)

				if not entry.IsHealthVisible then
					entry.HealthBg.Visible = true
					entry.IsHealthVisible = true
				end
			elseif entry.IsHealthVisible then
				entry.HealthBg.Visible = false
				entry.IsHealthVisible = false
			end

			-- 3C. Nhãn Tên & Khoảng cách (Studs) - chỉ cập nhật Text khi có thay đổi
			local showTop = cfg.NameTagEnabled or cfg.DistanceEnabled
			if showTop then
				local distInt = math_round(math_sqrt(distSq))
				local mask = (if cfg.NameTagEnabled then 1 else 0) + (if cfg.DistanceEnabled then 2 else 0)
				entry.TopLabel.Position = UDim2_fromOffset(centerSX, minSY - 3)

				if distInt ~= entry.LastDistanceInt or mask ~= entry.LastShowFlagsMask then
					entry.LastDistanceInt = distInt
					entry.LastShowFlagsMask = mask
					local topStr: string
					if cfg.NameTagEnabled and cfg.DistanceEnabled then
						topStr = string_format("%s [%dm]", entry.DisplayName, distInt)
					elseif cfg.NameTagEnabled then
						topStr = entry.DisplayName
					else
						topStr = string_format("[%dm]", distInt)
					end
					if topStr ~= entry.LastFormattedTop then
						entry.LastFormattedTop = topStr
						entry.TopLabel.Text = topStr
					end
				end

				if not entry.IsTopLabelVisible then
					entry.TopLabel.Visible = true
					entry.IsTopLabelVisible = true
				end
			elseif entry.IsTopLabelVisible then
				entry.TopLabel.Visible = false
				entry.IsTopLabelVisible = false
			end

			-- 3D. Nhãn Vũ khí đang cầm (Weapon Display)
			if cfg.WeaponTagEnabled then
				entry.BottomLabel.Position = UDim2_fromOffset(centerSX, maxSY + 3)
				local weaponStr = if entry.EquippedToolName ~= ""
					then string_format("[%s]", entry.EquippedToolName)
					else "[Tay không]"
				if weaponStr ~= entry.LastFormattedBottom then
					entry.LastFormattedBottom = weaponStr
					entry.BottomLabel.Text = weaponStr
				end
				if not entry.IsBottomLabelVisible then
					entry.BottomLabel.Visible = true
					entry.IsBottomLabelVisible = true
				end
			elseif entry.IsBottomLabelVisible then
				entry.BottomLabel.Visible = false
				entry.IsBottomLabelVisible = false
			end

			-- 3E. Tracer Line
			if cfg.TracerEnabled then
				updateLineFrame(entry.TracerLine, tracerOriginX, tracerOriginY, centerSX, maxSY, cfg.TracerThickness)
				entry.IsTracerVisible = entry.TracerLine.Visible
			elseif entry.IsTracerVisible then
				entry.TracerLine.Visible = false
				entry.IsTracerVisible = false
			end

			-- 3F. Đánh giá mục tiêu ưu tiên trong vòng FOV cho Target Lock Line & FOV Glow
			local aimPosWorld = if entry.Head ~= nil and entry.Head.Parent ~= nil
				then entry.Head.Position
				else rootPos
			local aimVp = camera:WorldToViewportPoint(aimPosWorld)
			if aimVp.Z > 0 then
				if extLockedChar ~= nil and character == extLockedChar then
					extLockedFound = true
					extLockedScreenX = aimVp.X
					extLockedScreenY = aimVp.Y
				end

				local dx = aimVp.X - fovX
				local dy = aimVp.Y - fovY
				local screenDistSq = dx * dx + dy * dy
				if screenDistSq <= fovSq then
					local metric: number
					if cfg.TargetLockMode == "Distance" then
						metric = distSq
					elseif cfg.TargetLockMode == "LowestHP" and hum ~= nil then
						metric = hum.Health
					else
						metric = screenDistSq
					end
					if metric < bestFovMetric then
						bestFovMetric = metric
						bestFovEntry = entry
						bestFovScreenX = aimVp.X
						bestFovScreenY = aimVp.Y
					end
				end
			end
		end

		-- 4. Áp dụng giới hạn tối đa 30 Highlight Chams gần nhất (không vượt ngưỡng 31 của Engine)
		local chamsCount = #chamsList
		if chamsCount > MAX_ACTIVE_HIGHLIGHTS then
			table_sort(chamsList, compareChamsDistance)
		end

		local maxChamsToEnable = math_min(chamsCount, MAX_ACTIVE_HIGHLIGHTS)
		for i = 1, chamsCount do
			local entry = chamsList[i]
			if i <= maxChamsToEnable and entry.Character ~= nil then
				if entry.Highlight.Adornee ~= entry.Character then
					entry.Highlight.Adornee = entry.Character
				end
				if not entry.Highlight.Enabled then
					entry.Highlight.Enabled = true
				end
				entry.IsHighlightActive = true
			elseif entry.IsHighlightActive then
				entry.Highlight.Enabled = false
				entry.Highlight.Adornee = nil
				entry.IsHighlightActive = false
			end
		end

		-- 5. Cập nhật vòng FOV động & Đường khóa mục tiêu
		local resolvedLockedChar: Model? = nil
		local lockScreenX = 0
		local lockScreenY = 0
		local hasLock = false

		if extLockedFound and extLockedChar ~= nil then
			resolvedLockedChar = extLockedChar
			lockScreenX = extLockedScreenX
			lockScreenY = extLockedScreenY
			hasLock = true
		elseif extLockedChar ~= nil then
			-- Nếu CombatEngine đang khóa mục tiêu khi ESP tắt, vẫn tính tọa độ để sáng FOV
			local targetRoot = extLockedChar:FindFirstChild("Head") or extLockedChar:FindFirstChild("HumanoidRootPart")
			if targetRoot ~= nil and targetRoot:IsA("BasePart") then
				local vp = camera:WorldToViewportPoint(targetRoot.Position)
				if vp.Z > 0 then
					resolvedLockedChar = extLockedChar
					lockScreenX = vp.X
					lockScreenY = vp.Y
					hasLock = true
				end
			end
		elseif bestFovEntry ~= nil and bestFovEntry.Character ~= nil then
			resolvedLockedChar = bestFovEntry.Character
			lockScreenX = bestFovScreenX
			lockScreenY = bestFovScreenY
			hasLock = true
		end

		if resolvedLockedChar ~= self._currentLockedCharacter then
			self._currentLockedCharacter = resolvedLockedChar
			self.OnTargetLockChanged:Fire(resolvedLockedChar)
		end

		local showFov = cfg.FOVEnabled
		if showFov ~= self._lastFovVisible then
			self._fovFrame.Visible = showFov
			self._lastFovVisible = showFov
		end

		if showFov then
			local diameter = math_round(cfg.FOVRadius * 2)
			if diameter ~= self._lastFovDiameter then
				self._fovFrame.Size = UDim2_fromOffset(diameter, diameter)
				self._lastFovDiameter = diameter
			end
			if fovX ~= self._lastFovX or fovY ~= self._lastFovY then
				self._fovFrame.Position = UDim2_fromOffset(fovX, fovY)
				self._lastFovX = fovX
				self._lastFovY = fovY
			end

			local targetCol = if hasLock then cfg.FOVLockedColor else cfg.FOVColor
			self._fovStroke.Color = targetCol
			self._fovGlowStroke.Color = targetCol
			if hasLock ~= self._lastFovLocked then
				self._lastFovLocked = hasLock
				self._fovStroke.Thickness = if hasLock then cfg.FOVThickness + 0.6 else cfg.FOVThickness
				self._fovGlowStroke.Transparency = if hasLock then 0.55 else 0.80
			end
		end

		if espEnabled and cfg.TargetLockLineEnabled and hasLock then
			updateLineFrame(self._lockLine, fovX, fovY, lockScreenX, lockScreenY, cfg.TargetLockLineThickness)
		elseif self._lockLine.Visible then
			self._lockLine.Visible = false
		end
	end

	function TelemetryEngineImpl.Start(self: any)
		if self._destroyed or self._running then
			return
		end
		self._running = true
		self._renderConn = RunService.RenderStepped:Connect(function(dt: number)
			self:Update(dt)
		end)
	end

	function TelemetryEngineImpl.Stop(self: any)
		if not self._running then
			return
		end
		self._running = false
		if self._renderConn ~= nil then
			self._renderConn:Disconnect()
			self._renderConn = nil
		end
		for _, entry in self._activeEntries do
			hideEntryVisuals(entry)
		end
		self._fovFrame.Visible = false
		self._lastFovVisible = false
		self._lockLine.Visible = false
	end

	function TelemetryEngineImpl.Destroy(self: any)
		if self._destroyed then
			return
		end
		self:Stop()
		self._destroyed = true

		for _, conn in self._connections do
			conn:Disconnect()
		end
		table_clear(self._connections)

		for _, conn in self._npcConnections do
			conn:Disconnect()
		end
		table_clear(self._npcConnections)

		for i = #self._activeEntries, 1, -1 do
			self:_releaseEntry(self._activeEntries[i])
		end
		table_clear(self._activeEntries)
		table_clear(self._playerToEntry)
		table_clear(self._npcToEntry)

		for _, entry in self._visualPool do
			entry.Container:Destroy()
			entry.Highlight:Destroy()
		end
		table_clear(self._visualPool)
		table_clear(self._chamsList)

		self.OnTargetLockChanged:Destroy()

		if self._hudGui ~= nil then
			self._hudGui:Destroy()
		end
		if self._chamsFolder ~= nil then
			self._chamsFolder:Destroy()
		end
	end

	return {
		TelemetryEngine = TelemetryEngineImpl,
	}
end)()

--==============================================================================
-- 5. PHÂN HỆ GIAO DIỆN PRO HUB (RAYFIELD / FLUENT / ORION / SIRIUS SENSE UI)
--==============================================================================

local UI = (function()
	local math_clamp = math.clamp
	local math_floor = math.floor
	local math_max = math.max
	local math_min = math.min
	local string_format = string.format
	local string_lower = string.lower
	local string_find = string.find
	local string_gsub = string.gsub
	local table_insert = table.insert
	local task_defer = task.defer
	local task_delay = task.delay
	local os_clock = os.clock
	local ipairs = ipairs
	local tonumber = tonumber
	local tostring = tostring
	local pcall = pcall

	local createElement = React.createElement
	local useState = React.useState
	local useEffect = React.useEffect
	local useRef = React.useRef
	local useMemo = React.useMemo
	local useCallback = React.useCallback
	local Event = React.Event
	local Change = React.Change
	local Fragment = React.Fragment

	local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local TWEEN_SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local TWEEN_SLIDER = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local TWEEN_TOAST = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local TWEEN_WINDOW = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	local function playTween(instance: Instance, info: TweenInfo, goals: { [string]: any }): Tween
		local tween = TweenService:Create(instance, info, goals)
		tween:Play()
		return tween
	end

	-- ========================================================================
	-- DANH SÁCH 5 TAB & DANH MỤC TÍNH NĂNG ĐẦY ĐỦ CHO GLOBAL SEARCH BAR
	-- ========================================================================

	type TabMeta = {
		id: TabId,
		label: string,
		icon: string,
		subtitle: string,
	}

	local TAB_LIST: { TabMeta } = {
		{
			id = "Combat",
			label = "Combat & Aim",
			icon = "◎",
			subtitle = "Target Lock, Prediction, Gravity Drop & Bộ lọc mục tiêu",
		},
		{
			id = "Visuals",
			label = "Visuals & ESP",
			icon = "◈",
			subtitle = "2D Corner Box, Highlight Chams, Thanh máu, Vũ khí & Tracers",
		},
		{
			id = "Defense",
			label = "Hitbox & Defense",
			icon = "🛡",
			subtitle = "Hitbox Expander 1x-10x, Auto Parry & Bù trễ Ping",
		},
		{
			id = "Config",
			label = "Profiles & Config",
			icon = "⚙",
			subtitle = "Quản lý Profile Default / Legit / Rage & Nhập/Xuất JSON",
		},
		{
			id = "Settings",
			label = "Settings & Theme",
			icon = "✦",
			subtitle = "4 Theme Presets, Viền Cầu Vồng, Glass & Phím tắt Menu",
		},
	}

	local FEATURE_CATALOG: { FeatureDef } = {
		-- --------------------------------------------------------------------
		-- TAB 1: COMBAT & AIM
		-- --------------------------------------------------------------------
		{
			id = "target_lock_toggle",
			tabId = "Combat",
			section = "Điều Khiển Target Lock",
			kind = "Toggle",
			label = "Target Lock (Khóa Mục Tiêu)",
			description = "Bật hệ thống hỗ trợ ngắm & khóa mục tiêu mượt chuẩn Camera RenderStep.",
			keywords = "target lock aimbot combat aim master",
			badge = "CORE",
			configKey = "TargetLockEnabled",
		},
		{
			id = "aim_keybind",
			tabId = "Combat",
			section = "Điều Khiển Target Lock",
			kind = "Keybind",
			label = "Phím kích hoạt (Hold / Toggle)",
			description = "Hỗ trợ bàn phím, MouseButton2 (Chuột phải) hoặc để trống để luôn khóa.",
			keywords = "keybind hold toggle mousebutton2 rmb phim tat",
			configKey = "AimKeybind",
		},
		{
			id = "sticky_target",
			tabId = "Combat",
			section = "Điều Khiển Target Lock",
			kind = "Toggle",
			label = "Sticky Target (Giữ Mục Tiêu)",
			description = "Giữ khóa mục tiêu hiện tại trong vùng FOV mở rộng cho tới khi hạ gục hoặc mất tầm nhìn.",
			keywords = "sticky target lock giu muc tieu",
			configKey = "StickyTarget",
		},
		{
			id = "target_part_dropdown",
			tabId = "Combat",
			section = "Mục Tiêu & Độ Mượt Camera",
			kind = "Dropdown",
			label = "Target Part (Bộ Phận Ngắm)",
			description = "Chọn vùng cơ thể ưu tiên khóa trên nhân vật mục tiêu.",
			keywords = "target part head uppertorso humanoidrootpart nearest random",
			configKey = "TargetPart",
			options = { "Head", "UpperTorso", "HumanoidRootPart", "Nearest", "Random" },
		},
		{
			id = "priority_dropdown",
			tabId = "Combat",
			section = "Mục Tiêu & Độ Mượt Camera",
			kind = "Dropdown",
			label = "Priority (Tiêu Chí Ưu Tiên)",
			description = "Sắp xếp mục tiêu theo khoảng cách tâm ngắm, khoảng cách thực hoặc máu thấp nhất.",
			keywords = "priority crosshair distance lowesthp uu tien",
			configKey = "TargetPriority",
			options = { "Crosshair", "Distance", "LowestHP" },
		},
		{
			id = "smoothness_slider",
			tabId = "Combat",
			section = "Mục Tiêu & Độ Mượt Camera",
			kind = "Slider",
			label = "Smoothness (Độ Mượt Camera)",
			description = "1 = khóa tức thì, giá trị càng lớn xoay Camera Lerp càng tự nhiên.",
			keywords = "smoothness do muot camera lerp legit",
			configKey = "Smoothness",
			min = 1,
			max = 20,
			step = 0.5,
			decimals = 1,
			suffix = "",
		},
		{
			id = "prediction_toggle",
			tabId = "Combat",
			section = "Dự Đoán Quỹ Đạo & Trọng Lực",
			kind = "Toggle",
			label = "Prediction (Dự Đoán Chuyển Động)",
			description = "Tính toán vận tốc AssemblyLinearVelocity của mục tiêu để đón đầu chính xác.",
			keywords = "prediction velocity du doan don dau",
			configKey = "PredictionEnabled",
		},
		{
			id = "prediction_factor",
			tabId = "Combat",
			section = "Dự Đoán Quỹ Đạo & Trọng Lực",
			kind = "Slider",
			label = "Hệ số Prediction (Giây)",
			description = "Độ lệch thời gian đón trước cộng thêm khi mục tiêu di chuyển nhanh.",
			keywords = "prediction factor giay lead time",
			configKey = "PredictionFactor",
			min = 0,
			max = 0.5,
			step = 0.01,
			decimals = 2,
			suffix = "s",
		},
		{
			id = "projectile_speed",
			tabId = "Combat",
			section = "Dự Đoán Quỹ Đạo & Trọng Lực",
			kind = "Slider",
			label = "Tốc độ đạn (0 = Hitscan)",
			description = "Dùng cho game bắn đạn bay 2 bước quỹ đạo; đặt 0 nếu dùng vũ khí tia tức thì.",
			keywords = "projectile speed bullet speed hitscan toc do dan",
			configKey = "ProjectileSpeed",
			min = 0,
			max = 1500,
			step = 25,
			decimals = 0,
			suffix = " st/s",
		},
		{
			id = "gravity_drop_toggle",
			tabId = "Combat",
			section = "Dự Đoán Quỹ Đạo & Trọng Lực",
			kind = "Toggle",
			label = "Gravity Drop (Bù Rơi Trọng Lực)",
			description = "Tự động nâng góc ngắm bù độ rơi parabol theo Workspace.Gravity.",
			keywords = "gravity drop ballistic trong luc bu roi",
			configKey = "GravityDropEnabled",
		},
		{
			id = "team_check_toggle",
			tabId = "Combat",
			section = "Bộ Lọc & Vùng FOV",
			kind = "Toggle",
			label = "Team Check (Bỏ Qua Đồng Đội)",
			description = "Không khóa vào người chơi cùng Team hoặc TeamColor (tự thích ứng FFA).",
			keywords = "team check dong doi friendly",
			configKey = "TeamCheck",
		},
		{
			id = "wall_check_toggle",
			tabId = "Combat",
			section = "Bộ Lọc & Vùng FOV",
			kind = "Toggle",
			label = "Wall Check (Kiểm Tra Vật Cản)",
			description = "Bắn tia Raycast kiểm tra đường nhìn, tự bỏ qua vùng trong suốt không va chạm.",
			keywords = "wall check raycast visibility vat can tuong",
			configKey = "WallCheck",
		},
		{
			id = "fov_radius_slider",
			tabId = "Combat",
			section = "Bộ Lọc & Vùng FOV",
			kind = "Slider",
			label = "FOV Radius (Bán Kính Vòng Ngắm)",
			description = "Phạm vi pixel quét mục tiêu quanh tâm ngắm hoặc con trỏ chuột.",
			keywords = "fov radius ban kinh pixel tam ngam",
			configKey = "FovRadius",
			min = 30,
			max = 500,
			step = 5,
			decimals = 0,
			suffix = " px",
		},
		{
			id = "fov_mode_dropdown",
			tabId = "Combat",
			section = "Bộ Lọc & Vùng FOV",
			kind = "Dropdown",
			label = "FOV Mode (Vị Trí Tâm FOV)",
			description = "Đặt vòng FOV cố định tại giữa màn hình (Center) hoặc bám theo chuột (Mouse).",
			keywords = "fov mode center mouse origin tam",
			configKey = "FovMode",
			options = { "Center", "Mouse" },
		},
		{
			id = "show_fov_circle",
			tabId = "Combat",
			section = "Bộ Lọc & Vùng FOV",
			kind = "Toggle",
			label = "Hiển thị vòng FOV động trên HUD",
			description = "Vẽ vòng tròn FOV phát sáng và đổi màu xanh khi đã khóa trúng mục tiêu.",
			keywords = "fov circle show ring glow overlay",
			badge = "LIVE",
			configKey = "ShowFovCircle",
		},

		-- --------------------------------------------------------------------
		-- TAB 2: VISUALS & ESP
		-- --------------------------------------------------------------------
		{
			id = "esp_master_toggle",
			tabId = "Visuals",
			section = "Điều Khiển Visuals & ESP",
			kind = "Toggle",
			label = "ESP Master Toggle (Bật/Tắt ESP)",
			description = "Kích hoạt lớp phủ định vị Object Pool siêu nhẹ không sinh rác RenderStepped.",
			keywords = "esp visuals master overlay sirius",
			badge = "PRO",
			configKey = "EspEnabled",
		},
		{
			id = "esp_keybind",
			tabId = "Visuals",
			section = "Điều Khiển Visuals & ESP",
			kind = "Keybind",
			label = "Phím tắt nhanh ESP",
			description = "Bấm để bật/tắt hoặc giữ nhanh toàn bộ hiển thị ESP.",
			keywords = "esp keybind shortcut f1 phim tat",
			configKey = "EspKeybind",
		},
		{
			id = "esp_team_check",
			tabId = "Visuals",
			section = "Điều Khiển Visuals & ESP",
			kind = "Toggle",
			label = "Bỏ qua đồng đội trên ESP",
			description = "Chỉ hiển thị khung ESP và Chams cho kẻ địch (tránh rối màn hình).",
			keywords = "esp team check dong doi",
			configKey = "EspTeamCheck",
		},
		{
			id = "corner_box_toggle",
			tabId = "Visuals",
			section = "Khung 2D & Highlight Chams",
			kind = "Toggle",
			label = "2D Corner Box (Khung 8 Góc)",
			description = "Vẽ khung 8 góc sắc nét kèm chống lật hộp khi mục tiêu tiến sát Camera.",
			keywords = "2d corner box khung esp",
			configKey = "CornerBoxEnabled",
		},
		{
			id = "chams_toggle",
			tabId = "Visuals",
			section = "Khung 2D & Highlight Chams",
			kind = "Toggle",
			label = "Highlight Chams (Phủ Sáng Xuyên Tường)",
			description = "Tự động giới hạn tối đa 30 Highlight gần nhất để đảm bảo ổn định Roblox Engine.",
			keywords = "highlight chams glow xuyen tuong",
			configKey = "ChamsEnabled",
		},
		{
			id = "chams_depth_mode",
			tabId = "Visuals",
			section = "Khung 2D & Highlight Chams",
			kind = "Dropdown",
			label = "Chế độ hiển thị Chams",
			description = "AlwaysOnTop hiển thị xuyên tường; Occluded chỉ sáng phần không bị che.",
			keywords = "chams depth mode alwaysontop occluded",
			configKey = "ChamsDepthMode",
			options = { "AlwaysOnTop", "Occluded" },
		},
		{
			id = "name_studs_toggle",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Toggle",
			label = "Name & Studs (Tên & Khoảng Cách)",
			description = "Hiển thị tên hiển thị kèm khoảng cách thực tế (studs) phía trên mục tiêu.",
			keywords = "name studs distance khoang cach ten",
			configKey = "ShowNameAndStuds",
		},
		{
			id = "hp_bar_toggle",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Toggle",
			label = "HP Bar (Thanh Máu Dọc Mượt)",
			description = "Thanh máu nội suy mượt chuyển sắc Xanh -> Vàng -> Đỏ theo tỉ lệ HP.",
			keywords = "hp bar health bar thanh mau",
			configKey = "HealthBarEnabled",
		},
		{
			id = "weapon_display_toggle",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Toggle",
			label = "Weapon Display (Hiển Thị Vũ Khí)",
			description = "Theo dõi Tool đang cầm qua sự kiện (0 FindFirstChild mỗi frame).",
			keywords = "weapon display tool vu khi",
			configKey = "WeaponDisplayEnabled",
		},
		{
			id = "tracers_toggle",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Toggle",
			label = "Tracers (Tia Dẫn Hướng)",
			description = "Vẽ đường nối từ điểm neo màn hình đến vị trí mục tiêu.",
			keywords = "tracers line tia dan huong",
			configKey = "TracerEnabled",
		},
		{
			id = "tracer_origin_dropdown",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Dropdown",
			label = "Điểm xuất phát Tracer",
			description = "Chọn gốc tia từ đáy màn hình (Bottom), tâm (Center) hoặc chuột (Mouse).",
			keywords = "tracer origin bottom center mouse",
			configKey = "TracerOrigin",
			options = { "Bottom", "Center", "Mouse" },
		},
		{
			id = "target_lock_line_toggle",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Toggle",
			label = "Đường khóa mục tiêu từ tâm FOV",
			description = "Nối trực tiếp tâm vòng FOV tới mục tiêu ưu tiên hoặc đang bị khóa.",
			keywords = "target lock line fov snapline",
			configKey = "TargetLockLineEnabled",
		},
		{
			id = "max_distance_slider",
			tabId = "Visuals",
			section = "Thông Tin Mục Tiêu & Tia Dẫn",
			kind = "Slider",
			label = "Max Distance (Tầm Quét Tối Đa)",
			description = "Giới hạn cự ly hiển thị ESP tính theo đơn vị studs.",
			keywords = "max distance studs tam quet khoang cach",
			configKey = "MaxDistance",
			min = 100,
			max = 3000,
			step = 50,
			decimals = 0,
			suffix = " studs",
		},

		-- --------------------------------------------------------------------
		-- TAB 3: HITBOX & DEFENSE
		-- --------------------------------------------------------------------
		{
			id = "hitbox_expander_toggle",
			tabId = "Defense",
			section = "Hitbox Expander (Mở Rộng Vùng Đánh)",
			kind = "Toggle",
			label = "Hitbox Expander Toggle",
			description = "Mở rộng kích thước vùng trúng đòn của địch và khôi phục 100% thông số gốc khi tắt.",
			keywords = "hitbox expander toggle mo rong vung danh",
			badge = "HITBOX",
			configKey = "HitboxExpanderEnabled",
		},
		{
			id = "hitbox_scale_slider",
			tabId = "Defense",
			section = "Hitbox Expander (Mở Rộng Vùng Đánh)",
			kind = "Slider",
			label = "Multiplier (Hệ Số Mở Rộng 1x-10x)",
			description = "Phóng đại kích thước Part mục tiêu từ 1x (gốc) đến tối đa 10x.",
			keywords = "hitbox multiplier scale 1x 10x kich thuoc",
			configKey = "HitboxScale",
			min = 1,
			max = 10,
			step = 0.5,
			decimals = 1,
			suffix = "x",
		},
		{
			id = "hitbox_transparency_slider",
			tabId = "Defense",
			section = "Hitbox Expander (Mở Rộng Vùng Đánh)",
			kind = "Slider",
			label = "Hitbox Transparency (Độ Trong Suốt)",
			description = "Điều chỉnh độ mờ của hộp Hitbox ForceField hiển thị trên kẻ địch.",
			keywords = "hitbox transparency do trong suot",
			configKey = "HitboxTransparency",
			min = 0,
			max = 1,
			step = 0.05,
			decimals = 2,
			suffix = "",
		},
		{
			id = "hitbox_part_dropdown",
			tabId = "Defense",
			section = "Hitbox Expander (Mở Rộng Vùng Đánh)",
			kind = "Dropdown",
			label = "Bộ phận mở rộng Hitbox",
			description = "Chọn bộ phận cơ thể sẽ được phóng to khi bật Hitbox Expander.",
			keywords = "hitbox part humanoidrootpart head uppertorso",
			configKey = "HitboxPart",
			options = { "HumanoidRootPart", "Head", "UpperTorso" },
		},
		{
			id = "auto_parry_toggle",
			tabId = "Defense",
			section = "Auto Parry & Phòng Thủ Thông Minh",
			kind = "Toggle",
			label = "Auto Parry Toggle (Tự Động Đỡ Đòn)",
			description = "Theo dõi vật thể bay hướng về người chơi và kích hoạt đỡ đòn đúng thời điểm.",
			keywords = "auto parry defense do don ball projectile",
			badge = "DEFENSE",
			configKey = "AutoParryEnabled",
		},
		{
			id = "parry_distance_slider",
			tabId = "Defense",
			section = "Auto Parry & Phòng Thủ Thông Minh",
			kind = "Slider",
			label = "Parry Distance (Khoảng Cách Đỡ)",
			description = "Ngưỡng khoảng cách bề mặt dự phòng (studs) để kích hoạt đỡ đòn ngay lập tức.",
			keywords = "parry distance studs khoang cach do don",
			configKey = "ParryDistance",
			min = 4,
			max = 40,
			step = 1,
			decimals = 0,
			suffix = " studs",
		},
		{
			id = "parry_reaction_slider",
			tabId = "Defense",
			section = "Auto Parry & Phòng Thủ Thông Minh",
			kind = "Slider",
			label = "Thời gian phản xạ Parry (TTI)",
			description = "Ngưỡng thời gian trước va chạm (giây) để tự kích hoạt đỡ đòn.",
			keywords = "parry reaction time to impact thoi gian phan xa",
			configKey = "ParryReactionTime",
			min = 0.05,
			max = 0.6,
			step = 0.01,
			decimals = 2,
			suffix = "s",
		},
		{
			id = "auto_dodge_toggle",
			tabId = "Defense",
			section = "Auto Parry & Phòng Thủ Thông Minh",
			kind = "Toggle",
			label = "Auto Dodge (Né Đòn Ngang Thông Minh)",
			description = "Tự động dò vật cản hai bên và bước né khỏi quỹ đạo vật thể đang lao tới.",
			keywords = "auto dodge ne don smart evade",
			configKey = "AutoDodgeEnabled",
		},
		{
			id = "ping_compensation_toggle",
			tabId = "Defense",
			section = "Bù Trễ Mạng (Ping Compensation)",
			kind = "Toggle",
			label = "Ping Compensation (Bù Trễ Ping Thực)",
			description = "Áp dụng Data Ping thực tế cho cả Prediction Aimbot và tính thời điểm Auto Parry.",
			keywords = "ping compensation network latency do tre mang",
			configKey = "PingCompensationEnabled",
		},
		{
			id = "ping_scale_slider",
			tabId = "Defense",
			section = "Bù Trễ Mạng (Ping Compensation)",
			kind = "Slider",
			label = "Hệ số nhân bù Ping",
			description = "Tinh chỉnh mức độ bù độ trễ mạng (1.0x = đúng theo Ping thực tế).",
			keywords = "ping scale multiplier he so ping",
			configKey = "PingCompensationScale",
			min = 0,
			max = 2.0,
			step = 0.1,
			decimals = 1,
			suffix = "x",
		},

		-- --------------------------------------------------------------------
		-- TAB 5: SETTINGS & THEME
		-- --------------------------------------------------------------------
		{
			id = "theme_select_dropdown",
			tabId = "Settings",
			section = "Chủ Đề & Kính Acrylic Glassmorphism",
			kind = "Dropdown",
			label = "4 Theme Presets",
			description = "Đồng bộ màu toàn bộ UI, FOV Circle, 2D Corner Box, Chams & Tracers.",
			keywords = "theme preset cyber red fluent violet sirius emerald arctic cyan mau sac",
			badge = "4 THEME",
			configKey = "Theme",
			options = { "Cyber Red", "Fluent Violet", "Sirius Emerald", "Arctic Cyan" },
		},
		{
			id = "glass_transparency_slider",
			tabId = "Settings",
			section = "Chủ Đề & Kính Acrylic Glassmorphism",
			kind = "Slider",
			label = "Glass Transparency (Độ Trong Suốt)",
			description = "Điều chỉnh độ mờ nền kính tối Acrylic của cửa sổ chính.",
			keywords = "glass acrylic transparency opacity do trong suot",
			configKey = "AcrylicTransparency",
			min = 0.02,
			max = 0.45,
			step = 0.01,
			decimals = 2,
			suffix = "",
		},
		{
			id = "rainbow_border_toggle",
			tabId = "Settings",
			section = "Viền Gradient Cầu Vồng",
			kind = "Toggle",
			label = "Rainbow Border Toggle (Viền Cầu Vồng)",
			description = "Bật/tắt viền chuyển sắc #9333ea -> #db2777 -> #ef4444 quanh Menu.",
			keywords = "rainbow border gradient vien cau vong",
			configKey = "RainbowBorderEnabled",
		},
		{
			id = "rainbow_speed_slider",
			tabId = "Settings",
			section = "Viền Gradient Cầu Vồng",
			kind = "Slider",
			label = "Rainbow Border Speed (Tốc Độ Xoay)",
			description = "Tốc độ quay góc Gradient cầu vồng mỗi giây (độ/giây).",
			keywords = "rainbow speed gradient rotation toc do xoay",
			configKey = "RainbowSpeed",
			min = 0,
			max = 180,
			step = 5,
			decimals = 0,
			suffix = "°/s",
		},
		{
			id = "menu_toggle_keybind",
			tabId = "Settings",
			section = "Phím Tắt & Tiện Ích Studio",
			kind = "Keybind",
			label = "Menu Toggle Keybind (Ẩn/Hiện Menu)",
			description = "Nhấn phím này bất cứ lúc nào để ẩn hoặc mở lại CYBER X Menu.",
			keywords = "menu toggle keybind rightshift hide show an hien",
			configKey = "MenuToggleKeybind",
		},
		{
			id = "telemetry_hud_toggle",
			tabId = "Settings",
			section = "Phím Tắt & Tiện Ích Studio",
			kind = "Toggle",
			label = "Hiển thị Telemetry FPS/ms/Ping/MB",
			description = "Hiển thị chỉ số hiệu năng thời gian thực trên thanh Header.",
			keywords = "telemetry fps ms ping memory mb header",
			configKey = "ShowTelemetryHud",
		},
		{
			id = "studio_npc_toggle",
			tabId = "Settings",
			section = "Phím Tắt & Tiện Ích Studio",
			kind = "Toggle",
			label = "Quét NPC / Dummy (Test Studio Play Solo)",
			description = "Tự nhận diện Rig/Dummy không phải Player trong Workspace để test 1 mình.",
			keywords = "studio npc dummy rig test play solo",
			badge = "STUDIO",
			configKey = "StudioNpcTargets",
		},
		{
			id = "fov_glow_toggle",
			tabId = "Settings",
			section = "Phím Tắt & Tiện Ích Studio",
			kind = "Toggle",
			label = "Viền phát sáng ngoài vòng FOV",
			description = "Bật hào quang nhẹ quanh vòng tròn FOV và tăng sáng khi khóa mục tiêu.",
			keywords = "fov glow effect hao quang",
			configKey = "FovGlowEnabled",
		},
		{
			id = "fov_opacity_slider",
			tabId = "Settings",
			section = "Phím Tắt & Tiện Ích Studio",
			kind = "Slider",
			label = "Độ rõ nét vòng tròn FOV",
			description = "Điều chỉnh độ đậm nhạt của nét vẽ vòng tròn FOV trên màn hình.",
			keywords = "fov opacity alpha do ro",
			configKey = "FovOpacity",
			min = 0.1,
			max = 1.0,
			step = 0.05,
			decimals = 2,
			suffix = "",
		},
	}

	-- ========================================================================
	-- BỘ COMPONENT REACT-LUA TÁI SỬ DỤNG
	-- ========================================================================

	local function StatusBadge(props: {
		text: string,
		color: Color3,
		textColor: Color3?,
		layoutOrder: number?,
	}): ReactElement
		return createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 18),
			BackgroundColor3 = props.color,
			BackgroundTransparency = 0.82,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder or 1,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
			createElement("UIStroke", {
				Color = props.color,
				Thickness = 1,
				Transparency = 0.55,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
			createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = props.text,
				TextSize = 10,
				TextColor3 = props.textColor or props.color,
			})
		)
	end

	local function SectionHeader(props: {
		title: string,
		theme: ThemePalette,
		layoutOrder: number,
	}): ReactElement
		return createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		},
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(3, 13),
				BackgroundColor3 = props.theme.Accent,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			),
			createElement("TextLabel", {
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -10, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = string.upper(props.title),
				TextSize = 11,
				TextColor3 = props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
		)
	end

	local function ActionButton(props: {
		text: string,
		onClick: () -> (),
		theme: ThemePalette,
		variant: ("Primary" | "Secondary" | "Danger")?,
		size: UDim2?,
		layoutOrder: number?,
	}): ReactElement
		local hovered, setHovered = useState(false)
		local variant = props.variant or "Secondary"

		local bgColor = props.theme.BgCard
		local borderColor = props.theme.BorderSubtle
		local textColor = props.theme.TextPrimary

		if variant == "Primary" then
			bgColor = if hovered then props.theme.AccentHover else props.theme.Accent
			borderColor = props.theme.AccentHover
			textColor = Color3.new(1, 1, 1)
		elseif variant == "Danger" then
			bgColor = if hovered then props.theme.Danger else Color3.fromRGB(58, 22, 26)
			borderColor = props.theme.Danger
			textColor = if hovered then Color3.new(1, 1, 1) else props.theme.Danger
		else
			bgColor = if hovered then props.theme.BgCardHover else props.theme.BgSurface
		end

		return createElement("TextButton", {
			Size = props.size or UDim2.fromOffset(120, 30),
			BackgroundColor3 = bgColor,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			Text = props.text,
			TextSize = 11,
			TextColor3 = textColor,
			LayoutOrder = props.layoutOrder or 1,
			[Event.MouseEnter] = function()
				setHovered(true)
			end,
			[Event.MouseLeave] = function()
				setHovered(false)
			end,
			[Event.Activated] = function()
				props.onClick()
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
			createElement("UIStroke", {
				Color = borderColor,
				Thickness = 1,
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})
		)
	end

	-- Component 1: ToggleSwitch
	local function ToggleSwitch(props: {
		label: string,
		description: string?,
		value: boolean,
		onChanged: (newValue: boolean) -> (),
		theme: ThemePalette,
		badge: string?,
		tabTag: string?,
		layoutOrder: number?,
	}): ReactElement
		local hovered, setHovered = useState(false)
		local trackRef = useRef(nil :: Frame?)
		local thumbRef = useRef(nil :: Frame?)
		local initialTrackColorRef = useRef(if props.value then props.theme.Accent else props.theme.BgInput)
		local initialThumbPosRef = useRef(if props.value then UDim2.new(1, -19, 0.5, 0) else UDim2.new(0, 3, 0.5, 0))
		local initialThumbColorRef = useRef(if props.value then Color3.new(1, 1, 1) else props.theme.TextSecondary)

		useEffect(function()
			local track = trackRef.current
			local thumb = thumbRef.current
			if track ~= nil and thumb ~= nil then
				local targetTrackColor = if props.value then props.theme.Accent else props.theme.BgInput
				local targetThumbPos = if props.value then UDim2.new(1, -19, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
				local targetThumbColor = if props.value then Color3.new(1, 1, 1) else props.theme.TextSecondary

				playTween(track, TWEEN_SMOOTH, { BackgroundColor3 = targetTrackColor })
				playTween(thumb, TWEEN_SMOOTH, {
					Position = targetThumbPos,
					BackgroundColor3 = targetThumbColor,
				})
			end
			return nil
		end, { props.value, props.theme.Id })

		return createElement("TextButton", {
			Size = UDim2.new(1, 0, 0, if props.description ~= nil and props.description ~= "" then 56 else 44),
			BackgroundColor3 = if hovered then props.theme.BgCardHover else props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = props.layoutOrder or 1,
			[Event.MouseEnter] = function()
				setHovered(true)
			end,
			[Event.MouseLeave] = function()
				setHovered(false)
			end,
			[Event.Activated] = function()
				props.onChanged(not props.value)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
			createElement("UIStroke", {
				Color = if props.value then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if props.value then 0.55 else 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, -60, 1, 0),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 3),
				}),
				createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = props.label,
						TextSize = 13,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}),
					if props.badge ~= nil
						then createElement(StatusBadge, {
							text = props.badge,
							color = props.theme.Accent,
							layoutOrder = 2,
						})
						else nil,
					if props.tabTag ~= nil
						then createElement(StatusBadge, {
							text = props.tabTag,
							color = props.theme.TextMuted,
							textColor = props.theme.TextSecondary,
							layoutOrder = 3,
						})
						else nil
				),
				if props.description ~= nil and props.description ~= ""
					then createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = props.description,
						TextSize = 11,
						TextColor3 = props.theme.TextMuted,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						LayoutOrder = 2,
					})
					else nil
			),
			createElement("Frame", {
				ref = trackRef,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(44, 22),
				BackgroundColor3 = initialTrackColorRef.current,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				createElement("UIStroke", {
					Color = if props.value then props.theme.AccentHover else props.theme.Border,
					Thickness = 1,
					Transparency = 0.35,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("Frame", {
					ref = thumbRef,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = initialThumbPosRef.current,
					Size = UDim2.fromOffset(16, 16),
					BackgroundColor3 = initialThumbColorRef.current,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				)
			)
		)
	end

	-- Component 2: ProSlider (Kéo mượt + Click nhập số trực tiếp)
	local function snapSliderValue(raw: number, minVal: number, maxVal: number, stepVal: number, decimals: number): number
		local clamped = math_clamp(raw, minVal, maxVal)
		local snapped = minVal + math_floor((clamped - minVal) / stepVal + 0.5) * stepVal
		snapped = math_clamp(snapped, minVal, maxVal)
		local mult = 10 ^ decimals
		return math_floor(snapped * mult + 0.5) / mult
	end

	local function formatSliderText(val: number, decimals: number, suffix: string): string
		local fmt = string_format("%%.%df%s", decimals, suffix)
		return string_format(fmt, val)
	end

	local function ProSlider(props: {
		label: string,
		description: string?,
		value: number,
		min: number,
		max: number,
		step: number?,
		decimals: number?,
		suffix: string?,
		onChanged: (newValue: number) -> (),
		theme: ThemePalette,
		tabTag: string?,
		layoutOrder: number?,
	}): ReactElement
		local stepVal = props.step or 1
		local decimals = props.decimals or 0
		local suffix = props.suffix or ""

		local hovered, setHovered = useState(false)
		local isDragging, setIsDragging = useState(false)
		local isEditing, setIsEditing = useState(false)
		local editText, setEditText = useState("")

		local trackRef = useRef(nil :: Frame?)
		local fillRef = useRef(nil :: Frame?)
		local knobRef = useRef(nil :: Frame?)
		local inputBoxRef = useRef(nil :: TextBox?)

		local latestPropsRef = useRef(props)
		latestPropsRef.current = props

		local ratio = if props.max > props.min
			then math_clamp((props.value - props.min) / (props.max - props.min), 0, 1)
			else 0
		local initialRatioRef = useRef(ratio)

		useEffect(function()
			local fill = fillRef.current
			local knob = knobRef.current
			if fill ~= nil and knob ~= nil then
				playTween(fill, TWEEN_SLIDER, { Size = UDim2.new(ratio, 0, 1, 0) })
				playTween(knob, TWEEN_SLIDER, { Position = UDim2.new(ratio, 0, 0.5, 0) })
			end
			return nil
		end, { ratio })

		useEffect(function()
			if isEditing then
				local box = inputBoxRef.current
				if box ~= nil then
					task_defer(function()
						if inputBoxRef.current ~= nil then
							inputBoxRef.current:CaptureFocus()
							inputBoxRef.current.SelectionStart = 1
							inputBoxRef.current.CursorPosition = #inputBoxRef.current.Text + 1
						end
					end)
				end
			end
			return nil
		end, { isEditing })

		useEffect(function()
			if not isDragging then
				return nil
			end

			local function updateFromScreenX(screenX: number)
				local track = trackRef.current
				if track == nil then
					return
				end
				local absX = track.AbsolutePosition.X
				local absWidth = math_max(track.AbsoluteSize.X, 1)
				local alpha = math_clamp((screenX - absX) / absWidth, 0, 1)
				local p = latestPropsRef.current
				local rawVal = p.min + alpha * (p.max - p.min)
				local nextVal = snapSliderValue(rawVal, p.min, p.max, p.step or 1, p.decimals or 0)
				if nextVal ~= p.value then
					p.onChanged(nextVal)
				end
			end

			local connChanged = UserInputService.InputChanged:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch then
					updateFromScreenX(input.Position.X)
				end
			end)

			local connEnded = UserInputService.InputEnded:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					setIsDragging(false)
				end
			end)

			local connFocusLost = UserInputService.WindowFocusReleased:Connect(function()
				setIsDragging(false)
			end)

			return function()
				connChanged:Disconnect()
				connEnded:Disconnect()
				connFocusLost:Disconnect()
			end
		end, { isDragging })

		local hasDesc = props.description ~= nil and props.description ~= ""

		return createElement("Frame", {
			Size = UDim2.new(1, 0, 0, if hasDesc then 74 else 60),
			BackgroundColor3 = if hovered or isDragging then props.theme.BgCardHover else props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder or 1,
			[Event.MouseEnter] = function()
				setHovered(true)
			end,
			[Event.MouseLeave] = function()
				setHovered(false)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
			createElement("UIStroke", {
				Color = if isDragging then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if isDragging then 0.35 else 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 10),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
			},
				createElement("Frame", {
					Size = UDim2.new(1, -92, 1, 0),
					BackgroundTransparency = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = props.label,
						TextSize = 13,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}),
					if props.tabTag ~= nil
						then createElement(StatusBadge, {
							text = props.tabTag,
							color = props.theme.TextMuted,
							textColor = props.theme.TextSecondary,
							layoutOrder = 2,
						})
						else nil
				),
				if isEditing
					then createElement("TextBox", {
						key = "val_edit",
						ref = inputBoxRef,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						Size = UDim2.fromOffset(82, 22),
						BackgroundColor3 = props.theme.BgInput,
						BorderSizePixel = 0,
						Font = Enum.Font.Code,
						Text = editText,
						TextSize = 12,
						TextColor3 = props.theme.AccentHover,
						ClearTextOnFocus = false,
						[Change.Text] = function(box: TextBox)
							setEditText(box.Text)
						end,
						[Event.FocusLost] = function(_box: TextBox, _enterPressed: boolean)
							local rawText = if inputBoxRef.current ~= nil then inputBoxRef.current.Text else editText
							local parsed = tonumber(rawText)
							if parsed ~= nil then
								local snapped = snapSliderValue(parsed, props.min, props.max, stepVal, decimals)
								props.onChanged(snapped)
							end
							setIsEditing(false)
						end,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
						createElement("UIStroke", {
							Color = props.theme.Accent,
							Thickness = 1,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						})
					)
					else createElement("TextButton", {
						key = "val_btn",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						Size = UDim2.fromOffset(82, 22),
						BackgroundColor3 = props.theme.BgInput,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Font = Enum.Font.Code,
						Text = formatSliderText(props.value, decimals, suffix),
						TextSize = 12,
						TextColor3 = props.theme.AccentHover,
						[Event.Activated] = function()
							setEditText(tostring(props.value))
							setIsEditing(true)
						end,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
						createElement("UIStroke", {
							Color = props.theme.BorderSubtle,
							Thickness = 1,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						})
					)
			),
			if hasDesc
				then createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 23),
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = props.description,
					TextSize = 11,
					TextColor3 = props.theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				else nil,
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Active = true,
				[Event.InputBegan] = function(_rbx: Instance, input: InputObject)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						local track = trackRef.current
						if track ~= nil then
							local absX = track.AbsolutePosition.X
							local absWidth = math_max(track.AbsoluteSize.X, 1)
							local alpha = math_clamp((input.Position.X - absX) / absWidth, 0, 1)
							local rawVal = props.min + alpha * (props.max - props.min)
							local snapped = snapSliderValue(rawVal, props.min, props.max, stepVal, decimals)
							if snapped ~= props.value then
								props.onChanged(snapped)
							end
						end
						setIsDragging(true)
					end
				end,
			},
				createElement("Frame", {
					ref = trackRef,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 6),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					createElement("Frame", {
						ref = fillRef,
						Size = UDim2.new(initialRatioRef.current, 0, 1, 0),
						BackgroundColor3 = props.theme.Accent,
						BorderSizePixel = 0,
					},
						createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
					),
					createElement("Frame", {
						ref = knobRef,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(initialRatioRef.current, 0, 0.5, 0),
						Size = UDim2.fromOffset(if isDragging then 16 else 14, if isDragging then 16 else 14),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 0,
						ZIndex = 2,
					},
						createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
						createElement("UIStroke", {
							Color = props.theme.Accent,
							Thickness = 2,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						})
					)
				)
			)
		)
	end

	-- Component 3: Dropdown (Accordion nội tuyến không xung đột ZIndex)
	local function Dropdown(props: {
		label: string,
		description: string?,
		options: { string },
		value: string,
		onChanged: (selected: string) -> (),
		theme: ThemePalette,
		badge: string?,
		tabTag: string?,
		layoutOrder: number?,
	}): ReactElement
		local isOpen, setIsOpen = useState(false)
		local hovered, setHovered = useState(false)
		local chevronRef = useRef(nil :: TextLabel?)

		useEffect(function()
			local chevron = chevronRef.current
			if chevron ~= nil then
				playTween(chevron, TWEEN_FAST, { Rotation = if isOpen then 180 else 0 })
			end
			return nil
		end, { isOpen })

		local headerHeight = if props.description ~= nil and props.description ~= "" then 56 else 44
		local optionItemHeight = 30
		local listContentHeight = #props.options * optionItemHeight + math_max(#props.options - 1, 0) * 4 + 12
		local maxListHeight = math_min(listContentHeight, 162)
		local totalHeight = if isOpen then headerHeight + maxListHeight + 6 else headerHeight

		local optionChildren: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			createElement("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
		}

		for idx, optionText in ipairs(props.options) do
			local isSelected = optionText == props.value
			table_insert(optionChildren, createElement("TextButton", {
				key = "opt_" .. tostring(idx) .. "_" .. optionText,
				Size = UDim2.new(1, 0, 0, optionItemHeight),
				BackgroundColor3 = if isSelected then props.theme.AccentSoft else props.theme.BgSurface,
				BackgroundTransparency = if isSelected then 0.2 else 0.15,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = idx,
				[Event.Activated] = function()
					props.onChanged(optionText)
					setIsOpen(false)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				if isSelected
					then createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 1,
						Transparency = 0.35,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
					else nil,
				createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),
				createElement("TextLabel", {
					Size = UDim2.new(1, -22, 1, 0),
					BackgroundTransparency = 1,
					Font = if isSelected then Enum.Font.GothamBold else Enum.Font.Gotham,
					Text = optionText,
					TextSize = 12,
					TextColor3 = if isSelected then props.theme.TextPrimary else props.theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				createElement("TextLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(18, 18),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = if isSelected then "✓" else "",
					TextSize = 12,
					TextColor3 = props.theme.AccentHover,
				})
			))
		end

		return createElement("Frame", {
			Size = UDim2.new(1, 0, 0, totalHeight),
			BackgroundColor3 = if hovered and not isOpen then props.theme.BgCardHover else props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = props.layoutOrder or 1,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
			createElement("UIStroke", {
				Color = if isOpen then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if isOpen then 0.4 else 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("TextButton", {
				Size = UDim2.new(1, 0, 0, headerHeight),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				[Event.MouseEnter] = function()
					setHovered(true)
				end,
				[Event.MouseLeave] = function()
					setHovered(false)
				end,
				[Event.Activated] = function()
					setIsOpen(function(prev)
						return not prev
					end)
				end,
			},
				createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				createElement("Frame", {
					Size = UDim2.new(1, -166, 1, 0),
					BackgroundTransparency = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 3),
					}),
					createElement("Frame", {
						Size = UDim2.new(1, 0, 0, 18),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					},
						createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, 6),
						}),
						createElement("TextLabel", {
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.GothamMedium,
							Text = props.label,
							TextSize = 13,
							TextColor3 = props.theme.TextPrimary,
							TextXAlignment = Enum.TextXAlignment.Left,
							LayoutOrder = 1,
						}),
						if props.badge ~= nil
							then createElement(StatusBadge, {
								text = props.badge,
								color = props.theme.Accent,
								layoutOrder = 2,
							})
							else nil,
						if props.tabTag ~= nil
							then createElement(StatusBadge, {
								text = props.tabTag,
								color = props.theme.TextMuted,
								textColor = props.theme.TextSecondary,
								layoutOrder = 3,
							})
							else nil
					),
					if props.description ~= nil and props.description ~= ""
						then createElement("TextLabel", {
							Size = UDim2.new(1, 0, 0, 14),
							BackgroundTransparency = 1,
							Font = Enum.Font.Gotham,
							Text = props.description,
							TextSize = 11,
							TextColor3 = props.theme.TextMuted,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							LayoutOrder = 2,
						})
						else nil
				),
				createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(156, 26),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIStroke", {
						Color = if isOpen then props.theme.Accent else props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 9),
						PaddingRight = UDim.new(0, 8),
					}),
					createElement("TextLabel", {
						Size = UDim2.new(1, -18, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = props.value,
						TextSize = 11,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
					createElement("TextLabel", {
						ref = chevronRef,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						Size = UDim2.fromOffset(14, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = "▾",
						TextSize = 12,
						TextColor3 = props.theme.AccentHover,
					})
				)
			),
			if isOpen
				then createElement("ScrollingFrame", {
					Position = UDim2.new(0, 8, 0, headerHeight),
					Size = UDim2.new(1, -16, 0, maxListHeight),
					BackgroundColor3 = props.theme.BgInput,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromOffset(0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 3,
					ScrollBarImageColor3 = props.theme.Accent,
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement(Fragment, nil, optionChildren)
				)
				else nil
		)
	end

	-- Component 4: KeybindPicker
	local function KeybindPicker(props: {
		label: string,
		description: string?,
		keyName: string,
		mode: KeybindMode,
		isActive: boolean?,
		onKeyChanged: (newKey: string) -> (),
		onModeChanged: (newMode: KeybindMode) -> (),
		onListeningChanged: ((listening: boolean) -> ())?,
		theme: ThemePalette,
		tabTag: string?,
		layoutOrder: number?,
	}): ReactElement
		local isListening, setIsListening = useState(false)
		local hovered, setHovered = useState(false)

		local latestPropsRef = useRef(props)
		latestPropsRef.current = props

		useEffect(function()
			if latestPropsRef.current.onListeningChanged ~= nil then
				latestPropsRef.current.onListeningChanged(isListening)
			end
			if not isListening then
				return nil
			end

			local armed = false
			task_defer(function()
				armed = true
			end)

			local conn = UserInputService.InputBegan:Connect(function(input: InputObject)
				if not armed then
					return
				end
				if UserInputService:GetFocusedTextBox() ~= nil then
					return
				end

				local p = latestPropsRef.current
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape then
						setIsListening(false)
						return
					elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
						p.onKeyChanged("None")
						setIsListening(false)
						return
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						p.onKeyChanged(input.KeyCode.Name)
						setIsListening(false)
						return
					end
				elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
					p.onKeyChanged("MouseButton2")
					setIsListening(false)
					return
				elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
					p.onKeyChanged("MouseButton3")
					setIsListening(false)
					return
				end
			end)

			return function()
				conn:Disconnect()
				if latestPropsRef.current.onListeningChanged ~= nil then
					latestPropsRef.current.onListeningChanged(false)
				end
			end
		end, { isListening })

		local hasDesc = props.description ~= nil and props.description ~= ""

		return createElement("Frame", {
			Size = UDim2.new(1, 0, 0, if hasDesc then 56 else 44),
			BackgroundColor3 = if hovered then props.theme.BgCardHover else props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder or 1,
			[Event.MouseEnter] = function()
				setHovered(true)
			end,
			[Event.MouseLeave] = function()
				setHovered(false)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
			createElement("UIStroke", {
				Color = if isListening or props.isActive then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if isListening or props.isActive then 0.3 else 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, -182, 1, 0),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 3),
				}),
				createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					if props.isActive
						then createElement("Frame", {
							Size = UDim2.fromOffset(7, 7),
							BackgroundColor3 = props.theme.Success,
							BorderSizePixel = 0,
							LayoutOrder = 0,
						},
							createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
						)
						else nil,
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = props.label,
						TextSize = 13,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}),
					if props.tabTag ~= nil
						then createElement(StatusBadge, {
							text = props.tabTag,
							color = props.theme.TextMuted,
							textColor = props.theme.TextSecondary,
							layoutOrder = 2,
						})
						else nil
				),
				if hasDesc
					then createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = props.description,
						TextSize = 11,
						TextColor3 = props.theme.TextMuted,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						LayoutOrder = 2,
					})
					else nil
			),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(174, 26),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
				createElement("TextButton", {
					Size = UDim2.fromOffset(56, 26),
					BackgroundColor3 = if props.mode == "Toggle" then props.theme.AccentSoft else props.theme.BgInput,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = props.mode,
					TextSize = 11,
					TextColor3 = if props.mode == "Toggle" then props.theme.AccentHover else props.theme.TextSecondary,
					LayoutOrder = 1,
					[Event.Activated] = function()
						local nextMode: KeybindMode = if props.mode == "Hold" then "Toggle" else "Hold"
						props.onModeChanged(nextMode)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					createElement("UIStroke", {
						Color = if props.mode == "Toggle" then props.theme.Accent else props.theme.BorderSubtle,
						Thickness = 1,
						Transparency = 0.3,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				),
				createElement("TextButton", {
					Size = UDim2.fromOffset(112, 26),
					BackgroundColor3 = if isListening then props.theme.AccentSoft else props.theme.BgInput,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.Code,
					Text = if isListening then "Nhấn phím..." else Core.FormatKeyDisplay(props.keyName),
					TextSize = 11,
					TextColor3 = if isListening then props.theme.AccentHover else props.theme.TextPrimary,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = 2,
					[Event.Activated] = function()
						setIsListening(function(prev)
							return not prev
						end)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					createElement("UIStroke", {
						Color = if isListening then props.theme.Accent else props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
			)
		)
	end

	-- Component 5: NotificationToast & NotificationCenter
	local function getToastColor(kind: ToastKind, theme: ThemePalette): Color3
		if kind == "Success" then
			return theme.Success
		elseif kind == "Warning" then
			return theme.Warning
		elseif kind == "Error" then
			return theme.Danger
		end
		return theme.Accent
	end

	local function getToastIcon(kind: ToastKind): string
		if kind == "Success" then
			return "✓"
		elseif kind == "Warning" then
			return "!"
		elseif kind == "Error" then
			return "✕"
		end
		return "i"
	end

	local function NotificationToast(props: {
		item: ToastItem,
		theme: ThemePalette,
		onDismiss: (id: string) -> (),
		layoutOrder: number,
	}): ReactElement
		local containerRef = useRef(nil :: Frame?)
		local progressRef = useRef(nil :: Frame?)
		local accentColor = getToastColor(props.item.kind, props.theme)

		useEffect(function()
			local card = containerRef.current
			local bar = progressRef.current
			local alive = true

			if card ~= nil then
				card.Position = UDim2.new(0, 340, 0, 0)
				playTween(card, TWEEN_TOAST, { Position = UDim2.new(0, 0, 0, 0) })
			end

			if bar ~= nil then
				bar.Size = UDim2.new(1, 0, 1, 0)
				local countdownInfo = TweenInfo.new(props.item.duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
				playTween(bar, countdownInfo, { Size = UDim2.new(0, 0, 1, 0) })
			end

			task_delay(math_max(props.item.duration - 0.18, 0.2), function()
				if not alive then
					return
				end
				if containerRef.current ~= nil then
					playTween(containerRef.current, TWEEN_FAST, { Position = UDim2.new(0, 360, 0, 0) })
				end
			end)

			task_delay(props.item.duration, function()
				if alive then
					props.onDismiss(props.item.id)
				end
			end)

			return function()
				alive = false
			end
		end, { props.item.id })

		return createElement("Frame", {
			Size = UDim2.fromOffset(312, 68),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			LayoutOrder = props.layoutOrder,
		},
			createElement("Frame", {
				ref = containerRef,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = props.theme.BgBase,
				BackgroundTransparency = 0.06,
				BorderSizePixel = 0,
				ClipsDescendants = true,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
				createElement("UIStroke", {
					Color = accentColor,
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("Frame", {
					Size = UDim2.new(0, 4, 1, 0),
					BackgroundColor3 = accentColor,
					BorderSizePixel = 0,
				}),
				createElement("Frame", {
					Position = UDim2.fromOffset(14, 14),
					Size = UDim2.fromOffset(26, 26),
					BackgroundColor3 = accentColor,
					BackgroundTransparency = 0.82,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					createElement("TextLabel", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = getToastIcon(props.item.kind),
						TextSize = 13,
						TextColor3 = accentColor,
					})
				),
				createElement("Frame", {
					Position = UDim2.fromOffset(48, 10),
					Size = UDim2.new(1, -82, 1, -18),
					BackgroundTransparency = 1,
				},
					createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 16),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = props.item.title,
						TextSize = 12,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
					createElement("TextLabel", {
						Position = UDim2.fromOffset(0, 18),
						Size = UDim2.new(1, 0, 0, 26),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = props.item.message,
						TextSize = 11,
						TextColor3 = props.theme.TextSecondary,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
					})
				),
				createElement("TextButton", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 8),
					Size = UDim2.fromOffset(20, 20),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "✕",
					TextSize = 11,
					TextColor3 = props.theme.TextMuted,
					[Event.Activated] = function()
						props.onDismiss(props.item.id)
					end,
				}),
				createElement("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					Size = UDim2.new(1, 0, 0, 3),
					BackgroundColor3 = props.theme.BgCard,
					BorderSizePixel = 0,
				},
					createElement("Frame", {
						ref = progressRef,
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = accentColor,
						BorderSizePixel = 0,
					})
				)
			)
		)
	end

	local function NotificationCenter(props: {
		toasts: { ToastItem },
		onDismiss: (id: string) -> (),
		theme: ThemePalette,
	}): ReactElement
		local children: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
		}

		for idx, toast in ipairs(props.toasts) do
			table_insert(children, createElement(NotificationToast, {
				key = toast.id,
				item = toast,
				theme = props.theme,
				onDismiss = props.onDismiss,
				layoutOrder = idx,
			}))
		end

		return createElement("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(320, 420),
			BackgroundTransparency = 1,
			ZIndex = 50,
		}, createElement(Fragment, nil, children))
	end

	-- Component 6: ConfigProfileManager (Tab 4 - Chọn Profile Default/Legit/Rage, Save, Load, Reset, Export JSON)
	type ConfigTabDraft = {
		selectedProfile: string,
		customProfileInput: string,
		jsonBuffer: string,
		showJsonBox: boolean,
	}

	local function ConfigProfileManager(props: {
		config: EngineConfig,
		configManager: ConfigManager,
		draftState: ConfigTabDraft,
		onLoadConfig: (nextCfg: EngineConfig) -> (),
		onResetConfig: () -> (),
		onNotify: (title: string, message: string, kind: ToastKind) -> (),
		theme: ThemePalette,
	}): ReactElement
		local selectedProfile, setSelectedProfile = useState(function(): string
			return if props.draftState.selectedProfile ~= ""
				then props.draftState.selectedProfile
				else props.configManager:GetActiveProfileName()
		end)
		local profiles, setProfiles = useState(function(): { ProfileRecord }
			return props.configManager:ListProfiles()
		end)
		local customProfileInput, setCustomProfileInput = useState(props.draftState.customProfileInput)
		local jsonBuffer, setJsonBuffer = useState(props.draftState.jsonBuffer)
		local showJsonBox, setShowJsonBox = useState(props.draftState.showJsonBox)
		local confirmReset, setConfirmReset = useState(false)

		local jsonBoxRef = useRef(nil :: TextBox?)

		useEffect(function()
			props.draftState.selectedProfile = selectedProfile
			props.draftState.customProfileInput = customProfileInput
			props.draftState.jsonBuffer = jsonBuffer
			props.draftState.showJsonBox = showJsonBox
			return nil
		end, { selectedProfile, customProfileInput, jsonBuffer, showJsonBox })

		useEffect(function()
			if not confirmReset then
				return nil
			end
			local active = true
			task_delay(3, function()
				if active then
					setConfirmReset(false)
				end
			end)
			return function()
				active = false
			end
		end, { confirmReset })

		local function refreshProfilesList()
			setProfiles(props.configManager:ListProfiles())
		end

		local function handleSaveSelected()
			local ok = props.configManager:SaveProfile(selectedProfile, props.config)
			refreshProfilesList()
			if ok then
				props.onNotify("Đã lưu Profile", "Đã lưu cấu hình hiện tại vào Profile '" .. selectedProfile .. "'.", "Success")
			else
				props.onNotify("Lỗi lưu Profile", "Không thể ghi cấu hình cho '" .. selectedProfile .. "'.", "Error")
			end
		end

		local function handleLoadSelected()
			local ok, loadedCfg = props.configManager:LoadProfile(selectedProfile)
			if ok and loadedCfg ~= nil then
				props.onLoadConfig(loadedCfg)
				refreshProfilesList()
				props.onNotify("Đã nạp Profile", "Đang áp dụng Profile '" .. selectedProfile .. "'.", "Success")
			else
				props.onNotify("Không tìm thấy Profile", "Profile '" .. selectedProfile .. "' chưa tồn tại.", "Warning")
			end
		end

		local function handleSaveCustomProfile()
			local trimmed = string_gsub(customProfileInput, "^%s*(.-)%s*$", "%1")
			if trimmed == "" then
				props.onNotify("Thiếu tên Profile", "Vui lòng nhập tên Profile trước khi lưu.", "Warning")
				return
			end
			props.configManager:SaveProfile(trimmed, props.config)
			setSelectedProfile(trimmed)
			refreshProfilesList()
			props.onNotify("Đã lưu Profile Mới", "Cấu hình '" .. trimmed .. "' đã được lưu thành công.", "Success")
		end

		local function handleExportCopyJson()
			local ok, encoded = props.configManager:ExportJSON(props.config)
			if not ok then
				props.onNotify("Lỗi xuất JSON", "Không thể mã hóa cấu hình hiện tại.", "Error")
				return
			end

			setJsonBuffer(encoded)
			setShowJsonBox(true)

			local copied = Core.TryCopyToClipboard(encoded)
			if copied then
				props.onNotify("Đã sao chép JSON", "Toàn bộ Config JSON đã nằm trong Clipboard.", "Success")
			else
				task_defer(function()
					local box = jsonBoxRef.current
					if box ~= nil then
						box:CaptureFocus()
						box.SelectionStart = 1
						box.CursorPosition = #encoded + 1
					end
				end)
				props.onNotify(
					"Export JSON Box (Roblox Studio)",
					"Đã mở & chọn sẵn JSON — Nhấn Ctrl+C để sao chép.",
					"Info"
				)
			end
		end

		local function handleImportJson()
			local trimmed = string_gsub(jsonBuffer, "^%s*(.-)%s*$", "%1")
			if trimmed == "" then
				props.onNotify("JSON trống", "Hãy dán chuỗi JSON cấu hình vào hộp bên dưới trước.", "Warning")
				return
			end
			local ok, decodedCfg, errMsg = props.configManager:ImportJSON(trimmed)
			if ok and decodedCfg ~= nil then
				props.onLoadConfig(decodedCfg)
				props.onNotify("Nạp JSON thành công", "Đã áp dụng toàn bộ thông số từ chuỗi JSON.", "Success")
			else
				props.onNotify("JSON không hợp lệ", errMsg or "Không thể đọc dữ liệu JSON.", "Error")
			end
		end

		-- Hàng chọn nhanh 3 Profile chính: Default / Legit / Rage
		local presetNames = { "Default", "Legit", "Rage" }
		local quickPresetButtons: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
		}

		for idx, pName in ipairs(presetNames) do
			local isChosen = selectedProfile == pName
			table_insert(quickPresetButtons, createElement("TextButton", {
				key = "qprof_" .. pName,
				Size = UDim2.new(0.3333, -4, 0, 32),
				BackgroundColor3 = if isChosen then props.theme.AccentSoft else props.theme.BgCard,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = if isChosen then Enum.Font.GothamBold else Enum.Font.GothamMedium,
				Text = (if isChosen then "● " else "") .. pName,
				TextSize = 12,
				TextColor3 = if isChosen then props.theme.AccentHover else props.theme.TextPrimary,
				LayoutOrder = idx,
				[Event.Activated] = function()
					setSelectedProfile(pName)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = if isChosen then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = if isChosen then 1.5 else 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			))
		end

		local profileRows: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
		}

		for idx, rec in ipairs(profiles) do
			local isSelectedRow = rec.name == selectedProfile
			local themeMeta = Core.THEME_PRESETS[rec.config.Theme] or Core.THEME_PRESETS.FluentViolet

			table_insert(profileRows, createElement("Frame", {
				key = "prof_row_" .. rec.name,
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundColor3 = if isSelectedRow then props.theme.AccentSoft else props.theme.BgCard,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				LayoutOrder = idx,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				createElement("UIStroke", {
					Color = if isSelectedRow then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = 1,
					Transparency = if isSelectedRow then 0.25 else 0.3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),
				createElement("TextButton", {
					Size = UDim2.new(1, -138, 1, 0),
					BackgroundTransparency = 1,
					Text = "",
					[Event.Activated] = function()
						setSelectedProfile(rec.name)
					end,
				},
					createElement("TextLabel", {
						Position = UDim2.fromOffset(0, 6),
						Size = UDim2.new(1, 0, 0, 16),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = rec.name .. (if rec.builtIn then " (Preset)" else " (Tùy chỉnh)"),
						TextSize = 12,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
					createElement("TextLabel", {
						Position = UDim2.fromOffset(0, 23),
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = "Cập nhật: " .. rec.updatedAt .. " • Theme " .. themeMeta.Name,
						TextSize = 10,
						TextColor3 = props.theme.TextMuted,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					})
				),
				createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(132, 26),
					BackgroundTransparency = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 6),
					}),
					createElement(ActionButton, {
						text = "Load",
						variant = "Primary",
						size = UDim2.fromOffset(58, 24),
						layoutOrder = 1,
						theme = props.theme,
						onClick = function()
							setSelectedProfile(rec.name)
							local ok, loadedCfg = props.configManager:LoadProfile(rec.name)
							if ok and loadedCfg ~= nil then
								props.onLoadConfig(loadedCfg)
							else
								props.onLoadConfig(Core.CloneConfig(rec.config))
							end
							props.onNotify("Đã nạp Profile", "Đang áp dụng cấu hình '" .. rec.name .. "'.", "Success")
						end,
					}),
					if not rec.builtIn
						then createElement(ActionButton, {
							text = "Xóa",
							variant = "Danger",
							size = UDim2.fromOffset(48, 24),
							layoutOrder = 2,
							theme = props.theme,
							onClick = function()
								props.configManager:DeleteCustomProfile(rec.name)
								refreshProfilesList()
								if selectedProfile == rec.name then
									setSelectedProfile("Default")
								end
								props.onNotify("Đã xóa Profile", "Đã gỡ bỏ profile '" .. rec.name .. "'.", "Warning")
							end,
						})
						else nil
				)
			))
		end

		return createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
			}),
			createElement(SectionHeader, {
				title = "Chọn Profile (Default / Legit / Rage) & Thao Tác Nhanh",
				theme = props.theme,
				layoutOrder = 1,
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, createElement(Fragment, nil, quickPresetButtons)),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				LayoutOrder = 3,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 8),
				}),
				createElement(ActionButton, {
					text = "Save (" .. selectedProfile .. ")",
					variant = "Primary",
					size = UDim2.fromOffset(132, 32),
					layoutOrder = 1,
					theme = props.theme,
					onClick = handleSaveSelected,
				}),
				createElement(ActionButton, {
					text = "Load (" .. selectedProfile .. ")",
					variant = "Secondary",
					size = UDim2.fromOffset(132, 32),
					layoutOrder = 2,
					theme = props.theme,
					onClick = handleLoadSelected,
				}),
				createElement(ActionButton, {
					text = if confirmReset then "Nhấn lại Reset!" else "Reset Default",
					variant = "Danger",
					size = UDim2.fromOffset(124, 32),
					layoutOrder = 3,
					theme = props.theme,
					onClick = function()
						if confirmReset then
							setConfirmReset(false)
							props.onResetConfig()
							setSelectedProfile("Default")
							refreshProfilesList()
							props.onNotify("Đã Reset Default", "Toàn bộ thiết lập đã khôi phục về mặc định.", "Warning")
						else
							setConfirmReset(true)
						end
					end,
				})
			),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 46),
				BackgroundColor3 = props.theme.BgCard,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				LayoutOrder = 4,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
				createElement("UIStroke", {
					Color = props.theme.BorderSubtle,
					Thickness = 1,
					Transparency = 0.25,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),
				createElement("TextBox", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, -126, 0, 30),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
					Font = Enum.Font.Gotham,
					PlaceholderText = "Nhập tên Profile mới để lưu...",
					PlaceholderColor3 = props.theme.TextMuted,
					Text = customProfileInput,
					TextSize = 12,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
					[Change.Text] = function(box: TextBox)
						setCustomProfileInput(box.Text)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
					createElement("UIStroke", {
						Color = props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				),
				createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(118, 30),
					BackgroundTransparency = 1,
				},
					createElement(ActionButton, {
						text = "Lưu Profile Mới",
						variant = "Primary",
						size = UDim2.fromScale(1, 1),
						theme = props.theme,
						onClick = handleSaveCustomProfile,
					})
				)
			),
			createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 5,
			}, createElement(Fragment, nil, profileRows)),
			createElement(SectionHeader, {
				title = "Export / Import JSON Box",
				theme = props.theme,
				layoutOrder = 6,
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				LayoutOrder = 7,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 8),
				}),
				createElement(ActionButton, {
					text = "Export JSON Box",
					variant = "Primary",
					size = UDim2.fromOffset(140, 32),
					layoutOrder = 1,
					theme = props.theme,
					onClick = handleExportCopyJson,
				}),
				createElement(ActionButton, {
					text = if showJsonBox then "Ẩn Hộp JSON" else "Mở Hộp Import JSON",
					variant = "Secondary",
					size = UDim2.fromOffset(146, 32),
					layoutOrder = 2,
					theme = props.theme,
					onClick = function()
						if not showJsonBox and jsonBuffer == "" then
							local ok, encoded = props.configManager:ExportJSON(props.config)
							if ok then
								setJsonBuffer(encoded)
							end
						end
						setShowJsonBox(function(prev)
							return not prev
						end)
					end,
				})
			),
			if showJsonBox
				then createElement("Frame", {
					key = "json_box_container",
					Size = UDim2.new(1, 0, 0, 134),
					BackgroundColor3 = props.theme.BgCard,
					BackgroundTransparency = 0.08,
					BorderSizePixel = 0,
					LayoutOrder = 8,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
					createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 1,
						Transparency = 0.45,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					createElement("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
					}),
					createElement("TextBox", {
						ref = jsonBoxRef,
						Size = UDim2.new(1, 0, 1, -36),
						BackgroundColor3 = props.theme.BgInput,
						BorderSizePixel = 0,
						Font = Enum.Font.Code,
						MultiLine = true,
						TextWrapped = true,
						ClearTextOnFocus = false,
						PlaceholderText = "Chuỗi JSON cấu hình sẽ xuất hiện tại đây...",
						PlaceholderColor3 = props.theme.TextMuted,
						Text = jsonBuffer,
						TextSize = 10,
						TextColor3 = props.theme.TextSecondary,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						[Change.Text] = function(box: TextBox)
							setJsonBuffer(box.Text)
						end,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
						createElement("UIPadding", {
							PaddingTop = UDim.new(0, 6),
							PaddingBottom = UDim.new(0, 6),
							PaddingLeft = UDim.new(0, 8),
							PaddingRight = UDim.new(0, 8),
						})
					),
					createElement("Frame", {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 0, 1, 0),
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundTransparency = 1,
					},
						createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Right,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 6),
						}),
						createElement(ActionButton, {
							text = "Chọn tất cả (Ctrl+C)",
							variant = "Secondary",
							size = UDim2.fromOffset(136, 26),
							layoutOrder = 1,
							theme = props.theme,
							onClick = function()
								local box = jsonBoxRef.current
								if box ~= nil then
									box:CaptureFocus()
									box.SelectionStart = 1
									box.CursorPosition = #box.Text + 1
								end
							end,
						}),
						createElement(ActionButton, {
							text = "Áp dụng JSON",
							variant = "Primary",
							size = UDim2.fromOffset(112, 26),
							layoutOrder = 2,
							theme = props.theme,
							onClick = handleImportJson,
						})
					)
				)
				else nil
		)
	end

	-- Sidebar bên trái: Logo CYBER X v4.0 PRO + Search Bar đa Tab + 5 Tab Buttons
	local function Sidebar(props: {
		activeTab: TabId,
		onSelectTab: (tab: TabId) -> (),
		searchQuery: string,
		onSearchChanged: (query: string) -> (),
		tabBadges: { [string]: string? },
		theme: ThemePalette,
	}): ReactElement
		local tabButtons: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 5),
			}),
		}

		for idx, tab in ipairs(TAB_LIST) do
			local isSelected = props.activeTab == tab.id and props.searchQuery == ""
			local badgeText = props.tabBadges[tab.id]

			table_insert(tabButtons, createElement("TextButton", {
				key = "tab_" .. tab.id,
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundColor3 = if isSelected then props.theme.AccentSoft else props.theme.BgSurface,
				BackgroundTransparency = if isSelected then 0.15 else 0.75,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = idx,
				[Event.Activated] = function()
					if props.searchQuery ~= "" then
						props.onSearchChanged("")
					end
					props.onSelectTab(tab.id)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				if isSelected
					then createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 1,
						Transparency = 0.45,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
					else nil,
				if isSelected
					then createElement("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 3, 0.5, 0),
						Size = UDim2.fromOffset(3, 18),
						BackgroundColor3 = props.theme.Accent,
						BorderSizePixel = 0,
					},
						createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
					)
					else nil,
				createElement("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 11, 0.5, 0),
					Size = UDim2.fromOffset(18, 18),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = tab.icon,
					TextSize = 13,
					TextColor3 = if isSelected then props.theme.AccentHover else props.theme.TextMuted,
				}),
				createElement("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 32, 0.5, 0),
					Size = UDim2.new(1, -72, 0, 18),
					BackgroundTransparency = 1,
					Font = if isSelected then Enum.Font.GothamBold else Enum.Font.GothamMedium,
					Text = tab.label,
					TextSize = 11,
					TextColor3 = if isSelected then props.theme.TextPrimary else props.theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				if badgeText ~= nil
					then createElement("Frame", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -6, 0.5, 0),
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(0, 16),
						BackgroundColor3 = if isSelected then props.theme.Accent else props.theme.BgCard,
						BackgroundTransparency = if isSelected then 0.2 else 0.1,
						BorderSizePixel = 0,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
						createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 5),
							PaddingRight = UDim.new(0, 5),
						}),
						createElement("TextLabel", {
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.Code,
							Text = badgeText,
							TextSize = 9,
							TextColor3 = if isSelected then Color3.new(1, 1, 1) else props.theme.TextSecondary,
						})
					)
					else nil
			))
		end

		return createElement("Frame", {
			Size = UDim2.new(0, 192, 1, 0),
			BackgroundColor3 = props.theme.BgSidebar,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
		},
			createElement("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 10, 0, -12),
				Size = UDim2.new(0, 1, 1, 22),
				BackgroundColor3 = props.theme.BorderSubtle,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundTransparency = 1,
			},
				createElement("Frame", {
					Position = UDim2.fromOffset(2, 4),
					Size = UDim2.fromOffset(32, 32),
					BackgroundColor3 = props.theme.Accent,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
					createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, props.theme.AccentHover),
							ColorSequenceKeypoint.new(1, props.theme.Accent),
						}),
						Rotation = 45,
					}),
					createElement("TextLabel", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBlack,
						Text = "CX",
						TextSize = 14,
						TextColor3 = Color3.new(1, 1, 1),
					})
				),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(42, 3),
					Size = UDim2.new(1, -42, 0, 18),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBlack,
					Text = "CYBER X",
					TextSize = 15,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				createElement("Frame", {
					Position = UDim2.fromOffset(42, 22),
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 15),
					BackgroundColor3 = props.theme.AccentSoft,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
					createElement("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }),
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "v4.0 ULTRA PRO",
						TextSize = 9,
						TextColor3 = props.theme.AccentHover,
					})
				)
			),
			createElement("Frame", {
				Position = UDim2.fromOffset(0, 54),
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = if props.searchQuery ~= "" then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = 1,
					Transparency = if props.searchQuery ~= "" then 0.25 else 0.3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(0, 16, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "⌕",
					TextSize = 13,
					TextColor3 = if props.searchQuery ~= "" then props.theme.AccentHover else props.theme.TextMuted,
				}),
				createElement("TextBox", {
					Position = UDim2.fromOffset(26, 0),
					Size = UDim2.new(1, -48, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					PlaceholderText = "Tìm tính năng...",
					PlaceholderColor3 = props.theme.TextMuted,
					Text = props.searchQuery,
					TextSize = 11,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
					[Change.Text] = function(box: TextBox)
						props.onSearchChanged(box.Text)
					end,
				}),
				if props.searchQuery ~= ""
					then createElement("TextButton", {
						key = "search_clear_btn",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -5, 0.5, 0),
						Size = UDim2.fromOffset(18, 18),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = "✕",
						TextSize = 10,
						TextColor3 = props.theme.TextMuted,
						[Event.Activated] = function()
							props.onSearchChanged("")
						end,
					})
					else nil
			),
			createElement("ScrollingFrame", {
				Position = UDim2.fromOffset(0, 94),
				Size = UDim2.new(1, 0, 1, -132),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromOffset(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = props.theme.Accent,
			}, createElement(Fragment, nil, tabButtons)),
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = props.theme.BgCard,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
				createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.fromOffset(8, 8),
					BackgroundColor3 = props.theme.Success,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(14, 0),
					Size = UDim2.new(1, -14, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = LocalPlayer.Name,
					TextSize = 11,
					TextColor3 = props.theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			)
		)
	end

	-- Top Header: Tên Tab + Telemetry Real-time + Đổi Theme nhanh + Thu gọn / Đóng
	local function TopHeader(props: {
		title: string,
		subtitle: string,
		showTelemetry: boolean,
		fpsRef: RefObject<TextLabel?>,
		msRef: RefObject<TextLabel?>,
		pingRef: RefObject<TextLabel?>,
		memRef: RefObject<TextLabel?>,
		isMinimized: boolean,
		onToggleMinimize: () -> (),
		onCloseMenu: () -> (),
		onCycleTheme: () -> (),
		onDragStart: (input: InputObject) -> (),
		theme: ThemePalette,
	}): ReactElement
		local headerRef = useRef(nil :: Frame?)

		return createElement("Frame", {
			ref = headerRef,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = props.theme.BgSurface,
			BackgroundTransparency = 0.14,
			BorderSizePixel = 0,
			Active = true,
			[Event.InputBegan] = function(_rbx: Instance, input: InputObject)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					local hdr = headerRef.current
					if hdr ~= nil and input.Position.X >= (hdr.AbsolutePosition.X + hdr.AbsoluteSize.X - 106) then
						return
					end
					props.onDragStart(input)
				end
			end,
		},
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = props.theme.BorderSubtle,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 10),
			}),
			createElement("Frame", {
				Size = UDim2.new(0, 152, 1, 0),
				BackgroundTransparency = 1,
			},
				createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 7),
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = props.title,
					TextSize = 14,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 26),
					Size = UDim2.new(1, 0, 0, 13),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = props.subtitle,
					TextSize = 10,
					TextColor3 = props.theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 30),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
				if props.showTelemetry
					then createElement("Frame", {
						key = "telemetry_pill",
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(0, 26),
						BackgroundColor3 = props.theme.BgInput,
						BackgroundTransparency = 0.1,
						BorderSizePixel = 0,
						LayoutOrder = 1,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
						createElement("UIStroke", {
							Color = props.theme.BorderSubtle,
							Thickness = 1,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						}),
						createElement("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
						createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 5),
						}),
						createElement("TextLabel", {
							ref = props.fpsRef,
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.Code,
							Text = "60 FPS",
							TextSize = 10,
							TextColor3 = props.theme.Success,
							LayoutOrder = 1,
						}),
						createElement("TextLabel", {
							ref = props.msRef,
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.Code,
							Text = "16.7ms",
							TextSize = 10,
							TextColor3 = props.theme.TextSecondary,
							LayoutOrder = 2,
						}),
						createElement("TextLabel", {
							ref = props.pingRef,
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.Code,
							Text = "0ms",
							TextSize = 10,
							TextColor3 = props.theme.TextSecondary,
							LayoutOrder = 3,
						}),
						createElement("TextLabel", {
							ref = props.memRef,
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.new(0, 0, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.Code,
							Text = "0MB",
							TextSize = 10,
							TextColor3 = props.theme.TextMuted,
							LayoutOrder = 4,
						})
					)
					else nil,
				createElement("TextButton", {
					Size = UDim2.fromOffset(28, 26),
					BackgroundColor3 = props.theme.BgCard,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
					LayoutOrder = 2,
					[Event.Activated] = function()
						props.onCycleTheme()
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 1,
						Transparency = 0.35,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					createElement("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(12, 12),
						BackgroundColor3 = props.theme.Accent,
						BorderSizePixel = 0,
					},
						createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
					)
				),
				createElement("TextButton", {
					Size = UDim2.fromOffset(26, 26),
					BackgroundColor3 = props.theme.BgCard,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = if props.isMinimized then "+" else "—",
					TextSize = 12,
					TextColor3 = props.theme.TextSecondary,
					LayoutOrder = 3,
					[Event.Activated] = function()
						props.onToggleMinimize()
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIStroke", {
						Color = props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				),
				createElement("TextButton", {
					Size = UDim2.fromOffset(26, 26),
					BackgroundColor3 = props.theme.BgCard,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = "✕",
					TextSize = 11,
					TextColor3 = props.theme.Danger,
					LayoutOrder = 4,
					[Event.Activated] = function()
						props.onCloseMenu()
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIStroke", {
						Color = props.theme.Danger,
						Thickness = 1,
						Transparency = 0.45,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
			)
		)
	end

	-- ========================================================================
	-- ỨNG DỤNG CHÍNH: CYBER X ENGINE MENU v4.0.0 ULTRA PRO
	-- ========================================================================

	local function CyberXEngineApp(appProps: {
		coreEngine: CoreEngine,
		combatEngine: CombatEngine,
		telemetryEngine: TelemetryEngine,
	}): ReactElement
		local config, setConfig = useState(function(): EngineConfig
			return Core.CloneConfig(appProps.coreEngine.ConfigManager:GetConfig())
		end)
		local activeTab, setActiveTab = useState("Combat" :: TabId)
		local searchQuery, setSearchQuery = useState("")
		local isMinimized, setIsMinimized = useState(false)
		local isVisible, setIsVisible = useState(true)
		local toasts, setToasts = useState({} :: { ToastItem })

		local aimbotKeyActive, setAimbotKeyActive = useState(false)

		local mainWindowRef = useRef(nil :: Frame?)
		local rainbowGradientRef = useRef(nil :: UIGradient?)
		local fpsLabelRef = useRef(nil :: TextLabel?)
		local msLabelRef = useRef(nil :: TextLabel?)
		local pingLabelRef = useRef(nil :: TextLabel?)
		local memLabelRef = useRef(nil :: TextLabel?)

		local dragStateRef = useRef({
			dragging = false,
			startInputPos = Vector2.zero,
			startWindowPos = Vector2.zero,
		})
		local configDraftRef = useRef({
			selectedProfile = appProps.coreEngine.ConfigManager:GetActiveProfileName(),
			customProfileInput = "MyCyberProfile",
			jsonBuffer = "",
			showJsonBox = false,
		} :: ConfigTabDraft)
		local toastSeqRef = useRef(0)

		local theme = Core.THEME_PRESETS[config.Theme] or Core.THEME_PRESETS.FluentViolet

		local runtimeRef = useRef({
			config = config,
			isVisible = isVisible,
			isMinimized = isMinimized,
		})
		runtimeRef.current.config = config
		runtimeRef.current.isVisible = isVisible
		runtimeRef.current.isMinimized = isMinimized

		local pushToast = useCallback(function(title: string, message: string, kind: ToastKind)
			toastSeqRef.current += 1
			local newId = "toast_" .. tostring(toastSeqRef.current) .. "_" .. tostring(math_floor(os_clock() * 1000))
			local newItem: ToastItem = {
				id = newId,
				title = title,
				message = message,
				kind = kind,
				duration = 3.8,
			}
			setToasts(function(prev: { ToastItem }): { ToastItem }
				local nextList: { ToastItem } = {}
				local startIdx = math_max(1, #prev - 2)
				for i = startIdx, #prev do
					table_insert(nextList, prev[i])
				end
				table_insert(nextList, newItem)
				return nextList
			end)
		end, {})

		local dismissToast = useCallback(function(toastId: string)
			setToasts(function(prev: { ToastItem }): { ToastItem }
				local nextList: { ToastItem } = {}
				for _, item in ipairs(prev) do
					if item.id ~= toastId then
						table_insert(nextList, item)
					end
				end
				return nextList
			end)
		end, {})

		-- Đồng bộ cấu hình mới xuống toàn bộ CoreEngine, CombatEngine & TelemetryEngine
		useEffect(function()
			local currentTheme = Core.THEME_PRESETS[config.Theme] or Core.THEME_PRESETS.FluentViolet
			appProps.coreEngine.ConfigManager:ApplyConfig(config)
			appProps.combatEngine:SyncFromEngineConfig(config, currentTheme)
			appProps.telemetryEngine:SyncFromEngineConfig(config, currentTheme)
			return nil
		end, { config })

		-- Lắng nghe trạng thái Aimbot & AutoParry từ CombatEngine để phản hồi UI
		useEffect(function()
			appProps.combatEngine.OnStateChanged = function(state: CombatState)
				setAimbotKeyActive(state.IsAiming)
				appProps.telemetryEngine:SetExternalLockedCharacter(
					if state.LockedTarget ~= nil then state.LockedTarget.Character else nil
				)
			end
			appProps.combatEngine.OnParryTriggered = function(projectile: BasePart, tti: number)
				pushToast(
					"Auto Parry Kích Hoạt",
					string_format("Đã đỡ '%s' (TTI: %.2fs).", projectile.Name, math_max(tti, 0)),
					"Info"
				)
			end
			return function()
				appProps.combatEngine.OnStateChanged = nil
				appProps.combatEngine.OnParryTriggered = nil
			end
		end, { pushToast })

		-- Thông báo khởi động hệ thống
		useEffect(function()
			pushToast(
				"CYBER X v4.0.0 ULTRA PRO",
				"Sẵn sàng chiến đấu! Nhấn " .. Core.FormatKeyDisplay(config.MenuToggleKeybind.Key) .. " để ẩn/hiện.",
				"Success"
			)
			return nil
		end, {})

		local updateConfigField = useCallback(function(key: string, val: any)
			setConfig(function(prev: EngineConfig): EngineConfig
				local nextCfg = Core.CloneConfig(prev) :: { [string]: any }
				nextCfg[key] = val
				return nextCfg :: EngineConfig
			end)
		end, {})

		local cycleTheme = useCallback(function()
			local currentId = runtimeRef.current.config.Theme
			local nextIdx = 1
			for i, id in ipairs(Core.THEME_ORDER) do
				if id == currentId then
					nextIdx = (i % #Core.THEME_ORDER) + 1
					break
				end
			end
			local nextId = Core.THEME_ORDER[nextIdx]
			updateConfigField("Theme", nextId)
			pushToast("Đã đổi Theme", "Chuyển sang chủ đề " .. Core.THEME_PRESETS[nextId].Name .. ".", "Info")
		end, { updateConfigField, pushToast })

		useEffect(function()
			local win = mainWindowRef.current
			if win ~= nil then
				local targetSize = if isMinimized then UDim2.fromOffset(660, 48) else UDim2.fromOffset(660, 440)
				playTween(win, TWEEN_WINDOW, { Size = targetSize })
			end
			return nil
		end, { isMinimized })

		local handleDragStart = useCallback(function(input: InputObject)
			local win = mainWindowRef.current
			if win == nil then
				return
			end
			local absPos = win.AbsolutePosition
			win.AnchorPoint = Vector2.zero
			win.Position = UDim2.fromOffset(absPos.X, absPos.Y)

			dragStateRef.current.dragging = true
			dragStateRef.current.startInputPos = Vector2.new(input.Position.X, input.Position.Y)
			dragStateRef.current.startWindowPos = absPos
		end, {})

		useEffect(function()
			local connChanged = UserInputService.InputChanged:Connect(function(input: InputObject)
				if not dragStateRef.current.dragging then
					return
				end
				if input.UserInputType ~= Enum.UserInputType.MouseMovement
					and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				local win = mainWindowRef.current
				if win == nil then
					return
				end
				local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStateRef.current.startInputPos
				local cam = Workspace.CurrentCamera
				local viewport = if cam ~= nil then cam.ViewportSize else Vector2.new(1280, 720)
				local topInset, _ = GuiService:GetGuiInset()
				local minY = topInset.Y + 6
				local maxX = math_max(12, viewport.X - win.AbsoluteSize.X - 12)
				local maxY = math_max(minY, viewport.Y - win.AbsoluteSize.Y - 12)
				local clampedX = math_clamp(dragStateRef.current.startWindowPos.X + delta.X, 12, maxX)
				local clampedY = math_clamp(dragStateRef.current.startWindowPos.Y + delta.Y, minY, maxY)
				win.Position = UDim2.fromOffset(clampedX, clampedY)
			end)

			local connEnded = UserInputService.InputEnded:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragStateRef.current.dragging = false
				end
			end)

			local connFocusLost = UserInputService.WindowFocusReleased:Connect(function()
				dragStateRef.current.dragging = false
			end)

			return function()
				connChanged:Disconnect()
				connEnded:Disconnect()
				connFocusLost:Disconnect()
			end
		end, {})

		-- Vòng lặp RenderStepped UI GC-Free: xoay viền cầu vồng, đồng bộ mục tiêu khóa & Telemetry Header
		useEffect(function()
			local accumTime = 0.0
			local rainbowAngle = 0.0

			local renderConn = RunService.RenderStepped:Connect(function(dt: number)
				local rt = runtimeRef.current
				local cfg = rt.config

				-- Đồng bộ mục tiêu khóa từ CombatEngine sang TelemetryEngine
				appProps.telemetryEngine:SetExternalLockedCharacter(appProps.combatEngine:GetLockedCharacter())

				if rt.isVisible and cfg.RainbowBorderEnabled then
					local grad = rainbowGradientRef.current
					if grad ~= nil then
						rainbowAngle = (rainbowAngle + dt * cfg.RainbowSpeed) % 360
						grad.Rotation = rainbowAngle
					end
				end

				accumTime += dt
				if accumTime >= 0.4 then
					accumTime = 0.0
					if rt.isVisible and cfg.ShowTelemetryHud then
						local metrics = appProps.coreEngine.PerformanceMonitor:GetMetrics()
						local fps = math_floor(metrics.FPS + 0.5)
						local palette = Core.THEME_PRESETS[cfg.Theme] or Core.THEME_PRESETS.FluentViolet

						local fpsLbl = fpsLabelRef.current
						local msLbl = msLabelRef.current
						local pingLbl = pingLabelRef.current
						local memLbl = memLabelRef.current

						if fpsLbl ~= nil then
							fpsLbl.Text = string_format("%d FPS", fps)
							if fps >= 55 then
								fpsLbl.TextColor3 = palette.Success
							elseif fps >= 30 then
								fpsLbl.TextColor3 = palette.Warning
							else
								fpsLbl.TextColor3 = palette.Danger
							end
						end
						if msLbl ~= nil then
							msLbl.Text = string_format("%.1fms", metrics.FrameLatencyMs)
						end
						if pingLbl ~= nil then
							pingLbl.Text = string_format("%dms", math_floor(metrics.PingMs + 0.5))
						end
						if memLbl ~= nil then
							local memVal = if metrics.TotalMemoryMB > 0 then metrics.TotalMemoryMB else math_floor(metrics.MemoryMB + 0.5)
							memLbl.Text = string_format("%dMB", memVal)
						end
					end
				end
			end)

			return function()
				renderConn:Disconnect()
			end
		end, {})

		-- Phím tắt toàn cục cho Menu Toggle & ESP Toggle/Hold
		useEffect(function()
			local connBegan = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
				if appProps.coreEngine.IsCapturingKeybind then
					return
				end
				if UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				local cfg = runtimeRef.current.config

				if Core.DoesInputMatchKey(input, cfg.MenuToggleKeybind.Key) then
					setIsVisible(function(prev)
						return not prev
					end)
					return
				end

				if gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
					return
				end

				if Core.DoesInputMatchKey(input, cfg.EspKeybind.Key) then
					if cfg.EspKeybind.Mode == "Hold" then
						updateConfigField("EspEnabled", true)
					else
						local nextEsp = not cfg.EspEnabled
						updateConfigField("EspEnabled", nextEsp)
					end
				end
			end)

			local connEnded = UserInputService.InputEnded:Connect(function(input: InputObject)
				local cfg = runtimeRef.current.config
				if cfg.EspKeybind.Mode == "Hold" and Core.DoesInputMatchKey(input, cfg.EspKeybind.Key) then
					updateConfigField("EspEnabled", false)
				end
			end)

			return function()
				connBegan:Disconnect()
				connEnded:Disconnect()
			end
		end, { updateConfigField })

		-- Tính toán Badge động hiển thị số tính năng đang bật trên 5 Tab
		local tabBadges = useMemo(function(): { [string]: string? }
			local combatCount = (if config.TargetLockEnabled then 1 else 0)
				+ (if config.PredictionEnabled then 1 else 0)
				+ (if config.GravityDropEnabled then 1 else 0)
				+ (if config.WallCheck then 1 else 0)
			local visualsCount = (if config.EspEnabled then 1 else 0)
				+ (if config.CornerBoxEnabled then 1 else 0)
				+ (if config.ChamsEnabled then 1 else 0)
				+ (if config.TracerEnabled then 1 else 0)
			local defenseCount = (if config.HitboxExpanderEnabled then 1 else 0)
				+ (if config.AutoParryEnabled then 1 else 0)
				+ (if config.AutoDodgeEnabled then 1 else 0)
				+ (if config.PingCompensationEnabled then 1 else 0)

			return {
				Combat = if combatCount > 0 then tostring(combatCount) .. " ON" else "PRO",
				Visuals = if visualsCount > 0 then tostring(visualsCount) .. " ON" else nil,
				Defense = if defenseCount > 0 then tostring(defenseCount) .. " ON" else nil,
				Config = "JSON",
				Settings = "4",
			}
		end, {
			config.TargetLockEnabled,
			config.PredictionEnabled,
			config.GravityDropEnabled,
			config.WallCheck,
			config.EspEnabled,
			config.CornerBoxEnabled,
			config.ChamsEnabled,
			config.TracerEnabled,
			config.HitboxExpanderEnabled,
			config.AutoParryEnabled,
			config.AutoDodgeEnabled,
			config.PingCompensationEnabled,
		})

		local handleKeybindListening = useCallback(function(listening: boolean)
			appProps.coreEngine.IsCapturingKeybind = listening
		end, {})

		local function renderFeatureItem(def: FeatureDef, showTabBadge: boolean, layoutOrder: number): ReactElement
			local cfgTable = config :: { [string]: any }
			local tabTag = if showTabBadge then string.upper(def.tabId) else nil

			if def.kind == "Toggle" then
				return createElement(ToggleSwitch, {
					key = def.id,
					label = def.label,
					description = def.description,
					value = cfgTable[def.configKey] == true,
					badge = def.badge,
					tabTag = tabTag,
					theme = theme,
					layoutOrder = layoutOrder,
					onChanged = function(newVal: boolean)
						updateConfigField(def.configKey, newVal)
					end,
				})
			elseif def.kind == "Slider" then
				return createElement(ProSlider, {
					key = def.id,
					label = def.label,
					description = def.description,
					value = cfgTable[def.configKey] :: number,
					min = def.min or 0,
					max = def.max or 100,
					step = def.step or 1,
					decimals = def.decimals or 0,
					suffix = def.suffix or "",
					tabTag = tabTag,
					theme = theme,
					layoutOrder = layoutOrder,
					onChanged = function(newVal: number)
						updateConfigField(def.configKey, newVal)
					end,
				})
			elseif def.kind == "Dropdown" then
				local currentVal = cfgTable[def.configKey] :: string
				if def.configKey == "Theme" then
					currentVal = theme.Name
				end
				return createElement(Dropdown, {
					key = def.id,
					label = def.label,
					description = def.description,
					options = def.options or {},
					value = currentVal,
					badge = def.badge,
					tabTag = tabTag,
					theme = theme,
					layoutOrder = layoutOrder,
					onChanged = function(selected: string)
						if def.configKey == "Theme" then
							local nextId = Core.THEME_NAME_TO_ID[selected] or "FluentViolet"
							updateConfigField("Theme", nextId)
							pushToast("Đã đổi Theme", "Áp dụng bộ màu " .. selected .. " thành công.", "Info")
						else
							updateConfigField(def.configKey, selected)
						end
					end,
				})
			else
				local kb = cfgTable[def.configKey] :: KeybindConfig
				local isActiveFlag = false
				if def.configKey == "AimKeybind" then
					isActiveFlag = aimbotKeyActive
				elseif def.configKey == "EspKeybind" then
					isActiveFlag = config.EspEnabled
				end

				return createElement(KeybindPicker, {
					key = def.id,
					label = def.label,
					description = def.description,
					keyName = kb.Key,
					mode = kb.Mode,
					isActive = isActiveFlag,
					tabTag = tabTag,
					theme = theme,
					layoutOrder = layoutOrder,
					onListeningChanged = handleKeybindListening,
					onKeyChanged = function(newKey: string)
						updateConfigField(def.configKey, { Key = newKey, Mode = kb.Mode })
						pushToast("Cập nhật Keybind", def.label .. " -> " .. Core.FormatKeyDisplay(newKey), "Success")
					end,
					onModeChanged = function(newMode: KeybindMode)
						updateConfigField(def.configKey, { Key = kb.Key, Mode = newMode })
					end,
				})
			end
		end

		local trimmedSearch = string_lower(string_gsub(searchQuery, "^%s*(.-)%s*$", "%1"))
		local isSearching = trimmedSearch ~= ""

		local contentChildren: { ReactElement } = {
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			createElement("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
		}

		local orderCursor = 0
		local function nextOrder(): number
			orderCursor += 1
			return orderCursor
		end

		if isSearching then
			local matchCount = 0
			for _, def in ipairs(FEATURE_CATALOG) do
				local haystack = string_lower(def.label .. " " .. def.description .. " " .. def.keywords .. " " .. def.tabId)
				if string_find(haystack, trimmedSearch, 1, true) ~= nil then
					matchCount += 1
					table_insert(contentChildren, renderFeatureItem(def, true, nextOrder()))
				end
			end

			-- Nếu từ khóa khớp với Profiles / JSON Config, hiển thị thẻ chuyển nhanh tới Tab 4
			local configHaystack = "profile default legit rage save load reset export import json config"
			if string_find(configHaystack, trimmedSearch, 1, true) ~= nil then
				matchCount += 1
				table_insert(contentChildren, createElement("Frame", {
					key = "search_jump_config",
					Size = UDim2.new(1, 0, 0, 56),
					BackgroundColor3 = theme.BgCard,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					LayoutOrder = nextOrder(),
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
					createElement("UIStroke", {
						Color = theme.Accent,
						Thickness = 1,
						Transparency = 0.45,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					createElement("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
					createElement("Frame", {
						Size = UDim2.new(1, -138, 1, 0),
						BackgroundTransparency = 1,
					},
						createElement("TextLabel", {
							Position = UDim2.fromOffset(0, 10),
							Size = UDim2.new(1, 0, 0, 18),
							BackgroundTransparency = 1,
							Font = Enum.Font.GothamBold,
							Text = "Profiles & Config (Default / Legit / Rage / JSON)",
							TextSize = 12,
							TextColor3 = theme.TextPrimary,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
						}),
						createElement("TextLabel", {
							Position = UDim2.fromOffset(0, 29),
							Size = UDim2.new(1, 0, 0, 14),
							BackgroundTransparency = 1,
							Font = Enum.Font.Gotham,
							Text = "Nhấn để mở trình quản lý Save / Load / Reset / Export JSON.",
							TextSize = 11,
							TextColor3 = theme.TextMuted,
							TextXAlignment = Enum.TextXAlignment.Left,
						})
					),
					createElement("Frame", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						Size = UDim2.fromOffset(128, 30),
						BackgroundTransparency = 1,
					},
						createElement(ActionButton, {
							text = "Mở Tab Config",
							variant = "Primary",
							size = UDim2.fromScale(1, 1),
							theme = theme,
							onClick = function()
								setSearchQuery("")
								setActiveTab("Config")
							end,
						})
					)
				))
			end

			if matchCount == 0 then
				table_insert(contentChildren, createElement("Frame", {
					key = "search_empty_state",
					Size = UDim2.new(1, 0, 0, 110),
					BackgroundColor3 = theme.BgCard,
					BackgroundTransparency = 0.2,
					BorderSizePixel = 0,
					LayoutOrder = nextOrder(),
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
					createElement("TextLabel", {
						Position = UDim2.fromOffset(0, 28),
						Size = UDim2.new(1, 0, 0, 22),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = "Không tìm thấy tính năng phù hợp",
						TextSize = 13,
						TextColor3 = theme.TextPrimary,
					}),
					createElement("TextLabel", {
						Position = UDim2.fromOffset(0, 52),
						Size = UDim2.new(1, 0, 0, 18),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = "Thử từ khóa: fov, smooth, hitbox, parry, chams, theme, json...",
						TextSize = 11,
						TextColor3 = theme.TextMuted,
					})
				))
			end
		elseif activeTab == "Config" then
			table_insert(contentChildren, createElement(ConfigProfileManager, {
				key = "config_manager_root",
				config = config,
				configManager = appProps.coreEngine.ConfigManager,
				draftState = configDraftRef.current,
				theme = theme,
				onNotify = pushToast,
				onLoadConfig = function(nextCfg: EngineConfig)
					setConfig(Core.CloneConfig(nextCfg))
				end,
				onResetConfig = function()
					local resetCfg = appProps.coreEngine.ConfigManager:ResetDefault()
					setConfig(resetCfg)
				end,
			}))
		else
			local lastSection = ""
			for _, def in ipairs(FEATURE_CATALOG) do
				if def.tabId == activeTab then
					if def.section ~= lastSection then
						lastSection = def.section
						table_insert(contentChildren, createElement(SectionHeader, {
							key = "sec_" .. activeTab .. "_" .. def.section,
							title = def.section,
							theme = theme,
							layoutOrder = nextOrder(),
						}))
					end
					table_insert(contentChildren, renderFeatureItem(def, false, nextOrder()))
				end
			end

			-- Ở Tab 5 (Settings & Theme), thêm hàng chọn nhanh 4 Theme & thử NotificationToast
			if activeTab == "Settings" then
				table_insert(contentChildren, createElement(SectionHeader, {
					key = "sec_quick_theme_test",
					title = "Chọn Nhanh 4 Theme Presets & Thử Hệ Thống Toast",
					theme = theme,
					layoutOrder = nextOrder(),
				}))

				local themeRowButtons: { ReactElement } = {
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 6),
					}),
				}
				for tIdx, tId in ipairs(Core.THEME_ORDER) do
					local preset = Core.THEME_PRESETS[tId]
					local isCur = config.Theme == tId
					table_insert(themeRowButtons, createElement("TextButton", {
						key = "qtheme_" .. tId,
						Size = UDim2.new(0.25, -4, 0, 32),
						BackgroundColor3 = if isCur then preset.AccentSoft else theme.BgCard,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Text = "",
						LayoutOrder = tIdx,
						[Event.Activated] = function()
							updateConfigField("Theme", tId)
							pushToast("Theme Preset", "Đã kích hoạt bộ màu " .. preset.Name .. ".", "Success")
						end,
					},
						createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
						createElement("UIStroke", {
							Color = if isCur then preset.Accent else theme.BorderSubtle,
							Thickness = if isCur then 1.5 else 1,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						}),
						createElement("Frame", {
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 8, 0.5, 0),
							Size = UDim2.fromOffset(10, 10),
							BackgroundColor3 = preset.Accent,
							BorderSizePixel = 0,
						},
							createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
						),
						createElement("TextLabel", {
							Position = UDim2.fromOffset(23, 0),
							Size = UDim2.new(1, -26, 1, 0),
							BackgroundTransparency = 1,
							Font = if isCur then Enum.Font.GothamBold else Enum.Font.GothamMedium,
							Text = preset.Name,
							TextSize = 10,
							TextColor3 = theme.TextPrimary,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
					))
				end

				table_insert(contentChildren, createElement("Frame", {
					key = "quick_theme_row",
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundTransparency = 1,
					LayoutOrder = nextOrder(),
				}, createElement(Fragment, nil, themeRowButtons)))

				table_insert(contentChildren, createElement("Frame", {
					key = "toast_test_row",
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundTransparency = 1,
					LayoutOrder = nextOrder(),
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
					}),
					createElement(ActionButton, {
						text = "Toast Success",
						variant = "Primary",
						size = UDim2.fromOffset(108, 30),
						layoutOrder = 1,
						theme = theme,
						onClick = function()
							pushToast("Thành công", "Toàn bộ 4 Engine CYBER X v4.0 đã đồng bộ mượt mà.", "Success")
						end,
					}),
					createElement(ActionButton, {
						text = "Toast Warning",
						variant = "Secondary",
						size = UDim2.fromOffset(108, 30),
						layoutOrder = 2,
						theme = theme,
						onClick = function()
							pushToast("Cảnh báo", "Hệ số Hitbox Scale lớn có thể dễ bị phát hiện.", "Warning")
						end,
					}),
					createElement(ActionButton, {
						text = "Toast Error",
						variant = "Danger",
						size = UDim2.fromOffset(100, 30),
						layoutOrder = 3,
						theme = theme,
						onClick = function()
							pushToast("Kiểm tra cảnh báo", "Mô phỏng thông báo lỗi từ NotificationCenter.", "Error")
						end,
					})
				))
			end
		end

		local currentHeaderTitle = "Combat & Aim"
		local currentHeaderSubtitle = ""
		if isSearching then
			currentHeaderTitle = "Tìm Kiếm Toàn Cục"
			currentHeaderSubtitle = "Đang lọc xuyên suốt 5 Tab cho: \"" .. searchQuery .. "\""
		else
			for _, meta in ipairs(TAB_LIST) do
				if meta.id == activeTab then
					currentHeaderTitle = meta.label
					currentHeaderSubtitle = meta.subtitle
					break
				end
			end
		end

		return createElement(Fragment, nil,
			createElement("Frame", {
				key = "main_window",
				ref = mainWindowRef,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(660, 440),
				BackgroundColor3 = theme.BgBase,
				BackgroundTransparency = config.AcrylicTransparency,
				BorderSizePixel = 0,
				Visible = isVisible,
				ClipsDescendants = true,
				ZIndex = 10,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				createElement("UIStroke", {
					Color = if config.RainbowBorderEnabled then Color3.new(1, 1, 1) else theme.Accent,
					Thickness = if config.RainbowBorderEnabled then 2 else 1.5,
					Transparency = if config.RainbowBorderEnabled then 0.08 else 0.3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				},
					if config.RainbowBorderEnabled
						then createElement("UIGradient", {
							key = "rainbow_grad",
							ref = rainbowGradientRef,
							Color = Core.RAINBOW_BORDER_SEQUENCE,
							Rotation = 0,
						})
						else nil
				),
				createElement("Frame", {
					key = "acrylic_sheen",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ZIndex = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
					createElement("UIGradient", {
						Color = ColorSequence.new(Color3.new(1, 1, 1), theme.Accent),
						Transparency = Core.ACRYLIC_SHEEN_SEQUENCE,
						Rotation = 135,
					})
				),
				if not isMinimized
					then createElement("Frame", {
						key = "sidebar_pane",
						Size = UDim2.new(0, 192, 1, 0),
						BackgroundTransparency = 1,
						ZIndex = 2,
					},
						createElement(Sidebar, {
							activeTab = activeTab,
							onSelectTab = setActiveTab,
							searchQuery = searchQuery,
							onSearchChanged = setSearchQuery,
							tabBadges = tabBadges,
							theme = theme,
						})
					)
					else nil,
				createElement("Frame", {
					key = "right_pane",
					Position = if isMinimized then UDim2.fromOffset(0, 0) else UDim2.fromOffset(192, 0),
					Size = if isMinimized then UDim2.fromScale(1, 1) else UDim2.new(1, -192, 1, 0),
					BackgroundTransparency = 1,
					ZIndex = 2,
				},
					createElement(TopHeader, {
						title = currentHeaderTitle,
						subtitle = currentHeaderSubtitle,
						showTelemetry = config.ShowTelemetryHud,
						fpsRef = fpsLabelRef,
						msRef = msLabelRef,
						pingRef = pingLabelRef,
						memRef = memLabelRef,
						isMinimized = isMinimized,
						onToggleMinimize = function()
							setIsMinimized(function(prev)
								return not prev
							end)
						end,
						onCloseMenu = function()
							setIsVisible(false)
							pushToast(
								"Đã ẩn CYBER X Menu",
								"Nhấn " .. Core.FormatKeyDisplay(config.MenuToggleKeybind.Key) .. " hoặc nút nổi góc trái dưới để mở lại.",
								"Info"
							)
						end,
						onCycleTheme = cycleTheme,
						onDragStart = handleDragStart,
						theme = theme,
					}),
					if not isMinimized
						then createElement("ScrollingFrame", {
							key = "body_scroll",
							Position = UDim2.fromOffset(0, 48),
							Size = UDim2.new(1, 0, 1, -48),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							CanvasSize = UDim2.fromOffset(0, 0),
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							ScrollBarThickness = 4,
							ScrollBarImageColor3 = theme.Accent,
							ScrollBarImageTransparency = 0.25,
							ScrollingDirection = Enum.ScrollingDirection.Y,
						}, createElement(Fragment, nil, contentChildren))
						else nil
				)
			),
			if not isVisible
				then createElement("TextButton", {
					key = "floating_reopen",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 18, 1, -18),
					Size = UDim2.fromOffset(154, 34),
					BackgroundColor3 = theme.BgBase,
					BackgroundTransparency = 0.08,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = "◈ CYBER X v4.0",
					TextSize = 12,
					TextColor3 = theme.TextPrimary,
					ZIndex = 40,
					[Event.Activated] = function()
						setIsVisible(true)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					createElement("UIStroke", {
						Color = theme.Accent,
						Thickness = 1.5,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
				else nil,
			createElement(NotificationCenter, {
				key = "notif_center",
				toasts = toasts,
				onDismiss = dismissToast,
				theme = theme,
			})
		)
	end

	-- ========================================================================
	-- HÀM KHỞI CHẠY & DỌN DẸP TOÀN HỆ THỐNG (SINGLE-FILE BOOTSTRAP)
	-- ========================================================================

	local function bootstrapCyberXMenu()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
		local guiName = "CyberXEngineMenuV4"

		local existingInPlayerGui = playerGui:FindFirstChild(guiName)
		if existingInPlayerGui ~= nil then
			existingInPlayerGui:Destroy()
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = guiName
		screenGui.ResetOnSpawn = false
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.IgnoreGuiInset = true
		screenGui.DisplayOrder = 100

		local mountedInCore = pcall(function()
			local coreGui = game:GetService("CoreGui")
			local oldCore = coreGui:FindFirstChild(guiName)
			if oldCore ~= nil then
				oldCore:Destroy()
			end
			screenGui.Parent = coreGui
		end)

		if not mountedInCore or screenGui.Parent == nil then
			screenGui.Parent = playerGui
		end

		-- Khởi tạo các phân hệ Engine lõi theo đúng thứ tự phụ thuộc
		local coreEngine = Core.CoreEngine.new(nil)
		local combatEngine = Combat.CombatEngine.new(coreEngine)
		local telemetryEngine = Telemetry.TelemetryEngine.new()

		local initialCfg = coreEngine.ConfigManager:GetConfig()
		local initialTheme = Core.THEME_PRESETS[initialCfg.Theme] or Core.THEME_PRESETS.FluentViolet
		combatEngine:SyncFromEngineConfig(initialCfg, initialTheme)
		telemetryEngine:SyncFromEngineConfig(initialCfg, initialTheme)

		coreEngine:Start()
		combatEngine:Start()
		telemetryEngine:Start()

		local mountHandle = React.mount(createElement(CyberXEngineApp, {
			coreEngine = coreEngine,
			combatEngine = combatEngine,
			telemetryEngine = telemetryEngine,
		}), screenGui)

		local tornDown = false
		local function teardownAll()
			if tornDown then
				return
			end
			tornDown = true
			pcall(function()
				mountHandle:unmount()
			end)
			combatEngine:Destroy()
			telemetryEngine:Destroy()
			coreEngine:Destroy()
		end

		screenGui.Destroying:Connect(teardownAll)
		local selfScript: Instance? = script
		if selfScript ~= nil then
			selfScript.Destroying:Connect(teardownAll)
		end
	end

	return {
		Bootstrap = bootstrapCyberXMenu,
	}
end)()

--==============================================================================
-- ĐIỂM VÀO CHÍNH (CHẠY NGAY KHI DÁN VÀO LOCALSCRIPT TRONG ROBLOX STUDIO)
--==============================================================================

UI.Bootstrap()

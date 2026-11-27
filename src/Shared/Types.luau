--!strict
--[=[
	Shared/Types.luau
	Định nghĩa toàn bộ kiểu dữ liệu --!strict dùng chung cho Cyber X Engine Menu v4.0.0.
]=]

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

return {}

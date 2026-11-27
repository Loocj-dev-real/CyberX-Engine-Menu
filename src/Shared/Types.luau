--!strict
-- Shared/Types.luau — Kiểu dữ liệu dùng chung cho toàn bộ Cyber X Engine.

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

return {}

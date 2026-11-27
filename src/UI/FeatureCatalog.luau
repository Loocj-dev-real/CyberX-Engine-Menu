--!strict
-- UI/FeatureCatalog.luau — Danh mục Tab & Control phục vụ render và tìm kiếm toàn cục.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared"):WaitForChild("Types"))

type TabId = Types.TabId

export type TabMeta = {
	id: TabId,
	label: string,
}

export type ControlDef = {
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

--!strict
-- Engine/Core.luau — Theme Presets, FastSignal, ConfigManager & PerformanceMonitor.

local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))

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

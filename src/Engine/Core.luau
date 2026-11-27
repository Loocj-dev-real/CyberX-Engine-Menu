--!strict
-- Engine/Core.luau — Theme Presets, FastSignal, ConfigManager & PerformanceMonitor.

local Players = game:GetService("Players")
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

--!strict
--[=[
	Engine/Core.luau
	Theme Presets, FastSignal, EventBus, ConfigManager & PerformanceMonitor.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")

local LocalPlayer: Player = (function(): Player
	local resolved = Players.LocalPlayer
	while resolved == nil do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		resolved = Players.LocalPlayer
	end
	return resolved :: Player
end)()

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

return Core

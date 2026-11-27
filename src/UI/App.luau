--!strict
--[=[
	UI/App.luau
	Thành phần gốc CyberXEngineApp và hàm Bootstrap khởi chạy toàn hệ thống.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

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


local EngineFolder = CyberXFolder:WaitForChild("Engine")
local MiniReact = require(EngineFolder:WaitForChild("MiniReact"))
local Core = require(EngineFolder:WaitForChild("Core"))
local Combat = require(EngineFolder:WaitForChild("Combat"))
local Telemetry = require(EngineFolder:WaitForChild("Telemetry"))
local React = MiniReact

local FeatureCatalog = require(script.Parent:WaitForChild("FeatureCatalog"))
local Components = require(script.Parent:WaitForChild("Components"))

local math_clamp = math.clamp
local math_floor = math.floor
local math_max = math.max
local string_format = string.format
local string_lower = string.lower
local string_find = string.find
local table_insert = table.insert
local task_delay = task.delay
local os_clock = os.clock
local ipairs = ipairs
local tostring = tostring
local pcall = pcall

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local useMemo = React.useMemo
local useCallback = React.useCallback
local Event = React.Event
local Fragment = React.Fragment

local TAB_LIST = FeatureCatalog.TAB_LIST
local FEATURE_CATALOG = FeatureCatalog.FEATURE_CATALOG

local TWEEN_WINDOW = Components.TWEEN_WINDOW
local playTween = Components.playTween
local SectionHeader = Components.SectionHeader
local ToggleSwitch = Components.ToggleSwitch
local ProSlider = Components.ProSlider
local Dropdown = Components.Dropdown
local KeybindPicker = Components.KeybindPicker
local NotificationCenter = Components.NotificationCenter
local ConfigProfileManager = Components.ConfigProfileManager
local Sidebar = Components.Sidebar
local TopHeader = Components.TopHeader
type ConfigTabDraft = Components.ConfigTabDraft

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

return {
	CyberXEngineApp = CyberXEngineApp,
	Bootstrap = bootstrapCyberXMenu,
}

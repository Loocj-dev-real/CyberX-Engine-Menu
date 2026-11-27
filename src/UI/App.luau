--!strict
-- UI/App.luau — Ứng dụng CyberXEngineApp & Bootstrap khởi chạy hệ thống.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CyberX = ReplicatedStorage:WaitForChild("CyberX")
local Shared = CyberX:WaitForChild("Shared")
local Engine = CyberX:WaitForChild("Engine")

local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))
local React = require(Engine:WaitForChild("MiniReact"))
local Core = require(Engine:WaitForChild("Core"))
local Combat = require(Engine:WaitForChild("Combat"))
local Telemetry = require(Engine:WaitForChild("Telemetry"))
local Movement = require(Engine:WaitForChild("Movement"))
local Catalog = require(script.Parent:WaitForChild("FeatureCatalog"))
local Components = require(script.Parent:WaitForChild("Components"))

type EngineConfig = Types.EngineConfig
type TabId = Types.TabId
type ToastItem = Types.ToastItem
type ToastKind = Types.ToastKind
type CombatEngine = Types.CombatEngine
type TelemetryEngine = Types.TelemetryEngine
type MovementEngine = Types.MovementEngine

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

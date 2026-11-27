--!strict
--[=[
	Engine/Telemetry.luau
	TelemetryEngine: Dynamic FOV Circle, Highlight Chams, 2D Corner Box, Health Bar & Tracers.
]=]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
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

return Telemetry

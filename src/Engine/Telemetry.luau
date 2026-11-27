--!strict
-- Engine/Telemetry.luau — Dynamic FOV, Highlight Chams, 2D Corner Box, HP Bar & Tracers.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))

type EngineConfig = Types.EngineConfig
type ThemePalette = Types.ThemePalette

local Telemetry = {}

local MAX_POOL = 48
local MAX_HIGHLIGHTS = 30

local function healthColor(ratio: number): Color3
	local r = math.clamp(ratio, 0, 1)
	if r >= 0.5 then
		local t = (r - 0.5) * 2
		return Color3.new(1 - 0.82 * t, 0.86 + 0.14 * t, 0.2 + 0.26 * t)
	end
	local t = r * 2
	return Color3.new(1, 0.22 + 0.64 * t, 0.22)
end

local function setLine(frame: Frame, x1: number, y1: number, x2: number, y2: number, thick: number, color: Color3)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 2 then
		frame.Visible = false
		return
	end
	frame.BackgroundColor3 = color
	frame.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
	frame.Size = UDim2.fromOffset(len, thick)
	frame.Rotation = math.deg(math.atan2(dy, dx))
	frame.Visible = true
end

function Telemetry.NewTelemetryEngine(initialCfg: EngineConfig, initialTheme: ThemePalette)
	local localPlayer = Utils.GetLocalPlayer()
	local cfg = initialCfg
	local theme = initialTheme
	local lockedChar: Model? = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "CyberX_Telemetry"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 50
	gui.Parent = Utils.GetSafeGuiParent(localPlayer)

	local chamsFolder = Instance.new("Folder")
	chamsFolder.Name = "CyberX_Chams"
	chamsFolder.Parent = gui

	-- Vòng tròn FOV động
	local fovFrame = Instance.new("Frame")
	fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	fovFrame.BackgroundTransparency = 1
	fovFrame.Visible = false
	fovFrame.Parent = gui
	Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
	local fovStroke = Instance.new("UIStroke")
	fovStroke.Thickness = 1.5
	fovStroke.Transparency = 0.25
	fovStroke.Parent = fovFrame

	-- Đường khóa mục tiêu
	local lockLine = Instance.new("Frame")
	lockLine.AnchorPoint = Vector2.new(0.5, 0.5)
	lockLine.BorderSizePixel = 0
	lockLine.Visible = false
	lockLine.Parent = gui

	-- Object Pool các thành phần ESP
	type PoolItem = {
		Root: Frame,
		Corners: { Frame },
		HpBg: Frame,
		HpFill: Frame,
		TopText: TextLabel,
		BotText: TextLabel,
		Tracer: Frame,
		Highlight: Highlight,
	}

	local pool: { PoolItem } = {}
	for i = 1, MAX_POOL do
		local container = Instance.new("Frame")
		container.BackgroundTransparency = 1
		container.Size = UDim2.fromScale(1, 1)
		container.Visible = false
		container.Parent = gui

		local corners: { Frame } = {}
		for _ = 1, 8 do
			local seg = Instance.new("Frame")
			seg.BorderSizePixel = 0
			seg.Visible = false
			seg.Parent = container
			table.insert(corners, seg)
		end

		local hpBg = Instance.new("Frame")
		hpBg.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
		hpBg.BorderSizePixel = 0
		hpBg.Visible = false
		hpBg.Parent = container

		local hpFill = Instance.new("Frame")
		hpFill.BorderSizePixel = 0
		hpFill.AnchorPoint = Vector2.new(0, 1)
		hpFill.Position = UDim2.fromScale(0, 1)
		hpFill.Parent = hpBg

		local topText = Instance.new("TextLabel")
		topText.BackgroundTransparency = 1
		topText.Font = Enum.Font.GothamBold
		topText.TextSize = 11
		topText.TextColor3 = Color3.fromRGB(245, 247, 252)
		topText.TextStrokeTransparency = 0.35
		topText.Size = UDim2.fromOffset(180, 16)
		topText.AnchorPoint = Vector2.new(0.5, 1)
		topText.Visible = false
		topText.Parent = container

		local botText = Instance.new("TextLabel")
		botText.BackgroundTransparency = 1
		botText.Font = Enum.Font.Code
		botText.TextSize = 10
		botText.TextColor3 = Color3.fromRGB(190, 200, 220)
		botText.TextStrokeTransparency = 0.4
		botText.Size = UDim2.fromOffset(160, 14)
		botText.AnchorPoint = Vector2.new(0.5, 0)
		botText.Visible = false
		botText.Parent = container

		local tracer = Instance.new("Frame")
		tracer.AnchorPoint = Vector2.new(0.5, 0.5)
		tracer.BorderSizePixel = 0
		tracer.Visible = false
		tracer.Parent = gui

		local hl = Instance.new("Highlight")
		hl.Enabled = false
		hl.Parent = chamsFolder

		pool[i] = {
			Root = container,
			Corners = corners,
			HpBg = hpBg,
			HpFill = hpFill,
			TopText = topText,
			BotText = botText,
			Tracer = tracer,
			Highlight = hl,
		}
	end

	local function hideItem(item: PoolItem)
		item.Root.Visible = false
		item.Tracer.Visible = false
		item.Highlight.Enabled = false
		item.Highlight.Adornee = nil
	end

	local targets: { { Name: string, Char: Model, Root: BasePart, Hum: Humanoid, Dist: number } } = {}

	local function renderStep()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local fovCenter = if cfg.FovMode == "Mouse"
			then UserInputService:GetMouseLocation()
			else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

		-- Cập nhật vòng FOV
		fovFrame.Visible = cfg.ShowFovCircle and cfg.TargetLockEnabled
		if fovFrame.Visible then
			fovFrame.Position = UDim2.fromOffset(fovCenter.X, fovCenter.Y)
			fovFrame.Size = UDim2.fromOffset(cfg.FovRadius * 2, cfg.FovRadius * 2)
			fovStroke.Color = if lockedChar ~= nil then Color3.fromRGB(46, 255, 132) else theme.Accent
		end

		-- Đường khóa mục tiêu
		if cfg.TargetLockLineEnabled and lockedChar and lockedChar.Parent then
			local lRoot = (lockedChar:FindFirstChild("Head") or lockedChar:FindFirstChild("HumanoidRootPart")) :: BasePart?
			if lRoot then
				local sp, on = cam:WorldToViewportPoint(lRoot.Position)
				if on and sp.Z > 0 then
					setLine(lockLine, fovCenter.X, fovCenter.Y, sp.X, sp.Y, 1.5, Color3.fromRGB(46, 255, 132))
				else
					lockLine.Visible = false
				end
			else
				lockLine.Visible = false
			end
		else
			lockLine.Visible = false
		end

		if not cfg.EspEnabled then
			for i = 1, MAX_POOL do
				if pool[i].Root.Visible or pool[i].Tracer.Visible or pool[i].Highlight.Enabled then
					hideItem(pool[i])
				end
			end
			return
		end

		table.clear(targets)
		local camPos = cam.CFrame.Position
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer and p.Character then
				local sameTeam = cfg.EspTeamCheck and localPlayer.Team ~= nil and p.Team == localPlayer.Team
				if not sameTeam then
					local root = p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					if root and hum and hum.Health > 0 then
						local d = (root.Position - camPos).Magnitude
						if d <= cfg.MaxDistance then
							table.insert(targets, {
								Name = p.DisplayName,
								Char = p.Character,
								Root = root,
								Hum = hum,
								Dist = d,
							})
						end
					end
				end
			end
		end

		table.sort(targets, function(a, b)
			return a.Dist < b.Dist
		end)

		local tracerOrigin = if cfg.TracerOrigin == "Bottom"
			then Vector2.new(vp.X * 0.5, vp.Y)
			elseif cfg.TracerOrigin == "Mouse" then UserInputService:GetMouseLocation()
			else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

		local count = math.min(#targets, MAX_POOL)
		for i = 1, MAX_POOL do
			local item = pool[i]
			if i > count then
				if item.Root.Visible or item.Tracer.Visible or item.Highlight.Enabled then
					hideItem(item)
				end
				continue
			end

			local t = targets[i]
			local isLocked = (lockedChar == t.Char)
			local boxColor = if isLocked then Color3.fromRGB(46, 255, 132) else theme.Accent

			-- Highlight Chams
			if cfg.ChamsEnabled and i <= MAX_HIGHLIGHTS then
				item.Highlight.Adornee = t.Char
				item.Highlight.FillColor = boxColor
				item.Highlight.OutlineColor = Color3.new(1, 1, 1)
				item.Highlight.FillTransparency = 0.68
				item.Highlight.DepthMode = if cfg.ChamsDepthMode == "AlwaysOnTop"
					then Enum.HighlightDepthMode.AlwaysOnTop
					else Enum.HighlightDepthMode.Occluded
				item.Highlight.Enabled = true
			else
				item.Highlight.Enabled = false
				item.Highlight.Adornee = nil
			end

			local topPt, onTop = cam:WorldToViewportPoint(t.Root.Position + Vector3.new(0, 3.1, 0))
			local botPt, onBot = cam:WorldToViewportPoint(t.Root.Position - Vector3.new(0, 3.3, 0))
			if (not onTop and not onBot) or topPt.Z <= 0.1 or botPt.Z <= 0.1 then
				item.Root.Visible = false
				item.Tracer.Visible = false
				continue
			end

			item.Root.Visible = true
			local h = math.max(math.abs(botPt.Y - topPt.Y), 14)
			local w = h * 0.58
			local cx = (topPt.X + botPt.X) * 0.5
			local x1, y1 = cx - w * 0.5, math.min(topPt.Y, botPt.Y)
			local x2, y2 = x1 + w, y1 + h

			-- 2D Corner Box (8 đoạn góc)
			if cfg.CornerBoxEnabled then
				local segLen = math.max(w * 0.26, 4)
				local th = 1.6
				local coords = {
					{ x1, y1, segLen, th },
					{ x1, y1, th, segLen },
					{ x2 - segLen, y1, segLen, th },
					{ x2 - th, y1, th, segLen },
					{ x1, y2 - th, segLen, th },
					{ x1, y2 - segLen, th, segLen },
					{ x2 - segLen, y2 - th, segLen, th },
					{ x2 - th, y2 - segLen, th, segLen },
				}
				for k = 1, 8 do
					local seg = item.Corners[k]
					local c = coords[k]
					seg.BackgroundColor3 = boxColor
					seg.Position = UDim2.fromOffset(c[1], c[2])
					seg.Size = UDim2.fromOffset(c[3], c[4])
					seg.Visible = true
				end
			else
				for k = 1, 8 do
					item.Corners[k].Visible = false
				end
			end

			-- Thanh máu
			if cfg.HealthBarEnabled then
				local ratio = math.clamp(t.Hum.Health / math.max(t.Hum.MaxHealth, 1), 0, 1)
				item.HpBg.Position = UDim2.fromOffset(x1 - 6, y1)
				item.HpBg.Size = UDim2.fromOffset(3, h)
				item.HpBg.Visible = true
				item.HpFill.Size = UDim2.fromScale(1, ratio)
				item.HpFill.BackgroundColor3 = healthColor(ratio)
			else
				item.HpBg.Visible = false
			end

			-- Tên + Khoảng cách
			if cfg.ShowNameAndStuds then
				item.TopText.Position = UDim2.fromOffset(cx, y1 - 3)
				item.TopText.Text = string.format("%s [%dm]", t.Name, math.floor(t.Dist))
				item.TopText.Visible = true
			else
				item.TopText.Visible = false
			end

			-- Vũ khí đang cầm
			if cfg.WeaponDisplayEnabled then
				local tool = t.Char:FindFirstChildOfClass("Tool")
				if tool then
					item.BotText.Position = UDim2.fromOffset(cx, y2 + 2)
					item.BotText.Text = tool.Name
					item.BotText.Visible = true
				else
					item.BotText.Visible = false
				end
			else
				item.BotText.Visible = false
			end

			-- Tracer
			if cfg.TracerEnabled then
				setLine(item.Tracer, tracerOrigin.X, tracerOrigin.Y, cx, y2, 1.2, boxColor)
			else
				item.Tracer.Visible = false
			end
		end
	end

	local conn = RunService.RenderStepped:Connect(renderStep)

	return {
		SyncConfig = function(_self: any, nextCfg: EngineConfig, nextTheme: ThemePalette)
			cfg = nextCfg
			theme = nextTheme
		end,
		SetLockedCharacter = function(_self: any, char: Model?)
			lockedChar = char
		end,
		Destroy = function()
			conn:Disconnect()
			gui:Destroy()
		end,
	}
end

return Telemetry

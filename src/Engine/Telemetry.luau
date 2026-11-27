--!strict
-- Engine/Telemetry.luau — Dynamic FOV, Highlight Chams, 2D ESP, Radar Arrows, Target HUD & Active Modules.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))

type EngineConfig = Types.EngineConfig
type ThemePalette = Types.ThemePalette
type TelemetryEngine = Types.TelemetryEngine

local Telemetry = {}
local MAX_POOL, MAX_HIGHLIGHTS, MAX_WATERMARK = 48, 30, 24
local LOCKED_COLOR = Color3.fromRGB(46, 255, 132)
local LOOK_RAY_COLOR = Color3.fromRGB(240, 242, 248)
local DARK_OUTLINE = Color3.fromRGB(10, 12, 16)

type TargetEntry = { Name: string, Char: Model, Root: BasePart, Head: BasePart?, Hum: Humanoid, Dist: number }
type WmRow = { Row: Frame, Accent: Frame, Text: TextLabel }
type PoolItem = {
	Root: Frame, Corners: { Frame }, HpBg: Frame, HpFill: Frame,
	TopText: TextLabel, BotText: TextLabel, HeadDot: Frame, LookRay: Frame,
	Tracer: Frame, Arrow: Frame, ArrowTop: Frame, ArrowBot: Frame, Highlight: Highlight,
}

local function healthColor(ratio: number): Color3
	local r = math.clamp(ratio, 0, 1)
	if r >= 0.5 then
		local t = (r - 0.5) * 2
		return Color3.new(1 - 0.82 * t, 0.86 + 0.14 * t, 0.2 + 0.26 * t)
	end
	return Color3.new(1, 0.22 + 0.64 * (r * 2), 0.22)
end

local function setRect(frame: Frame, x: number, y: number, w: number, h: number, color: Color3)
	frame.BackgroundColor3, frame.Position, frame.Size, frame.Visible = color, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), true
end

local function setLine(frame: Frame, x1: number, y1: number, x2: number, y2: number, thick: number, color: Color3)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 2 then frame.Visible = false; return end
	frame.BackgroundColor3, frame.Position = color, UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
	frame.Size, frame.Rotation, frame.Visible = UDim2.fromOffset(len, thick), math.deg(math.atan2(dy, dx)), true
end

local function projectSegment(cam: Camera, p1: Vector3, sp1: Vector3, p2: Vector3, sp2: Vector3): (number, number, number, number, boolean)
	if sp1.Z <= 0.1 and sp2.Z <= 0.1 then return 0, 0, 0, 0, false end
	local a, b = sp1, sp2
	if sp1.Z <= 0.1 then a = cam:WorldToViewportPoint(p2:Lerp(p1, math.clamp((sp2.Z - 0.15) / (sp2.Z - sp1.Z), 0, 1)))
	elseif sp2.Z <= 0.1 then b = cam:WorldToViewportPoint(p1:Lerp(p2, math.clamp((sp1.Z - 0.15) / (sp1.Z - sp2.Z), 0, 1))) end
	return a.X, a.Y, b.X, b.Y, true
end

local function measureLabelWidth(label: string): number
	local ok, bounds = pcall(function() return TextService:GetTextSize(label, 11, Enum.Font.Code, Vector2.new(400, 20)) end)
	if ok and typeof(bounds) == "Vector2" then return math.max(math.ceil(bounds.X) + 16, 40) end
	return math.max(#label * 7 + 16, 40)
end

local function sortByDist(a: TargetEntry, b: TargetEntry): boolean return a.Dist < b.Dist end

local function mkFrame(parent: Instance, size: UDim2, pos: UDim2?, bg: Color3?, trans: number?, anchor: Vector2?, vis: boolean?): Frame
	local f = Instance.new("Frame")
	f.Size, f.BorderSizePixel = size, 0
	if pos then f.Position = pos end
	if bg then f.BackgroundColor3 = bg end
	if trans ~= nil then f.BackgroundTransparency = trans end
	if anchor then f.AnchorPoint = anchor end
	if vis ~= nil then f.Visible = vis end
	f.Parent = parent
	return f
end

local function mkText(parent: Instance, font: Enum.Font, size: number, color: Color3, pos: UDim2?, boxSize: UDim2?, align: Enum.TextXAlignment?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3 = 1, font, size, color
	if pos then l.Position = pos end
	if boxSize then l.Size = boxSize end
	if align then l.TextXAlignment = align end
	l.Parent = parent
	return l
end

local function mkStroke(parent: Instance, thick: number, color: Color3, trans: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color = thick, color
	if trans ~= nil then s.Transparency = trans end
	s.Parent = parent
	return s
end

local function mkCorner(parent: Instance, radius: UDim) Instance.new("UICorner", parent).CornerRadius = radius end

local function mkWing(parent: Instance, y: number, w: number, h: number, rot: number, z: number, color: Color3): Frame
	local f = mkFrame(parent, UDim2.fromOffset(w, h), UDim2.fromOffset(8, y), color, nil, Vector2.new(0.5, 0.5))
	f.Rotation, f.ZIndex = rot, z
	return f
end

function Telemetry.NewTelemetryEngine(initialCfg: EngineConfig, initialTheme: ThemePalette): TelemetryEngine
	local localPlayer = Utils.GetLocalPlayer()
	local cfg, theme = initialCfg, initialTheme
	local lockedChar: Model? = nil
	local destroyed = false

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "CyberX_Telemetry", false, true
	gui.ZIndexBehavior, gui.DisplayOrder = Enum.ZIndexBehavior.Sibling, 50
	gui.Parent = Utils.GetSafeGuiParent(localPlayer)

	local chamsFolder = Instance.new("Folder")
	chamsFolder.Name, chamsFolder.Parent = "CyberX_Chams", gui

	local fovFrame = mkFrame(gui, UDim2.new(), nil, nil, 1, Vector2.new(0.5, 0.5), false)
	mkCorner(fovFrame, UDim.new(1, 0))
	local fovStroke = mkStroke(fovFrame, 1.5, theme.Accent, 0.25)
	local lockLine = mkFrame(gui, UDim2.new(), nil, LOCKED_COLOR, nil, Vector2.new(0.5, 0.5), false)

	-- Target Info HUD (dưới-giữa phía trên hotbar)
	local targetHud = mkFrame(gui, UDim2.fromOffset(248, 54), UDim2.new(0.5, 0, 1, -92), theme.BgSurface, 0.08, Vector2.new(0.5, 1), false)
	targetHud.ClipsDescendants, targetHud.ZIndex = true, 10
	mkCorner(targetHud, UDim.new(0, 6))
	local hudStroke = mkStroke(targetHud, 1, theme.Border)
	local hudAccent = mkFrame(targetHud, UDim2.new(0, 2, 1, 0), UDim2.new(), theme.Accent)
	local hudName = mkText(targetHud, Enum.Font.GothamBold, 12, theme.TextPrimary, UDim2.fromOffset(12, 7), UDim2.new(1, -68, 0, 16), Enum.TextXAlignment.Left)
	hudName.TextTruncate = Enum.TextTruncate.AtEnd
	local hudDist = mkText(targetHud, Enum.Font.Code, 11, theme.TextSecondary, UDim2.new(1, -56, 0, 7), UDim2.fromOffset(46, 16), Enum.TextXAlignment.Right)
	local hudTool = mkText(targetHud, Enum.Font.Code, 10, theme.TextMuted, UDim2.fromOffset(12, 23), UDim2.new(1, -104, 0, 14), Enum.TextXAlignment.Left)
	hudTool.TextTruncate = Enum.TextTruncate.AtEnd
	local hudHpLabel = mkText(targetHud, Enum.Font.Code, 10, theme.TextSecondary, UDim2.new(1, -94, 0, 23), UDim2.fromOffset(84, 14), Enum.TextXAlignment.Right)
	local hudHpBg = mkFrame(targetHud, UDim2.new(1, -22, 0, 4), UDim2.new(0, 12, 1, -11), theme.BgInput)
	mkCorner(hudHpBg, UDim.new(1, 0))
	local hudHpFill = mkFrame(hudHpBg, UDim2.fromScale(1, 1))
	mkCorner(hudHpFill, UDim.new(1, 0))

	-- Active Modules Watermark (góc trên-phải)
	local topInsetY = 36
	pcall(function() topInsetY = GuiService:GetGuiInset().Y end)
	local wmContainer = mkFrame(gui, UDim2.fromOffset(260, 0), UDim2.new(1, -12, 0, topInsetY + 10), nil, 1, Vector2.new(1, 0), false)
	wmContainer.AutomaticSize, wmContainer.ZIndex = Enum.AutomaticSize.Y, 10
	local wmLayout = Instance.new("UIListLayout")
	wmLayout.HorizontalAlignment, wmLayout.SortOrder, wmLayout.Padding, wmLayout.Parent = Enum.HorizontalAlignment.Right, Enum.SortOrder.LayoutOrder, UDim.new(0, 2), wmContainer

	local wmRows: { WmRow } = {}
	local function createWmRow(): WmRow
		local row = mkFrame(wmContainer, UDim2.fromOffset(80, 20), nil, theme.BgSurface, 0.14, nil, false)
		return {
			Row = row,
			Accent = mkFrame(row, UDim2.fromOffset(2, 20), UDim2.new(1, -2, 0, 0), theme.Accent),
			Text = mkText(row, Enum.Font.Code, 11, theme.TextPrimary, UDim2.fromOffset(6, 0), UDim2.new(1, -14, 1, 0), Enum.TextXAlignment.Right),
		}
	end
	for i = 1, MAX_WATERMARK do wmRows[i] = createWmRow() end

	local activeLabels: { string } = {}
	local function refreshWatermark()
		if destroyed or not cfg.ActiveListEnabled or #activeLabels == 0 then
			wmContainer.Visible = false
			for i = 1, #wmRows do wmRows[i].Row.Visible = false end
			return
		end
		for i, lbl in ipairs(activeLabels) do
			local item = wmRows[i] or createWmRow()
			wmRows[i] = item
			item.Row.LayoutOrder, item.Row.Size = i, UDim2.fromOffset(measureLabelWidth(lbl), 20)
			item.Row.BackgroundColor3, item.Accent.BackgroundColor3 = theme.BgSurface, theme.Accent
			item.Text.TextColor3, item.Text.Text, item.Row.Visible = theme.TextPrimary, lbl, true
		end
		for i = #activeLabels + 1, #wmRows do wmRows[i].Row.Visible = false end
		wmContainer.Visible = true
	end

	local function applyTheme()
		targetHud.BackgroundColor3, hudStroke.Color, hudAccent.BackgroundColor3 = theme.BgSurface, theme.Border, theme.Accent
		hudName.TextColor3, hudDist.TextColor3, hudTool.TextColor3, hudHpBg.BackgroundColor3 = theme.TextPrimary, theme.TextSecondary, theme.TextMuted, theme.BgInput
		refreshWatermark()
	end
	applyTheme()

	-- Object Pool ESP
	local pool: { PoolItem } = {}
	for i = 1, MAX_POOL do
		local container = mkFrame(gui, UDim2.fromScale(1, 1), nil, nil, 1, nil, false)
		local corners: { Frame } = {}
		for k = 1, 8 do corners[k] = mkFrame(container, UDim2.new(), nil, nil, nil, nil, false) end
		local hpBg = mkFrame(container, UDim2.new(), nil, Color3.fromRGB(16, 18, 24), nil, nil, false)
		local hpFill = mkFrame(hpBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 1), nil, nil, Vector2.new(0, 1))
		local topText = mkText(container, Enum.Font.GothamBold, 11, Color3.fromRGB(245, 247, 252), nil, UDim2.fromOffset(180, 16))
		topText.TextStrokeTransparency, topText.AnchorPoint, topText.Visible = 0.35, Vector2.new(0.5, 1), false
		local botText = mkText(container, Enum.Font.Code, 10, Color3.fromRGB(190, 200, 220), nil, UDim2.fromOffset(160, 14))
		botText.TextStrokeTransparency, botText.AnchorPoint, botText.Visible = 0.4, Vector2.new(0.5, 0), false

		local headDot = mkFrame(container, UDim2.fromOffset(6, 6), nil, nil, nil, Vector2.new(0.5, 0.5), false)
		headDot.ZIndex = 2
		mkCorner(headDot, UDim.new(1, 0))
		mkStroke(headDot, 1, DARK_OUTLINE)

		local lookRay = mkFrame(container, UDim2.new(), nil, nil, nil, Vector2.new(0.5, 0.5), false)
		local tracer = mkFrame(gui, UDim2.new(), nil, nil, nil, Vector2.new(0.5, 0.5), false)
		local arrow = mkFrame(gui, UDim2.fromOffset(16, 16), nil, nil, 1, Vector2.new(0.5, 0.5), false)
		mkWing(arrow, 5, 12, 4, 38, 1, DARK_OUTLINE)
		mkWing(arrow, 11, 12, 4, -38, 1, DARK_OUTLINE)
		local arrowTop = mkWing(arrow, 5, 10, 2, 38, 2, theme.Accent)
		local arrowBot = mkWing(arrow, 11, 10, 2, -38, 2, theme.Accent)

		local hl = Instance.new("Highlight")
		hl.Enabled, hl.Parent = false, chamsFolder

		pool[i] = {
			Root = container, Corners = corners, HpBg = hpBg, HpFill = hpFill,
			TopText = topText, BotText = botText, HeadDot = headDot, LookRay = lookRay,
			Tracer = tracer, Arrow = arrow, ArrowTop = arrowTop, ArrowBot = arrowBot, Highlight = hl,
		}
	end

	local function hideItem(item: PoolItem)
		item.Root.Visible, item.Tracer.Visible, item.Arrow.Visible = false, false, false
		item.Highlight.Enabled, item.Highlight.Adornee = false, nil
	end

	local function hidePoolFrom(startIdx: number)
		for i = startIdx, MAX_POOL do
			local item = pool[i]
			if item.Root.Visible or item.Tracer.Visible or item.Arrow.Visible or item.Highlight.Enabled then hideItem(item) end
		end
	end

	local targets: { TargetEntry } = {}
	local targetPool: { TargetEntry } = {}
	local targetCount = 0
	local npcCache: { [Model]: boolean } = {}
	local npcConns: { RBXScriptConnection } = {}
	local npcSeeded = false
	local playerChars: { [Model]: boolean } = {}

	local function trackNpcInst(inst: Instance, add: boolean)
		if inst:IsA("Model") then
			if not add or inst:FindFirstChildOfClass("Humanoid") ~= nil then
				npcCache[inst] = if add then true else nil
			end
		elseif inst:IsA("Humanoid") then
			local parent = inst.Parent
			if parent and parent:IsA("Model") then
				npcCache[parent] = if add then true else nil
			end
		end
	end

	local function syncNpcTracking()
		if cfg.StudioNpcTargets then
			if not npcSeeded then
				npcSeeded = true
				for _, desc in ipairs(Workspace:GetDescendants()) do
					trackNpcInst(desc, true)
				end
				table.insert(npcConns, Workspace.DescendantAdded:Connect(function(inst: Instance)
					trackNpcInst(inst, true)
				end))
				table.insert(npcConns, Workspace.DescendantRemoving:Connect(function(inst: Instance)
					trackNpcInst(inst, false)
				end))
			end
		elseif npcSeeded then
			npcSeeded = false
			for _, c in ipairs(npcConns) do
				c:Disconnect()
			end
			table.clear(npcConns)
			table.clear(npcCache)
		end
	end
	syncNpcTracking()

	local function tryPushChar(name: string, char: Model, camPos: Vector3)
		local rootObj, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
		if not rootObj or not rootObj:IsA("BasePart") or not hum or hum.Health <= 0 then return end
		local dist = (rootObj.Position - camPos).Magnitude
		if dist > cfg.MaxDistance then return end
		targetCount += 1
		local headObj = char:FindFirstChild("Head")
		local head = if headObj and headObj:IsA("BasePart") then headObj else nil
		local existing: TargetEntry? = targetPool[targetCount]
		if existing == nil then
			local created: TargetEntry = { Name = name, Char = char, Root = rootObj, Head = head, Hum = hum, Dist = dist }
			targetPool[targetCount], targets[targetCount] = created, created
		else
			existing.Name, existing.Char, existing.Root, existing.Head, existing.Hum, existing.Dist = name, char, rootObj, head, hum, dist
			targets[targetCount] = existing
		end
	end

	local function collectTargets(camPos: Vector3)
		table.clear(targets)
		targetCount = 0
		if cfg.StudioNpcTargets then table.clear(playerChars) end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			if char then
				if cfg.StudioNpcTargets then playerChars[char] = true end
				if p ~= localPlayer and not (cfg.EspTeamCheck and localPlayer.Team ~= nil and p.Team == localPlayer.Team) then
					tryPushChar(p.DisplayName, char, camPos)
				end
			end
		end
		if cfg.StudioNpcTargets then
			for m in pairs(npcCache) do
				if m.Parent == nil or not m:IsDescendantOf(Workspace) then
					npcCache[m] = nil
				elseif not playerChars[m] then
					tryPushChar(m.Name, m, camPos)
				end
			end
		end
	end

	local lastHudChar: Model? = nil
	local displayedHpRatio, lastHudDist, lastHudHp, lastHudMaxHp, lastHudTool = 1, -1, -1, -1, ""

	local function updateTargetHud(camPos: Vector3, dt: number)
		local char = lockedChar
		local hum = if char and char.Parent then char:FindFirstChildOfClass("Humanoid") else nil
		local rObj = if char and char.Parent then (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Head")) else nil
		local root = if rObj and rObj:IsA("BasePart") then rObj else nil
		if not cfg.TargetHudEnabled or char == nil or not hum or not root then
			targetHud.Visible, lastHudChar = false, nil
			return
		end

		local switched = (char ~= lastHudChar)
		if switched then
			lastHudChar = char
			local p = Players:GetPlayerFromCharacter(char)
			hudName.Text = if p then p.DisplayName else char.Name
			lastHudDist, lastHudHp, lastHudMaxHp, lastHudTool = -1, -1, -1, ""
		end

		local maxHp = math.max(hum.MaxHealth, 1)
		local targetRatio = math.clamp(hum.Health / maxHp, 0, 1)
		displayedHpRatio = if switched then targetRatio else displayedHpRatio + (targetRatio - displayedHpRatio) * math.min(dt * 14, 1)
		local hpCol = healthColor(displayedHpRatio)
		hudHpFill.Size, hudHpFill.BackgroundColor3 = UDim2.fromScale(math.clamp(displayedHpRatio, 0, 1), 1), hpCol

		local distInt = math.floor((root.Position - camPos).Magnitude)
		if distInt ~= lastHudDist then
			lastHudDist = distInt
			hudDist.Text = string.format("%dm", distInt)
		end

		local hpInt, maxHpInt = math.max(math.floor(hum.Health + 0.5), 0), math.max(math.floor(maxHp + 0.5), 1)
		if hpInt ~= lastHudHp or maxHpInt ~= lastHudMaxHp then
			lastHudHp, lastHudMaxHp = hpInt, maxHpInt
			hudHpLabel.Text, hudHpLabel.TextColor3 = string.format("%d / %d HP", hpInt, maxHpInt), hpCol
		end

		local tool = char:FindFirstChildOfClass("Tool")
		local toolName = if tool then tool.Name else "No Tool"
		if toolName ~= lastHudTool then
			lastHudTool, hudTool.Text = toolName, toolName
		end
		targetHud.Visible = true
	end

	local function renderStep(dt: number)
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local vp, camPos = cam.ViewportSize, cam.CFrame.Position
		local fovCenter = if cfg.FovMode == "Mouse" then UserInputService:GetMouseLocation() else Vector2.new(vp.X * 0.5, vp.Y * 0.5)

		fovFrame.Visible = cfg.ShowFovCircle and cfg.TargetLockEnabled
		if fovFrame.Visible then
			fovFrame.Position, fovFrame.Size = UDim2.fromOffset(fovCenter.X, fovCenter.Y), UDim2.fromOffset(cfg.FovRadius * 2, cfg.FovRadius * 2)
			fovStroke.Color = if lockedChar ~= nil then LOCKED_COLOR else theme.Accent
		end

		local showLock = false
		if cfg.TargetLockLineEnabled and lockedChar and lockedChar.Parent then
			local lObj = lockedChar:FindFirstChild("Head") or lockedChar:FindFirstChild("HumanoidRootPart")
			if lObj and lObj:IsA("BasePart") then
				local sp, on = cam:WorldToViewportPoint(lObj.Position)
				if on and sp.Z > 0 then
					setLine(lockLine, fovCenter.X, fovCenter.Y, sp.X, sp.Y, 1.5, LOCKED_COLOR)
					showLock = lockLine.Visible
				end
			end
		end
		if not showLock then lockLine.Visible = false end

		updateTargetHud(camPos, dt)

		if not cfg.EspEnabled then
			hidePoolFrom(1)
			return
		end

		collectTargets(camPos)
		table.sort(targets, sortByDist)

		local tracerOrigin = if cfg.TracerOrigin == "Bottom" then Vector2.new(vp.X * 0.5, vp.Y)
			elseif cfg.TracerOrigin == "Mouse" then UserInputService:GetMouseLocation()
			else Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local arrowRadius = math.min(220, math.min(vp.X, vp.Y) * 0.42)
		local count = math.min(#targets, MAX_POOL)
		hidePoolFrom(count + 1)

		for i = 1, count do
			local item = pool[i]

			local t = targets[i]
			local isLocked = (lockedChar == t.Char)
			local boxColor = if isLocked then LOCKED_COLOR else theme.Accent

			local showChams = cfg.ChamsEnabled and i <= MAX_HIGHLIGHTS
			item.Highlight.Enabled = showChams
			item.Highlight.Adornee = if showChams then t.Char else nil
			if showChams then
				item.Highlight.FillColor, item.Highlight.OutlineColor, item.Highlight.FillTransparency = boxColor, Color3.new(1, 1, 1), 0.68
				item.Highlight.DepthMode = if cfg.ChamsDepthMode == "AlwaysOnTop" then Enum.HighlightDepthMode.AlwaysOnTop else Enum.HighlightDepthMode.Occluded
			end

			local topPt, onTop = cam:WorldToViewportPoint(t.Root.Position + Vector3.new(0, 3.1, 0))
			local botPt, onBot = cam:WorldToViewportPoint(t.Root.Position - Vector3.new(0, 3.3, 0))
			if (not onTop and not onBot) or topPt.Z <= 0.1 or botPt.Z <= 0.1 then
				item.Root.Visible, item.Tracer.Visible = false, false
				item.Arrow.Visible = cfg.OffscreenArrowsEnabled
				if cfg.OffscreenArrowsEnabled then
					local rel = cam.CFrame:PointToObjectSpace(t.Root.Position)
					local dx, dy = rel.X, -rel.Y
					local mag = math.sqrt(dx * dx + dy * dy)
					if mag < 1e-4 then dx, dy = 0, 1 else dx /= mag; dy /= mag end
					item.Arrow.Position = UDim2.fromOffset(vp.X * 0.5 + dx * arrowRadius, vp.Y * 0.5 + dy * arrowRadius)
					item.Arrow.Rotation = math.deg(math.atan2(dy, dx))
					item.ArrowTop.BackgroundColor3, item.ArrowBot.BackgroundColor3 = boxColor, boxColor
				end
				continue
			end

			item.Arrow.Visible, item.Root.Visible = false, true
			local h = math.max(math.abs(botPt.Y - topPt.Y), 14)
			local w = h * 0.58
			local cx = (topPt.X + botPt.X) * 0.5
			local x1, y1 = cx - w * 0.5, math.min(topPt.Y, botPt.Y)
			local x2, y2 = x1 + w, y1 + h

			if cfg.CornerBoxEnabled then
				local s, th = math.max(w * 0.26, 4), 1.6
				setRect(item.Corners[1], x1, y1, s, th, boxColor)
				setRect(item.Corners[2], x1, y1, th, s, boxColor)
				setRect(item.Corners[3], x2 - s, y1, s, th, boxColor)
				setRect(item.Corners[4], x2 - th, y1, th, s, boxColor)
				setRect(item.Corners[5], x1, y2 - th, s, th, boxColor)
				setRect(item.Corners[6], x1, y2 - s, th, s, boxColor)
				setRect(item.Corners[7], x2 - s, y2 - th, s, th, boxColor)
				setRect(item.Corners[8], x2 - th, y2 - s, th, s, boxColor)
			else
				for k = 1, 8 do item.Corners[k].Visible = false end
			end

			item.HpBg.Visible = cfg.HealthBarEnabled
			if cfg.HealthBarEnabled then
				local ratio = math.clamp(t.Hum.Health / math.max(t.Hum.MaxHealth, 1), 0, 1)
				item.HpBg.Position, item.HpBg.Size = UDim2.fromOffset(x1 - 6, y1), UDim2.fromOffset(3, h)
				item.HpFill.Size, item.HpFill.BackgroundColor3 = UDim2.fromScale(1, ratio), healthColor(ratio)
			end

			item.TopText.Visible = cfg.ShowNameAndStuds
			if cfg.ShowNameAndStuds then
				item.TopText.Position, item.TopText.Text = UDim2.fromOffset(cx, y1 - 3), string.format("%s [%dm]", t.Name, math.floor(t.Dist))
			end

			local tool = if cfg.WeaponDisplayEnabled then t.Char:FindFirstChildOfClass("Tool") else nil
			item.BotText.Visible = (tool ~= nil)
			if tool then item.BotText.Position, item.BotText.Text = UDim2.fromOffset(cx, y2 + 2), tool.Name end

			local head = t.Head
			local showDot, showRay = false, false
			if head and head.Parent then
				local hPos = head.Position
				local hSp, hOn = cam:WorldToViewportPoint(hPos)
				if cfg.HeadDotEnabled and hOn and hSp.Z > 0.1 then
					item.HeadDot.BackgroundColor3, item.HeadDot.Position, showDot = boxColor, UDim2.fromOffset(hSp.X, hSp.Y), true
				end
				if cfg.LookVectorEnabled then
					local tipPos = hPos + head.CFrame.LookVector * 12
					local tSp, _ = cam:WorldToViewportPoint(tipPos)
					local lx1, ly1, lx2, ly2, okSeg = projectSegment(cam, hPos, hSp, tipPos, tSp)
					if okSeg then
						setLine(item.LookRay, lx1, ly1, lx2, ly2, 1.5, if isLocked then LOCKED_COLOR else LOOK_RAY_COLOR)
						showRay = item.LookRay.Visible
					end
				end
			end
			item.HeadDot.Visible = showDot
			if not showRay then item.LookRay.Visible = false end

			if cfg.TracerEnabled then setLine(item.Tracer, tracerOrigin.X, tracerOrigin.Y, cx, y2, 1.2, boxColor) else item.Tracer.Visible = false end
		end
	end

	local conn = RunService.RenderStepped:Connect(renderStep)

	return {
		SyncConfig = function(_self: any, nextCfg: EngineConfig, nextTheme: ThemePalette)
			if destroyed then return end
			cfg, theme = nextCfg, nextTheme
			syncNpcTracking()
			applyTheme()
		end,
		SetLockedCharacter = function(_self: any, char: Model?) if not destroyed then lockedChar = char end end,
		SetActiveLabels = function(_self: any, labels: { string })
			if destroyed then return end
			table.clear(activeLabels)
			if type(labels) == "table" then
				for _, lbl in ipairs(labels) do
					if type(lbl) == "string" and lbl ~= "" then table.insert(activeLabels, lbl) end
				end
			end
			table.sort(activeLabels, function(a: string, b: string): boolean return if #a ~= #b then #a > #b else a < b end)
			refreshWatermark()
		end,
		Destroy = function()
			if destroyed then return end
			destroyed = true
			conn:Disconnect()
			for _, c in ipairs(npcConns) do c:Disconnect() end
			table.clear(npcConns)
			npcSeeded = false
			lockedChar, lastHudChar = nil, nil
			table.clear(targets); table.clear(targetPool); table.clear(npcCache); table.clear(playerChars); table.clear(activeLabels)
			for i = 1, #pool do hideItem(pool[i]) end
			pcall(function() gui:Destroy() end)
		end,
	}
end

return Telemetry

--!strict
-- Engine/Combat.luau — Aimbot, Prediction, Wall/Team Check, Hitbox Expander & Auto Parry.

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

local Combat = {}

local PROJECTILE_KEYWORDS = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" }
local PARRY_REMOTE_NAMES = { "parryevent", "parry", "deflect", "blockevent", "block" }
local RANDOM_PARTS = { "Head", "UpperTorso", "HumanoidRootPart" }

function Combat.NewCombatEngine(coreEngine: any)
	local localPlayer = Utils.GetLocalPlayer()
	local rng = Random.new()
	local bindName = "CyberX_Combat_Step"

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true
	rayParams.RespectCanCollide = false

	local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
	local aimToggleActive = false
	local lockedChar: Model? = nil
	local lockedPart: BasePart? = nil
	local randomSlot = 1
	local lastRandomTick = os.clock()
	local lastParryTick = 0
	local lastDodgeTick = 0

	local expanded: { [BasePart]: { Size: Vector3, Transparency: number, CanCollide: boolean } } = {}
	local conns: { RBXScriptConnection } = {}
	local stateCb: ((boolean, Model?) -> ())? = nil
	local parryCb: ((BasePart, number) -> ())? = nil

	local vimService: any = nil
	pcall(function()
		vimService = (game :: any):GetService("VirtualInputManager")
	end)

	local function isSameTeam(p: Player): boolean
		if localPlayer.Team ~= nil and p.Team ~= nil then
			return localPlayer.Team == p.Team
		end
		return false
	end

	local function resolveTargetPart(char: Model, mode: string, cam: Camera, refPoint: Vector2): BasePart?
		if mode == "Random" then
			local now = os.clock()
			if now - lastRandomTick > 0.4 then
				lastRandomTick = now
				randomSlot = rng:NextInteger(1, #RANDOM_PARTS)
			end
			mode = RANDOM_PARTS[randomSlot]
		elseif mode == "Nearest" then
			local best: BasePart? = nil
			local bestD = math.huge
			for _, name in ipairs(RANDOM_PARTS) do
				local part = char:FindFirstChild(name)
				if part and part:IsA("BasePart") then
					local sp, on = cam:WorldToViewportPoint(part.Position)
					if on then
						local d = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
						if d < bestD then
							bestD = d
							best = part
						end
					end
				end
			end
			if best then
				return best
			end
		end

		local found = char:FindFirstChild(mode)
		if found and found:IsA("BasePart") then
			return found
		end
		if mode == "UpperTorso" then
			local torso = char:FindFirstChild("Torso")
			if torso and torso:IsA("BasePart") then
				return torso
			end
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		return if hrp and hrp:IsA("BasePart") then hrp else nil
	end

	local function isVisible(camPos: Vector3, targetPart: BasePart, targetChar: Model): boolean
		if not cfg.WallCheck then
			return true
		end
		local filter = {}
		if localPlayer.Character then
			table.insert(filter, localPlayer.Character)
		end
		rayParams.FilterDescendantsInstances = filter
		local dir = targetPart.Position - camPos
		local hit = Workspace:Raycast(camPos, dir, rayParams)
		return hit == nil or hit.Instance:IsDescendantOf(targetChar)
	end

	local function restoreAllHitboxes()
		for part, orig in pairs(expanded) do
			if part.Parent ~= nil then
				part.Size = orig.Size
				part.Transparency = orig.Transparency
				part.CanCollide = orig.CanCollide
			end
			expanded[part] = nil
		end
	end

	local function collectTargets(out: { { Player: Player?, Char: Model } })
		table.clear(out)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer and p.Character ~= nil then
				if not cfg.TeamCheck or not isSameTeam(p) then
					table.insert(out, { Player = p, Char = p.Character })
				end
			end
		end
		if cfg.StudioNpcTargets then
			local playerChars: { [Model]: boolean } = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p.Character then
					playerChars[p.Character] = true
				end
			end
			for _, desc in ipairs(Workspace:GetDescendants()) do
				if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
					local m = desc.Parent :: Model
					if not playerChars[m] and m:FindFirstChild("HumanoidRootPart") then
						table.insert(out, { Player = nil, Char = m })
					end
				end
			end
		end
	end

	local function updateHitboxes(targets: { { Player: Player?, Char: Model } })
		if not cfg.HitboxExpanderEnabled then
			if next(expanded) ~= nil then
				restoreAllHitboxes()
			end
			return
		end
		local wanted: { [BasePart]: boolean } = {}
		for _, item in ipairs(targets) do
			local hum = item.Char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local part = resolveTargetPart(item.Char, cfg.HitboxPart, Workspace.CurrentCamera :: Camera, Vector2.zero)
				if part then
					wanted[part] = true
					if expanded[part] == nil then
						expanded[part] = {
							Size = part.Size,
							Transparency = part.Transparency,
							CanCollide = part.CanCollide,
						}
					end
					local base = expanded[part].Size
					part.Size = base * cfg.HitboxScale
					part.Transparency = cfg.HitboxTransparency
					part.CanCollide = false
				end
			end
		end
		for part, orig in pairs(expanded) do
			if not wanted[part] or part.Parent == nil then
				if part.Parent ~= nil then
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.CanCollide = orig.CanCollide
				end
				expanded[part] = nil
			end
		end
	end

	local function isProjectile(part: BasePart): boolean
		local lower = string.lower(part.Name)
		for _, kw in ipairs(PROJECTILE_KEYWORDS) do
			if string.find(lower, kw, 1, true) then
				return true
			end
		end
		return false
	end

	local function triggerParry(localChar: Model)
		for _, desc in ipairs(localChar:GetDescendants()) do
			if desc:IsA("RemoteEvent") then
				local low = string.lower(desc.Name)
				for _, name in ipairs(PARRY_REMOTE_NAMES) do
					if low == name then
						pcall(function()
							desc:FireServer()
						end)
						return
					end
				end
			end
		end
		if vimService ~= nil then
			pcall(function()
				vimService:SendKeyEvent(true, Enum.KeyCode.F, false, game)
				task.delay(0.04, function()
					pcall(function()
						vimService:SendKeyEvent(false, Enum.KeyCode.F, false, game)
					end)
				end)
			end)
		end
		local tool = localChar:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function()
				tool:Activate()
			end)
		end
	end

	local function stepAutoDefense(pingSec: number)
		if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
			return
		end
		local localChar = localPlayer.Character
		local root = localChar and localChar:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = localChar and localChar:FindFirstChildOfClass("Humanoid")
		if not localChar or not root or not hum or hum.Health <= 0 then
			return
		end

		local now = os.clock()
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("BasePart") and not obj:IsDescendantOf(localChar) and isProjectile(obj) then
				local vel = obj.AssemblyLinearVelocity
				local speed = vel.Magnitude
				if speed > 8 then
					local toPlayer = root.Position - obj.Position
					local dist = toPlayer.Magnitude
					if dist < 240 and vel.Unit:Dot(toPlayer.Unit) > 0.72 then
						local tti = (dist / speed) - (if cfg.PingCompensationEnabled then pingSec * cfg.PingCompensationScale else 0)
						if cfg.AutoParryEnabled and (now - lastParryTick >= 0.3) and (dist <= cfg.ParryDistance or tti <= cfg.ParryReactionTime) then
							lastParryTick = now
							triggerParry(localChar)
							if parryCb then
								parryCb(obj, math.max(tti, 0))
							end
							break
						elseif cfg.AutoDodgeEnabled and (now - lastDodgeTick >= 0.45) and tti <= 0.28 and hum.SeatPart == nil then
							lastDodgeTick = now
							local side = Vector3.new(-vel.Z, 0, vel.X)
							if side.Magnitude > 0.01 then
								hum:Move(side.Unit, true)
							end
						end
					end
				end
			end
		end
	end

	local targetBuf: { { Player: Player?, Char: Model } } = {}

	local function isAimingNow(): boolean
		if not cfg.TargetLockEnabled then
			return false
		end
		local key = cfg.AimKeybind.Key
		if key == "" or key == "None" then
			return true
		end
		if cfg.AimKeybind.Mode == "Toggle" then
			return aimToggleActive
		end
		return Utils.IsInputActive(key)
	end

	local function stepCombat(dt: number)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		collectTargets(targetBuf)
		updateHitboxes(targetBuf)

		local metrics = coreEngine.GetMetrics()
		local pingSec = math.clamp(metrics.PingMs / 1000, 0, 0.45)
		stepAutoDefense(pingSec)

		local aiming = isAimingNow()
		if not aiming then
			lockedChar = nil
			lockedPart = nil
			if stateCb then
				stateCb(false, nil)
			end
			return
		end

		local refPoint = if cfg.FovMode == "Mouse"
			then UserInputService:GetMouseLocation()
			else Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

		-- Giữ mục tiêu cũ nếu bật StickyTarget
		if cfg.StickyTarget and lockedChar and lockedChar.Parent then
			local hum = lockedChar:FindFirstChildOfClass("Humanoid")
			local part = resolveTargetPart(lockedChar, cfg.TargetPart, cam, refPoint)
			if hum and hum.Health > 0 and part and isVisible(cam.CFrame.Position, part, lockedChar) then
				local sp, on = cam:WorldToViewportPoint(part.Position)
				if on and (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude <= cfg.FovRadius * 1.25 then
					lockedPart = part
				else
					lockedChar, lockedPart = nil, nil
				end
			else
				lockedChar, lockedPart = nil, nil
			end
		else
			lockedChar, lockedPart = nil, nil
		end

		if lockedPart == nil then
			local bestScore = math.huge
			for _, item in ipairs(targetBuf) do
				local hum = item.Char:FindFirstChildOfClass("Humanoid")
				if hum and (not cfg.AliveCheck or hum.Health > 0) then
					local part = resolveTargetPart(item.Char, cfg.TargetPart, cam, refPoint)
					if part and isVisible(cam.CFrame.Position, part, item.Char) then
						local sp, on = cam:WorldToViewportPoint(part.Position)
						if on then
							local fovDist = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
							if fovDist <= cfg.FovRadius then
								local score = fovDist
								if cfg.TargetPriority == "Distance" then
									score = (part.Position - cam.CFrame.Position).Magnitude
								elseif cfg.TargetPriority == "LowestHP" then
									score = hum.Health
								end
								if score < bestScore then
									bestScore = score
									lockedChar = item.Char
									lockedPart = part
								end
							end
						end
					end
				end
			end
		end

		if lockedPart then
			local aimPos = lockedPart.Position
			if cfg.PredictionEnabled then
				local vel = lockedPart.AssemblyLinearVelocity
				local travelTime = if cfg.ProjectileSpeed > 10
					then (aimPos - cam.CFrame.Position).Magnitude / cfg.ProjectileSpeed
					else 0
				local totalLead = cfg.PredictionFactor + pingSec + travelTime
				aimPos += vel * totalLead
				if cfg.GravityDropEnabled and travelTime > 0 then
					aimPos += Vector3.new(0, 0.5 * Workspace.Gravity * travelTime * travelTime, 0)
				end
			end
			local targetCF = CFrame.lookAt(cam.CFrame.Position, aimPos)
			if cfg.Smoothness <= 1 then
				cam.CFrame = targetCF
			else
				local alpha = math.clamp(dt * math.max(22 - cfg.Smoothness, 1.5), 0, 1)
				cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
			end
		end

		if stateCb then
			stateCb(aiming, lockedChar)
		end
	end

	return {
		Start = function()
			RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 5, stepCombat)
			table.insert(conns, UserInputService.InputBegan:Connect(function(input: InputObject, gp: boolean)
				if coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				if gp and input.UserInputType == Enum.UserInputType.Keyboard then
					return
				end
				if cfg.TargetLockEnabled and cfg.AimKeybind.Mode == "Toggle" and Utils.MatchesInput(input, cfg.AimKeybind.Key) then
					aimToggleActive = not aimToggleActive
				end
			end))
		end,
		SyncConfig = function(_self: any, nextCfg: EngineConfig, _theme: ThemePalette)
			cfg = nextCfg
			if cfg.AimKeybind.Mode ~= "Toggle" or not cfg.TargetLockEnabled then
				aimToggleActive = false
			end
		end,
		GetLockedCharacter = function(): Model?
			return lockedChar
		end,
		SetCallbacks = function(_self: any, onState: ((boolean, Model?) -> ())?, onParry: ((BasePart, number) -> ())?)
			stateCb = onState
			parryCb = onParry
		end,
		Destroy = function()
			pcall(function()
				RunService:UnbindFromRenderStep(bindName)
			end)
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			table.clear(conns)
			restoreAllHitboxes()
		end,
	}
end

return Combat

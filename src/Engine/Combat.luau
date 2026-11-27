--!strict
-- Engine/Combat.luau — Aimbot, Triggerbot, Prediction, Hitbox Expander & Auto Defense.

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
type CombatEngine = Types.CombatEngine
type TargetEntry = { Player: Player?, Char: Model }
type HitboxBackup = { Size: Vector3, Transparency: number, CanCollide: boolean }

local Combat = {}

local PROJECTILE_KEYWORDS = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" }
local PARRY_REMOTE_NAMES = { "parryevent", "parry", "deflect", "blockevent", "block" }
local RANDOM_PARTS = { "Head", "UpperTorso", "HumanoidRootPart" }

function Combat.NewCombatEngine(coreEngine: any): CombatEngine
	local localPlayer = Utils.GetLocalPlayer()
	local rng = Random.new()
	local bindName = "CyberX_Combat_Step"

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true
	rayParams.RespectCanCollide = false
	local rayFilter: { Instance } = {}

	local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
	local started = false
	local aimToggleActive = false
	local lockedChar: Model? = nil
	local lockedPart: BasePart? = nil
	local randomSlot = 1
	local lastRandomTick = os.clock()
	local lastParryTick = 0
	local lastDodgeTick = 0
	local lastTriggerTick = 0

	local expanded: { [BasePart]: HitboxBackup } = {}
	local projectileCache: { [BasePart]: boolean? } = {}
	local npcCache: { [Model]: boolean? } = {}
	local playerChars: { [Model]: boolean } = {}
	local targetBuf: { TargetEntry } = {}
	local conns: { RBXScriptConnection } = {}
	local stateCb: ((boolean, Model?) -> ())? = nil
	local parryCb: ((BasePart, number) -> ())? = nil

	local function isSameTeam(p: Player): boolean
		return localPlayer.Team ~= nil and p.Team ~= nil and localPlayer.Team == p.Team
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

	local function updateCache(inst: Instance, add: boolean)
		if inst:IsA("BasePart") then
			if not add or isProjectile(inst) then
				projectileCache[inst] = if add then true else nil
			end
		elseif inst:IsA("Model") then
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

	local function updateRayFilter(localChar: Model?)
		table.clear(rayFilter)
		if localChar ~= nil then
			table.insert(rayFilter, localChar)
		end
		rayParams.FilterDescendantsInstances = rayFilter
	end

	local function hasForceField(char: Model): boolean
		return cfg.IgnoreForceField and char:FindFirstChildOfClass("ForceField") ~= nil
	end

	local function isTargetValid(char: Model, checkAlive: boolean): boolean
		if hasForceField(char) then
			return false
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum == nil then
			return false
		end
		return not checkAlive or hum.Health > 0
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
					if on and sp.Z > 0 then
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
		updateRayFilter(localPlayer.Character)
		local hit = Workspace:Raycast(camPos, targetPart.Position - camPos, rayParams)
		return hit == nil or hit.Instance:IsDescendantOf(targetChar)
	end

	local function restoreHitboxPart(part: BasePart, orig: HitboxBackup)
		if part.Parent ~= nil then
			part.Size = orig.Size
			part.Transparency = orig.Transparency
			part.CanCollide = orig.CanCollide
		end
		expanded[part] = nil
	end

	local function restoreAllHitboxes()
		for part, orig in pairs(expanded) do
			restoreHitboxPart(part, orig)
		end
	end

	local function collectTargets(out: { TargetEntry })
		table.clear(out)
		local needNpc = cfg.StudioNpcTargets
		if needNpc then
			table.clear(playerChars)
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			if char ~= nil then
				if needNpc then
					playerChars[char] = true
				end
				if p ~= localPlayer and (not cfg.TeamCheck or not isSameTeam(p)) and not hasForceField(char) then
					table.insert(out, { Player = p, Char = char })
				end
			end
		end
		if needNpc then
			for m in pairs(npcCache) do
				if m.Parent == nil or not m:IsDescendantOf(Workspace) then
					npcCache[m] = nil
				elseif not playerChars[m] and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChildOfClass("Humanoid") and not hasForceField(m) then
					table.insert(out, { Player = nil, Char = m })
				end
			end
		end
	end

	local function updateHitboxes(targets: { TargetEntry }, cam: Camera)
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
				local part = resolveTargetPart(item.Char, cfg.HitboxPart, cam, Vector2.zero)
				if part then
					wanted[part] = true
					if expanded[part] == nil then
						expanded[part] = {
							Size = part.Size,
							Transparency = part.Transparency,
							CanCollide = part.CanCollide,
						}
					end
					part.Size = expanded[part].Size * cfg.HitboxScale
					part.Transparency = cfg.HitboxTransparency
					part.CanCollide = false
				end
			end
		end
		for part, orig in pairs(expanded) do
			if not wanted[part] or part.Parent == nil then
				restoreHitboxPart(part, orig)
			end
		end
	end

	local function isAllowedOwner(owner: Player?): boolean
		if owner ~= nil then
			return owner ~= localPlayer and (not cfg.TeamCheck or not isSameTeam(owner))
		end
		return cfg.StudioNpcTargets
	end

	local function triggerParry(localChar: Model)
		for _, desc in ipairs(localChar:GetDescendants()) do
			if desc:IsA("RemoteEvent") then
				local low = string.lower(desc.Name)
				for _, name in ipairs(PARRY_REMOTE_NAMES) do
					if low == name then
						pcall(desc.FireServer, desc)
						return
					end
				end
			end
		end
		Utils.TrySendKey(Enum.KeyCode.F, 0.04)
		local tool = localChar:FindFirstChildOfClass("Tool")
		if tool ~= nil then
			pcall(tool.Activate, tool)
		end
	end

	local function stepAutoDefense(pingSec: number)
		if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
			return
		end
		local localChar = localPlayer.Character
		local root = if localChar then localChar:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		local hum = if localChar then localChar:FindFirstChildOfClass("Humanoid") else nil
		if localChar == nil or root == nil or hum == nil or hum.Health <= 0 then
			return
		end

		local now = os.clock()
		for obj in pairs(projectileCache) do
			if obj.Parent == nil or not obj:IsDescendantOf(Workspace) then
				projectileCache[obj] = nil
				continue
			end
			if obj:IsDescendantOf(localChar) then
				continue
			end
			local vel = obj.AssemblyLinearVelocity
			local speed = vel.Magnitude
			if speed <= 8 then
				continue
			end
			local toPlayer = root.Position - obj.Position
			local dist = toPlayer.Magnitude
			if dist >= 240 or (dist > 0.01 and vel.Unit:Dot(toPlayer.Unit) <= 0.72) then
				continue
			end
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

	local function resolveHitCharacter(inst: Instance): (Model?, Player?)
		local cur: Instance? = inst
		while cur ~= nil and cur ~= Workspace do
			if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") ~= nil then
				return cur, Players:GetPlayerFromCharacter(cur)
			end
			cur = cur.Parent
		end
		return nil, nil
	end

	local function stepTriggerbot(cam: Camera, refPoint: Vector2)
		if not cfg.TriggerbotEnabled or coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
			return
		end
		local now = os.clock()
		if now - lastTriggerTick < math.max(cfg.TriggerbotDelayMs, 0) / 1000 then
			return
		end

		local localChar = localPlayer.Character
		local localHum = if localChar then localChar:FindFirstChildOfClass("Humanoid") else nil
		if localChar == nil or localHum == nil or localHum.Health <= 0 then
			return
		end
		updateRayFilter(localChar)
		local unitRay = cam:ViewportPointToRay(refPoint.X, refPoint.Y)
		local hit = Workspace:Raycast(unitRay.Origin, unitRay.Direction * math.max(cfg.MaxDistance, 1000), rayParams)
		if hit == nil then
			return
		end

		local hitChar, hitPlayer = resolveHitCharacter(hit.Instance)
		if hitChar == nil or hitChar == localChar or not isAllowedOwner(hitPlayer) or not isTargetValid(hitChar, cfg.AliveCheck) then
			return
		end

		lastTriggerTick = now
		local clicked = Utils.TryMouseClick(refPoint.X, refPoint.Y)
		local tool = localChar:FindFirstChildOfClass("Tool")
		if tool ~= nil and (not clicked or tool.ManualActivationOnly) then
			pcall(tool.Activate, tool)
		end
	end

	local function isAimingNow(): boolean
		if not cfg.TargetLockEnabled or coreEngine.IsCapturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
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

	local function evalCandidate(char: Model, cam: Camera, refPoint: Vector2, fovLimit: number): (BasePart?, number)
		if not isTargetValid(char, cfg.AliveCheck) then
			return nil, math.huge
		end
		local part = resolveTargetPart(char, cfg.TargetPart, cam, refPoint)
		if not part or not isVisible(cam.CFrame.Position, part, char) then
			return nil, math.huge
		end
		local sp, on = cam:WorldToViewportPoint(part.Position)
		if not on or sp.Z <= 0 then
			return nil, math.huge
		end
		local fovDist = (Vector2.new(sp.X, sp.Y) - refPoint).Magnitude
		if fovDist > fovLimit then
			return nil, math.huge
		end
		return part, fovDist
	end

	local function stepCombat(dt: number)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		collectTargets(targetBuf)
		updateHitboxes(targetBuf, cam)

		local metrics = coreEngine.GetMetrics()
		local pingSec = math.clamp(metrics.PingMs / 1000, 0, 0.45)
		stepAutoDefense(pingSec)

		local camCenter = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local refPoint = if cfg.FovMode == "Mouse" then UserInputService:GetMouseLocation() else camCenter
		local aiming = isAimingNow()

		if not aiming then
			lockedChar = nil
			lockedPart = nil
		else
			if cfg.StickyTarget and lockedChar and lockedChar.Parent then
				local owner = Players:GetPlayerFromCharacter(lockedChar)
				local part = if isAllowedOwner(owner) then evalCandidate(lockedChar, cam, refPoint, cfg.FovRadius * 1.25) else nil
				if part then
					lockedPart = part
				else
					lockedChar, lockedPart = nil, nil
				end
			else
				lockedChar, lockedPart = nil, nil
			end

			if lockedPart == nil then
				local bestScore = math.huge
				for _, item in ipairs(targetBuf) do
					local part, fovDist = evalCandidate(item.Char, cam, refPoint, cfg.FovRadius)
					if part then
						local score = fovDist
						if cfg.TargetPriority == "Distance" then
							score = (part.Position - cam.CFrame.Position).Magnitude
						elseif cfg.TargetPriority == "LowestHP" then
							local hum = item.Char:FindFirstChildOfClass("Humanoid")
							score = if hum then hum.Health else math.huge
						end
						if score < bestScore then
							bestScore = score
							lockedChar = item.Char
							lockedPart = part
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
					aimPos += vel * (cfg.PredictionFactor + pingSec + travelTime)
					if cfg.GravityDropEnabled and travelTime > 0 then
						aimPos += Vector3.new(0, 0.5 * Workspace.Gravity * travelTime * travelTime, 0)
					end
				end

				local aimScreen, _ = cam:WorldToViewportPoint(aimPos)
				local inDeadzone = cfg.AimDeadzone > 0
					and aimScreen.Z > 0
					and (Vector2.new(aimScreen.X, aimScreen.Y) - camCenter).Magnitude <= cfg.AimDeadzone
				if not inDeadzone and (aimPos - cam.CFrame.Position).Magnitude > 0.01 then
					local targetCF = CFrame.lookAt(cam.CFrame.Position, aimPos)
					if cfg.Smoothness <= 1 then
						cam.CFrame = targetCF
					else
						local alpha = math.clamp(dt * math.max(22 - cfg.Smoothness, 1.5), 0, 1)
						cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
					end
				end
			end
		end

		if stateCb then
			stateCb(aiming, lockedChar)
		end

		stepTriggerbot(cam, refPoint)
	end

	return {
		Start = function()
			if started then
				return
			end
			started = true
			table.clear(projectileCache)
			table.clear(npcCache)
			for _, desc in ipairs(Workspace:GetDescendants()) do
				updateCache(desc, true)
			end
			table.insert(conns, Workspace.DescendantAdded:Connect(function(inst: Instance)
				updateCache(inst, true)
			end))
			table.insert(conns, Workspace.DescendantRemoving:Connect(function(inst: Instance)
				updateCache(inst, false)
			end))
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
			if not cfg.HitboxExpanderEnabled and next(expanded) ~= nil then
				restoreAllHitboxes()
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
			started = false
			pcall(function()
				RunService:UnbindFromRenderStep(bindName)
			end)
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			table.clear(conns)
			lockedChar = nil
			lockedPart = nil
			if stateCb then
				pcall(stateCb, false, nil)
			end
			stateCb = nil
			parryCb = nil
			restoreAllHitboxes()
			table.clear(projectileCache)
			table.clear(npcCache)
			table.clear(playerChars)
			table.clear(targetBuf)
		end,
	}
end

return Combat

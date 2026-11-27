--!strict
-- Engine/Movement.luau — WalkSpeed, JumpPower, Fly, InfiniteJump, Noclip, AntiAFK & FullBright.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))

type EngineConfig = Types.EngineConfig
type MovementEngine = Types.MovementEngine
type JumpBackup = { Power: number, UseJumpPower: boolean }
type LightingBackup = {
	Brightness: number,
	ClockTime: number,
	FogEnd: number,
	GlobalShadows: boolean,
	Ambient: Color3,
}

local Movement = {}

local FULLBRIGHT_AMBIENT = Color3.fromRGB(178, 178, 178)

function Movement.NewMovementEngine(coreEngine: any): MovementEngine
	local localPlayer = Utils.GetLocalPlayer()
	local cfg: EngineConfig = coreEngine.ConfigManager:GetConfig()
	local started = false
	local conns: { RBXScriptConnection } = {}

	local trackedHum: Humanoid? = nil
	local origWalkSpeed: number? = nil
	local origJump: JumpBackup? = nil

	local flyRoot: BasePart? = nil
	local flyHum: Humanoid? = nil
	local origPlatformStand = false
	local flyAtt: Attachment? = nil
	local flyVel: LinearVelocity? = nil
	local flyAlign: AlignOrientation? = nil

	local noclipOrig: { [BasePart]: boolean } = {}
	local origLighting: LightingBackup? = nil

	local function restoreSpeed()
		if origWalkSpeed ~= nil and trackedHum ~= nil and trackedHum.Parent ~= nil then
			trackedHum.WalkSpeed = origWalkSpeed
		end
		origWalkSpeed = nil
	end

	local function restoreJump()
		if origJump ~= nil and trackedHum ~= nil and trackedHum.Parent ~= nil then
			trackedHum.JumpPower = origJump.Power
			trackedHum.UseJumpPower = origJump.UseJumpPower
		end
		origJump = nil
	end

	local function syncHumanoidStats(hum: Humanoid?)
		if hum ~= trackedHum then
			restoreSpeed()
			restoreJump()
			trackedHum = hum
		end
		if hum == nil then
			return
		end

		if cfg.SpeedEnabled and hum.Health > 0 then
			if origWalkSpeed == nil then
				origWalkSpeed = hum.WalkSpeed
			end
			if hum.WalkSpeed ~= cfg.WalkSpeed then
				hum.WalkSpeed = cfg.WalkSpeed
			end
		elseif origWalkSpeed ~= nil then
			restoreSpeed()
		end

		if cfg.JumpPowerEnabled and hum.Health > 0 then
			if origJump == nil then
				origJump = {
					Power = hum.JumpPower,
					UseJumpPower = hum.UseJumpPower,
				}
			end
			if not hum.UseJumpPower then
				hum.UseJumpPower = true
			end
			if hum.JumpPower ~= cfg.JumpPower then
				hum.JumpPower = cfg.JumpPower
			end
		elseif origJump ~= nil then
			restoreJump()
		end
	end

	local function cleanupFly()
		if flyVel ~= nil then
			flyVel:Destroy()
			flyVel = nil
		end
		if flyAlign ~= nil then
			flyAlign:Destroy()
			flyAlign = nil
		end
		if flyAtt ~= nil then
			flyAtt:Destroy()
			flyAtt = nil
		end
		if flyHum ~= nil and flyHum.Parent ~= nil then
			flyHum.PlatformStand = origPlatformStand
			if not origPlatformStand and flyHum.Health > 0 and flyHum.SeatPart == nil then
				flyHum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		flyHum = nil
		flyRoot = nil
	end

	local function ensureFlyRig(root: BasePart, hum: Humanoid, cam: Camera)
		local valid = flyRoot == root
			and flyHum == hum
			and flyAtt ~= nil and flyAtt.Parent == root
			and flyVel ~= nil and flyVel.Parent == root
			and flyAlign ~= nil and flyAlign.Parent == root
		if valid then
			return
		end

		cleanupFly()
		flyRoot = root
		flyHum = hum
		origPlatformStand = hum.PlatformStand
		hum.PlatformStand = true

		local att = Instance.new("Attachment")
		att.Name = "CyberX_FlyAttachment"
		att.Parent = root
		flyAtt = att

		local lv = Instance.new("LinearVelocity")
		lv.Name = "CyberX_FlyVelocity"
		lv.Attachment0 = att
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.RelativeTo = Enum.ActuatorRelativeTo.World
		lv.MaxForce = 1e6
		lv.VectorVelocity = Vector3.zero
		lv.Parent = root
		flyVel = lv

		local ao = Instance.new("AlignOrientation")
		ao.Name = "CyberX_FlyAlign"
		ao.Attachment0 = att
		ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
		ao.RigidityEnabled = false
		ao.MaxTorque = 1e6
		ao.Responsiveness = 45
		ao.CFrame = cam.CFrame.Rotation
		ao.Parent = root
		flyAlign = ao
	end

	local function resolveRoot(char: Model?): BasePart?
		if char == nil then
			return nil
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		return if hrp and hrp:IsA("BasePart") then hrp else nil
	end

	local function stepFly(char: Model?, hum: Humanoid?)
		local root = resolveRoot(char)
		local cam = Workspace.CurrentCamera
		if not cfg.FlyEnabled or char == nil or root == nil or hum == nil or hum.Health <= 0 or hum.SeatPart ~= nil or cam == nil then
			if flyRoot ~= nil or flyVel ~= nil or flyAlign ~= nil or flyAtt ~= nil then
				cleanupFly()
			end
			return
		end

		ensureFlyRig(root, hum, cam)
		if not hum.PlatformStand then
			hum.PlatformStand = true
		end

		local camCF = cam.CFrame
		local move = Vector3.zero
		if UserInputService:GetFocusedTextBox() == nil then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				move += camCF.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				move -= camCF.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				move += camCF.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				move -= camCF.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				move += Vector3.yAxis
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
				move -= Vector3.yAxis
			end
		end

		if flyVel ~= nil then
			flyVel.VectorVelocity = if move.Magnitude > 0.001 then move.Unit * cfg.FlySpeed else Vector3.zero
		end
		if flyAlign ~= nil then
			flyAlign.CFrame = camCF.Rotation
		end
	end

	local function restoreNoclip()
		for part, origCollide in pairs(noclipOrig) do
			if part.Parent ~= nil then
				part.CanCollide = origCollide
			end
			noclipOrig[part] = nil
		end
	end

	local function stepNoclip()
		if not cfg.NoclipEnabled then
			if next(noclipOrig) ~= nil then
				restoreNoclip()
			end
			return
		end
		local char = localPlayer.Character
		if char == nil then
			if next(noclipOrig) ~= nil then
				restoreNoclip()
			end
			return
		end

		for part, origCollide in pairs(noclipOrig) do
			if part.Parent == nil or not part:IsDescendantOf(char) then
				if part.Parent ~= nil then
					part.CanCollide = origCollide
				end
				noclipOrig[part] = nil
			end
		end

		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") then
				if noclipOrig[desc] == nil then
					noclipOrig[desc] = desc.CanCollide
				end
				if desc.CanCollide then
					desc.CanCollide = false
				end
			end
		end
	end

	local function applyFullBright()
		if origLighting == nil then
			origLighting = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				GlobalShadows = Lighting.GlobalShadows,
				Ambient = Lighting.Ambient,
			}
		end
		if Lighting.Brightness ~= 2 then
			Lighting.Brightness = 2
		end
		if Lighting.ClockTime ~= 14 then
			Lighting.ClockTime = 14
		end
		if Lighting.FogEnd ~= 100000 then
			Lighting.FogEnd = 100000
		end
		if Lighting.GlobalShadows then
			Lighting.GlobalShadows = false
		end
		if Lighting.Ambient ~= FULLBRIGHT_AMBIENT then
			Lighting.Ambient = FULLBRIGHT_AMBIENT
		end
	end

	local function restoreFullBright()
		if origLighting == nil then
			return
		end
		Lighting.Brightness = origLighting.Brightness
		Lighting.ClockTime = origLighting.ClockTime
		Lighting.FogEnd = origLighting.FogEnd
		Lighting.GlobalShadows = origLighting.GlobalShadows
		Lighting.Ambient = origLighting.Ambient
		origLighting = nil
	end

	return {
		Start = function()
			if started then
				return
			end
			started = true

			table.insert(conns, RunService.Heartbeat:Connect(function()
				local char = localPlayer.Character
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				syncHumanoidStats(hum)
				stepFly(char, hum)
				if cfg.FullBrightEnabled then
					applyFullBright()
				elseif origLighting ~= nil then
					restoreFullBright()
				end
			end))

			table.insert(conns, RunService.Stepped:Connect(stepNoclip))

			table.insert(conns, UserInputService.JumpRequest:Connect(function()
				if not cfg.InfiniteJumpEnabled or cfg.FlyEnabled or UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				local char = localPlayer.Character
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if hum and hum.Health > 0 then
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end))

			table.insert(conns, localPlayer.Idled:Connect(function()
				if cfg.AntiAfkEnabled then
					Utils.TryAntiAfkPulse()
				end
			end))

			if cfg.FullBrightEnabled then
				applyFullBright()
			end
		end,
		SyncConfig = function(_self: any, nextCfg: EngineConfig)
			cfg = nextCfg
			if not cfg.SpeedEnabled then
				restoreSpeed()
			end
			if not cfg.JumpPowerEnabled then
				restoreJump()
			end
			if not cfg.FlyEnabled then
				cleanupFly()
			end
			if not cfg.NoclipEnabled then
				restoreNoclip()
			end
			if cfg.FullBrightEnabled then
				if started then
					applyFullBright()
				end
			else
				restoreFullBright()
			end
		end,
		Destroy = function()
			started = false
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			table.clear(conns)
			cleanupFly()
			restoreNoclip()
			restoreSpeed()
			restoreJump()
			restoreFullBright()
			trackedHum = nil
		end,
	}
end

return Movement

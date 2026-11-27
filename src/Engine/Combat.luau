--!strict
--[=[
	Engine/Combat.luau
	CombatEngine: Smooth Camera Aimbot, Prediction, Wall/Team Check, Hitbox Expander & Auto Parry.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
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


local Combat = (function()
	local math_clamp = math.clamp
	local math_sqrt = math.sqrt
	local math_max = math.max
	local os_clock = os.clock
	local table_clear = table.clear
	local table_insert = table.insert
	local string_lower = string.lower
	local string_find = string.find
	local pcall = pcall
	local type = type

	local VECTOR3_ZERO = Vector3.zero
	local CFRAME_LOOK_AT = CFrame.lookAt

	type PlayerCacheEntry = {
		Owner: Player?,
		Character: Model,
		Humanoid: Humanoid?,
		RootPart: BasePart?,
		Head: BasePart?,
		UpperTorso: BasePart?,
		Connections: { RBXScriptConnection },
	}

	type ExpandedPartState = {
		Part: BasePart,
		OwnerEntry: PlayerCacheEntry,
		OriginalSize: Vector3,
		OriginalTransparency: number,
		OriginalMaterial: Enum.Material,
		OriginalColor: Color3,
		OriginalCanCollide: boolean,
		OriginalMassless: boolean,
	}

	local sharedRng = Random.new()
	local COMBAT_BIND_NAME = "CyberX_CombatEngine_v4_RenderStep"

	local function readStatsItemSafe(item: Instance): number
		return (item :: any):GetValue()
	end

	local function getServiceSafe(serviceName: string): Instance
		return (game :: any):GetService(serviceName)
	end

	local function fireParryRemoteSafe(remote: RemoteEvent)
		remote:FireServer()
	end

	local function sendVimKeySafe(vim: any, keyCode: Enum.KeyCode, isDown: boolean)
		vim:SendKeyEvent(isDown, keyCode, false, game)
	end

	local function releaseVimKeySafe(vim: any, keyCode: Enum.KeyCode)
		pcall(sendVimKeySafe, vim, keyCode, false)
	end

	local function sendVimMouseSafe(vim: any, x: number, y: number, buttonCode: number, isDown: boolean)
		vim:SendMouseButtonEvent(x, y, buttonCode, isDown, game, 0)
	end

	local function releaseVimMouseSafe(vim: any, x: number, y: number, buttonCode: number)
		pcall(sendVimMouseSafe, vim, x, y, buttonCode, false)
	end

	local function activateToolSafe(tool: Tool)
		tool:Activate()
	end

	local function buildLowercaseSet(list: { string }): { [string]: boolean }
		local set: { [string]: boolean } = {}
		for _, value in list do
			set[string_lower(value)] = true
		end
		return set
	end

	local function buildLowercaseArray(list: { string }): { string }
		local arr: { string } = table.create(#list)
		for index, value in list do
			arr[index] = string_lower(value)
		end
		return arr
	end

	local function createDefaultCombatConfig(): CombatConfig
		return {
			AimEnabled = false,
			AimMode = "Hold",
			AimKeyName = "MouseButton2",
			Smoothness = 6,
			FovRadius = 150,
			FovOrigin = "Center",
			StickyTarget = true,
			StickyFovMultiplier = 1.4,

			TeamCheck = true,
			WallCheck = true,
			WallCheckIgnoreTransparent = true,

			TargetPart = "Head",
			TargetPriority = "Crosshair",
			RandomPartInterval = 0.4,

			PredictionEnabled = true,
			UsePingCompensation = true,
			PingCompensationScale = 1.0,
			PredictionFactor = 0.04,
			ProjectileSpeed = 0,
			MaxPredictionOffset = 45,
			GravityDropCompensation = false,
			ProjectileGravity = 0,
			FallbackBallisticSpeed = 350,
			GravityDropScale = 1.0,

			HitboxExpanderEnabled = false,
			HitboxPart = "HumanoidRootPart",
			HitboxScale = 2,
			HitboxTransparency = 0.65,
			HitboxMaterial = Enum.Material.ForceField,
			HitboxColor = Color3.fromRGB(139, 92, 246),
			HitboxDisableCollision = true,

			AutoParryEnabled = false,
			ParryReactionTime = 0.24,
			ParryDistanceThreshold = 14,
			ParryPingScale = 1.0,
			ParryCooldown = 0.18,
			PerProjectileParryCooldown = 0.35,
			ParryApproachRadius = 11,
			RequireIncomingTrajectory = true,
			MinProjectileSpeed = 8,
			MaxProjectileScanDistance = 260,
			CharacterHitRadius = 3.0,
			ParryKeybind = Enum.KeyCode.F,
			ParryEvent = nil,
			ParryEventNames = { "ParryEvent", "Parry", "Deflect", "BlockEvent", "Block" },
			UseVirtualInputFallback = true,
			UseToolActivateFallback = true,
			ProjectileFolderNames = { "Balls", "Projectiles", "ProjectileFolder", "Bullets", "Abilities" },
			ProjectileNameKeywords = { "ball", "projectile", "orb", "fireball", "slash", "missile", "arrow" },

			AutoDodgeEnabled = false,
			DodgeReactionTime = 0.28,
			DodgeCooldown = 0.45,
			AutoDodgeDashSpeed = 0,

			StudioNpcTargets = false,
			IgnoreInstances = {},
		}
	end

	local CombatEngineImpl = {}
	CombatEngineImpl.__index = CombatEngineImpl

	function CombatEngineImpl.new(coreRef: CoreEngine?): CombatEngine
		local config = createDefaultCombatConfig()

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.IgnoreWater = true
		raycastParams.RespectCanCollide = false

		local targetSnapshot: TargetSnapshot = {
			Name = "",
			Health = 0,
			MaxHealth = 100,
			Distance = 0,
			PartName = "",
			OwnerPlayer = nil,
			Character = nil,
		}

		local stateSnapshot: CombatState = {
			IsAiming = false,
			HasLockedTarget = false,
			CurrentPingMs = 0,
			TrackedProjectileCount = 0,
			ExpandedHitboxCount = 0,
			LastParryTime = 0,
			LockedTarget = nil,
		}

		local self = setmetatable({
			Config = config,
			OnStateChanged = nil :: ((CombatState) -> ())?,
			OnParryTriggered = nil :: ((BasePart, number) -> ())?,

			_coreRef = coreRef,
			_bindName = COMBAT_BIND_NAME,
			_destroyed = false,
			_running = false,

			_camera = Workspace.CurrentCamera :: Camera?,
			_localEntry = nil :: PlayerCacheEntry?,
			_localSeatVehicle = nil :: Model?,

			_raycastParams = raycastParams,
			_raycastFilterList = {} :: { Instance },

			_entries = {} :: { PlayerCacheEntry },
			_entryIndexMap = {} :: { [PlayerCacheEntry]: number },
			_playerToEntry = {} :: { [Player]: PlayerCacheEntry },
			_npcToEntry = {} :: { [Model]: PlayerCacheEntry },

			_isAiming = false,
			_lockedEntry = nil :: PlayerCacheEntry?,
			_lockedPart = nil :: BasePart?,
			_randomPartSlot = 1,
			_lastRandomSwitchTime = os_clock(),

			_pingStatsItem = nil :: Instance?,
			_cachedPingSeconds = 0,
			_lastPingUpdateTime = 0,

			_expandedParts = {} :: { [BasePart]: ExpandedPartState },
			_expandedCount = 0,

			_trackedProjectiles = {} :: { BasePart },
			_projectileIndexMap = {} :: { [BasePart]: number },
			_projectileFolderSet = buildLowercaseSet(config.ProjectileFolderNames),
			_projectileKeywordsLower = buildLowercaseArray(config.ProjectileNameKeywords),
			_parryEventNameSet = buildLowercaseSet(config.ParryEventNames),
			_cachedParryRemote = nil :: RemoteEvent?,
			_vimService = nil :: any,
			_vimAvailable = false,
			_lastParryTime = 0,
			_lastDodgeTime = 0,
			_projectileParryTimestamps = {} :: { [BasePart]: number },

			_stateSnapshot = stateSnapshot,
			_targetSnapshot = targetSnapshot,
			_lastNotifyAiming = false,
			_lastNotifyLocked = false,
			_lastNotifyTime = 0,

			_connections = {} :: { RBXScriptConnection },
			_npcConnections = {} :: { RBXScriptConnection },
		}, CombatEngineImpl)

		self:_initializeServicesCache()
		self:_bindEvents()
		self:_scanInitialProjectiles()
		self:_resolveParryRemote()
		self:Start()

		return (self :: any) :: CombatEngine
	end

	function CombatEngineImpl.Start(self: any)
		if self._destroyed or self._running then
			return
		end
		self._running = true
		pcall(function()
			RunService:UnbindFromRenderStep(self._bindName)
		end)
		RunService:BindToRenderStep(
			self._bindName,
			Enum.RenderPriority.Camera.Value + 5,
			function(dt: number)
				self:_stepRender(dt)
			end
		)
	end

	function CombatEngineImpl.Stop(self: any)
		if not self._running then
			return
		end
		self._running = false
		pcall(function()
			RunService:UnbindFromRenderStep(self._bindName)
		end)
		self._isAiming = false
		self._lockedEntry = nil
		self._lockedPart = nil
		self:_restoreAllHitboxes()
	end

	function CombatEngineImpl.Destroy(self: any)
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

		for _, entry in self._entries do
			for _, conn in entry.Connections do
				conn:Disconnect()
			end
			table_clear(entry.Connections)
		end

		if self._localEntry ~= nil then
			for _, conn in self._localEntry.Connections do
				conn:Disconnect()
			end
			table_clear(self._localEntry.Connections)
			self._localEntry = nil
		end

		table_clear(self._entries)
		table_clear(self._entryIndexMap)
		table_clear(self._playerToEntry)
		table_clear(self._npcToEntry)
		table_clear(self._trackedProjectiles)
		table_clear(self._projectileIndexMap)
		table_clear(self._projectileParryTimestamps)
		table_clear(self._raycastFilterList)
	end

	function CombatEngineImpl.SyncFromEngineConfig(self: any, cfg: EngineConfig, theme: ThemePalette)
		if self._destroyed then
			return
		end

		local c = self.Config :: CombatConfig
		local prevAimEnabled = c.AimEnabled
		local prevAimMode = c.AimMode
		local prevAimKey = c.AimKeyName
		local prevNpc = c.StudioNpcTargets

		c.AimEnabled = cfg.TargetLockEnabled
		c.AimMode = cfg.AimKeybind.Mode
		c.AimKeyName = cfg.AimKeybind.Key
		c.Smoothness = math_clamp(cfg.Smoothness, 1, 20)
		c.FovRadius = math_max(20, cfg.FovRadius)
		c.FovOrigin = cfg.FovMode
		c.StickyTarget = cfg.StickyTarget
		c.TeamCheck = cfg.TeamCheck
		c.WallCheck = cfg.WallCheck
		c.TargetPart = cfg.TargetPart
		c.TargetPriority = cfg.TargetPriority
		c.PredictionEnabled = cfg.PredictionEnabled
		c.PredictionFactor = cfg.PredictionFactor
		c.ProjectileSpeed = math_max(0, cfg.ProjectileSpeed)
		c.GravityDropCompensation = cfg.GravityDropEnabled
		c.UsePingCompensation = cfg.PingCompensationEnabled
		c.PingCompensationScale = math_max(0, cfg.PingCompensationScale)

		c.HitboxExpanderEnabled = cfg.HitboxExpanderEnabled
		c.HitboxScale = math_clamp(cfg.HitboxScale, 1, 10)
		c.HitboxTransparency = math_clamp(cfg.HitboxTransparency, 0, 1)
		c.HitboxPart = cfg.HitboxPart
		c.HitboxColor = theme.Accent

		c.AutoParryEnabled = cfg.AutoParryEnabled
		c.ParryDistanceThreshold = math_max(0, cfg.ParryDistance)
		c.ParryReactionTime = math_clamp(cfg.ParryReactionTime, 0.03, 1.0)
		c.ParryPingScale = if cfg.PingCompensationEnabled then math_max(0, cfg.PingCompensationScale) else 0
		c.AutoDodgeEnabled = cfg.AutoDodgeEnabled
		c.StudioNpcTargets = cfg.StudioNpcTargets

		if not c.AimEnabled then
			self._isAiming = false
			self._lockedEntry = nil
			self._lockedPart = nil
		elseif c.AimKeyName == "None" or c.AimKeyName == "" then
			self._isAiming = true
		elseif prevAimMode ~= c.AimMode or prevAimKey ~= c.AimKeyName or (not prevAimEnabled and c.AimEnabled) then
			if c.AimMode == "Hold" or prevAimKey ~= c.AimKeyName then
				self._isAiming = false
			end
		end

		if not c.HitboxExpanderEnabled or c.HitboxScale <= 1 then
			self:_restoreAllHitboxes()
		end

		if prevNpc ~= c.StudioNpcTargets then
			self:_rebuildStudioNpcRegistry()
		end
	end

	function CombatEngineImpl.GetState(self: any): CombatState
		return self._stateSnapshot
	end

	function CombatEngineImpl.GetLockedCharacter(self: any): Model?
		if self._lockedEntry ~= nil and self._lockedPart ~= nil then
			return self._lockedEntry.Character
		end
		return nil
	end

	function CombatEngineImpl.ResetAimLock(self: any)
		self._isAiming = false
		self._lockedEntry = nil
		self._lockedPart = nil
	end

	function CombatEngineImpl._initializeServicesCache(self: any)
		local networkStats = StatsService:FindFirstChild("Network")
		if networkStats ~= nil then
			local serverStatsItem = networkStats:FindFirstChild("ServerStatsItem")
			if serverStatsItem ~= nil then
				self._pingStatsItem = serverStatsItem:FindFirstChild("Data Ping")
			end
		end

		local ok, vim = pcall(getServiceSafe, "VirtualInputManager")
		if ok and vim ~= nil then
			self._vimService = vim
			self._vimAvailable = true
		else
			self._vimService = nil
			self._vimAvailable = false
		end
	end

	function CombatEngineImpl._bindEvents(self: any)
		table_insert(self._connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self._camera = Workspace.CurrentCamera
		end))

		table_insert(self._connections, UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if not self.Config.AimEnabled then
				return
			end
			if self._coreRef ~= nil and self._coreRef.IsCapturingKeybind then
				return
			end
			if UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			if gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
				return
			end
			local keyName = self.Config.AimKeyName
			if keyName == "" or keyName == "None" then
				return
			end
			if Core.DoesInputMatchKey(input, keyName) then
				if self.Config.AimMode == "Hold" then
					self._isAiming = true
				else
					self._isAiming = not self._isAiming
					if not self._isAiming then
						self._lockedEntry = nil
						self._lockedPart = nil
					end
				end
			end
		end))

		table_insert(self._connections, UserInputService.InputEnded:Connect(function(input: InputObject)
			if self.Config.AimMode == "Hold" and Core.DoesInputMatchKey(input, self.Config.AimKeyName) then
				self._isAiming = false
				self._lockedEntry = nil
				self._lockedPart = nil
			end
		end))

		table_insert(self._connections, UserInputService.WindowFocusReleased:Connect(function()
			if self.Config.AimMode == "Hold" then
				self._isAiming = false
				self._lockedEntry = nil
				self._lockedPart = nil
			end
		end))

		if LocalPlayer.Character ~= nil then
			self:_setupLocalCharacter(LocalPlayer.Character)
		end
		table_insert(self._connections, LocalPlayer.CharacterAdded:Connect(function(character: Model)
			self:_setupLocalCharacter(character)
		end))
		table_insert(self._connections, LocalPlayer.CharacterRemoving:Connect(function()
			self:_clearLocalCharacter()
		end))

		for _, player in Players:GetPlayers() do
			if player ~= LocalPlayer then
				self:_registerPlayer(player)
			end
		end
		table_insert(self._connections, Players.PlayerAdded:Connect(function(player: Player)
			if player ~= LocalPlayer then
				self:_registerPlayer(player)
			end
		end))
		table_insert(self._connections, Players.PlayerRemoving:Connect(function(player: Player)
			self:_unregisterPlayer(player)
		end))

		table_insert(self._connections, Workspace.DescendantAdded:Connect(function(descendant: Instance)
			self:_tryRegisterProjectile(descendant)
		end))
		table_insert(self._connections, Workspace.DescendantRemoving:Connect(function(descendant: Instance)
			if descendant:IsA("BasePart") then
				self:_unregisterProjectile(descendant)
			end
		end))

		table_insert(self._connections, ReplicatedStorage.DescendantAdded:Connect(function(descendant: Instance)
			if not self.Config.ParryEvent and not self._cachedParryRemote and descendant:IsA("RemoteEvent") then
				if self._parryEventNameSet[string_lower(descendant.Name)] then
					self._cachedParryRemote = descendant
				end
			end
		end))
		table_insert(self._connections, ReplicatedStorage.DescendantRemoving:Connect(function(descendant: Instance)
			if descendant == self._cachedParryRemote and not self.Config.ParryEvent then
				self._cachedParryRemote = nil
			end
		end))
	end

	function CombatEngineImpl._populateCharacterEntry(entry: PlayerCacheEntry, character: Model)
		local function bindPart(inst: Instance)
			if inst:IsA("Humanoid") then
				entry.Humanoid = inst
			elseif inst:IsA("BasePart") then
				local name = inst.Name
				if name == "HumanoidRootPart" then
					entry.RootPart = inst
				elseif name == "Head" then
					entry.Head = inst
				elseif name == "UpperTorso" then
					entry.UpperTorso = inst
				elseif name == "Torso" and entry.UpperTorso == nil then
					entry.UpperTorso = inst
				end
			end
		end

		for _, child in character:GetChildren() do
			bindPart(child)
		end

		table_insert(entry.Connections, character.ChildAdded:Connect(bindPart))
		table_insert(entry.Connections, character.ChildRemoved:Connect(function(inst: Instance)
			if inst == entry.Humanoid then
				entry.Humanoid = nil
			elseif inst == entry.RootPart then
				entry.RootPart = nil
			elseif inst == entry.Head then
				entry.Head = nil
			elseif inst == entry.UpperTorso then
				local nextTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
				entry.UpperTorso = if nextTorso ~= nil and nextTorso:IsA("BasePart") then nextTorso else nil
			end
		end))
	end

	function CombatEngineImpl._setupLocalCharacter(self: any, character: Model)
		self:_clearLocalCharacter()

		local entry: PlayerCacheEntry = {
			Owner = LocalPlayer,
			Character = character,
			Humanoid = nil,
			RootPart = nil,
			Head = nil,
			UpperTorso = nil,
			Connections = {},
		}
		CombatEngineImpl._populateCharacterEntry(entry, character)

		local function hookSeatMonitor(hum: Humanoid)
			local function updateSeatVehicle()
				local seat = hum.SeatPart
				if seat ~= nil then
					local model = seat:FindFirstAncestorOfClass("Model")
					if model ~= nil and model ~= character then
						self._localSeatVehicle = model
					else
						self._localSeatVehicle = nil
					end
				else
					self._localSeatVehicle = nil
				end
				self:_rebuildRaycastFilter()
			end
			updateSeatVehicle()
			table_insert(entry.Connections, hum:GetPropertyChangedSignal("SeatPart"):Connect(updateSeatVehicle))
		end

		if entry.Humanoid ~= nil then
			hookSeatMonitor(entry.Humanoid)
		else
			table_insert(entry.Connections, character.ChildAdded:Connect(function(child: Instance)
				if child:IsA("Humanoid") then
					hookSeatMonitor(child)
				end
			end))
		end

		self._localEntry = entry
		self:_rebuildRaycastFilter()
	end

	function CombatEngineImpl._clearLocalCharacter(self: any)
		local entry = self._localEntry
		if entry ~= nil then
			for _, conn in entry.Connections do
				conn:Disconnect()
			end
			table_clear(entry.Connections)
			self._localEntry = nil
		end
		self._localSeatVehicle = nil
		self:_rebuildRaycastFilter()
	end

	function CombatEngineImpl._rebuildRaycastFilter(self: any)
		local filter = self._raycastFilterList
		table_clear(filter)

		if self._localEntry ~= nil and self._localEntry.Character.Parent ~= nil then
			table_insert(filter, self._localEntry.Character)
		end
		if self._localSeatVehicle ~= nil and self._localSeatVehicle.Parent ~= nil then
			table_insert(filter, self._localSeatVehicle)
		end
		for _, extra in self.Config.IgnoreInstances do
			if extra.Parent ~= nil then
				table_insert(filter, extra)
			end
		end

		self._raycastParams.FilterDescendantsInstances = filter
	end

	function CombatEngineImpl._addTargetModelEntry(self: any, owner: Player?, character: Model): PlayerCacheEntry
		local entry: PlayerCacheEntry = {
			Owner = owner,
			Character = character,
			Humanoid = nil,
			RootPart = nil,
			Head = nil,
			UpperTorso = nil,
			Connections = {},
		}
		CombatEngineImpl._populateCharacterEntry(entry, character)

		local idx = #self._entries + 1
		self._entries[idx] = entry
		self._entryIndexMap[entry] = idx

		if owner ~= nil then
			self._playerToEntry[owner] = entry
		else
			self._npcToEntry[character] = entry
		end

		return entry
	end

	function CombatEngineImpl._removeTargetEntry(self: any, entry: PlayerCacheEntry)
		if self._lockedEntry == entry then
			self._lockedEntry = nil
			self._lockedPart = nil
		end

		self:_restoreEntryHitboxes(entry)

		for _, conn in entry.Connections do
			conn:Disconnect()
		end
		table_clear(entry.Connections)

		if entry.Owner ~= nil then
			if self._playerToEntry[entry.Owner] == entry then
				self._playerToEntry[entry.Owner] = nil
			end
		else
			if self._npcToEntry[entry.Character] == entry then
				self._npcToEntry[entry.Character] = nil
			end
		end

		local idx = self._entryIndexMap[entry]
		if idx ~= nil then
			local lastIdx = #self._entries
			if idx ~= lastIdx then
				local lastEntry = self._entries[lastIdx]
				self._entries[idx] = lastEntry
				self._entryIndexMap[lastEntry] = idx
			end
			self._entries[lastIdx] = nil
			self._entryIndexMap[entry] = nil
		end
	end

	function CombatEngineImpl._registerPlayer(self: any, player: Player)
		if player.Character ~= nil then
			self:_addTargetModelEntry(player, player.Character)
		end

		table_insert(self._connections, player.CharacterAdded:Connect(function(character: Model)
			local existing = self._playerToEntry[player]
			if existing ~= nil then
				self:_removeTargetEntry(existing)
			end
			self:_addTargetModelEntry(player, character)
		end))

		table_insert(self._connections, player.CharacterRemoving:Connect(function(character: Model)
			local existing = self._playerToEntry[player]
			if existing ~= nil and existing.Character == character then
				self:_removeTargetEntry(existing)
			end
		end))
	end

	function CombatEngineImpl._unregisterPlayer(self: any, player: Player)
		local existing = self._playerToEntry[player]
		if existing ~= nil then
			self:_removeTargetEntry(existing)
		end
	end

	function CombatEngineImpl._tryRegisterStudioNpc(self: any, model: Instance)
		if not model:IsA("Model") or self._npcToEntry[model] ~= nil then
			return
		end
		if Players:GetPlayerFromCharacter(model) ~= nil then
			return
		end
		if self._localEntry ~= nil and self._localEntry.Character == model then
			return
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		if hum ~= nil and root ~= nil and root:IsA("BasePart") then
			self:_addTargetModelEntry(nil, model)
		end
	end

	function CombatEngineImpl._rebuildStudioNpcRegistry(self: any)
		for _, conn in self._npcConnections do
			conn:Disconnect()
		end
		table_clear(self._npcConnections)

		for i = #self._entries, 1, -1 do
			local entry = self._entries[i]
			if entry.Owner == nil then
				self:_removeTargetEntry(entry)
			end
		end

		if not self.Config.StudioNpcTargets then
			return
		end

		for _, desc in Workspace:GetDescendants() do
			if desc:IsA("Model") then
				self:_tryRegisterStudioNpc(desc)
			end
		end

		table_insert(self._npcConnections, Workspace.DescendantAdded:Connect(function(desc: Instance)
			if not self.Config.StudioNpcTargets then
				return
			end
			if desc:IsA("Model") then
				self:_tryRegisterStudioNpc(desc)
			elseif (desc:IsA("Humanoid") or (desc:IsA("BasePart") and desc.Name == "HumanoidRootPart"))
				and desc.Parent ~= nil
				and desc.Parent:IsA("Model")
			then
				self:_tryRegisterStudioNpc(desc.Parent)
			end
		end))

		table_insert(self._npcConnections, Workspace.DescendantRemoving:Connect(function(desc: Instance)
			if desc:IsA("Model") then
				local existing = self._npcToEntry[desc]
				if existing ~= nil then
					self:_removeTargetEntry(existing)
				end
			end
		end))
	end

	function CombatEngineImpl._isSameTeam(_self: any, targetPlayer: Player?): boolean
		if targetPlayer == nil then
			return false
		end
		local localTeam = LocalPlayer.Team
		local targetTeam = targetPlayer.Team

		if localTeam ~= nil and targetTeam ~= nil then
			if localTeam == targetTeam then
				return true
			end
			if localTeam.TeamColor == targetTeam.TeamColor then
				return true
			end
			return false
		end

		if not LocalPlayer.Neutral and not targetPlayer.Neutral then
			return LocalPlayer.TeamColor == targetPlayer.TeamColor
		end
		return false
	end

	function CombatEngineImpl._isEntryAlive(entry: PlayerCacheEntry): boolean
		if entry.Character.Parent == nil then
			return false
		end
		local hum = entry.Humanoid
		if hum == nil or hum.Parent == nil or hum.Health <= 0 then
			return false
		end
		return true
	end

	function CombatEngineImpl._isLineOfSightClear(
		self: any,
		origin: Vector3,
		targetPos: Vector3,
		targetChar: Model,
		targetPart: BasePart
	): boolean
		local offset = targetPos - origin
		local totalDistance = offset.Magnitude
		if totalDistance < 1e-4 then
			return true
		end

		local unitDirection = offset / totalDistance
		local currentOrigin = origin
		local remainingDistance = totalDistance
		local rayParams = self._raycastParams
		local ignoreTransparent = self.Config.WallCheckIgnoreTransparent

		for _ = 1, 3 do
			local hitResult = Workspace:Raycast(currentOrigin, unitDirection * remainingDistance, rayParams)
			if hitResult == nil then
				return true
			end

			local hitInst = hitResult.Instance
			if hitInst == targetPart or hitInst:IsDescendantOf(targetChar) then
				return true
			end

			if ignoreTransparent and hitInst:IsA("BasePart") and not hitInst.CanCollide and hitInst.Transparency >= 0.9 then
				local step = hitResult.Distance + 0.05
				if step >= remainingDistance then
					return true
				end
				remainingDistance -= step
				currentOrigin = hitResult.Position + unitDirection * 0.05
			else
				return false
			end
		end

		return false
	end

	function CombatEngineImpl._resolveTargetPart(
		self: any,
		entry: PlayerCacheEntry,
		camera: Camera,
		crosshairX: number,
		crosshairY: number
	): BasePart?
		local mode = self.Config.TargetPart

		if mode == "Head" then
			local part = entry.Head or entry.RootPart or entry.UpperTorso
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "HumanoidRootPart" then
			local part = entry.RootPart or entry.UpperTorso or entry.Head
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "UpperTorso" then
			local part = entry.UpperTorso or entry.RootPart or entry.Head
			return if part ~= nil and part.Parent ~= nil then part else nil
		elseif mode == "Random" then
			local slot = self._randomPartSlot
			local selected: BasePart? = nil
			if slot == 1 then
				selected = entry.Head or entry.UpperTorso or entry.RootPart
			elseif slot == 2 then
				selected = entry.UpperTorso or entry.RootPart or entry.Head
			else
				selected = entry.RootPart or entry.Head or entry.UpperTorso
			end
			return if selected ~= nil and selected.Parent ~= nil then selected else nil
		end

		-- Chế độ Nearest: chọn bộ phận gần tâm ngắm nhất mà không cấp phát bảng
		local bestPart: BasePart? = nil
		local bestDistSq = math.huge

		local head = entry.Head
		if head ~= nil and head.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(head.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = head
				end
			end
		end

		local torso = entry.UpperTorso
		if torso ~= nil and torso.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(torso.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = torso
				end
			end
		end

		local root = entry.RootPart
		if root ~= nil and root.Parent ~= nil then
			local vp = camera:WorldToViewportPoint(root.Position)
			if vp.Z > 0 then
				local dx = vp.X - crosshairX
				local dy = vp.Y - crosshairY
				local dSq = dx * dx + dy * dy
				if dSq < bestDistSq then
					bestDistSq = dSq
					bestPart = root
				end
			end
		end

		if bestPart ~= nil then
			return bestPart
		end
		local fallback = root or head or torso
		return if fallback ~= nil and fallback.Parent ~= nil then fallback else nil
	end

	function CombatEngineImpl._isLockedTargetStillValid(
		self: any,
		entry: PlayerCacheEntry,
		camera: Camera,
		cameraPos: Vector3,
		crosshairX: number,
		crosshairY: number
	): BasePart?
		if not CombatEngineImpl._isEntryAlive(entry) then
			return nil
		end
		if self.Config.TeamCheck and self:_isSameTeam(entry.Owner) then
			return nil
		end

		local part = self:_resolveTargetPart(entry, camera, crosshairX, crosshairY)
		if part == nil then
			return nil
		end

		local vp = camera:WorldToViewportPoint(part.Position)
		if vp.Z <= 0 then
			return nil
		end

		local stickyFov = self.Config.FovRadius * self.Config.StickyFovMultiplier
		local dx = vp.X - crosshairX
		local dy = vp.Y - crosshairY
		if (dx * dx + dy * dy) > (stickyFov * stickyFov) then
			return nil
		end

		if self.Config.WallCheck and not self:_isLineOfSightClear(cameraPos, part.Position, entry.Character, part) then
			return nil
		end

		return part
	end

	function CombatEngineImpl._acquireBestTarget(
		self: any,
		camera: Camera,
		cameraPos: Vector3,
		localOriginPos: Vector3,
		crosshairX: number,
		crosshairY: number
	): (PlayerCacheEntry?, BasePart?)
		local cfg = self.Config
		local fovSq = cfg.FovRadius * cfg.FovRadius
		local priority = cfg.TargetPriority
		local teamCheck = cfg.TeamCheck
		local wallCheck = cfg.WallCheck

		local bestEntry: PlayerCacheEntry? = nil
		local bestPart: BasePart? = nil
		local bestMetric = math.huge
		local bestTieBreak = math.huge

		local entries = self._entries
		for i = 1, #entries do
			local entry = entries[i]
			if not CombatEngineImpl._isEntryAlive(entry) then
				continue
			end
			if teamCheck and self:_isSameTeam(entry.Owner) then
				continue
			end

			local part = self:_resolveTargetPart(entry, camera, crosshairX, crosshairY)
			if part == nil then
				continue
			end

			local vp = camera:WorldToViewportPoint(part.Position)
			if vp.Z <= 0 then
				continue
			end

			local dx = vp.X - crosshairX
			local dy = vp.Y - crosshairY
			local screenDistSq = dx * dx + dy * dy
			if screenDistSq > fovSq then
				continue
			end

			if wallCheck and not self:_isLineOfSightClear(cameraPos, part.Position, entry.Character, part) then
				continue
			end

			local metric: number
			if priority == "Crosshair" then
				metric = screenDistSq
			elseif priority == "Distance" then
				local delta = part.Position - localOriginPos
				metric = delta:Dot(delta)
			else
				local hum = entry.Humanoid :: Humanoid
				metric = hum.Health
			end

			if metric < bestMetric or (metric == bestMetric and screenDistSq < bestTieBreak) then
				bestMetric = metric
				bestTieBreak = screenDistSq
				bestEntry = entry
				bestPart = part
			end
		end

		return bestEntry, bestPart
	end

	function CombatEngineImpl._computePredictedPosition(self: any, targetPart: BasePart, originPos: Vector3): Vector3
		local cfg = self.Config
		local rawPos = targetPart.Position

		if not cfg.PredictionEnabled and not cfg.GravityDropCompensation then
			return rawPos
		end

		local velocity = targetPart.AssemblyLinearVelocity
		if velocity:Dot(velocity) < 0.0025 then
			velocity = VECTOR3_ZERO
		end

		local pingLead = if cfg.UsePingCompensation then self._cachedPingSeconds * cfg.PingCompensationScale else 0
		local delta = rawPos - originPos
		local distance = delta.Magnitude

		local flightTime = 0
		if cfg.ProjectileSpeed > 0 then
			flightTime = distance / cfg.ProjectileSpeed
			local estimatedPos = rawPos + velocity * (flightTime + pingLead + cfg.PredictionFactor)
			flightTime = (estimatedPos - originPos).Magnitude / cfg.ProjectileSpeed
		end

		local predictedPos = rawPos
		if cfg.PredictionEnabled then
			local totalLeadTime = flightTime + pingLead + cfg.PredictionFactor
			local offset = velocity * totalLeadTime
			local maxOffset = cfg.MaxPredictionOffset
			if offset:Dot(offset) > (maxOffset * maxOffset) then
				offset = offset.Unit * maxOffset
			end
			predictedPos += offset
		end

		if cfg.GravityDropCompensation then
			local gravity = if cfg.ProjectileGravity > 0 then cfg.ProjectileGravity else Workspace.Gravity
			local dropTime = if cfg.ProjectileSpeed > 0 then flightTime else (distance / cfg.FallbackBallisticSpeed)
			local dropHeight = 0.5 * gravity * dropTime * dropTime * cfg.GravityDropScale
			predictedPos += Vector3.new(0, dropHeight, 0)
		end

		return predictedPos
	end

	function CombatEngineImpl._restorePartState(self: any, state: ExpandedPartState)
		local part = state.Part
		if part.Parent ~= nil then
			part.Size = state.OriginalSize
			part.Transparency = state.OriginalTransparency
			part.Material = state.OriginalMaterial
			part.Color = state.OriginalColor
			part.CanCollide = state.OriginalCanCollide
			part.Massless = state.OriginalMassless
		end
		if self._expandedParts[part] ~= nil then
			self._expandedParts[part] = nil
			self._expandedCount = math_max(0, self._expandedCount - 1)
		end
	end

	function CombatEngineImpl._restoreEntryHitboxes(self: any, entry: PlayerCacheEntry)
		for _, state in self._expandedParts do
			if state.OwnerEntry == entry then
				self:_restorePartState(state)
			end
		end
	end

	function CombatEngineImpl._restoreAllHitboxes(self: any)
		if self._expandedCount == 0 then
			return
		end
		for _, state in self._expandedParts do
			self:_restorePartState(state)
		end
		self._expandedCount = 0
	end

	function CombatEngineImpl._resolveHitboxPartForEntry(entry: PlayerCacheEntry, mode: HitboxPartMode): BasePart?
		if mode == "Head" then
			return if entry.Head ~= nil and entry.Head.Parent ~= nil then entry.Head else nil
		elseif mode == "UpperTorso" then
			return if entry.UpperTorso ~= nil and entry.UpperTorso.Parent ~= nil then entry.UpperTorso else nil
		end
		return if entry.RootPart ~= nil and entry.RootPart.Parent ~= nil then entry.RootPart else nil
	end

	function CombatEngineImpl._stepHitboxExpander(self: any)
		local cfg = self.Config
		if not cfg.HitboxExpanderEnabled or cfg.HitboxScale <= 1 then
			self:_restoreAllHitboxes()
			return
		end

		local scale = cfg.HitboxScale
		local targetTransparency = cfg.HitboxTransparency
		local targetMaterial = cfg.HitboxMaterial
		local targetColor = cfg.HitboxColor
		local disableCollision = cfg.HitboxDisableCollision
		local teamCheck = cfg.TeamCheck
		local partMode = cfg.HitboxPart

		for part, state in self._expandedParts do
			local entry = state.OwnerEntry
			local validEntry = self._entryIndexMap[entry] ~= nil and CombatEngineImpl._isEntryAlive(entry)
			local isEnemy = validEntry and (not teamCheck or not self:_isSameTeam(entry.Owner))
			local expectedPart = if isEnemy then CombatEngineImpl._resolveHitboxPartForEntry(entry, partMode) else nil
			if part.Parent == nil or not isEnemy or part ~= expectedPart then
				self:_restorePartState(state)
			end
		end

		local entries = self._entries
		for i = 1, #entries do
			local entry = entries[i]
			if not CombatEngineImpl._isEntryAlive(entry) then
				continue
			end
			if teamCheck and self:_isSameTeam(entry.Owner) then
				continue
			end

			local part = CombatEngineImpl._resolveHitboxPartForEntry(entry, partMode)
			if part == nil then
				continue
			end

			local state = self._expandedParts[part]
			if state == nil then
				state = {
					Part = part,
					OwnerEntry = entry,
					OriginalSize = part.Size,
					OriginalTransparency = part.Transparency,
					OriginalMaterial = part.Material,
					OriginalColor = part.Color,
					OriginalCanCollide = part.CanCollide,
					OriginalMassless = part.Massless,
				}
				self._expandedParts[part] = state
				self._expandedCount += 1
			end

			local desiredSize = state.OriginalSize * scale
			if part.Size ~= desiredSize then
				part.Size = desiredSize
			end
			if part.Transparency ~= targetTransparency then
				part.Transparency = targetTransparency
			end
			if part.Material ~= targetMaterial then
				part.Material = targetMaterial
			end
			if part.Color ~= targetColor then
				part.Color = targetColor
			end
			if disableCollision then
				if part.CanCollide then
					part.CanCollide = false
				end
				if not part.Massless then
					part.Massless = true
				end
			end
		end
	end

	function CombatEngineImpl._resolveParryRemote(self: any)
		if self.Config.ParryEvent ~= nil and self.Config.ParryEvent.Parent ~= nil then
			self._cachedParryRemote = self.Config.ParryEvent
			return
		end
		for _, desc in ReplicatedStorage:GetDescendants() do
			if desc:IsA("RemoteEvent") and self._parryEventNameSet[string_lower(desc.Name)] then
				self._cachedParryRemote = desc
				return
			end
		end
	end

	function CombatEngineImpl._isMatchingProjectile(self: any, part: BasePart): boolean
		if part:IsA("Terrain") then
			return false
		end
		if part:GetAttribute("Parryable") == true or part:GetAttribute("realBall") == true then
			return true
		end
		if self._localEntry ~= nil and part:IsDescendantOf(self._localEntry.Character) then
			return false
		end
		for i = 1, #self._entries do
			if part:IsDescendantOf(self._entries[i].Character) then
				return false
			end
		end

		local parent = part.Parent
		while parent ~= nil and parent ~= Workspace do
			if self._projectileFolderSet[string_lower(parent.Name)] then
				return true
			end
			parent = parent.Parent
		end

		local lowerName = string_lower(part.Name)
		local keywords = self._projectileKeywordsLower
		for i = 1, #keywords do
			if string_find(lowerName, keywords[i], 1, true) then
				return true
			end
		end

		return false
	end

	function CombatEngineImpl._tryRegisterProjectile(self: any, instance: Instance)
		if not instance:IsA("BasePart") then
			return
		end
		if self._projectileIndexMap[instance] ~= nil then
			return
		end
		if not self:_isMatchingProjectile(instance) then
			return
		end

		local idx = #self._trackedProjectiles + 1
		self._trackedProjectiles[idx] = instance
		self._projectileIndexMap[instance] = idx
	end

	function CombatEngineImpl._unregisterProjectile(self: any, part: BasePart)
		self._projectileParryTimestamps[part] = nil

		local idx = self._projectileIndexMap[part]
		if idx == nil then
			return
		end

		local lastIdx = #self._trackedProjectiles
		if idx ~= lastIdx then
			local lastPart = self._trackedProjectiles[lastIdx]
			self._trackedProjectiles[idx] = lastPart
			self._projectileIndexMap[lastPart] = idx
		end
		self._trackedProjectiles[lastIdx] = nil
		self._projectileIndexMap[part] = nil
	end

	function CombatEngineImpl._scanInitialProjectiles(self: any)
		table_clear(self._trackedProjectiles)
		table_clear(self._projectileIndexMap)
		table_clear(self._projectileParryTimestamps)

		for _, desc in Workspace:GetDescendants() do
			self:_tryRegisterProjectile(desc)
		end
	end

	function CombatEngineImpl._triggerParryAction(self: any, projectile: BasePart, timeToImpact: number): boolean
		local cfg = self.Config
		local triggered = false

		local remote = cfg.ParryEvent or self._cachedParryRemote
		if remote ~= nil and remote.Parent ~= nil then
			local ok = pcall(fireParryRemoteSafe, remote)
			if ok then
				triggered = true
			end
		end

		if not triggered and cfg.UseVirtualInputFallback and self._vimAvailable and self._vimService ~= nil then
			local keybind = cfg.ParryKeybind
			if keybind.EnumType == Enum.KeyCode then
				local key = keybind :: Enum.KeyCode
				local ok = pcall(sendVimKeySafe, self._vimService, key, true)
				if ok then
					task.delay(0.03, releaseVimKeySafe, self._vimService, key)
					triggered = true
				else
					self._vimAvailable = false
				end
			elseif keybind.EnumType == Enum.UserInputType then
				local mouseBtn = if keybind == Enum.UserInputType.MouseButton2 then 1 else 0
				local mouseLoc = UserInputService:GetMouseLocation()
				local ok = pcall(sendVimMouseSafe, self._vimService, mouseLoc.X, mouseLoc.Y, mouseBtn, true)
				if ok then
					task.delay(0.03, releaseVimMouseSafe, self._vimService, mouseLoc.X, mouseLoc.Y, mouseBtn)
					triggered = true
				else
					self._vimAvailable = false
				end
			end
		end

		if not triggered and cfg.UseToolActivateFallback and self._localEntry ~= nil then
			local localChar = self._localEntry.Character
			for _, child in localChar:GetChildren() do
				if child:IsA("Tool") then
					local ok = pcall(activateToolSafe, child)
					if ok then
						triggered = true
						break
					end
				end
			end
		end

		if triggered and self.OnParryTriggered ~= nil then
			self.OnParryTriggered(projectile, timeToImpact)
		end

		return triggered
	end

	function CombatEngineImpl._performSmartDodge(
		self: any,
		localRoot: BasePart,
		localHum: Humanoid,
		projectileVelocity: Vector3
	)
		if localHum.SeatPart ~= nil then
			return
		end

		local localPos = localRoot.Position
		local sideVec = Vector3.new(-projectileVelocity.Z, 0, projectileVelocity.X)
		if sideVec:Dot(sideVec) < 0.001 then
			local right = localRoot.CFrame.RightVector
			sideVec = Vector3.new(right.X, 0, right.Z)
			if sideVec:Dot(sideVec) < 0.001 then
				sideVec = Vector3.new(1, 0, 0)
			end
		end
		local sideDir = sideVec.Unit

		local rightWall = Workspace:Raycast(localPos, sideDir * 6, self._raycastParams)
		local leftWall = Workspace:Raycast(localPos, -sideDir * 6, self._raycastParams)

		local chosenDir = sideDir
		if rightWall ~= nil and leftWall == nil then
			chosenDir = -sideDir
		elseif rightWall ~= nil and leftWall ~= nil then
			chosenDir = if leftWall.Distance > rightWall.Distance then -sideDir else sideDir
		else
			local groundCheck = Workspace:Raycast(localPos + sideDir * 4, Vector3.new(0, -14, 0), self._raycastParams)
			if groundCheck == nil then
				chosenDir = -sideDir
			end
		end

		localHum:Move(chosenDir, false)
		if self.Config.AutoDodgeDashSpeed > 0 then
			local currentVel = localRoot.AssemblyLinearVelocity
			localRoot.AssemblyLinearVelocity = Vector3.new(
				chosenDir.X * self.Config.AutoDodgeDashSpeed,
				currentVel.Y,
				chosenDir.Z * self.Config.AutoDodgeDashSpeed
			)
		end
	end

	function CombatEngineImpl._stepAutoDefense(self: any, now: number)
		local cfg = self.Config
		if not cfg.AutoParryEnabled and not cfg.AutoDodgeEnabled then
			return
		end

		local localEntry = self._localEntry
		if localEntry == nil or not CombatEngineImpl._isEntryAlive(localEntry) then
			return
		end

		local localRoot = localEntry.RootPart
		local localHum = localEntry.Humanoid
		if localRoot == nil or localRoot.Parent == nil or localHum == nil then
			return
		end

		local localPos = localRoot.Position
		local minSpeedSq = cfg.MinProjectileSpeed * cfg.MinProjectileSpeed
		local maxScanSq = cfg.MaxProjectileScanDistance * cfg.MaxProjectileScanDistance
		local pingOffset = self._cachedPingSeconds * cfg.ParryPingScale

		local projectiles = self._trackedProjectiles
		for i = #projectiles, 1, -1 do
			local part = projectiles[i]
			if part.Parent == nil then
				self:_unregisterProjectile(part)
				continue
			end

			local vel = part.AssemblyLinearVelocity
			local speedSq = vel:Dot(vel)
			if speedSq < minSpeedSq then
				continue
			end

			local toPlayer = localPos - part.Position
			local dot = vel:Dot(toPlayer)
			if dot <= 0 then
				continue
			end

			local distSq = toPlayer:Dot(toPlayer)
			if distSq > maxScanSq then
				continue
			end

			local partRadius = part.Size.Magnitude * 0.5
			if cfg.RequireIncomingTrajectory then
				local tClosest = dot / speedSq
				local closestPoint = part.Position + vel * tClosest
				local missVec = closestPoint - localPos
				local approachRadius = cfg.ParryApproachRadius + partRadius
				if missVec:Dot(missVec) > (approachRadius * approachRadius) then
					continue
				end
			end

			local dist = math_sqrt(distSq)
			local closingSpeed = dot / math_max(dist, 0.001)
			local surfaceDist = math_max(0, dist - (partRadius + cfg.CharacterHitRadius))
			local rawTimeToImpact = surfaceDist / math_max(closingSpeed, 0.001)
			local adjustedTimeToImpact = rawTimeToImpact - pingOffset

			if cfg.AutoParryEnabled and (adjustedTimeToImpact <= cfg.ParryReactionTime or surfaceDist <= cfg.ParryDistanceThreshold) then
				if (now - self._lastParryTime) >= cfg.ParryCooldown then
					local lastPartTime = self._projectileParryTimestamps[part]
					if lastPartTime == nil or (now - lastPartTime) >= cfg.PerProjectileParryCooldown then
						if self:_triggerParryAction(part, adjustedTimeToImpact) then
							self._lastParryTime = now
							self._projectileParryTimestamps[part] = now
						end
					end
				end
			end

			if cfg.AutoDodgeEnabled and adjustedTimeToImpact <= cfg.DodgeReactionTime then
				if (now - self._lastDodgeTime) >= cfg.DodgeCooldown then
					self:_performSmartDodge(localRoot, localHum, vel)
					self._lastDodgeTime = now
				end
			end
		end
	end

	function CombatEngineImpl._updatePingCache(self: any, now: number)
		if (now - self._lastPingUpdateTime) < 0.15 then
			return
		end
		self._lastPingUpdateTime = now

		local pingItem = self._pingStatsItem
		if pingItem == nil or pingItem.Parent == nil then
			local networkStats = StatsService:FindFirstChild("Network")
			if networkStats ~= nil then
				local serverStats = networkStats:FindFirstChild("ServerStatsItem")
				if serverStats ~= nil then
					pingItem = serverStats:FindFirstChild("Data Ping")
					self._pingStatsItem = pingItem
				end
			end
		end

		if pingItem ~= nil then
			local ok, pingMs = pcall(readStatsItemSafe, pingItem)
			if ok and type(pingMs) == "number" and pingMs >= 0 then
				self._cachedPingSeconds = pingMs / 1000
				self._stateSnapshot.CurrentPingMs = pingMs
				return
			end
		end

		local okNet, netSec = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
		if okNet and type(netSec) == "number" and netSec >= 0 then
			self._cachedPingSeconds = netSec
			self._stateSnapshot.CurrentPingMs = netSec * 1000
			return
		end

		self._cachedPingSeconds = 0
		self._stateSnapshot.CurrentPingMs = 0
	end

	function CombatEngineImpl._stepRender(self: any, dt: number)
		if self._destroyed then
			return
		end

		local now = os_clock()
		local cfg = self.Config

		self:_updatePingCache(now)

		if cfg.TargetPart == "Random" and (now - self._lastRandomSwitchTime) >= cfg.RandomPartInterval then
			self._lastRandomSwitchTime = now
			local step = sharedRng:NextInteger(1, 2)
			self._randomPartSlot = ((self._randomPartSlot + step - 1) % 3) + 1
		end

		self:_stepHitboxExpander()
		self:_stepAutoDefense(now)

		local camera = self._camera
		if camera == nil then
			camera = Workspace.CurrentCamera
			self._camera = camera
		end

		local crosshairX = 0
		local crosshairY = 0
		if camera ~= nil then
			if cfg.FovOrigin == "Mouse" then
				local mousePos = UserInputService:GetMouseLocation()
				crosshairX = mousePos.X
				crosshairY = mousePos.Y
			else
				local viewport = camera.ViewportSize
				crosshairX = viewport.X * 0.5
				crosshairY = viewport.Y * 0.5
			end
		end

		local shouldAim = cfg.AimEnabled and (self._isAiming or cfg.AimKeyName == "None" or cfg.AimKeyName == "")
		if shouldAim and camera ~= nil then
			local cameraPos = camera.CFrame.Position
			local localOriginPos = if self._localEntry ~= nil and self._localEntry.RootPart ~= nil
				then self._localEntry.RootPart.Position
				else cameraPos

			local activeEntry: PlayerCacheEntry? = nil
			local activePart: BasePart? = nil

			if cfg.StickyTarget and self._lockedEntry ~= nil then
				local validPart = self:_isLockedTargetStillValid(
					self._lockedEntry,
					camera,
					cameraPos,
					crosshairX,
					crosshairY
				)
				if validPart ~= nil then
					activeEntry = self._lockedEntry
					activePart = validPart
				end
			end

			if activeEntry == nil or activePart == nil then
				activeEntry, activePart = self:_acquireBestTarget(
					camera,
					cameraPos,
					localOriginPos,
					crosshairX,
					crosshairY
				)
			end

			self._lockedEntry = activeEntry
			self._lockedPart = activePart

			if activeEntry ~= nil and activePart ~= nil then
				local aimPosition = self:_computePredictedPosition(activePart, cameraPos)
				if (aimPosition - cameraPos):Dot(aimPosition - cameraPos) > 1e-6 then
					local targetCFrame = CFRAME_LOOK_AT(cameraPos, aimPosition)
					local smoothness = math_clamp(cfg.Smoothness, 1, 20)
					if smoothness <= 1 then
						camera.CFrame = targetCFrame
					else
						local alpha = math_clamp(dt * (22 - smoothness), 0, 1)
						camera.CFrame = camera.CFrame:Lerp(targetCFrame, alpha)
					end
				end
			end
		else
			self._lockedEntry = nil
			self._lockedPart = nil
		end

		local state = self._stateSnapshot
		local hasLocked = self._lockedEntry ~= nil and self._lockedPart ~= nil
		state.IsAiming = shouldAim
		state.HasLockedTarget = hasLocked
		state.TrackedProjectileCount = #self._trackedProjectiles
		state.ExpandedHitboxCount = self._expandedCount
		state.LastParryTime = self._lastParryTime

		if hasLocked and self._lockedEntry ~= nil and self._lockedPart ~= nil then
			local snap = self._targetSnapshot
			local hum = self._lockedEntry.Humanoid
			snap.Name = if self._lockedEntry.Owner ~= nil
				then self._lockedEntry.Owner.DisplayName
				else self._lockedEntry.Character.Name
			snap.Health = if hum ~= nil then hum.Health else 0
			snap.MaxHealth = if hum ~= nil then hum.MaxHealth else 100
			snap.PartName = self._lockedPart.Name
			snap.OwnerPlayer = self._lockedEntry.Owner
			snap.Character = self._lockedEntry.Character
			if camera ~= nil then
				snap.Distance = (self._lockedPart.Position - camera.CFrame.Position).Magnitude
			else
				snap.Distance = 0
			end
			state.LockedTarget = snap
		else
			state.LockedTarget = nil
		end

		if self.OnStateChanged ~= nil then
			local stateChanged = (shouldAim ~= self._lastNotifyAiming) or (hasLocked ~= self._lastNotifyLocked)
			if stateChanged or (hasLocked and (now - self._lastNotifyTime) >= 0.1) then
				self._lastNotifyAiming = shouldAim
				self._lastNotifyLocked = hasLocked
				self._lastNotifyTime = now
				self.OnStateChanged(state)
			end
		end
	end

	return {
		CombatEngine = CombatEngineImpl,
	}
end)()

return Combat

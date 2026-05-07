local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local MapBuilder = require(script.Parent.Parent.Managers.MapBuilder)
local NpcManager = require(script.Parent.Parent.Managers.NpcManager)
local PlayerDataManager = require(script.Parent.Parent.Managers.PlayerDataManager)
local PoopManager = require(script.Parent.Parent.Managers.PoopManager)
local PigeonManager = require(script.Parent.Parent.Managers.PigeonManager)
local ShopManager = require(script.Parent.Parent.Managers.ShopManager)

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local worldFolder = Instance.new("Folder")
worldFolder.Name = "GuguRuntime"
worldFolder.Parent = workspace

local function ensureRemote(name)
	local remote = remotesFolder:FindFirstChild(name)

	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotesFolder
	end

	return remote
end

local function applyMovement(player, wantsSprint)
	local data = PlayerDataManager.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not data or not humanoid then
		return
	end

	local speedBonus = PlayerDataManager.hasItem(player, GameConfig.SHOP_ITEM_ID) and GameConfig.SNEAKER_SPEED_BONUS or 0

	if wantsSprint and data.Stamina >= GameConfig.STAMINA_MIN_TO_SPRINT then
		humanoid.WalkSpeed = GameConfig.PLAYER_SPRINT_SPEED + speedBonus
	else
		humanoid.WalkSpeed = GameConfig.PLAYER_DEFAULT_SPEED + speedBonus
	end
end

local function setupCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.MaxHealth = GameConfig.PLAYER_MAX_HEALTH
	humanoid.Health = GameConfig.PLAYER_MAX_HEALTH
	humanoid.WalkSpeed = GameConfig.PLAYER_DEFAULT_SPEED
	ShopManager.applyOwnedItems(player)
end

ensureRemote(RemoteNames.UpdateHud)
ensureRemote(RemoteNames.RequestSprint)
ensureRemote(RemoteNames.ShowToast)

local mapFolder = MapBuilder.build()
PlayerDataManager.init(remotesFolder)
PoopManager.init(PlayerDataManager, worldFolder, remotesFolder)
PigeonManager.init(PoopManager, worldFolder)
ShopManager.init(PlayerDataManager, mapFolder, remotesFolder)
NpcManager.init(PlayerDataManager, mapFolder, remotesFolder)
PigeonManager.start()

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		setupCharacter(player, character)
	end)
end)

ensureRemote(RemoteNames.RequestSprint).OnServerEvent:Connect(function(player, wantsSprint)
	if typeof(wantsSprint) ~= "boolean" then
		return
	end

	applyMovement(player, wantsSprint)
end)

task.spawn(function()
	while true do
		for _, player in Players:GetPlayers() do
			local data = PlayerDataManager.get(player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if data and humanoid then
				local speedBonus = PlayerDataManager.hasItem(player, GameConfig.SHOP_ITEM_ID) and GameConfig.SNEAKER_SPEED_BONUS or 0
				local defaultSpeed = GameConfig.PLAYER_DEFAULT_SPEED + speedBonus
				local isSprinting = humanoid.WalkSpeed > defaultSpeed
				local delta = GameConfig.STAMINA_UPDATE_INTERVAL
				local nextStamina = data.Stamina

				if isSprinting and humanoid.MoveDirection.Magnitude > 0 then
					nextStamina -= GameConfig.STAMINA_DRAIN_PER_SECOND * delta
				else
					nextStamina += GameConfig.STAMINA_RECOVER_PER_SECOND * delta
				end

				PlayerDataManager.setStamina(player, nextStamina)

				if nextStamina <= 0 then
					humanoid.WalkSpeed = defaultSpeed
				end
			end
		end

		task.wait(GameConfig.STAMINA_UPDATE_INTERVAL)
	end
end)

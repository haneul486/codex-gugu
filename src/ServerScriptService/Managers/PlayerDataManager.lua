local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local PlayerDataManager = {}

local playerData = {}
local remotesFolder

local function getRemote(name)
	return remotesFolder:FindFirstChild(name)
end

local function fireHud(player)
	local data = playerData[player]
	local remote = getRemote(RemoteNames.UpdateHud)

	if data and remote then
		remote:FireClient(player, data)
	end
end

local function createLeaderstats(player, data)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local money = Instance.new("IntValue")
	money.Name = "Money"
	money.Value = data.Money
	money.Parent = leaderstats
end

function PlayerDataManager.init(folder)
	remotesFolder = folder

	Players.PlayerAdded:Connect(function(player)
		local data = {
			Money = GameConfig.STARTING_MONEY,
			HP = GameConfig.PLAYER_MAX_HEALTH,
			Stamina = GameConfig.STAMINA_MAX,
			Dodges = 0,
			QuestText = GameConfig.QUEST_START_TEXT,
			QuestComplete = false,
			Inventory = {},
		}

		playerData[player] = data
		createLeaderstats(player, data)
		fireHud(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		playerData[player] = nil
	end)
end

function PlayerDataManager.get(player)
	return playerData[player]
end

function PlayerDataManager.addMoney(player, amount)
	local data = playerData[player]
	if not data then
		return
	end

	data.Money += amount

	local leaderstats = player:FindFirstChild("leaderstats")
	local money = leaderstats and leaderstats:FindFirstChild("Money")
	if money then
		money.Value = data.Money
	end

	fireHud(player)
end

function PlayerDataManager.damage(player, amount)
	local data = playerData[player]
	if not data then
		return
	end

	data.HP = math.max(0, data.HP - amount)

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Health = math.min(humanoid.Health, data.HP)
	end

	fireHud(player)
end

function PlayerDataManager.setStamina(player, value)
	local data = playerData[player]
	if not data then
		return
	end

	data.Stamina = math.clamp(value, 0, GameConfig.STAMINA_MAX)
	fireHud(player)
end

function PlayerDataManager.addDodge(player)
	local data = playerData[player]
	if not data then
		return
	end

	data.Dodges += 1

	if data.Dodges >= GameConfig.QUEST_DODGES_REQUIRED and not data.QuestComplete then
		data.QuestComplete = true
		data.QuestText = GameConfig.QUEST_COMPLETE_TEXT
		PlayerDataManager.addMoney(player, GameConfig.QUEST_REWARD)
	end

	fireHud(player)
end

function PlayerDataManager.hasItem(player, itemId)
	local data = playerData[player]
	return data and data.Inventory[itemId] == true
end

function PlayerDataManager.spendMoney(player, amount)
	local data = playerData[player]
	if not data or data.Money < amount then
		return false
	end

	data.Money -= amount

	local leaderstats = player:FindFirstChild("leaderstats")
	local money = leaderstats and leaderstats:FindFirstChild("Money")
	if money then
		money.Value = data.Money
	end

	fireHud(player)
	return true
end

function PlayerDataManager.grantItem(player, itemId)
	local data = playerData[player]
	if not data then
		return
	end

	data.Inventory[itemId] = true
	fireHud(player)
end

function PlayerDataManager.getQuestHint(player)
	local data = playerData[player]
	if not data then
		return "Walk around Seocho and watch the sky."
	end

	if data.QuestComplete then
		if data.Inventory[GameConfig.SHOP_ITEM_ID] then
			return "Nice sneakers. Next goal: survive longer and stack money."
		end

		return "You earned sneaker money. Visit Seocho Mart."
	end

	local remaining = math.max(0, GameConfig.QUEST_DODGES_REQUIRED - data.Dodges)
	return "Dodge " .. remaining .. " more pigeon drops near the street."
end

return PlayerDataManager

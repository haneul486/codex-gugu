local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local ShopManager = {}

local dataManager
local remotesFolder

local function toast(player, message)
	local remote = remotesFolder and remotesFolder:FindFirstChild(RemoteNames.ShowToast)
	if remote then
		remote:FireClient(player, message)
	end
end

local function getHumanoid(player)
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function applySneakerBonus(player)
	local humanoid = getHumanoid(player)
	if humanoid then
		humanoid.WalkSpeed = GameConfig.PLAYER_DEFAULT_SPEED + GameConfig.SNEAKER_SPEED_BONUS
	end
end

local function createPrompt(parent)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SneakerShopPrompt"
	prompt.ActionText = "Buy Sneakers"
	prompt.ObjectText = GameConfig.SHOP_ITEM_NAME .. " - " .. GameConfig.SHOP_ITEM_PRICE .. " Won"
	prompt.MaxActivationDistance = GameConfig.SHOP_PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return prompt
end

function ShopManager.init(manager, folder, remoteFolder)
	dataManager = manager
	remotesFolder = remoteFolder

	local shopPart = folder:FindFirstChild("ConvenienceStore")
	if not shopPart then
		return
	end

	local prompt = createPrompt(shopPart)
	prompt.Triggered:Connect(function(player)
		if dataManager.hasItem(player, GameConfig.SHOP_ITEM_ID) then
			toast(player, "Already wearing comfy sneakers")
			return
		end

		if not dataManager.spendMoney(player, GameConfig.SHOP_ITEM_PRICE) then
			toast(player, "Need " .. GameConfig.SHOP_ITEM_PRICE .. " Won for sneakers")
			return
		end

		dataManager.grantItem(player, GameConfig.SHOP_ITEM_ID)
		applySneakerBonus(player)
		toast(player, "Sneakers equipped. Run feels better")
	end)
end

function ShopManager.applyOwnedItems(player)
	if dataManager.hasItem(player, GameConfig.SHOP_ITEM_ID) then
		applySneakerBonus(player)
	end
end

return ShopManager

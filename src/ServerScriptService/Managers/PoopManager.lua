local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local ObjectPool = require(ReplicatedStorage.Shared.ObjectPool)
local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local PoopManager = {}

local pool
local dataManager
local activeFolder
local remotesFolder

local function getRoot(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function createPoopPart()
	local part = Instance.new("Part")
	part.Name = "GuguPoop"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.2, 1.2, 1.2)
	part.Color = Color3.fromRGB(85, 76, 55)
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = true
	part.Anchored = true
	return part
end

local function nearestPlayers(position, radius)
	local results = {}

	for _, player in Players:GetPlayers() do
		local root = getRoot(player)
		if root and (root.Position - position).Magnitude <= radius then
			table.insert(results, player)
		end
	end

	return results
end

local function toast(player, message)
	local remote = remotesFolder and remotesFolder:FindFirstChild(RemoteNames.ShowToast)
	if remote then
		remote:FireClient(player, message)
	end
end

function PoopManager.init(manager, folder, remoteFolder)
	dataManager = manager
	activeFolder = folder
	remotesFolder = remoteFolder
	pool = ObjectPool.new(GameConfig.POOP_POOL_SIZE, createPoopPart)
end

function PoopManager.dropAt(position)
	local poop = pool:acquire()
	local startPosition = position + Vector3.new(0, GameConfig.POOP_FALL_HEIGHT, 0)
	local endPosition = position
	local alreadyHit = {}

	poop.Position = startPosition
	poop.Parent = activeFolder

	local touchConnection
	touchConnection = poop.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)

		if player and not alreadyHit[player] then
			alreadyHit[player] = true
			dataManager.damage(player, GameConfig.POOP_HIT_DAMAGE)
			toast(player, "Hit! Laundry fee mood")
		end
	end)

	local tween = TweenService:Create(
		poop,
		TweenInfo.new(GameConfig.POOP_FALL_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = endPosition }
	)

	tween:Play()
	tween.Completed:Once(function()
		for _, player in nearestPlayers(endPosition, GameConfig.POOP_HIT_RADIUS) do
			if not alreadyHit[player] then
				alreadyHit[player] = true
				dataManager.damage(player, GameConfig.POOP_HIT_DAMAGE)
				toast(player, "Direct hit! HP -" .. GameConfig.POOP_HIT_DAMAGE)
			end
		end

		for _, player in nearestPlayers(endPosition, GameConfig.POOP_DODGE_RADIUS) do
			if not alreadyHit[player] then
				dataManager.addMoney(player, GameConfig.POOP_DODGE_REWARD)
				dataManager.addDodge(player)
				toast(player, "Clean dodge +" .. GameConfig.POOP_DODGE_REWARD)
			end
		end

		task.delay(GameConfig.POOP_LIFETIME_AFTER_LAND, function()
			if touchConnection then
				touchConnection:Disconnect()
			end

			pool:release(poop)
		end)
	end)
end

return PoopManager

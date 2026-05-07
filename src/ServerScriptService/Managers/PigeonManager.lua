local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local ObjectPool = require(ReplicatedStorage.Shared.ObjectPool)
local PigeonStates = require(ReplicatedStorage.Shared.PigeonStates)

local PigeonManager = {}

local pool
local pigeons = {}
local poopManager
local activeFolder
local running = false

local function createPigeonModel()
	local model = Instance.new("Model")
	model.Name = "GuguPigeon"

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(2.2, 1.2, 1.4)
	body.Color = Color3.fromRGB(118, 125, 132)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(0.9, 0.9, 0.9)
	head.Color = Color3.fromRGB(82, 90, 96)
	head.Material = Enum.Material.SmoothPlastic
	head.Anchored = true
	head.CanCollide = false
	head.Parent = model

	local beak = Instance.new("Part")
	beak.Name = "Beak"
	beak.Size = Vector3.new(0.45, 0.25, 0.5)
	beak.Color = Color3.fromRGB(232, 182, 57)
	beak.Material = Enum.Material.SmoothPlastic
	beak.Anchored = true
	beak.CanCollide = false
	beak.Parent = model

	model.PrimaryPart = body
	CollectionService:AddTag(model, "Pigeon")
	return model
end

local function positionPigeon(model, position)
	local body = model:FindFirstChild("Body")
	local head = model:FindFirstChild("Head")
	local beak = model:FindFirstChild("Beak")

	if not body or not head or not beak then
		return
	end

	body.CFrame = CFrame.new(position)
	head.CFrame = body.CFrame * CFrame.new(0, 0.35, -0.9)
	beak.CFrame = head.CFrame * CFrame.new(0, -0.05, -0.55)
end

local function isNearAnyPlayer(position)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")

		if root and (root.Position - position).Magnitude <= GameConfig.PIGEON_ACTIVE_RADIUS then
			return true
		end
	end

	return false
end

local function randomGroundOffset()
	local radius = GameConfig.PIGEON_WALK_RADIUS
	return Vector3.new(math.random(-radius, radius), 0, math.random(-radius, radius))
end

local function setState(entry, state)
	entry.state = state
	entry.model:SetAttribute("State", state)
end

local function updatePigeon(entry)
	if not isNearAnyPlayer(entry.homePosition) then
		entry.model.Parent = nil
		setState(entry, PigeonStates.Idle)
		return
	end

	if entry.model.Parent ~= activeFolder then
		entry.model.Parent = activeFolder
	end

	local roll = math.random()

	if roll <= GameConfig.PIGEON_POOP_CHANCE then
		setState(entry, PigeonStates.Pooping)
		poopManager.dropAt(entry.position + randomGroundOffset())
	elseif roll <= 0.55 then
		entry.position = entry.homePosition + randomGroundOffset()
		positionPigeon(entry.model, entry.position)
		setState(entry, PigeonStates.Walking)
	else
		setState(entry, PigeonStates.Pecking)
	end
end

function PigeonManager.init(manager, folder)
	poopManager = manager
	activeFolder = folder
	pool = ObjectPool.new(GameConfig.PIGEON_POOL_SIZE, createPigeonModel)

	for _, spawnPosition in GameConfig.PIGEON_SPAWN_POINTS do
		local model = pool:acquire()
		positionPigeon(model, spawnPosition)

		table.insert(pigeons, {
			model = model,
			homePosition = spawnPosition,
			position = spawnPosition,
			state = PigeonStates.Idle,
		})
	end
end

function PigeonManager.start()
	if running then
		return
	end

	running = true

	task.spawn(function()
		while running do
			for _, entry in pigeons do
				updatePigeon(entry)
			end

			task.wait(GameConfig.PIGEON_UPDATE_INTERVAL)
		end
	end)
end

return PigeonManager

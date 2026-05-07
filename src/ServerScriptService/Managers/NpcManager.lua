local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local NpcManager = {}

local dataManager
local remotesFolder

local function toast(player, message)
	local remote = remotesFolder and remotesFolder:FindFirstChild(RemoteNames.ShowToast)
	if remote then
		remote:FireClient(player, message)
	end
end

local function makeGuideNpc(parent)
	local npc = Instance.new("Part")
	npc.Name = "PartTimeBossNpc"
	npc.Size = Vector3.new(3, 5, 3)
	npc.Position = Vector3.new(-64, 2.5, 32)
	npc.Color = Color3.fromRGB(238, 184, 94)
	npc.Material = Enum.Material.SmoothPlastic
	npc.Anchored = true
	npc.Parent = parent

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "QuestHintPrompt"
	prompt.ActionText = "Ask"
	prompt.ObjectText = "Part-time Boss"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = npc

	return prompt
end

function NpcManager.init(manager, folder, remoteFolder)
	dataManager = manager
	remotesFolder = remoteFolder

	local prompt = makeGuideNpc(folder)
	prompt.Triggered:Connect(function(player)
		toast(player, dataManager.getQuestHint(player))
	end)
end

return NpcManager

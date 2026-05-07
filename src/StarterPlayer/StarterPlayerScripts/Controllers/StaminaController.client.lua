local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local requestSprint = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild(RemoteNames.RequestSprint)
local SPRINT_ACTION = "GuguSprint"

local function handleSprint(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		requestSprint:FireServer(true)
	elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
		requestSprint:FireServer(false)
	end
end

ContextActionService:BindAction(SPRINT_ACTION, handleSprint, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
ContextActionService:SetTitle(SPRINT_ACTION, "Run")
ContextActionService:SetPosition(SPRINT_ACTION, UDim2.fromScale(0.82, 0.72))

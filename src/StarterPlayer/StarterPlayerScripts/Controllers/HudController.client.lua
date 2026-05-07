local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local RemoteNames = require(ReplicatedStorage.Shared.RemoteNames)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local updateHud = remotes:WaitForChild(RemoteNames.UpdateHud)
local showToast = remotes:WaitForChild(RemoteNames.ShowToast)

local gui = Instance.new("ScreenGui")
gui.Name = "GuguHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromOffset(330, 136)
root.Position = UDim2.fromOffset(18, 18)
root.BackgroundColor3 = Color3.fromRGB(248, 248, 244)
root.BackgroundTransparency = 0.08
root.BorderSizePixel = 0
root.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = root

local function makeLabel(name, position, size, textSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromRGB(32, 32, 32)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextSize = textSize
	label.Parent = root
	return label
end

local moneyLabel = makeLabel("Money", UDim2.fromOffset(14, 10), UDim2.fromOffset(300, 24), 20)
local questLabel = makeLabel("Quest", UDim2.fromOffset(14, 38), UDim2.fromOffset(300, 22), 16)
local hpLabel = makeLabel("HP", UDim2.fromOffset(14, 70), UDim2.fromOffset(70, 20), 14)
local staminaLabel = makeLabel("Stamina", UDim2.fromOffset(14, 100), UDim2.fromOffset(90, 20), 14)

local function makeBar(name, y, color)
	local back = Instance.new("Frame")
	back.Name = name .. "Back"
	back.Position = UDim2.fromOffset(104, y)
	back.Size = UDim2.fromOffset(200, 12)
	back.BackgroundColor3 = Color3.fromRGB(221, 221, 215)
	back.BorderSizePixel = 0
	back.Parent = root

	local fill = Instance.new("Frame")
	fill.Name = name .. "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = back

	return fill
end

local hpFill = makeBar("HP", 74, Color3.fromRGB(219, 76, 76))
local staminaFill = makeBar("Stamina", 104, Color3.fromRGB(67, 136, 214))

local toast = Instance.new("TextLabel")
toast.Name = "Toast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.fromScale(0.5, 0.08)
toast.Size = UDim2.fromOffset(360, 44)
toast.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
toast.BackgroundTransparency = 1
toast.Font = Enum.Font.GothamBold
toast.TextColor3 = Color3.fromRGB(255, 255, 255)
toast.TextSize = 18
toast.TextTransparency = 1
toast.Parent = gui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 8)
toastCorner.Parent = toast

local function setBar(fill, ratio)
	fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
end

updateHud.OnClientEvent:Connect(function(data)
	moneyLabel.Text = "Won " .. tostring(data.Money)
	questLabel.Text = data.QuestText
	hpLabel.Text = "HP"
	staminaLabel.Text = "Stamina"
	setBar(hpFill, data.HP / 100)
	setBar(staminaFill, data.Stamina / 100)
end)

showToast.OnClientEvent:Connect(function(message)
	toast.Text = message
	TweenService:Create(toast, TweenInfo.new(0.12), {
		BackgroundTransparency = 0.1,
		TextTransparency = 0,
	}):Play()

	task.delay(1.1, function()
		TweenService:Create(toast, TweenInfo.new(0.2), {
			BackgroundTransparency = 1,
			TextTransparency = 1,
		}):Play()
	end)
end)

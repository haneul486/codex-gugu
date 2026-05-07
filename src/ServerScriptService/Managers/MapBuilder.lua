local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local MapBuilder = {}

local function makePart(name, size, position, color, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function makeSign(text, position, parent)
	local post = makePart("SignPost", Vector3.new(0.3, 7, 0.3), position, Color3.fromRGB(65, 65, 65), parent)

	local board = makePart("KoreanSign", Vector3.new(9, 3, 0.35), position + Vector3.new(0, 4, 0), Color3.fromRGB(245, 245, 238), parent)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(25, 25, 25)
	label.TextScaled = true
	label.Parent = gui

	return post
end

function MapBuilder.build()
	local map = Instance.new("Folder")
	map.Name = "SeoulBlock"
	map.Parent = workspace

	makePart("AsphaltRoad", GameConfig.MAP_BLOCK_SIZE, Vector3.new(10, -0.55, 0), Color3.fromRGB(58, 61, 64), map)
	makePart("SidewalkLeft", Vector3.new(180, 0.4, 18), Vector3.new(10, 0, -52), Color3.fromRGB(154, 150, 143), map)
	makePart("SidewalkRight", Vector3.new(180, 0.4, 18), Vector3.new(10, 0, 52), Color3.fromRGB(154, 150, 143), map)
	makePart("CrosswalkA", Vector3.new(44, 0.08, 4), Vector3.new(-34, 0.05, 0), Color3.fromRGB(235, 235, 225), map)
	makePart("CrosswalkB", Vector3.new(44, 0.08, 4), Vector3.new(52, 0.05, 0), Color3.fromRGB(235, 235, 225), map)

	for index = 1, 8 do
		local x = -78 + (index * 18)
		local height = 18 + ((index % 3) * 8)
		local color = index % 2 == 0 and Color3.fromRGB(196, 198, 196) or Color3.fromRGB(177, 184, 188)
		makePart("OfficeBuilding", Vector3.new(12, height, 16), Vector3.new(x, height / 2, -72), color, map)
	end

	makePart("BusStop", Vector3.new(18, 5, 4), Vector3.new(-56, 2.5, 42), Color3.fromRGB(43, 113, 168), map)
	makePart("ConvenienceStore", Vector3.new(26, 10, 18), Vector3.new(42, 5, 72), Color3.fromRGB(76, 156, 92), map)
	makePart("Cafe", Vector3.new(22, 9, 18), Vector3.new(74, 4.5, -72), Color3.fromRGB(142, 104, 78), map)
	makeSign("Seocho Mart", Vector3.new(42, 0, 61), map)
	makeSign("GUGU Hagwon", Vector3.new(-22, 0, -61), map)
	makeSign("Bus Stop", Vector3.new(-56, 0, 34), map)

	return map
end

return MapBuilder

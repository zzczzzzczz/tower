-- Config.Path를 따라 길, 적 출구, 기지, 나무를 만듭니다.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Path = require(ReplicatedStorage.Shared.Path)

local MapBuilder = {}

local function part(name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, parent: Instance)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

function MapBuilder.build()
	local folder = Instance.new("Folder")
	folder.Name = "Generated"

	local dirt = Color3.fromRGB(190, 155, 105)
	local width = Config.PathWidth
	for i, segment in Path.Segments do
		local middle = (segment.From + segment.To) / 2
		-- 겹치는 모서리가 깜빡이지 않도록 구간마다 높이를 아주 조금 다르게 둡니다.
		local y = 0.05 + i * 0.01
		part(
			"Road",
			Vector3.new(width, 0.2, segment.Length + width),
			CFrame.lookAt(middle + Vector3.new(0, y, 0), middle + Vector3.new(0, y, 0) + segment.Direction),
			dirt,
			Enum.Material.Sand,
			folder
		)
	end

	local start = Config.Path[1]
	local portal = part("Portal", Vector3.new(1, 12, 10), CFrame.new(start + Vector3.new(-3, 6, 0)), Color3.fromRGB(150, 60, 220), Enum.Material.Neon, folder)
	portal.Transparency = 0.3

	local finish = Config.Path[#Config.Path]
	local wall = Color3.fromRGB(200, 200, 210)
	part("Base", Vector3.new(10, 10, 12), CFrame.new(finish + Vector3.new(5, 5, 0)), wall, Enum.Material.Brick, folder)
	for _, z in { -6, 6 } do
		part("BaseTower", Vector3.new(4, 15, 4), CFrame.new(finish + Vector3.new(1, 7.5, z)), wall, Enum.Material.Brick, folder)
		part("BaseRoof", Vector3.new(5, 2, 5), CFrame.new(finish + Vector3.new(1, 16, z)), Color3.fromRGB(60, 110, 200), Enum.Material.SmoothPlastic, folder)
	end

	-- 나무는 타워 자리를 막지 않도록 맵 가장자리에만 둡니다.
	local random = Random.new(7)
	for x = -84, 84, 12 do
		for _, z in { -63, 63 } do
			local position = Vector3.new(x + random:NextNumber(-3, 3), 0, z)
			local height = random:NextNumber(4, 7)
			part("Trunk", Vector3.new(1, height, 1), CFrame.new(position + Vector3.new(0, height / 2, 0)), Color3.fromRGB(110, 75, 45), Enum.Material.Wood, folder)
			local leaves = part("Leaves", Vector3.one * random:NextNumber(5, 7), CFrame.new(position + Vector3.new(0, height + 1.5, 0)), Color3.fromRGB(60, 130, 60), Enum.Material.Grass, folder)
			leaves.Shape = Enum.PartType.Ball
		end
	end

	folder.Parent = Workspace.Map
end

return MapBuilder

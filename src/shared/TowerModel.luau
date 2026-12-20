-- 타워 모양을 만듭니다. 실제 타워와 설치 미리보기가 함께 사용합니다.
local Config = require(script.Parent.Config)

local TowerModel = {}

local function part(name: string, size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(position)
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local BARRELS = {
	Archer = Vector3.new(0.4, 0.4, 2.2),
	Cannon = Vector3.new(1.3, 1.3, 3),
	Frost = Vector3.new(0.8, 0.8, 1.6),
	Sniper = Vector3.new(0.4, 0.4, 4.5),
}

function TowerModel.create(typeName: string): Model
	local color = Config.Towers[typeName].Color
	local stone = Color3.fromRGB(150, 145, 140)

	local model = Instance.new("Model")
	model.Name = typeName
	part("Base", Vector3.new(4, 1, 4), Vector3.new(0, 0.5, 0), stone, model)
	part("Body", Vector3.new(2.6, 4, 2.6), Vector3.new(0, 3, 0), color, model)
	part("Top", Vector3.new(3.4, 0.6, 3.4), Vector3.new(0, 5.3, 0), stone, model)

	-- Head는 클라이언트에서 적을 향해 회전합니다. 정면은 -Z입니다.
	local head = Instance.new("Model")
	head.Name = "Head"
	local core = part("Core", Vector3.new(1.8, 1.6, 1.8), Vector3.new(0, 6.4, 0), color, head)
	local barrel = BARRELS[typeName] or BARRELS.Archer
	part("Barrel", barrel, Vector3.new(0, 6.4, -0.9 - barrel.Z / 2), Color3.fromRGB(50, 50, 55), head)
	if typeName == "Frost" then
		core.Material = Enum.Material.Ice
	end
	head.PrimaryPart = core
	head.Parent = model

	model.WorldPivot = CFrame.new(0, 0, 0)
	return model
end

return TowerModel

-- 사람 모양 타워를 만듭니다. 실제 타워, 설치 미리보기, 메뉴 그림이 함께 사용합니다.
local Config = require(script.Parent.Config)

local TowerModel = {}

local SKIN = Color3.fromRGB(240, 200, 160)
local METAL = Color3.fromRGB(45, 45, 50)
local PANTS = Color3.fromRGB(50, 55, 70)

local function part(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

-- 사람의 정면은 -Z, 오른손은 +X입니다.
-- 이름이 "Weapon"인 부품에서 총알이나 수류탄이 나갑니다.
local EQUIP = {
	Pistoler = function(unit: Model, color: Color3)
		part("RightArm", Vector3.new(0.9, 0.9, 2), at(1.4, 3.8, -0.9), SKIN, unit)
		part("LeftArm", Vector3.new(0.9, 2, 0.9), at(-1.45, 3.3, 0), SKIN, unit)
		part("Grip", Vector3.new(0.3, 0.8, 0.4), at(1.4, 3.9, -2), METAL, unit)
		part("Weapon", Vector3.new(0.35, 0.4, 1.4), at(1.4, 4.35, -2.4), METAL, unit)
		-- 야구 모자
		part("Cap", Vector3.new(1.4, 0.4, 1.4), at(0, 5.75, 0), color, unit)
		part("CapBrim", Vector3.new(1.4, 0.15, 0.7), at(0, 5.6, -1), color, unit)
	end,
	Grenadier = function(unit: Model, color: Color3)
		part("RightArm", Vector3.new(0.9, 2, 0.9), at(1.45, 5, 0), SKIN, unit)
		part("LeftArm", Vector3.new(0.9, 0.9, 2), at(-1.4, 3.8, -0.9), SKIN, unit)
		local grenade = part("Weapon", Vector3.new(0.9, 0.9, 0.9), at(1.45, 6.4, 0), Color3.fromRGB(45, 75, 40), unit)
		grenade.Shape = Enum.PartType.Ball
		part("Pin", Vector3.new(0.25, 0.35, 0.25), at(1.45, 6.95, 0), METAL, unit)
		-- 철모와 탄띠
		part("Helmet", Vector3.new(1.6, 0.6, 1.6), at(0, 5.75, 0), color:Lerp(Color3.new(0, 0, 0), 0.3), unit)
		part("Belt", Vector3.new(2.1, 0.35, 1.1), at(0, 2.5, 0), Color3.fromRGB(110, 85, 50), unit)
	end,
	Sniper = function(unit: Model, color: Color3)
		part("RightArm", Vector3.new(0.9, 0.9, 1.6), at(1.3, 3.8, -0.8), SKIN, unit)
		part("LeftArm", Vector3.new(0.9, 0.9, 2.4), CFrame.new(-0.6, 3.7, -1.4) * CFrame.Angles(0, math.rad(-45), 0), SKIN, unit)
		part("Stock", Vector3.new(0.4, 0.7, 1.4), at(0.8, 4.2, -1), Color3.fromRGB(100, 70, 45), unit)
		part("Weapon", Vector3.new(0.25, 0.25, 4), at(0.8, 4.4, -3.4), METAL, unit)
		part("Scope", Vector3.new(0.3, 0.3, 1), at(0.8, 4.75, -1.5), METAL, unit)
		-- 챙이 넓은 모자
		part("HatBrim", Vector3.new(2.2, 0.15, 2.2), at(0, 5.6, 0), color, unit)
		part("Hat", Vector3.new(1.3, 0.6, 1.3), at(0, 5.95, 0), color, unit)
	end,
}

function TowerModel.create(typeName: string): Model
	local color = Config.Towers[typeName].Color

	local model = Instance.new("Model")
	model.Name = typeName
	part("Base", Vector3.new(4, 0.4, 4), at(0, 0.2, 0), Color3.fromRGB(150, 145, 140), model)

	-- Unit(사람)은 클라이언트에서 적을 향해 몸을 돌립니다.
	local unit = Instance.new("Model")
	unit.Name = "Unit"
	part("LeftLeg", Vector3.new(0.95, 2, 0.95), at(-0.5, 1.4, 0), PANTS, unit)
	part("RightLeg", Vector3.new(0.95, 2, 0.95), at(0.5, 1.4, 0), PANTS, unit)
	local torso = part("Torso", Vector3.new(2, 2, 1), at(0, 3.4, 0), color, unit)
	local head = part("Head", Vector3.new(1.2, 1.2, 1.2), at(0, 5, 0), SKIN, unit)
	local face = Instance.new("Decal")
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head
	EQUIP[typeName](unit, color)
	unit.PrimaryPart = torso
	unit.Parent = model

	model.WorldPivot = CFrame.new(0, 0, 0)
	return model
end

return TowerModel

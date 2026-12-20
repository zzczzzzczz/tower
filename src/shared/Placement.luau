-- 타워를 놓을 수 있는지 검사. 최종 판정은 항상 서버가 합니다.
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)
local Path = require(script.Parent.Path)

local Placement = {}

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
end

function Placement.check(position: Vector3): (boolean, string?)
	local half = Config.MapHalfSize
	-- NaN이 들어와도 거부되도록 "범위 안인가"를 뒤집어 검사합니다.
	if not (math.abs(position.X) <= half.X and math.abs(position.Z) <= half.Y) then
		return false, "맵 밖에는 설치할 수 없어요"
	end
	if Path.distanceTo(position) < Config.PathWidth / 2 + 2 then
		return false, "길 위에는 설치할 수 없어요"
	end
	local spawnLocation = Workspace.Map:FindFirstChild("SpawnLocation")
	if spawnLocation and flatDistance(position, spawnLocation.Position) < 9 then
		return false, "시작 지점에는 설치할 수 없어요"
	end
	for _, tower in Workspace.Towers:GetChildren() do
		if flatDistance(position, tower:GetPivot().Position) < Config.TowerSpacing then
			return false, "다른 타워와 너무 가까워요"
		end
	end
	return true, nil
end

return Placement

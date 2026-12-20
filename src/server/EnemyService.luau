-- 적의 이동과 체력. 서버는 "길을 얼마나 왔는지"만 계산하고,
-- 화면에서 부드럽게 움직이는 일은 클라이언트가 합니다.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Path = require(ReplicatedStorage.Shared.Path)

local EnemyService = {}

-- Main에서 지정하는 콜백
EnemyService.onKilled = function(_info) end
EnemyService.onLeaked = function(_info) end

local SYNC_INTERVAL = 0.1
local enemies = {} -- [enemy] = true
local count = 0

local function remove(enemy)
	if enemies[enemy] then
		enemies[enemy] = nil
		count -= 1
		enemy.Part:Destroy()
	end
end

function EnemyService.spawn(typeName: string, healthScale: number)
	local info = Config.Enemies[typeName]
	local health = math.floor(info.Health * healthScale)
	local start = Path.sample(0)

	local part = Instance.new("Part")
	part.Name = typeName
	part.Anchored = true
	part.CanCollide = false
	part.Size = Vector3.one * info.Size
	part.Color = info.Color
	part.Material = Enum.Material.SmoothPlastic
	part.CFrame = CFrame.new(start + Vector3.new(0, info.Size / 2, 0))
	part:SetAttribute("MaxHealth", health)
	part:SetAttribute("Health", health)
	part:SetAttribute("Speed", info.Speed)
	part:SetAttribute("Distance", 0)

	local enemy = {
		Part = part,
		Info = info,
		Health = health,
		Distance = 0,
		Position = start,
		SlowFactor = 1,
		SlowUntil = 0,
		SyncTimer = 0,
	}
	enemies[enemy] = true
	count += 1
	part.Parent = Workspace.Enemies
end

function EnemyService.step(dt: number)
	local now = os.clock()
	for enemy in table.clone(enemies) do
		if not enemies[enemy] then
			continue -- 이번 프레임에 이미 제거됨
		end
		if now >= enemy.SlowUntil then
			enemy.SlowFactor = 1
		end
		local speed = enemy.Info.Speed * enemy.SlowFactor
		enemy.Distance += speed * dt
		enemy.Position = Path.sample(enemy.Distance)

		if enemy.Distance >= Path.Length then
			remove(enemy)
			EnemyService.onLeaked(enemy.Info)
			continue
		end

		enemy.SyncTimer += dt
		if enemy.SyncTimer >= SYNC_INTERVAL then
			enemy.SyncTimer = 0
			enemy.Part:SetAttribute("Speed", speed)
			enemy.Part:SetAttribute("Distance", enemy.Distance)
		end
	end
end

function EnemyService.damage(enemy, amount: number)
	if not enemies[enemy] then
		return
	end
	enemy.Health -= amount
	if enemy.Health <= 0 then
		remove(enemy)
		EnemyService.onKilled(enemy.Info)
	else
		enemy.Part:SetAttribute("Health", enemy.Health)
	end
end

function EnemyService.slow(enemy, factor: number, duration: number)
	enemy.SlowFactor = math.min(enemy.SlowFactor, factor)
	enemy.SlowUntil = math.max(enemy.SlowUntil, os.clock() + duration)
end

function EnemyService.inRadius(position: Vector3, radius: number)
	local found = {}
	for enemy in enemies do
		if (enemy.Position - position).Magnitude <= radius then
			table.insert(found, enemy)
		end
	end
	return found
end

-- 사거리 안에서 기지에 가장 가까운 적
function EnemyService.firstInRange(position: Vector3, range: number)
	local best = nil
	for _, enemy in EnemyService.inRadius(position, range) do
		if not best or enemy.Distance > best.Distance then
			best = enemy
		end
	end
	return best
end

function EnemyService.count(): number
	return count
end

function EnemyService.clear()
	for enemy in table.clone(enemies) do
		remove(enemy)
	end
end

return EnemyService

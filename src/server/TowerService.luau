-- 타워 설치, 업그레이드, 판매, 공격. 클라이언트가 보낸 값은 모두 다시 검사합니다.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Path = require(ReplicatedStorage.Shared.Path)
local Placement = require(ReplicatedStorage.Shared.Placement)
local TowerModel = require(ReplicatedStorage.Shared.TowerModel)
local Economy = require(script.Parent.Economy)
local EnemyService = require(script.Parent.EnemyService)
local LoadoutService = require(script.Parent.LoadoutService)

local TowerShot = ReplicatedStorage.Remotes.TowerShot

local TowerService = {}
local towers = {} -- [Model] = tower

local function ownedCount(userId: number): number
	local total = 0
	for _, tower in towers do
		if tower.OwnerId == userId then
			total += 1
		end
	end
	return total
end

local function findOwned(player: Player, model: any)
	local tower = if typeof(model) == "Instance" then towers[model] else nil
	if not tower then
		return nil, "TowerGone"
	end
	if tower.OwnerId ~= player.UserId then
		return nil, "NotYours"
	end
	return tower, nil
end

function TowerService.place(player: Player, typeName: any, position: any): (boolean, string?)
	local info = if type(typeName) == "string" then Config.Towers[typeName] else nil
	if not info or typeof(position) ~= "Vector3" then
		return false, "BadRequest"
	end
	if not LoadoutService.has(player, typeName) then
		return false, "NotInLoadout"
	end
	local allowed, reason = Placement.check(position)
	if not allowed then
		return false, reason
	end
	if ownedCount(player.UserId) >= Config.MaxTowersPerPlayer then
		return false, "TowerLimit"
	end
	local cost = info.Levels[1].Cost
	if not Economy.trySpend(player, cost) then
		return false, "NoCash"
	end

	local ground = Vector3.new(position.X, 0, position.Z)
	local model = TowerModel.create(typeName)
	model:SetAttribute("Type", typeName)
	model:SetAttribute("Level", 1)
	model:SetAttribute("OwnerId", player.UserId)
	model:SetAttribute("SellValue", math.floor(cost * Config.SellRate))
	model:PivotTo(CFrame.new(ground))

	towers[model] = {
		Model = model,
		Info = info,
		Level = 1,
		OwnerId = player.UserId,
		Spent = cost,
		Position = ground,
		Reload = 0,
	}
	model.Parent = Workspace.Towers
	return true, nil
end

function TowerService.upgrade(player: Player, model: any): (boolean, string?)
	local tower, reason = findOwned(player, model)
	if not tower then
		return false, reason
	end
	local nextLevel = tower.Info.Levels[tower.Level + 1]
	if not nextLevel then
		return false, "MaxLevel"
	end
	if not Economy.trySpend(player, nextLevel.Cost) then
		return false, "NoCash"
	end
	tower.Level += 1
	tower.Spent += nextLevel.Cost
	tower.Model:ScaleTo(1 + 0.12 * (tower.Level - 1))
	tower.Model:SetAttribute("SellValue", math.floor(tower.Spent * Config.SellRate))
	tower.Model:SetAttribute("Level", tower.Level)
	return true, nil
end

function TowerService.sell(player: Player, model: any): (boolean, string?)
	local tower, reason = findOwned(player, model)
	if not tower then
		return false, reason
	end
	towers[tower.Model] = nil
	tower.Model:Destroy()
	Economy.add(player, math.floor(tower.Spent * Config.SellRate))
	return true, nil
end

local function shoot(tower, stats, target)
	local height = Vector3.new(0, target.Info.Size / 2, 0)
	local flightTime = tower.Info.FlightTime
	if not flightTime then
		TowerShot:FireAllClients(tower.Model, target.Position + height)
		EnemyService.damage(target, stats.Damage)
		return
	end

	-- 수류탄은 날아가는 동안 적이 이동할 위치로 던집니다.
	local landing = Path.sample(target.Distance + target.Info.Speed * flightTime)
	TowerShot:FireAllClients(tower.Model, landing + height, stats.Splash, flightTime)
	task.delay(flightTime, function()
		for _, enemy in EnemyService.inRadius(landing, stats.Splash) do
			EnemyService.damage(enemy, stats.Damage)
		end
	end)
end

function TowerService.step(dt: number)
	for _, tower in towers do
		tower.Reload = math.max(0, tower.Reload - dt)
		if tower.Reload == 0 then
			local stats = tower.Info.Levels[tower.Level]
			local target = EnemyService.firstInRange(tower.Position, stats.Range)
			if target then
				tower.Reload = stats.Cooldown
				shoot(tower, stats, target)
			end
		end
	end
end

function TowerService.clear()
	for model in towers do
		model:Destroy()
	end
	table.clear(towers)
end

return TowerService

-- 플레이어 코인. 나갔다 들어와도 같은 게임 안에서는 유지됩니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Economy = {}
local cashByUserId: { [number]: number } = {}

local function publish(player: Player)
	local cash = cashByUserId[player.UserId]
	player:SetAttribute("Cash", cash)
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "leaderstats"
		local value = Instance.new("IntValue")
		value.Name = "코인"
		value.Parent = stats
		stats.Parent = player
	end
	stats["코인"].Value = cash
end

function Economy.setup(player: Player)
	if cashByUserId[player.UserId] == nil then
		cashByUserId[player.UserId] = Config.StartCash
	end
	publish(player)
end

function Economy.add(player: Player, amount: number)
	cashByUserId[player.UserId] = (cashByUserId[player.UserId] or Config.StartCash) + amount
	publish(player)
end

function Economy.addToAll(amount: number)
	for _, player in Players:GetPlayers() do
		Economy.add(player, amount)
	end
end

function Economy.trySpend(player: Player, amount: number): boolean
	if (cashByUserId[player.UserId] or 0) < amount then
		return false
	end
	Economy.add(player, -amount)
	return true
end

function Economy.reset()
	table.clear(cashByUserId)
	for _, player in Players:GetPlayers() do
		Economy.setup(player)
	end
end

return Economy

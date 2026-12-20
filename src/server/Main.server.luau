-- 게임 진행: 준비 시간 → 웨이브 → 승리/패배 → 다시 시작
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(script.Parent.Economy)
local EnemyService = require(script.Parent.EnemyService)
local MapBuilder = require(script.Parent.MapBuilder)
local TowerService = require(script.Parent.TowerService)

local Remotes = ReplicatedStorage.Remotes
local State = ReplicatedStorage.GameState

local baseHealth = Config.BaseHealth
local skipRequested = false

local function setBaseHealth(value: number)
	baseHealth = math.max(0, value)
	State:SetAttribute("BaseHealth", baseHealth)
end

local function isPlaying(): boolean
	local phase = State:GetAttribute("Phase")
	return phase == "Countdown" or phase == "Wave"
end

State:SetAttribute("Phase", "Waiting")
State:SetAttribute("Wave", 0)
State:SetAttribute("Timer", 0)
setBaseHealth(Config.BaseHealth)
MapBuilder.build()

EnemyService.onKilled = function(info)
	Economy.addToAll(info.Reward)
end
EnemyService.onLeaked = function(info)
	setBaseHealth(baseHealth - info.LeakDamage)
end

Players.PlayerAdded:Connect(Economy.setup)
for _, player in Players:GetPlayers() do
	Economy.setup(player)
end

local function whilePlaying(action)
	return function(...)
		if not isPlaying() then
			return false, "지금은 할 수 없어요"
		end
		return action(...)
	end
end
Remotes.PlaceTower.OnServerInvoke = whilePlaying(TowerService.place)
Remotes.UpgradeTower.OnServerInvoke = whilePlaying(TowerService.upgrade)
Remotes.SellTower.OnServerInvoke = whilePlaying(TowerService.sell)
Remotes.SkipCountdown.OnServerEvent:Connect(function()
	if State:GetAttribute("Phase") == "Countdown" then
		skipRequested = true
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if State:GetAttribute("Phase") == "Wave" then
		EnemyService.step(dt)
		TowerService.step(dt)
	end
end)

local function countdown(seconds: number)
	skipRequested = false
	State:SetAttribute("Phase", "Countdown")
	local deadline = os.clock() + seconds
	while os.clock() < deadline and not skipRequested do
		State:SetAttribute("Timer", math.ceil(deadline - os.clock()))
		task.wait(0.1)
	end
	State:SetAttribute("Timer", 0)
end

-- 웨이브를 막아내면 true, 기지가 무너지면 false
local function runWave(wave: number): boolean
	State:SetAttribute("Phase", "Wave")
	local extraPlayers = math.max(0, #Players:GetPlayers() - 1)
	local healthScale = (1 + (wave - 1) * Config.HealthGrowth) * (1 + extraPlayers * Config.HealthPerExtraPlayer)

	for _, group in Config.Waves[wave] do
		local typeName, amount, interval = group[1], group[2], group[3]
		for _ = 1, amount do
			if baseHealth <= 0 then
				return false
			end
			EnemyService.spawn(typeName, healthScale)
			task.wait(interval)
		end
	end
	while EnemyService.count() > 0 and baseHealth > 0 do
		task.wait(0.1)
	end
	return baseHealth > 0
end

local function runGame(): boolean
	EnemyService.clear()
	TowerService.clear()
	Economy.reset()
	setBaseHealth(Config.BaseHealth)

	for wave = 1, #Config.Waves do
		State:SetAttribute("Wave", wave)
		countdown(if wave == 1 then Config.FirstCountdown else Config.Countdown)
		if not runWave(wave) then
			return false
		end
		Economy.addToAll(Config.WaveBonusBase + Config.WaveBonusPerWave * wave)
	end
	return true
end

while true do
	while #Players:GetPlayers() == 0 do
		task.wait(0.5)
	end
	local won = runGame()
	State:SetAttribute("Phase", if won then "Victory" else "Defeat")
	EnemyService.clear()
	task.wait(Config.RestartDelay)
end

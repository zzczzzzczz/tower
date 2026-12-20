-- 한 판의 진행: 준비 시간 → 웨이브 → 승리/패배 → 메뉴로
-- 맵이 하나라서 한 서버에서는 한 번에 한 판만 진행됩니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(script.Parent.Economy)
local EnemyService = require(script.Parent.EnemyService)
local TowerService = require(script.Parent.TowerService)

local State = ReplicatedStorage.GameState

local MatchService = {}

local busy = false
local baseHealth = 0
local rewardRemainder = 0
local matchId = 0

local function participants(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("InMatch") then
			table.insert(list, player)
		end
	end
	return list
end

local function rewardAll(amount: number)
	for _, player in participants() do
		Economy.add(player, amount)
	end
end

local function setBaseHealth(value: number)
	baseHealth = math.max(0, value)
	State:SetAttribute("BaseHealth", baseHealth)
end

-- 기지가 무너졌거나 모두 나갔으면 판이 끝납니다.
local function isOver(): boolean
	return baseHealth <= 0 or #participants() == 0
end

local function spawnCharacter(player: Player)
	task.spawn(function()
		player:LoadCharacter()
	end)
end

local function countdown(seconds: number)
	State:SetAttribute("Phase", "Countdown")
	local deadline = os.clock() + seconds
	while os.clock() < deadline and not isOver() do
		State:SetAttribute("Timer", math.ceil(deadline - os.clock()))
		task.wait(0.1)
	end
	State:SetAttribute("Timer", 0)
end

local function spawnWave(wave: number, id: number)
	local extraPlayers = math.max(0, #participants() - 1)
	local healthScale = (1 + (wave - 1) * Config.HealthGrowth) * (1 + extraPlayers * Config.HealthPerExtraPlayer)

	for _, group in Config.Waves[wave] do
		local typeName, amount, interval = group[1], group[2], group[3]
		for _ = 1, amount do
			if isOver() then
				return
			end
			if id ~= matchId then
				return
			end
			EnemyService.spawn(typeName, healthScale)
			task.wait(interval)
		end
	end
end

local function runWaves(): boolean
	State:SetAttribute("Wave", 1)
	countdown(Config.FirstCountdown)
	if isOver() then
		return false
	end
	State:SetAttribute("Phase", "Wave")
	local pendingSpawns = 0
	local id = matchId
	for wave = 1, #Config.Waves do
		State:SetAttribute("Wave", wave)
		State:SetAttribute("WaveSoon", false)
		pendingSpawns += 1
		task.spawn(function()
			spawnWave(wave, id)
			pendingSpawns -= 1
		end)
		if wave < #Config.Waves then
			local deadline = os.clock() + Config.WaveDuration
			while os.clock() < deadline and not isOver() do
				if deadline - os.clock() <= Config.WaveWarning then
					State:SetAttribute("WaveSoon", true)
				end
				task.wait(0.1)
			end
			State:SetAttribute("WaveSoon", false)
			if not isOver() then
				rewardAll(Config.WaveBonusBase + Config.WaveBonusPerWave * wave)
			end
		end
		if isOver() then
			return false
		end
	end
	while (pendingSpawns > 0 or EnemyService.count() > 0) and not isOver() do
		task.wait(0.1)
	end
	if isOver() then
		return false
	end
	rewardAll(Config.WaveBonusBase + Config.WaveBonusPerWave * #Config.Waves)
	return true
end

function MatchService.isBusy(): boolean
	return busy
end

function MatchService.isPlaying(player: Player): boolean
	local phase = State:GetAttribute("Phase")
	return player:GetAttribute("InMatch") == true and (phase == "Countdown" or phase == "Wave")
end

-- 판이 끝나고 모두 메뉴로 돌아갈 때까지 기다립니다.
function MatchService.run(players: { Player })
	busy = true
	matchId += 1
	State:SetAttribute("WaveSoon", false)
	rewardRemainder = 0
	State:SetAttribute("Wave", 0)
	State:SetAttribute("Phase", "Countdown")
	setBaseHealth(Config.BaseHealth)
	for _, player in players do
		Economy.set(player, Config.StartCash)
		player:SetAttribute("InMatch", true)
		spawnCharacter(player)
	end

	local won = runWaves()
	matchId += 1
	State:SetAttribute("WaveSoon", false)
	State:SetAttribute("Phase", if won then "Victory" else "Defeat")
	EnemyService.clear()
	if #participants() > 0 then
		task.wait(Config.ResultDelay)
	end

	TowerService.clear()
	for _, player in participants() do
		player:SetAttribute("InMatch", false)
		if player.Character then
			player.Character:Destroy()
			player.Character = nil
		end
	end
	State:SetAttribute("Phase", "Waiting")
	busy = false
end

-- 자동 스폰을 꺼 두었으므로, 게임 중에 쓰러지면 직접 다시 살립니다.
function MatchService.watchCharacter(player: Player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid then
			return
		end
		humanoid.Died:Connect(function()
			task.wait(3)
			if player.Parent and player:GetAttribute("InMatch") and player.Character == character then
				spawnCharacter(player)
			end
		end)
	end)
end

function MatchService.start()
	State:SetAttribute("Phase", "Waiting")
	State:SetAttribute("Wave", 0)
	State:SetAttribute("Timer", 0)
	setBaseHealth(Config.BaseHealth)

	EnemyService.onDamaged = function(amount)
		rewardRemainder += amount * Config.CashPerHealth
		local whole = math.floor(rewardRemainder + 0.000001)
		if whole > 0 then
			rewardRemainder -= whole
			rewardAll(whole)
		end
	end
	EnemyService.onLeaked = function(info)
		setBaseHealth(baseHealth - info.LeakDamage)
	end
	RunService.Heartbeat:Connect(function(dt)
		if State:GetAttribute("Phase") == "Wave" then
			EnemyService.step(dt)
			TowerService.step(dt)
		end
	end)
end

return MatchService

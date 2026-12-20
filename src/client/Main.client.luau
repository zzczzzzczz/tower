-- 클라이언트 시작점: 처음에는 메뉴만, 게임이 시작되면 게임 화면만 보여 줍니다.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local player = Players.LocalPlayer
while not player:GetAttribute("Ready") do
	player:GetAttributeChangedSignal("Ready"):Wait()
end

local Build = require(script.Parent:WaitForChild("Build"))
local EnemyRenderer = require(script.Parent:WaitForChild("EnemyRenderer"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Menu = require(script.Parent:WaitForChild("Menu"))
local ShotEffects = require(script.Parent:WaitForChild("ShotEffects"))

local function refresh()
	local inMatch = player:GetAttribute("InMatch") == true
	Menu.setVisible(not inMatch)
	Hud.setVisible(inMatch)
	if not inMatch then
		Build.cancel()
	end
	-- 메뉴에서는 채팅, 플레이어 목록 같은 로블록스 기본 UI도 숨깁니다.
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, inMatch)
	end)
end

Menu.start()
Hud.start()
Build.start()
EnemyRenderer.start()
ShotEffects.start()
player:GetAttributeChangedSignal("InMatch"):Connect(refresh)
refresh()

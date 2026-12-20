-- 서버 시작점: 맵을 만들고, 플레이어와 클라이언트 요청을 각 서비스에 연결합니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutService = require(script.Parent.LoadoutService)
local MapBuilder = require(script.Parent.MapBuilder)
local MatchService = require(script.Parent.MatchService)
local RoomService = require(script.Parent.RoomService)
local TowerService = require(script.Parent.TowerService)

local Remotes = ReplicatedStorage.Remotes

MapBuilder.build()
MatchService.start()

local function onPlayer(player: Player)
	RoomService.setup(player)
	LoadoutService.setup(player)
	MatchService.watchCharacter(player)
	player:SetAttribute("Ready", true) -- 클라이언트는 이 값을 보고 메뉴를 엽니다.
end
for _, player in Players:GetPlayers() do
	onPlayer(player)
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(RoomService.remove)

-- 게임 중인 플레이어만 할 수 있는 동작
local function whilePlaying(action)
	return function(player, ...)
		if not MatchService.isPlaying(player) then
			return false, "NotNow"
		end
		return action(player, ...)
	end
end
Remotes.PlaceTower.OnServerInvoke = whilePlaying(TowerService.place)
Remotes.UpgradeTower.OnServerInvoke = whilePlaying(TowerService.upgrade)
Remotes.SellTower.OnServerInvoke = whilePlaying(TowerService.sell)
Remotes.SkipCountdown.OnServerEvent:Connect(MatchService.skipCountdown)

Remotes.CreateRoom.OnServerInvoke = RoomService.create
Remotes.JoinRoom.OnServerInvoke = RoomService.join
Remotes.LeaveRoom.OnServerInvoke = RoomService.leave
Remotes.StartMatch.OnServerInvoke = RoomService.startMatch
Remotes.SetLoadoutSlot.OnServerInvoke = LoadoutService.setSlot

-- 방 만들기, 참가, 나가기, 시작.
-- 방은 ReplicatedStorage.Rooms 안의 Folder이고, 플레이어가 있는 방은 RoomId 속성(0이면 없음)으로 압니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local LoadoutService = require(script.Parent.LoadoutService)
local MatchService = require(script.Parent.MatchService)

local roomsFolder = ReplicatedStorage.Rooms

local RoomService = {}
local rooms: { [number]: Folder } = {}
local nextId = 0

local function roomOf(player: Player): (Folder?, number)
	local id = player:GetAttribute("RoomId") or 0
	return rooms[id], id
end

local function members(id: number): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("RoomId") == id then
			table.insert(list, player)
		end
	end
	return list
end

local function setHost(room: Folder, player: Player)
	room:SetAttribute("HostId", player.UserId)
	room:SetAttribute("HostName", player.DisplayName)
end

function RoomService.setup(player: Player)
	player:SetAttribute("RoomId", 0)
	player:SetAttribute("InMatch", false)
end

function RoomService.create(player: Player, capacity: any): (boolean, string?)
	if type(capacity) ~= "number" or capacity % 1 ~= 0 or capacity < 1 or capacity > Config.MaxRoomPlayers then
		return false, "BadRequest"
	end
	if roomOf(player) then
		return false, "AlreadyInRoom"
	end
	nextId += 1
	local room = Instance.new("Folder")
	room.Name = "Room" .. nextId
	room:SetAttribute("Id", nextId)
	room:SetAttribute("Capacity", capacity)
	room:SetAttribute("Playing", false)
	setHost(room, player)
	rooms[nextId] = room
	room.Parent = roomsFolder
	player:SetAttribute("RoomId", nextId)
	return true, nil
end

function RoomService.join(player: Player, id: any): (boolean, string?)
	local room = if type(id) == "number" then rooms[id] else nil
	if not room then
		return false, "RoomGone"
	end
	if roomOf(player) then
		return false, "AlreadyInRoom"
	end
	if room:GetAttribute("Playing") then
		return false, "RoomPlaying"
	end
	if #members(id) >= room:GetAttribute("Capacity") then
		return false, "RoomFull"
	end
	player:SetAttribute("RoomId", id)
	return true, nil
end

-- 게임에서 나갈 때도 호출되므로 여기서는 게임 중인지 검사하지 않습니다.
function RoomService.remove(player: Player)
	local room, id = roomOf(player)
	player:SetAttribute("RoomId", 0)
	player:SetAttribute("InMatch", false)
	if not room then
		return
	end
	local rest = members(id)
	if #rest == 0 then
		rooms[id] = nil
		room:Destroy()
	elseif room:GetAttribute("HostId") == player.UserId then
		setHost(room, rest[1])
	end
end

function RoomService.leave(player: Player): (boolean, string?)
	if player:GetAttribute("InMatch") then
		return false, "NotNow"
	end
	RoomService.remove(player)
	return true, nil
end

function RoomService.startMatch(player: Player): (boolean, string?)
	local room, id = roomOf(player)
	if not room then
		return false, "RoomGone"
	end
	if room:GetAttribute("HostId") ~= player.UserId then
		return false, "HostOnly"
	end
	if MatchService.isBusy() then
		return false, "MatchBusy"
	end
	local players = members(id)
	if #players < room:GetAttribute("Capacity") then
		return false, "RoomNotReady"
	end
	for _, member in players do
		if LoadoutService.isEmpty(member) then
			return false, "LoadoutEmpty"
		end
	end
	room:SetAttribute("Playing", true)
	task.spawn(function()
		MatchService.run(players)
		room:SetAttribute("Playing", false)
	end)
	return true, nil
end

return RoomService

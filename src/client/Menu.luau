-- 메인 메뉴: 게임 시작(방), 편성, 설정, 상점
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Server = require(script.Parent:WaitForChild("Server"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Text = require(script.Parent:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local player = Players.LocalPlayer
local roomsFolder = ReplicatedStorage:WaitForChild("Rooms")
local Color = Ui.Color

local Menu = {}

local gui = Ui.screen("MainMenu", 10)
gui.Enabled = false
gui.IgnoreGuiInset = true
-- 게임 세상이 보이지 않도록 화면 전체를 덮습니다. (UIScale로 줄어들어도 남는 곳이 없게 크게)
Ui.create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(4, 4),
	BackgroundColor3 = Color.Background,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 0,
}, gui)

local pages: { [string]: any } = {}

local function showPage(name: string)
	for pageName, page in pages do
		page.Visible = pageName == name
	end
end

-- 제목과 뒤로 버튼이 있는 900 x 600 페이지
local function createPage(name: string): any
	local page = Ui.group({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(900, 600),
		Visible = false,
	}, gui)
	Text.bind(Ui.label({ Size = UDim2.new(1, 0, 0, 50), TextSize = 34 }, page), name)
	local back = Ui.button({
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.fromOffset(120, 44),
		BackgroundColor3 = Color.Card,
	}, page, function()
		showPage("Home")
	end)
	Text.bind(back, "Back")
	pages[name] = page
	return page
end

----------------------------------------------------------------
-- 첫 화면
----------------------------------------------------------------
local function buildHome()
	local home = Ui.group({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(500, 560),
	}, gui)
	pages.Home = home
	Text.bind(Ui.label({ Size = UDim2.new(1, 0, 0, 120), TextSize = 64 }, home), "Title")

	for index, name in { "Play", "Loadout", "Settings", "Shop" } do
		local button = Ui.button({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 150 + (index - 1) * 96),
			Size = UDim2.fromOffset(340, 80),
			TextSize = 28,
			BackgroundColor3 = if name == "Play" then Color.Green else Color.Card,
		}, home, function()
			showPage(name)
		end)
		Text.bind(button, name)
	end
end

----------------------------------------------------------------
-- 게임 시작: 방 만들기와 목록 / 방 안
----------------------------------------------------------------
local function playersIn(roomId: number): { Player }
	local list = {}
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("RoomId") == roomId then
			table.insert(list, other)
		end
	end
	return list
end

local function buildCreatePanel(lobby: any)
	local panel = Ui.panel({ Size = UDim2.new(0, 300, 1, 0) }, lobby)
	Text.bind(Ui.label({ Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 30), TextSize = 24 }, panel), "CreateRoom")
	Text.bind(Ui.label({ Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 24), TextColor3 = Color.Muted }, panel), "MaxPlayers")

	local capacity = Config.MaxRoomPlayers
	local buttons = {}
	local row = Ui.group({ Position = UDim2.fromOffset(0, 124), Size = UDim2.new(1, 0, 0, 60) }, panel)
	Ui.row(row, 8)
	local function refresh()
		for number, button in buttons do
			button.BackgroundColor3 = if number == capacity then Color.Blue else Color.Card
		end
	end
	for number = 1, Config.MaxRoomPlayers do
		buttons[number] = Ui.button({
			LayoutOrder = number,
			Size = UDim2.fromOffset(58, 58),
			Text = tostring(number),
			TextSize = 24,
		}, row, function()
			capacity = number
			refresh()
		end)
	end
	refresh()

	local create = Ui.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 216),
		Size = UDim2.fromOffset(256, 60),
		TextSize = 22,
		BackgroundColor3 = Color.Green,
	}, panel, function()
		Server.request("CreateRoom", capacity)
	end)
	Text.bind(create, "CreateRoom")
end

-- 방 목록을 만들고, 목록을 새로 그리는 함수를 돌려줍니다.
local function buildRoomList(lobby: any): () -> ()
	local panel = Ui.panel({ Position = UDim2.fromOffset(316, 0), Size = UDim2.new(1, -316, 1, 0) }, lobby)
	Text.bind(Ui.label({ Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 30), TextSize = 24 }, panel), "RoomList")
	local emptyLabel = Ui.label({ Position = UDim2.fromOffset(0, 200), Size = UDim2.new(1, 0, 0, 30), TextColor3 = Color.Muted }, panel)
	Text.bind(emptyLabel, "NoRooms")
	local list = Ui.create("ScrollingFrame", {
		Position = UDim2.fromOffset(16, 72),
		Size = UDim2.new(1, -32, 1, -88),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, panel)
	Ui.create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)

	return function()
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local rooms = roomsFolder:GetChildren()
		emptyLabel.Visible = #rooms == 0
		for _, room in rooms do
			local id = room:GetAttribute("Id")
			local size = room:GetAttribute("Capacity")
			local count = #playersIn(id)
			local playing = room:GetAttribute("Playing")
			local open = not playing and count < size

			local row = Ui.panel({ LayoutOrder = id, Size = UDim2.new(1, -10, 0, 64), BackgroundColor3 = Color.Card }, list)
			Ui.label({
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -240, 1, 0),
				Text = Text.get("RoomName", { name = room:GetAttribute("HostName") }),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			Ui.label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -136, 0, 0),
				Size = UDim2.new(0, 70, 1, 0),
				Text = `{count}/{size}`,
				TextColor3 = Color.Muted,
			}, row)
			Ui.button({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(110, 42),
				Text = Text.get(if playing then "Playing" else "Join"),
				BackgroundColor3 = if open then Color.Blue else Color.Gray,
			}, row, function()
				Server.request("JoinRoom", id)
			end)
		end
	end
end

-- 방 안 화면을 만들고, 화면과 내용을 새로 그리는 함수를 돌려줍니다.
local function buildRoomPanel(page: any): (any, (any) -> ())
	local panel = Ui.panel({
		Position = UDim2.fromOffset(0, 70),
		Size = UDim2.new(1, 0, 1, -70),
		Visible = false,
	}, page)
	local title = Ui.label({ Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 36), TextSize = 28 }, panel)
	local seatRow = Ui.group({ Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, 0, 0, 180) }, panel)
	Ui.row(seatRow, 16)
	local seats = {}
	for index = 1, Config.MaxRoomPlayers do
		local seat = Ui.panel({ LayoutOrder = index, Size = UDim2.fromOffset(190, 170), BackgroundColor3 = Color.Card }, seatRow)
		seats[index] = {
			Frame = seat,
			Name = Ui.label({
				Position = UDim2.fromOffset(8, 56),
				Size = UDim2.new(1, -16, 0, 30),
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, seat),
			Role = Ui.label({
				Position = UDim2.fromOffset(0, 94),
				Size = UDim2.new(1, 0, 0, 24),
				TextSize = 16,
				TextColor3 = Color.Gold,
			}, seat),
		}
	end

	local start = Ui.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 330),
		Size = UDim2.fromOffset(300, 64),
		TextSize = 24,
		BackgroundColor3 = Color.Green,
	}, panel, function()
		Server.request("StartMatch")
	end)
	Text.bind(start, "StartMatch")
	local waiting = Ui.label({ Position = UDim2.fromOffset(0, 345), Size = UDim2.new(1, 0, 0, 30), TextColor3 = Color.Muted }, panel)
	Text.bind(waiting, "WaitingHost")
	local leave = Ui.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 414),
		Size = UDim2.fromOffset(300, 50),
		BackgroundColor3 = Color.Red,
	}, panel, function()
		Server.request("LeaveRoom")
	end)
	Text.bind(leave, "LeaveRoom")

	return panel, function(room: any)
		local hostId = room:GetAttribute("HostId")
		local capacity = room:GetAttribute("Capacity")
		local inside = playersIn(room:GetAttribute("Id"))
		local roomName = Text.get("RoomName", { name = room:GetAttribute("HostName") })
		title.Text = `{roomName}  ({#inside}/{capacity})`
		for index, seat in seats do
			local member = inside[index]
			seat.Frame.Visible = index <= capacity
			seat.Name.Text = if member then member.DisplayName else Text.get("EmptySeat")
			seat.Name.TextColor3 = if member then Color.White else Color.Muted
			seat.Role.Text = if member and member.UserId == hostId then Text.get("Host") else ""
		end
		start.Visible = hostId == player.UserId
		start.Active = #inside >= capacity
		start.Interactable = #inside >= capacity
		start.AutoButtonColor = #inside >= capacity
		start.BackgroundColor3 = if #inside >= capacity then Color.Green else Color.Gray
		waiting.Visible = hostId ~= player.UserId or #inside < capacity
		waiting.Text = Text.get(if #inside < capacity then "RoomNotReady" else "WaitingHost")
	end
end

local function buildPlay()
	local page = createPage("Play")
	local lobby = Ui.group({ Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 1, -70) }, page)
	buildCreatePanel(lobby)
	local refreshList = buildRoomList(lobby)
	local roomPanel, refreshRoom = buildRoomPanel(page)

	local function refresh()
		local roomId = player:GetAttribute("RoomId") or 0
		local myRoom = nil
		for _, room in roomsFolder:GetChildren() do
			if room:GetAttribute("Id") == roomId then
				myRoom = room
			end
		end
		lobby.Visible = myRoom == nil
		roomPanel.Visible = myRoom ~= nil
		if myRoom then
			refreshRoom(myRoom)
		else
			refreshList()
		end
	end

	local function watchRoom(room: Instance)
		room.AttributeChanged:Connect(refresh)
	end
	local function watchPlayer(other: Player)
		other:GetAttributeChangedSignal("RoomId"):Connect(refresh)
	end
	for _, room in roomsFolder:GetChildren() do
		watchRoom(room)
	end
	for _, other in Players:GetPlayers() do
		watchPlayer(other)
	end
	roomsFolder.ChildAdded:Connect(function(room)
		watchRoom(room)
		refresh()
	end)
	roomsFolder.ChildRemoved:Connect(refresh)
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function()
		task.defer(refresh)
	end)
	Text.onChanged(refresh)
end

----------------------------------------------------------------
-- 편성
----------------------------------------------------------------
local function isEquipped(typeName: string): boolean
	for index = 1, Config.LoadoutSlots do
		if player:GetAttribute("Slot" .. index) == typeName then
			return true
		end
	end
	return false
end

local function buildLoadout()
	local page = createPage("Loadout")
	local selected: string? = nil
	local cards = {}
	local slots = {}
	local hint

	local function refresh()
		for typeName, card in cards do
			card.Frame.Visible = player:GetAttribute("Owned_" .. typeName) == true
			card.Stroke.Enabled = selected == typeName
			card.Status.Text = if isEquipped(typeName) then Text.get("Equipped") else ""
		end
		for index, slot in slots do
			local typeName = player:GetAttribute("Slot" .. index) or ""
			local filled = typeName ~= ""
			slot.SetPortrait(if filled then typeName else nil)
			slot.Name.Text = Text.get(if filled then "Tower_" .. typeName else "Empty")
			slot.Name.TextColor3 = if filled then Color.White else Color.Muted
		end
		if selected then
			hint.Text = Text.get("LoadoutPick", { name = Text.get("Tower_" .. selected) })
			hint.TextColor3 = Color.Gold
		else
			hint.Text = Text.get("LoadoutHint")
			hint.TextColor3 = Color.Muted
		end
	end

	-- 타워를 고른 상태면 그 칸에 장착하고, 아니면 칸을 비웁니다.
	local function onSlot(index: number)
		local current = player:GetAttribute("Slot" .. index) or ""
		local newType = if selected and selected ~= current then selected else ""
		if newType == "" and current == "" then
			Server.notify("PickTower")
			return
		end
		if Server.request("SetLoadoutSlot", index, newType) then
			selected = nil
		end
		refresh()
	end

	Text.bind(
		Ui.label({ Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 26), TextColor3 = Color.Muted }, page),
		"OwnedTowers"
	)
	local ownedRow = Ui.group({ Position = UDim2.fromOffset(0, 100), Size = UDim2.new(1, 0, 0, 220) }, page)
	Ui.row(ownedRow, 16)
	for order, typeName in Config.TowerOrder do
		local card = Ui.button({
			LayoutOrder = order,
			Size = UDim2.fromOffset(170, 210),
			BackgroundColor3 = Color.Card,
		}, ownedRow, function()
			selected = if selected == typeName then nil else typeName
			refresh()
		end)
		Ui.portrait({ Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 140) }, card)(typeName)
		Text.bind(Ui.label({ Position = UDim2.fromOffset(0, 148), Size = UDim2.new(1, 0, 0, 26) }, card), "Tower_" .. typeName)
		cards[typeName] = {
			Frame = card,
			Stroke = Ui.create("UIStroke", {
				Color = Color.Gold,
				Thickness = 4,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Enabled = false,
			}, card),
			Status = Ui.label({
				Position = UDim2.fromOffset(0, 176),
				Size = UDim2.new(1, 0, 0, 22),
				TextSize = 14,
				TextColor3 = Color.Gold,
			}, card),
		}
		player:GetAttributeChangedSignal("Owned_" .. typeName):Connect(refresh)
	end

	hint = Ui.label({ Position = UDim2.fromOffset(0, 334), Size = UDim2.new(1, 0, 0, 26), TextSize = 16 }, page)

	local slotRow = Ui.group({ Position = UDim2.fromOffset(0, 374), Size = UDim2.new(1, 0, 0, 210) }, page)
	Ui.row(slotRow, 12)
	for index = 1, Config.LoadoutSlots do
		local slot = Ui.button({
			LayoutOrder = index,
			Size = UDim2.fromOffset(164, 200),
			BackgroundColor3 = Color.Panel,
		}, slotRow, function()
			onSlot(index)
		end)
		Ui.label({
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.fromOffset(30, 22),
			Text = tostring(index),
			TextColor3 = Color.Muted,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, slot)
		slots[index] = {
			SetPortrait = Ui.portrait({ Position = UDim2.fromOffset(10, 14), Size = UDim2.new(1, -20, 0, 140) }, slot),
			Name = Ui.label({ Position = UDim2.fromOffset(0, 160), Size = UDim2.new(1, 0, 0, 26), TextSize = 16 }, slot),
		}
		player:GetAttributeChangedSignal("Slot" .. index):Connect(refresh)
	end
	Text.onChanged(refresh)
end

----------------------------------------------------------------
-- 상점 (가격을 정하기 전이라 보여 주기만 합니다)
----------------------------------------------------------------
local function buildShop()
	local page = createPage("Shop")
	local row = Ui.group({ Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 440) }, page)
	Ui.row(row, 20)

	for order, typeName in Config.TowerOrder do
		local info = Config.Towers[typeName]
		local card = Ui.panel({ LayoutOrder = order, Size = UDim2.fromOffset(280, 430) }, row)
		Ui.portrait({ Position = UDim2.fromOffset(20, 12), Size = UDim2.new(1, -40, 0, 250) }, card)(typeName)
		Text.bind(
			Ui.label({ Position = UDim2.fromOffset(0, 270), Size = UDim2.new(1, 0, 0, 32), TextSize = 24 }, card),
			"Tower_" .. typeName
		)
		local description = Ui.label({
			Position = UDim2.fromOffset(0, 306),
			Size = UDim2.new(1, 0, 0, 24),
			TextSize = 15,
			Font = Enum.Font.Gotham,
			TextColor3 = Color.Muted,
		}, card)
		Text.bind(description, "Desc_" .. typeName)
		local price = Ui.label({ Position = UDim2.fromOffset(0, 344), Size = UDim2.new(1, 0, 0, 28), TextColor3 = Color.Gold, TextSize = 20 }, card)
		local status = Ui.label({ Position = UDim2.fromOffset(0, 380), Size = UDim2.new(1, 0, 0, 26), TextSize = 16 }, card)

		local attribute = "Owned_" .. typeName
		local function refresh()
			local owned = player:GetAttribute(attribute) == true
			price.Text = if info.ShopPrice then Text.get("Price", { price = info.ShopPrice }) else Text.get("PriceUnset")
			status.Text = Text.get(if owned then "Owned" else "NotOwnedYet")
			status.TextColor3 = if owned then Color3.fromRGB(120, 220, 140) else Color.Muted
		end
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
		Text.onChanged(refresh)
	end
end

----------------------------------------------------------------
-- 설정
----------------------------------------------------------------
local function buildSettings()
	local page = createPage("Settings")

	local function settingRow(y: number, key: string): any
		local row = Ui.panel({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, y),
			Size = UDim2.fromOffset(620, 100),
		}, page)
		local name = Ui.label({
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(0, 200, 1, 0),
			TextSize = 24,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		Text.bind(name, key)
		return row
	end

	local soundButton
	local function refreshSound()
		local on = Sounds.isEnabled()
		soundButton.Text = Text.get(if on then "On" else "Off")
		soundButton.BackgroundColor3 = if on then Color.Green else Color.Gray
	end
	soundButton = Ui.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0),
		Size = UDim2.fromOffset(140, 56),
		TextSize = 20,
	}, settingRow(140, "Sound"), function()
		Sounds.setEnabled(not Sounds.isEnabled())
		refreshSound()
	end)
	Text.onChanged(refreshSound)

	local languageRow = settingRow(260, "Language")
	local languageButtons = {}
	for index, entry in { { "en", "English" }, { "ko", "한국어" } } do
		languageButtons[entry[1]] = Ui.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -24 - (index - 1) * 152, 0.5, 0),
			Size = UDim2.fromOffset(140, 56),
			TextSize = 20,
			Text = entry[2],
		}, languageRow, function()
			Text.setLanguage(entry[1])
		end)
	end
	Text.onChanged(function()
		for language, button in languageButtons do
			button.BackgroundColor3 = if language == Text.getLanguage() then Color.Blue else Color.Card
		end
	end)
end

function Menu.start()
	buildHome()
	buildPlay()
	buildLoadout()
	buildShop()
	buildSettings()
	showPage("Home")
end

function Menu.setVisible(visible: boolean)
	gui.Enabled = visible
end

return Menu

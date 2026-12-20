-- 게임 중 화면. 버튼이 눌렸을 때 할 일은 Build가 콜백으로 넣어 줍니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Text = require(script.Parent:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local player = Players.LocalPlayer
local State = ReplicatedStorage:WaitForChild("GameState")
local Color = Ui.Color

local Hud = {}
Hud.onTowerButton = function(_typeName: string) end
Hud.onUpgrade = function() end
Hud.onSell = function() end
Hud.onConfirmPlace = function() end

-- 편성의 index번째 칸에 있는 타워 종류. 빈 칸이면 nil
function Hud.towerInSlot(index: number): string?
	local typeName = player:GetAttribute("Slot" .. index) or ""
	return if typeName ~= "" then typeName else nil
end

local gui = Ui.screen("GameHud", 5)
gui.Enabled = false

-- 위: 웨이브, 기지 체력, 코인
local top = Ui.panel({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(440, 78),
	BackgroundTransparency = 0.15,
}, gui)
local waveLabel = Ui.label({ Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 30), TextSize = 23 }, top)
local healthBar = Ui.panel({
	Position = UDim2.fromOffset(12, 35),
	Size = UDim2.new(1, -24, 0, 30),
	BackgroundColor3 = Color.Gray,
	ClipsDescendants = true,
}, top)
local healthFill = Ui.create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color.Green,
	BorderSizePixel = 0,
}, healthBar)
local healthLabel = Ui.label({ Size = UDim2.fromScale(1, 1), TextSize = 18, TextStrokeTransparency = 0.5, ZIndex = 2 }, healthBar)
local statusLabel = Ui.label({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 88),
	Size = UDim2.fromOffset(360, 28),
	TextStrokeTransparency = 0.4,
}, gui)
-- 가운데: 승리/패배
local resultLabel = Ui.label({
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromOffset(800, 90),
	TextSize = 60,
	TextStrokeTransparency = 0.3,
	Visible = false,
}, gui)

-- 아래: 편성한 타워 5칸
local bar = Ui.group({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(700, 112),
}, gui)
Ui.row(bar, 8)
local cashPanel = Ui.panel({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -128),
	Size = UDim2.fromOffset(260, 48),
}, gui)
local cashLabel = Ui.label({
	Size = UDim2.fromScale(1, 1),
	TextColor3 = Color.Gold,
	TextSize = 28,
}, cashPanel)
local towersLabel = Ui.label({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -180),
	Size = UDim2.fromOffset(180, 26),
	TextStrokeTransparency = 0.4,
}, gui)
Text.bind(towersLabel, "Towers")

local slots = {}
for index = 1, Config.LoadoutSlots do
	local card = Ui.button({
		LayoutOrder = index,
		Size = UDim2.fromOffset(126, 112),
		BackgroundColor3 = Color.Panel,
	}, bar, function()
		local typeName = Hud.towerInSlot(index)
		if typeName then
			Hud.onTowerButton(typeName)
		end
	end)
	Ui.label({
		Position = UDim2.fromOffset(8, 4),
		Size = UDim2.fromOffset(20, 20),
		Text = tostring(index),
		TextSize = 14,
		TextColor3 = Color.Muted,
	}, card)
	slots[index] = {
		Stroke = Ui.create("UIStroke", {
			Color = Color.Gray,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, card),
		SetPortrait = Ui.portrait({ Position = UDim2.fromOffset(26, 2), Size = UDim2.new(1, -52, 0, 64) }, card),
		Name = Ui.label({ Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 20), TextSize = 15 }, card),
		Price = Ui.label({ Position = UDim2.fromOffset(0, 87), Size = UDim2.new(1, 0, 0, 18), TextSize = 14 }, card),
	}
end

-- 편성 칸 위: 안내 문구와 터치용 설치 버튼
local hintLabel = Ui.label({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -210),
	Size = UDim2.fromOffset(700, 24),
	TextSize = 16,
	TextStrokeTransparency = 0.4,
}, gui)
local confirmButton = Ui.button({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -242),
	Size = UDim2.fromOffset(160, 44),
	BackgroundColor3 = Color.Green,
	Visible = false,
}, gui, function()
	Hud.onConfirmPlace()
end)

-- 왼쪽: 선택한 타워 정보
local info = Ui.panel({
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(230, 222),
	BackgroundTransparency = 0.15,
	Visible = false,
}, gui)
local infoTitle = Ui.label({ Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 26), TextSize = 20 }, info)
local infoStats = Ui.label({
	Position = UDim2.fromOffset(14, 42),
	Size = UDim2.new(1, -28, 0, 72),
	TextSize = 14,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, info)
local upgradeButton = Ui.button({
	Position = UDim2.fromOffset(12, 122),
	Size = UDim2.new(1, -24, 0, 40),
	TextSize = 16,
}, info, function()
	Hud.onUpgrade()
end)
local sellButton = Ui.button({
	Position = UDim2.fromOffset(12, 170),
	Size = UDim2.new(1, -24, 0, 40),
	TextSize = 16,
	BackgroundColor3 = Color.Red,
}, info, function()
	Hud.onSell()
end)

local placingType: string? = nil

local function refreshSlots()
	local cash = player:GetAttribute("Cash") or 0
	cashLabel.Text = Text.get("Coins", { amount = cash })
	for index, slot in slots do
		local typeName = Hud.towerInSlot(index)
		slot.SetPortrait(typeName)
		slot.Stroke.Thickness = if typeName and typeName == placingType then 5 else 2
		if typeName then
			local config = Config.Towers[typeName]
			local cost = config.Levels[1].Cost
			slot.Stroke.Color = config.Color
			slot.Name.Text = Text.get("Tower_" .. typeName)
			slot.Price.Text = Text.get("Coins", { amount = cost })
			slot.Price.TextColor3 = if cash >= cost then Color.Gold else Color.Red
		else
			slot.Stroke.Color = Color.Gray
			slot.Name.Text = ""
			slot.Price.Text = ""
		end
	end
end

function Hud.setPlacing(typeName: string?, touch: boolean)
	placingType = typeName
	confirmButton.Visible = typeName ~= nil and touch
	if typeName then
		hintLabel.Text = Text.get(if touch then "PlaceHintTouch" else "PlaceHint")
	else
		hintLabel.Text = ""
	end
	refreshSlots()
end

function Hud.showTower(tower: Model?)
	info.Visible = tower ~= nil
	if not tower then
		return
	end
	local typeName = tower:GetAttribute("Type")
	local level = tower:GetAttribute("Level")
	local levels = Config.Towers[typeName].Levels
	local now, after = levels[level], levels[level + 1]

	local function line(key: string): string
		local name = Text.get(key)
		return if after then `{name}: {now[key]} → {after[key]}` else `{name}: {now[key]}`
	end
	local towerName = Text.get("Tower_" .. typeName)
	infoTitle.Text = `{towerName} Lv.{level}`
	infoStats.Text = table.concat({ line("Damage"), line("Range"), line("Cooldown") }, "\n")

	local mine = tower:GetAttribute("OwnerId") == player.UserId
	upgradeButton.Visible = mine
	sellButton.Visible = mine
	upgradeButton.Text = if after then Text.get("Upgrade", { cost = after.Cost }) else Text.get("MaxLevelButton")
	upgradeButton.BackgroundColor3 = if after then Color.Green else Color.Gray
	sellButton.Text = Text.get("Sell", { amount = tower:GetAttribute("SellValue") })
end

local function refreshState()
	local phase = State:GetAttribute("Phase")
	waveLabel.Text = Text.get("Wave", { now = State:GetAttribute("Wave") or 0, max = #Config.Waves })
	healthLabel.Text = Text.get("Base", { now = State:GetAttribute("BaseHealth") or 0, max = Config.BaseHealth })
	healthFill.Size = UDim2.fromScale(math.clamp((State:GetAttribute("BaseHealth") or 0) / Config.BaseHealth, 0, 1), 1)
	resultLabel.Visible = phase == "Victory" or phase == "Defeat"

	if phase == "Countdown" then
		statusLabel.TextColor3 = Color.White
		statusLabel.Text = Text.get("FirstWave", { seconds = State:GetAttribute("Timer") or 0 })
	elseif phase == "Wave" and State:GetAttribute("WaveSoon") then
		statusLabel.TextColor3 = Color.Gold
		statusLabel.Text = Text.get("WaveSoon", { seconds = Config.WaveWarning })
	elseif phase == "Victory" or phase == "Defeat" then
		statusLabel.TextColor3 = Color.White
		statusLabel.Text = Text.get("ReturnToMenu")
		resultLabel.Text = Text.get(phase)
		resultLabel.TextColor3 = if phase == "Victory" then Color.Gold else Color.Red
	else
		statusLabel.Text = ""
	end
end

function Hud.setVisible(visible: boolean)
	gui.Enabled = visible
end

function Hud.start()
	Text.bind(confirmButton, "PlaceHere")
	State.AttributeChanged:Connect(refreshState)
	player:GetAttributeChangedSignal("Cash"):Connect(refreshSlots)
	for index = 1, Config.LoadoutSlots do
		player:GetAttributeChangedSignal("Slot" .. index):Connect(refreshSlots)
	end
	Text.onChanged(refreshState)
	Text.onChanged(refreshSlots)
end

return Hud

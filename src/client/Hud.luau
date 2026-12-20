-- 화면 UI. 버튼이 눌렸을 때 할 일은 Main이 콜백으로 넣어 줍니다.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local player = Players.LocalPlayer
local State = ReplicatedStorage:WaitForChild("GameState")

local Hud = {}
Hud.onTowerButton = function(_typeName: string) end
Hud.onSkip = function() end
Hud.onUpgrade = function() end
Hud.onSell = function() end
Hud.onConfirmPlace = function() end

local PANEL = Color3.fromRGB(30, 34, 46)
local WHITE = Color3.fromRGB(245, 245, 250)
local GOLD = Color3.fromRGB(255, 210, 80)
local GREEN = Color3.fromRGB(70, 170, 90)
local RED = Color3.fromRGB(200, 75, 70)

local function create(className: string, properties, parent: Instance?)
	local object = Instance.new(className)
	for key, value in properties do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function panel(properties, parent)
	local frame = create("Frame", properties, parent)
	frame.BackgroundColor3 = PANEL
	frame.BackgroundTransparency = 0.15
	create("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
	return frame
end

local function label(properties, parent)
	local text = create("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = WHITE,
		TextSize = 18,
	}, parent)
	for key, value in properties do
		text[key] = value
	end
	return text
end

local function button(properties, parent)
	local object = create("TextButton", {
		Font = Enum.Font.GothamBold,
		TextColor3 = WHITE,
		TextSize = 18,
		BackgroundColor3 = GREEN,
	}, parent)
	for key, value in properties do
		object[key] = value
	end
	create("UICorner", { CornerRadius = UDim.new(0, 8) }, object)
	return object
end

local gui = create("ScreenGui", { Name = "TowerDefenseHud", ResetOnSpawn = false }, nil)
local scale = create("UIScale", {}, gui)

-- 위: 웨이브, 기지 체력, 코인
local top = panel({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(460, 68) }, gui)
local waveLabel = label({ Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1 / 3, 0, 0, 28) }, top)
local healthLabel = label({ Position = UDim2.new(1 / 3, 0, 0, 6), Size = UDim2.new(1 / 3, 0, 0, 28) }, top)
local cashLabel = label({ Position = UDim2.new(2 / 3, 0, 0, 6), Size = UDim2.new(1 / 3, 0, 0, 28), TextColor3 = GOLD }, top)
local statusLabel = label({ Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 24), TextSize = 15 }, top)
local skipButton = button({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 84),
	Size = UDim2.fromOffset(150, 36),
	Text = "바로 시작",
	Visible = false,
}, gui)
skipButton.Activated:Connect(function()
	Hud.onSkip()
end)

-- 가운데: 승리/패배
local resultLabel = label({
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromOffset(600, 90),
	TextSize = 60,
	TextStrokeTransparency = 0.3,
	Visible = false,
}, gui)

-- 아래: 타워 상점
local shop = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(#Config.TowerOrder * 130, 92),
	BackgroundTransparency = 1,
}, gui)
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, shop)

local shopButtons = {}
for index, typeName in Config.TowerOrder do
	local info = Config.Towers[typeName]
	local card = button({
		LayoutOrder = index,
		Size = UDim2.fromOffset(122, 92),
		BackgroundColor3 = PANEL,
		Text = "",
	}, shop)
	local stroke = create("UIStroke", {
		Color = info.Color,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, card)
	label({ Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 24), Text = `[{index}] {info.Name}` }, card)
	label({ Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 20), Text = info.Description, TextSize = 12, Font = Enum.Font.Gotham }, card)
	local price = label({ Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 24), Text = `{info.Levels[1].Cost} 코인`, TextColor3 = GOLD, TextSize = 16 }, card)
	card.Activated:Connect(function()
		Hud.onTowerButton(typeName)
	end)
	shopButtons[typeName] = { Stroke = stroke, Price = price, Cost = info.Levels[1].Cost }
end

-- 상점 위: 안내 문구와 터치용 설치 버튼
local hintLabel = label({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -112),
	Size = UDim2.fromOffset(600, 24),
	TextSize = 16,
	TextStrokeTransparency = 0.4,
	Text = "",
}, gui)
local confirmButton = button({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -142),
	Size = UDim2.fromOffset(140, 44),
	Text = "여기에 설치",
	Visible = false,
}, gui)
confirmButton.Activated:Connect(function()
	Hud.onConfirmPlace()
end)

-- 왼쪽: 선택한 타워 정보
local info = panel({
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(230, 222),
	Visible = false,
}, gui)
local infoTitle = label({ Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 26), TextSize = 20 }, info)
local infoStats = label({
	Position = UDim2.fromOffset(14, 42),
	Size = UDim2.new(1, -28, 0, 72),
	TextSize = 14,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, info)
local upgradeButton = button({ Position = UDim2.fromOffset(12, 122), Size = UDim2.new(1, -24, 0, 40), TextSize = 16 }, info)
local sellButton = button({ Position = UDim2.fromOffset(12, 170), Size = UDim2.new(1, -24, 0, 40), TextSize = 16, BackgroundColor3 = RED }, info)
upgradeButton.Activated:Connect(function()
	Hud.onUpgrade()
end)
sellButton.Activated:Connect(function()
	Hud.onSell()
end)

-- 알림
local toast = label({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 128),
	Size = UDim2.fromOffset(500, 30),
	TextColor3 = Color3.fromRGB(255, 140, 120),
	TextStrokeTransparency = 0.3,
	Visible = false,
}, gui)
local toastId = 0

function Hud.notify(message: string)
	toastId += 1
	local id = toastId
	toast.Text = message
	toast.Visible = true
	task.delay(2, function()
		if toastId == id then
			toast.Visible = false
		end
	end)
end

function Hud.setPlacing(typeName: string?, touch: boolean)
	for name, entry in shopButtons do
		entry.Stroke.Thickness = if name == typeName then 5 else 2
	end
	confirmButton.Visible = typeName ~= nil and touch
	if not typeName then
		hintLabel.Text = ""
	elseif touch then
		hintLabel.Text = "바닥을 눌러 위치를 정하세요 (상점 버튼을 다시 누르면 취소)"
	else
		hintLabel.Text = "클릭: 설치   Q: 취소"
	end
end

function Hud.showTower(tower: Model?)
	info.Visible = tower ~= nil
	if not tower then
		return
	end
	local config = Config.Towers[tower:GetAttribute("Type")]
	local level = tower:GetAttribute("Level")
	local now, after = config.Levels[level], config.Levels[level + 1]

	local function line(name: string, key: string): string
		return if after then `{name}: {now[key]} → {after[key]}` else `{name}: {now[key]}`
	end
	infoTitle.Text = `{config.Name} Lv.{level}`
	infoStats.Text = table.concat({
		line("공격력", "Damage"),
		line("사거리", "Range"),
		line("공격 간격(초)", "Cooldown"),
	}, "\n")

	local mine = tower:GetAttribute("OwnerId") == player.UserId
	upgradeButton.Visible = mine
	sellButton.Visible = mine
	upgradeButton.Text = if after then `업그레이드 ({after.Cost})` else "최고 레벨"
	upgradeButton.BackgroundColor3 = if after then GREEN else Color3.fromRGB(90, 90, 100)
	sellButton.Text = `판매 (+{tower:GetAttribute("SellValue")})`
end

local function refreshState()
	local phase = State:GetAttribute("Phase")
	waveLabel.Text = `웨이브 {State:GetAttribute("Wave") or 0}/{#Config.Waves}`
	healthLabel.Text = `기지 {State:GetAttribute("BaseHealth") or 0}/{Config.BaseHealth}`
	skipButton.Visible = phase == "Countdown"
	resultLabel.Visible = phase == "Victory" or phase == "Defeat"

	if phase == "Countdown" then
		statusLabel.Text = `다음 웨이브까지 {State:GetAttribute("Timer") or 0}초`
	elseif phase == "Wave" then
		statusLabel.Text = "적이 몰려옵니다!"
	elseif phase == "Victory" then
		statusLabel.Text = "잠시 후 새 게임이 시작됩니다"
		resultLabel.Text = "승리!"
		resultLabel.TextColor3 = GOLD
	elseif phase == "Defeat" then
		statusLabel.Text = "잠시 후 새 게임이 시작됩니다"
		resultLabel.Text = "기지가 무너졌습니다"
		resultLabel.TextColor3 = RED
	else
		statusLabel.Text = "준비 중..."
	end
end

local function refreshCash()
	local cash = player:GetAttribute("Cash") or 0
	cashLabel.Text = `{cash} 코인`
	for _, entry in shopButtons do
		entry.Price.TextColor3 = if cash >= entry.Cost then GOLD else RED
	end
end

local function refreshScale()
	local camera = Workspace.CurrentCamera
	if camera then
		scale.Scale = math.clamp(camera.ViewportSize.Y / 720, 0.55, 1.4)
	end
end

function Hud.start()
	State.AttributeChanged:Connect(refreshState)
	player:GetAttributeChangedSignal("Cash"):Connect(refreshCash)
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)
	refreshState()
	refreshCash()
	refreshScale()
	gui.Parent = player:WaitForChild("PlayerGui")
end

return Hud

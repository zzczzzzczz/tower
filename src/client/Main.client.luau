-- 입력 처리: 타워 설치 미리보기, 선택, 업그레이드, 판매
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Placement = require(Shared:WaitForChild("Placement"))
local TowerModel = require(Shared:WaitForChild("TowerModel"))
local EnemyRenderer = require(script.Parent:WaitForChild("EnemyRenderer"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local ShotEffects = require(script.Parent:WaitForChild("ShotEffects"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local map = Workspace:WaitForChild("Map")
local towersFolder = Workspace:WaitForChild("Towers")

local OK_COLOR = Color3.fromRGB(90, 220, 110)
local BAD_COLOR = Color3.fromRGB(230, 80, 70)
local RANGE_COLOR = Color3.fromRGB(120, 190, 255)

local placing: string? = nil -- 설치 중인 타워 종류
local usingTouch = false
local ghost: Model? = nil
local ghostPosition: Vector3? = nil
local selected: Model? = nil
local selectedConnections: { RBXScriptConnection } = {}
local busy = false -- 서버 응답을 기다리는 동안 중복 요청을 막습니다

-- 사거리 원과 선택 테두리는 하나씩만 만들어 재사용합니다.
local rangeDisc = Instance.new("Part")
rangeDisc.Name = "RangeDisc"
rangeDisc.Shape = Enum.PartType.Cylinder
rangeDisc.Anchored = true
rangeDisc.CanCollide = false
rangeDisc.CanQuery = false
rangeDisc.CanTouch = false
rangeDisc.CastShadow = false
rangeDisc.Material = Enum.Material.Neon
rangeDisc.Transparency = 0.75

local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.Enabled = false
highlight.Parent = script

local function showRange(position: Vector3, range: number, color: Color3)
	rangeDisc.Size = Vector3.new(0.1, range * 2, range * 2)
	-- 원기둥은 X축 방향으로 서 있으므로 눕혀서 바닥에 깝니다.
	rangeDisc.CFrame = CFrame.new(position + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
	rangeDisc.Color = color
	rangeDisc.Parent = Workspace
end

local function raycast(ray: Ray, targets: { Instance }): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = targets
	return Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
end

local function mouseRay(): Ray
	local position = UserInputService:GetMouseLocation()
	return Workspace.CurrentCamera:ViewportPointToRay(position.X, position.Y)
end

local function selectTower(tower: Model?)
	for _, connection in selectedConnections do
		connection:Disconnect()
	end
	table.clear(selectedConnections)
	selected = tower
	highlight.Adornee = tower
	highlight.Enabled = tower ~= nil
	Hud.showTower(tower)
	if not tower then
		rangeDisc.Parent = nil
		return
	end

	local function refresh()
		local info = Config.Towers[tower:GetAttribute("Type")]
		showRange(tower:GetPivot().Position, info.Levels[tower:GetAttribute("Level")].Range, RANGE_COLOR)
		Hud.showTower(tower)
	end
	refresh()
	table.insert(selectedConnections, tower:GetAttributeChangedSignal("Level"):Connect(refresh))
	table.insert(selectedConnections, tower.AncestryChanged:Connect(function()
		if not tower:IsDescendantOf(Workspace) and selected == tower then
			selectTower(nil)
		end
	end))
end

local function stopPlacing()
	placing = nil
	ghostPosition = nil
	if ghost then
		ghost:Destroy()
		ghost = nil
	end
	rangeDisc.Parent = nil
	Hud.setPlacing(nil, false)
end

local function startPlacing(typeName: string)
	local same = placing == typeName
	stopPlacing()
	if same then
		return -- 같은 버튼을 다시 누르면 취소
	end
	selectTower(nil)
	placing = typeName
	usingTouch = UserInputService:GetLastInputType() == Enum.UserInputType.Touch

	local model = TowerModel.create(typeName)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 0.5
		end
	end
	ghost = model
	Hud.setPlacing(typeName, usingTouch)
end

local function moveGhost(ray: Ray)
	local hit = raycast(ray, { map:WaitForChild("Ground") })
	if hit then
		ghostPosition = Vector3.new(hit.Position.X, 0, hit.Position.Z)
	end
end

-- 서버에 요청하고, 거절되면 이유를 화면에 보여 줍니다.
local function request(remote: RemoteFunction, ...): boolean
	if busy then
		return false
	end
	busy = true
	local sent, success, message = pcall(remote.InvokeServer, remote, ...)
	busy = false
	if not sent then
		Hud.notify("서버와 통신하지 못했어요")
		return false
	end
	if not success and message then
		Hud.notify(message)
	end
	return success == true
end

local function tryPlace()
	local typeName, position = placing, ghostPosition
	if not typeName then
		return
	end
	if not position then
		Hud.notify("먼저 바닥을 눌러 위치를 정하세요")
		return
	end
	local allowed, reason = Placement.check(position)
	if not allowed then
		Hud.notify(reason :: string)
		return
	end
	if request(Remotes:WaitForChild("PlaceTower"), typeName, position) and placing == typeName then
		stopPlacing()
	end
end

local function selectFromRay(ray: Ray)
	local hit = raycast(ray, { towersFolder, map })
	local node: Instance? = hit and hit.Instance
	while node and node.Parent ~= towersFolder do
		node = node.Parent
	end
	selectTower(node :: Model?)
end

Hud.onTowerButton = startPlacing
Hud.onConfirmPlace = tryPlace
Hud.onSkip = function()
	Remotes:WaitForChild("SkipCountdown"):FireServer()
end
Hud.onUpgrade = function()
	if selected then
		request(Remotes:WaitForChild("UpgradeTower"), selected)
	end
end
Hud.onSell = function()
	if selected then
		request(Remotes:WaitForChild("SellTower"), selected)
	end
end

local NUMBER_KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if placing then
			moveGhost(mouseRay())
			tryPlace()
		else
			selectFromRay(mouseRay())
		end
	elseif input.KeyCode == Enum.KeyCode.Q then
		if placing then
			stopPlacing()
		else
			selectTower(nil)
		end
	else
		local index = table.find(NUMBER_KEYS, input.KeyCode)
		if index and Config.TowerOrder[index] then
			startPlacing(Config.TowerOrder[index])
		end
	end
end)

UserInputService.TouchTap:Connect(function(positions, processed)
	if processed or not positions[1] then
		return
	end
	local ray = Workspace.CurrentCamera:ScreenPointToRay(positions[1].X, positions[1].Y)
	if placing then
		moveGhost(ray)
	else
		selectFromRay(ray)
	end
end)

RunService.RenderStepped:Connect(function()
	if not placing or not ghost then
		return
	end
	if not usingTouch then
		moveGhost(mouseRay())
	end
	if not ghostPosition then
		return
	end
	ghost.Parent = Workspace
	ghost:PivotTo(CFrame.new(ghostPosition))
	local color = if Placement.check(ghostPosition) then OK_COLOR else BAD_COLOR
	for _, part in ghost:GetDescendants() do
		if part:IsA("BasePart") then
			part.Color = color
		end
	end
	showRange(ghostPosition, Config.Towers[placing].Levels[1].Range, color)
end)

-- 새 게임이 시작되거나 게임이 끝나면 설치 중이던 것을 정리합니다.
local State = ReplicatedStorage:WaitForChild("GameState")
State:GetAttributeChangedSignal("Phase"):Connect(function()
	local phase = State:GetAttribute("Phase")
	if phase == "Victory" or phase == "Defeat" then
		stopPlacing()
		selectTower(nil)
	end
end)

EnemyRenderer.start()
ShotEffects.start()
Hud.start()

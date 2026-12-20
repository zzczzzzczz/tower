-- 서버가 0.1초마다 알려 주는 이동 거리를 이용해 적을 매 프레임 부드럽게 움직입니다.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Path = require(ReplicatedStorage.Shared.Path)

local EnemyRenderer = {}
local views = {} -- [Part] = { Estimated, Shown }

local function addHealthBar(part: BasePart)
	local gui = Instance.new("BillboardGui")
	gui.Name = "HealthBar"
	gui.Size = UDim2.fromScale(math.max(3, part.Size.X), 0.5)
	gui.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 1, 0)
	gui.AlwaysOnTop = true

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
	back.BorderSizePixel = 0
	back.Parent = gui

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(90, 220, 90)
	fill.BorderSizePixel = 0
	fill.Parent = back
	gui.Parent = part

	part:GetAttributeChangedSignal("Health"):Connect(function()
		local ratio = (part:GetAttribute("Health") or 0) / (part:GetAttribute("MaxHealth") or 1)
		fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
	end)
end

local function track(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	local distance = part:GetAttribute("Distance") or 0
	local view = { Estimated = distance, Shown = distance }
	views[part] = view
	part:GetAttributeChangedSignal("Distance"):Connect(function()
		view.Estimated = part:GetAttribute("Distance") or view.Estimated
	end)
	addHealthBar(part)
end

function EnemyRenderer.start()
	local folder = Workspace:WaitForChild("Enemies")
	folder.ChildAdded:Connect(track)
	folder.ChildRemoved:Connect(function(part)
		views[part] = nil
	end)
	for _, part in folder:GetChildren() do
		track(part)
	end

	RunService.RenderStepped:Connect(function(dt)
		for part, view in views do
			local move = (part:GetAttribute("Speed") or 0) * dt
			view.Estimated += move
			view.Shown += move
			view.Shown += (view.Estimated - view.Shown) * math.min(1, dt * 10)
			local position, direction = Path.sample(view.Shown)
			position += Vector3.new(0, part.Size.Y / 2 + 0.2, 0)
			part.CFrame = CFrame.lookAt(position, position + direction)
		end
	end)
end

return EnemyRenderer

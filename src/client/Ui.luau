-- 메뉴와 게임 화면이 함께 쓰는 UI 부품
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local TowerModel = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TowerModel"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local Ui = {}

Ui.Color = {
	Background = Color3.fromRGB(18, 21, 31),
	Panel = Color3.fromRGB(32, 37, 52),
	Card = Color3.fromRGB(46, 53, 73),
	White = Color3.fromRGB(245, 245, 250),
	Muted = Color3.fromRGB(165, 172, 190),
	Gold = Color3.fromRGB(255, 210, 80),
	Green = Color3.fromRGB(62, 155, 85),
	Blue = Color3.fromRGB(65, 115, 205),
	Red = Color3.fromRGB(195, 72, 68),
	Gray = Color3.fromRGB(85, 90, 105),
}

function Ui.create(className: string, properties, parent: Instance?): any
	local object = Instance.new(className) :: any
	for key, value in properties do
		object[key] = value
	end
	object.Parent = parent
	return object
end

-- defaults 위에 properties를 덮어써서 만듭니다.
local function createWith(className: string, defaults, properties, parent: Instance?): any
	for key, value in properties do
		defaults[key] = value
	end
	return Ui.create(className, defaults, parent)
end

function Ui.corner(object: Instance, radius: number)
	Ui.create("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
end

function Ui.group(properties, parent: Instance?): any
	return createWith("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 }, properties, parent)
end

function Ui.panel(properties, parent: Instance?): any
	local frame = createWith("Frame", { BackgroundColor3 = Ui.Color.Panel, BorderSizePixel = 0 }, properties, parent)
	Ui.corner(frame, 12)
	return frame
end

function Ui.label(properties, parent: Instance?): any
	return createWith("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Ui.Color.White,
		TextSize = 18,
		Text = "",
	}, properties, parent)
end

function Ui.button(properties, parent: Instance?, onClick: () -> ()): any
	local object = createWith("TextButton", {
		Font = Enum.Font.GothamBold,
		TextColor3 = Ui.Color.White,
		TextSize = 18,
		Text = "",
		BackgroundColor3 = Ui.Color.Blue,
		BorderSizePixel = 0,
	}, properties, parent)
	Ui.corner(object, 10)
	object.Activated:Connect(function()
		Sounds.play("Click")
		onClick()
	end)
	return object
end

function Ui.row(parent: Instance, padding: number)
	Ui.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, padding),
	}, parent)
end

-- 타워 모습을 그립니다. 돌려준 함수에 타워 종류를 넣으면 바뀌고, nil이면 비웁니다.
function Ui.portrait(properties, parent: Instance?): (string?) -> ()
	local frame = createWith("ViewportFrame", {
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-1, -2, 2),
	}, properties, parent)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(4, 5, -10), Vector3.new(0, 3.4, -0.5))
	camera.Parent = frame
	frame.CurrentCamera = camera

	local shown: string? = nil
	local model: Model? = nil
	return function(typeName: string?)
		if typeName == shown then
			return
		end
		shown = typeName
		if model then
			model:Destroy()
			model = nil
		end
		if typeName then
			local newModel = TowerModel.create(typeName)
			newModel.Parent = frame
			model = newModel
		end
	end
end

-- 화면 크기에 맞춰 커지고 작아지는 ScreenGui
function Ui.screen(name: string, displayOrder: number): any
	local gui = Ui.create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		DisplayOrder = displayOrder,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local scale = Ui.create("UIScale", {}, gui)
	local camera = Workspace.CurrentCamera
	local function refresh()
		local size = camera.ViewportSize
		scale.Scale = math.clamp(math.min(size.Y / 720, size.X / 1000), 0.4, 1.5)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	refresh()
	return gui
end

return Ui

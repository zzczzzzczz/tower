-- 서버에 요청하고, 거절되면 이유를 화면에 잠깐 보여 줍니다.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(script.Parent:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Server = {}

local gui = Ui.screen("Toast", 20)
local toast = Ui.label({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 128),
	Size = UDim2.fromOffset(560, 40),
	BackgroundColor3 = Color3.fromRGB(60, 25, 28),
	BackgroundTransparency = 0.1,
	TextColor3 = Color3.fromRGB(255, 190, 175),
	Visible = false,
}, gui)
Ui.corner(toast, 10)

local toastId = 0
local busy = false -- 응답을 기다리는 동안 중복 요청을 막습니다

function Server.notify(key: string)
	toastId += 1
	local id = toastId
	toast.Text = Text.get(key)
	toast.Visible = true
	task.delay(2.5, function()
		if toastId == id then
			toast.Visible = false
		end
	end)
end

function Server.request(remoteName: string, ...): boolean
	if busy then
		return false
	end
	busy = true
	local remote = Remotes:WaitForChild(remoteName)
	local sent, success, reason = pcall(remote.InvokeServer, remote, ...)
	busy = false
	if not sent then
		Server.notify("NoServer")
		return false
	end
	if not success and reason then
		Server.notify(reason)
	end
	return success == true
end

return Server

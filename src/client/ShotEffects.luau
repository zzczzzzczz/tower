-- 타워가 쏠 때 몸 돌리기, 총알 자국, 수류탄과 폭발 효과
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Sounds = require(script.Parent:WaitForChild("Sounds"))

local player = Players.LocalPlayer

local ShotEffects = {}

local function effectPart(color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	return p
end

local function fadeOut(p: Part, duration: number, goal)
	p.Parent = Workspace
	goal.Transparency = 1
	TweenService:Create(p, TweenInfo.new(duration), goal):Play()
	Debris:AddItem(p, duration)
end

local function explode(position: Vector3, radius: number)
	local blast = effectPart(Color3.fromRGB(255, 160, 60))
	blast.Shape = Enum.PartType.Ball
	blast.Size = Vector3.one
	blast.Transparency = 0.4
	blast.Position = position
	fadeOut(blast, 0.3, { Size = Vector3.one * radius * 2 })
	Sounds.play("Explosion")
end

-- 수류탄이 포물선으로 날아가 터집니다.
local function throwGrenade(origin: Vector3, target: Vector3, splash: number, flightTime: number)
	local grenade = effectPart(Color3.fromRGB(45, 75, 40))
	grenade.Material = Enum.Material.SmoothPlastic
	grenade.Shape = Enum.PartType.Ball
	grenade.Size = Vector3.one * 0.9
	grenade.Position = origin
	grenade.Parent = Workspace

	local elapsed = 0
	while elapsed < flightTime do
		elapsed += RunService.Heartbeat:Wait()
		local alpha = math.min(1, elapsed / flightTime)
		grenade.Position = origin:Lerp(target, alpha) + Vector3.new(0, math.sin(alpha * math.pi) * 5, 0)
	end
	grenade:Destroy()
	if player:GetAttribute("InMatch") then
		explode(target, splash)
	end
end

local function onShot(tower: Model?, target: Vector3, splash: number?, flightTime: number?)
	-- 이미 팔렸거나 아직 도착하지 않은 타워는 nil로 올 수 있습니다.
	if not tower or not tower.Parent or not player:GetAttribute("InMatch") then
		return
	end
	local unit = tower:FindFirstChild("Unit") :: Model?
	local weapon = unit and unit:FindFirstChild("Weapon") :: BasePart?
	if not unit or not weapon then
		return
	end

	local center = unit:GetPivot().Position
	local flat = Vector3.new(target.X, center.Y, target.Z)
	if (flat - center).Magnitude > 0.1 then
		unit:PivotTo(CFrame.lookAt(center, flat))
	end

	local origin = weapon.Position
	if splash and flightTime then
		throwGrenade(origin, target, splash, flightTime)
		return
	end

	Sounds.play(tower:GetAttribute("Type"))
	local offset = target - origin
	if offset.Magnitude > 0.1 then
		local tracer = effectPart(Color3.fromRGB(255, 225, 130))
		tracer.Size = Vector3.new(0.15, 0.15, offset.Magnitude)
		tracer.CFrame = CFrame.lookAt(origin + offset / 2, target)
		fadeOut(tracer, 0.12, {})
	end
end

function ShotEffects.start()
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TowerShot").OnClientEvent:Connect(onShot)
end

return ShotEffects

-- 타워가 쏠 때의 회전, 광선, 폭발 효과
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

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

local function onShot(tower: Model?, target: Vector3, splash: number?)
	-- 이미 팔렸거나 아직 도착하지 않은 타워는 nil로 올 수 있습니다.
	if not tower or not tower.Parent then
		return
	end
	local head = tower:FindFirstChild("Head")
	local info = Config.Towers[tower:GetAttribute("Type")]
	if not head or not info then
		return
	end

	local origin = head:GetPivot().Position
	local flat = Vector3.new(target.X, origin.Y, target.Z)
	if (flat - origin).Magnitude > 0.1 then
		head:PivotTo(CFrame.lookAt(origin, flat))
	end

	local offset = target - origin
	if offset.Magnitude > 0.1 then
		local beam = effectPart(info.Color)
		beam.Size = Vector3.new(0.25, 0.25, offset.Magnitude)
		beam.CFrame = CFrame.lookAt(origin + offset / 2, target)
		fadeOut(beam, 0.15, {})
	end
	if splash then
		local blast = effectPart(info.Color)
		blast.Shape = Enum.PartType.Ball
		blast.Size = Vector3.one
		blast.Transparency = 0.4
		blast.Position = target
		fadeOut(blast, 0.3, { Size = Vector3.one * splash * 2 })
	end
end

function ShotEffects.start()
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TowerShot").OnClientEvent:Connect(onShot)
end

return ShotEffects

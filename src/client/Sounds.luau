-- 효과음. 로블록스에 기본으로 들어 있는 소리만 사용합니다.
-- 다른 소리로 바꾸려면 Id에 "rbxassetid://숫자"를 넣으세요.
local SoundService = game:GetService("SoundService")

local SOUNDS = {
	Click = { Id = "rbxasset://sounds/volume_slider.ogg", Volume = 0.5, Speed = 1 },
	Place = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 0.6, Speed = 1 },
	Pistoler = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.12, Speed = 3 },
	Sniper = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.3, Speed = 1.8 },
	Explosion = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.35, Speed = 1 },
}

local Sounds = {}
local enabled = true
local loaded = {}

-- 나중에 배경 음악을 넣을 때도 이 그룹에 넣으면 설정의 사운드 버튼이 함께 적용됩니다.
local group = Instance.new("SoundGroup")
group.Name = "GameSound"
group.Parent = SoundService

for name, info in SOUNDS do
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = info.Id
	sound.Volume = info.Volume
	sound.PlaybackSpeed = info.Speed
	sound.SoundGroup = group
	sound.Parent = group
	loaded[name] = sound
end

function Sounds.play(name: string)
	local sound = loaded[name]
	if sound and enabled then
		sound:Play()
	end
end

function Sounds.isEnabled(): boolean
	return enabled
end

function Sounds.setEnabled(value: boolean)
	enabled = value
	group.Volume = if value then 1 else 0
end

return Sounds

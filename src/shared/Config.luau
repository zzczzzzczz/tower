-- 게임 밸런스는 대부분 이 파일의 숫자만 바꾸면 조절됩니다.
local Config = {}

Config.StartCash = 250
Config.BaseHealth = 20
Config.FirstCountdown = 20 -- 첫 웨이브 전 준비 시간(초)
Config.Countdown = 12 -- 웨이브 사이 준비 시간(초)
Config.RestartDelay = 10 -- 게임이 끝난 뒤 다시 시작할 때까지(초)
Config.WaveBonusBase = 50
Config.WaveBonusPerWave = 10
Config.HealthGrowth = 0.18 -- 웨이브마다 늘어나는 적 체력 비율
Config.HealthPerExtraPlayer = 0.6 -- 플레이어가 1명 늘 때마다 늘어나는 적 체력 비율
Config.SellRate = 0.7
Config.MaxTowersPerPlayer = 20

Config.PathWidth = 8
Config.TowerSpacing = 5
-- Workspace.Map.Ground 크기(180 x 130)보다 조금 안쪽
Config.MapHalfSize = Vector2.new(87, 62)

-- 적이 지나가는 길. 점을 순서대로 잇습니다. (Y는 항상 0)
Config.Path = {
	Vector3.new(-80, 0, -40),
	Vector3.new(-30, 0, -40),
	Vector3.new(-30, 0, 30),
	Vector3.new(10, 0, 30),
	Vector3.new(10, 0, -30),
	Vector3.new(50, 0, -30),
	Vector3.new(50, 0, 40),
	Vector3.new(75, 0, 40),
}

-- 상점 버튼에 표시되는 순서
Config.TowerOrder = { "Archer", "Cannon", "Frost", "Sniper" }

-- Levels[1].Cost는 설치 비용, 그 뒤는 업그레이드 비용입니다.
Config.Towers = {
	Archer = {
		Name = "궁수",
		Description = "빠른 단일 공격",
		Color = Color3.fromRGB(95, 170, 80),
		Levels = {
			{ Cost = 100, Damage = 8, Range = 18, Cooldown = 0.6 },
			{ Cost = 90, Damage = 14, Range = 20, Cooldown = 0.55 },
			{ Cost = 200, Damage = 26, Range = 22, Cooldown = 0.45 },
		},
	},
	Cannon = {
		Name = "대포",
		Description = "느리지만 범위 공격",
		Color = Color3.fromRGB(90, 95, 110),
		Levels = {
			{ Cost = 250, Damage = 25, Range = 16, Cooldown = 1.8, Splash = 7 },
			{ Cost = 200, Damage = 45, Range = 17, Cooldown = 1.7, Splash = 8 },
			{ Cost = 400, Damage = 90, Range = 19, Cooldown = 1.5, Splash = 9 },
		},
	},
	Frost = {
		Name = "얼음",
		Description = "주변 적을 느리게",
		Color = Color3.fromRGB(110, 200, 240),
		Levels = {
			{ Cost = 200, Damage = 4, Range = 15, Cooldown = 1, Splash = 5, Slow = 0.6, SlowTime = 1.5 },
			{ Cost = 150, Damage = 8, Range = 17, Cooldown = 0.9, Splash = 6, Slow = 0.5, SlowTime = 1.8 },
			{ Cost = 300, Damage = 15, Range = 19, Cooldown = 0.8, Splash = 7, Slow = 0.4, SlowTime = 2 },
		},
	},
	Sniper = {
		Name = "저격수",
		Description = "아주 긴 사거리",
		Color = Color3.fromRGB(170, 90, 160),
		Levels = {
			{ Cost = 400, Damage = 80, Range = 38, Cooldown = 2.4 },
			{ Cost = 350, Damage = 150, Range = 42, Cooldown = 2.2 },
			{ Cost = 700, Damage = 320, Range = 48, Cooldown = 1.8 },
		},
	},
}

-- LeakDamage: 기지에 도착했을 때 깎이는 기지 체력
Config.Enemies = {
	Normal = { Name = "일반", Health = 30, Speed = 10, Reward = 8, LeakDamage = 1, Size = 3, Color = Color3.fromRGB(220, 80, 70) },
	Fast = { Name = "돌격병", Health = 20, Speed = 18, Reward = 7, LeakDamage = 1, Size = 2.2, Color = Color3.fromRGB(245, 200, 60) },
	Tank = { Name = "탱커", Health = 150, Speed = 6, Reward = 25, LeakDamage = 3, Size = 4.5, Color = Color3.fromRGB(110, 80, 160) },
	Boss = { Name = "보스", Health = 1200, Speed = 5, Reward = 200, LeakDamage = 10, Size = 7, Color = Color3.fromRGB(60, 30, 40) },
}

-- 각 웨이브는 { 적 종류, 마릿수, 나오는 간격(초) } 묶음을 순서대로 내보냅니다.
Config.Waves = {
	{ { "Normal", 8, 1.2 } },
	{ { "Normal", 12, 1 } },
	{ { "Normal", 8, 0.9 }, { "Fast", 6, 0.8 } },
	{ { "Fast", 10, 0.7 }, { "Normal", 8, 0.8 } },
	{ { "Tank", 3, 2.5 }, { "Normal", 10, 0.8 } },
	{ { "Fast", 14, 0.6 } },
	{ { "Tank", 5, 2 }, { "Normal", 12, 0.7 } },
	{ { "Normal", 10, 0.6 }, { "Fast", 12, 0.5 }, { "Tank", 3, 2 } },
	{ { "Tank", 8, 1.8 } },
	{ { "Boss", 1, 3 }, { "Normal", 10, 0.8 } },
	{ { "Fast", 20, 0.45 }, { "Normal", 10, 0.6 } },
	{ { "Tank", 10, 1.5 }, { "Fast", 10, 0.5 } },
	{ { "Normal", 25, 0.45 }, { "Fast", 15, 0.4 } },
	{ { "Tank", 14, 1.3 }, { "Fast", 10, 0.5 } },
	{ { "Boss", 2, 8 }, { "Tank", 10, 1.5 }, { "Fast", 15, 0.4 } },
}

return Config

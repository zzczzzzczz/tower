-- 한국어/영어 문구. 새 문구는 두 언어에 같은 키로 추가하세요. {이름}은 값으로 바뀝니다.
local Text = {}

local STRINGS = {
	ko = {
		Title = "타워 디펜스",
		Play = "게임 시작",
		Loadout = "편성",
		Settings = "설정",
		Shop = "상점",
		Back = "← 뒤로",

		CreateRoom = "방 만들기",
		MaxPlayers = "최대 인원",
		RoomList = "열려 있는 방",
		NoRooms = "아직 열린 방이 없어요. 방을 만들어 보세요!",
		RoomName = "{name}의 방",
		Join = "참가",
		Playing = "게임 중",
		EmptySeat = "빈 자리",
		Host = "방장",
		StartMatch = "시작하기",
		WaitingHost = "방장이 시작하기를 기다리는 중...",
		LeaveRoom = "방 나가기",

		OwnedTowers = "보유 타워",
		LoadoutHint = "타워를 고른 뒤 장착할 칸을 누르세요. 장착된 칸을 누르면 해제됩니다.",
		LoadoutPick = "{name}을(를) 장착할 칸을 누르세요",
		Empty = "비어 있음",
		Equipped = "장착 중",

		Owned = "보유 중",
		NotOwnedYet = "미보유",
		PriceUnset = "가격 미정",
		Price = "가격 {price}",

		Sound = "사운드",
		On = "켜짐",
		Off = "꺼짐",
		Language = "언어",

		Tower_Pistoler = "피스톨러",
		Tower_Grenadier = "그레네디어",
		Tower_Sniper = "스나이퍼",
		Desc_Pistoler = "권총을 빠르게 쏩니다",
		Desc_Grenadier = "수류탄으로 여러 적을 공격",
		Desc_Sniper = "먼 곳의 적을 강하게 저격",

		Wave = "웨이브 {now}/{max}",
		Towers = "타워",
		FirstWave = "첫 웨이브까지 {seconds}초",
		WaveSoon = "{seconds}초 후 다음 웨이브 시작!",
		RoomNotReady = "정원이 모두 찬 후 시작할 수 있어요",
		Base = "기지 {now}/{max}",
		Coins = "{amount} 코인",
		NextWave = "다음 웨이브까지 {seconds}초",
		Incoming = "적이 몰려옵니다!",
		StartNow = "바로 시작",
		Victory = "승리!",
		Defeat = "기지가 무너졌습니다",
		ReturnToMenu = "잠시 후 메뉴로 돌아갑니다",
		PlaceHint = "클릭: 설치   Q: 취소",
		PlaceHintTouch = "바닥을 눌러 위치를 정하세요 (버튼을 다시 누르면 취소)",
		PlaceHere = "여기에 설치",
		Damage = "공격력",
		Range = "사거리",
		Cooldown = "공격 간격(초)",
		Upgrade = "업그레이드 ({cost})",
		MaxLevelButton = "최고 레벨",
		Sell = "판매 (+{amount})",

		-- 요청이 거절된 이유
		OutOfMap = "맵 밖에는 설치할 수 없어요",
		OnPath = "길 위에는 설치할 수 없어요",
		OnSpawn = "시작 지점에는 설치할 수 없어요",
		TooClose = "다른 타워와 너무 가까워요",
		PickSpot = "먼저 바닥을 눌러 위치를 정하세요",
		PickTower = "먼저 위에서 타워를 고르세요",
		BadRequest = "잘못된 요청이에요",
		NotNow = "지금은 할 수 없어요",
		NotInLoadout = "편성에 없는 타워예요",
		NotOwned = "보유하지 않은 타워예요",
		TowerLimit = "타워를 더 설치할 수 없어요",
		TowerGone = "타워를 찾을 수 없어요",
		NotYours = "다른 플레이어의 타워예요",
		NoCash = "코인이 부족해요",
		MaxLevel = "이미 최고 레벨이에요",
		AlreadyInRoom = "이미 방에 들어가 있어요",
		RoomGone = "방이 사라졌어요",
		RoomPlaying = "이미 게임 중인 방이에요",
		RoomFull = "방이 가득 찼어요",
		HostOnly = "방장만 시작할 수 있어요",
		MatchBusy = "다른 방이 게임 중이에요. 끝난 뒤 시작할 수 있어요",
		LoadoutEmpty = "편성이 비어 있는 플레이어가 있어요",
		NoServer = "서버와 통신하지 못했어요",
	},
	en = {
		Title = "Tower Defense",
		Play = "Play",
		Loadout = "Loadout",
		Settings = "Settings",
		Shop = "Shop",
		Back = "← Back",

		CreateRoom = "Create Room",
		MaxPlayers = "Max players",
		RoomList = "Open rooms",
		NoRooms = "No open rooms yet. Create one!",
		RoomName = "{name}'s room",
		Join = "Join",
		Playing = "In game",
		EmptySeat = "Empty",
		Host = "Host",
		StartMatch = "Start",
		WaitingHost = "Waiting for the host to start...",
		LeaveRoom = "Leave Room",

		OwnedTowers = "Your towers",
		LoadoutHint = "Pick a tower, then a slot. Press a filled slot to unequip it.",
		LoadoutPick = "Choose a slot for {name}",
		Empty = "Empty",
		Equipped = "Equipped",

		Owned = "Owned",
		NotOwnedYet = "Not owned",
		PriceUnset = "Price TBD",
		Price = "Price {price}",

		Sound = "Sound",
		On = "On",
		Off = "Off",
		Language = "Language",

		Tower_Pistoler = "Pistoler",
		Tower_Grenadier = "Grenadier",
		Tower_Sniper = "Sniper",
		Desc_Pistoler = "Fires a pistol rapidly",
		Desc_Grenadier = "Throws grenades at groups",
		Desc_Sniper = "Heavy shots from far away",

		Wave = "Wave {now}/{max}",
		Towers = "Towers",
		FirstWave = "First wave in {seconds}s",
		WaveSoon = "Next wave starts in {seconds}s!",
		RoomNotReady = "The room must be full to start",
		Base = "Base {now}/{max}",
		Coins = "{amount} coins",
		NextWave = "Next wave in {seconds}s",
		Incoming = "Enemies incoming!",
		StartNow = "Start now",
		Victory = "Victory!",
		Defeat = "Your base has fallen",
		ReturnToMenu = "Returning to the menu shortly",
		PlaceHint = "Click: place   Q: cancel",
		PlaceHintTouch = "Tap the ground to choose a spot (press the button again to cancel)",
		PlaceHere = "Place here",
		Damage = "Damage",
		Range = "Range",
		Cooldown = "Cooldown (s)",
		Upgrade = "Upgrade ({cost})",
		MaxLevelButton = "Max level",
		Sell = "Sell (+{amount})",

		OutOfMap = "You can't place outside the map",
		OnPath = "You can't place on the path",
		OnSpawn = "You can't place on the spawn point",
		TooClose = "Too close to another tower",
		PickSpot = "Tap the ground to choose a spot first",
		PickTower = "Pick a tower above first",
		BadRequest = "Invalid request",
		NotNow = "You can't do that right now",
		NotInLoadout = "That tower isn't in your loadout",
		NotOwned = "You don't own that tower",
		TowerLimit = "You can't place any more towers",
		TowerGone = "That tower no longer exists",
		NotYours = "That tower belongs to another player",
		NoCash = "Not enough coins",
		MaxLevel = "Already at max level",
		AlreadyInRoom = "You're already in a room",
		RoomGone = "That room no longer exists",
		RoomPlaying = "That room is already in a game",
		RoomFull = "That room is full",
		HostOnly = "Only the host can start",
		MatchBusy = "Another room is playing. Try again when it ends",
		LoadoutEmpty = "A player has an empty loadout",
		NoServer = "Couldn't reach the server",
	},
}

local language = "ko"
local listeners = {}

function Text.get(key: string, values: { [string]: any }?): string
	local template = STRINGS[language][key] or key
	if not values then
		return template
	end
	return (string.gsub(template, "{(%w+)}", function(name)
		return tostring(values[name])
	end))
end

-- 언어가 바뀔 때마다 실행합니다. 등록할 때도 한 번 실행합니다.
function Text.onChanged(callback: () -> ())
	table.insert(listeners, callback)
	callback()
end

-- 글자가 고정된 라벨이나 버튼에 사용합니다.
function Text.bind(object, key: string)
	Text.onChanged(function()
		object.Text = Text.get(key)
	end)
end

function Text.getLanguage(): string
	return language
end

function Text.setLanguage(newLanguage: string)
	if newLanguage == language or not STRINGS[newLanguage] then
		return
	end
	language = newLanguage
	for _, callback in listeners do
		callback()
	end
end

return Text

-- 보유 타워와 편성.
-- 보유: 플레이어의 Owned_<타워> 속성 / 편성: Slot1 ~ Slot5 속성 (빈 칸은 "")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local LoadoutService = {}

function LoadoutService.setup(player: Player)
	for typeName, info in Config.Towers do
		player:SetAttribute("Owned_" .. typeName, info.OwnedByDefault == true)
	end
	for index = 1, Config.LoadoutSlots do
		player:SetAttribute("Slot" .. index, Config.DefaultLoadout[index] or "")
	end
end

function LoadoutService.has(player: Player, typeName: string): boolean
	for index = 1, Config.LoadoutSlots do
		if player:GetAttribute("Slot" .. index) == typeName then
			return true
		end
	end
	return false
end

function LoadoutService.isEmpty(player: Player): boolean
	for index = 1, Config.LoadoutSlots do
		if (player:GetAttribute("Slot" .. index) or "") ~= "" then
			return false
		end
	end
	return true
end

-- typeName이 ""이면 그 칸을 비웁니다.
function LoadoutService.setSlot(player: Player, index: any, typeName: any): (boolean, string?)
	if type(index) ~= "number" or type(typeName) ~= "string" then
		return false, "BadRequest"
	end
	if index % 1 ~= 0 or index < 1 or index > Config.LoadoutSlots then
		return false, "BadRequest"
	end
	if player:GetAttribute("InMatch") then
		return false, "NotNow"
	end
	if typeName ~= "" then
		if not Config.Towers[typeName] or not player:GetAttribute("Owned_" .. typeName) then
			return false, "NotOwned"
		end
		-- 같은 타워는 한 칸에만 들어갑니다. 이미 있으면 새 칸으로 옮깁니다.
		for other = 1, Config.LoadoutSlots do
			if player:GetAttribute("Slot" .. other) == typeName then
				player:SetAttribute("Slot" .. other, "")
			end
		end
	end
	player:SetAttribute("Slot" .. index, typeName)
	return true, nil
end

return LoadoutService

-- 한 판 안에서만 쓰는 코인. 플레이어의 Cash 속성으로 클라이언트에 보입니다.
local Economy = {}

function Economy.set(player: Player, amount: number)
	player:SetAttribute("Cash", amount)
end

function Economy.add(player: Player, amount: number)
	Economy.set(player, (player:GetAttribute("Cash") or 0) + amount)
end

function Economy.trySpend(player: Player, amount: number): boolean
	if (player:GetAttribute("Cash") or 0) < amount then
		return false
	end
	Economy.add(player, -amount)
	return true
end

return Economy

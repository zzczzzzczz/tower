-- 길 위의 위치 계산. 서버와 클라이언트가 같은 계산을 씁니다.
local Config = require(script.Parent.Config)

local Path = {}

local segments = {}
local total = 0
for i = 1, #Config.Path - 1 do
	local from, to = Config.Path[i], Config.Path[i + 1]
	local length = (to - from).Magnitude
	table.insert(segments, {
		From = from,
		To = to,
		Length = length,
		Start = total,
		Direction = (to - from).Unit,
	})
	total += length
end

Path.Segments = segments
Path.Length = total

-- 시작점에서 distance만큼 이동한 위치와 진행 방향
function Path.sample(distance: number): (Vector3, Vector3)
	distance = math.clamp(distance, 0, total)
	for _, segment in segments do
		if distance <= segment.Start + segment.Length then
			return segment.From + segment.Direction * (distance - segment.Start), segment.Direction
		end
	end
	local last = segments[#segments]
	return last.To, last.Direction
end

-- 바닥 위의 한 점에서 길 중심선까지의 최단 거리
function Path.distanceTo(position: Vector3): number
	local best = math.huge
	local point = Vector3.new(position.X, 0, position.Z)
	for _, segment in segments do
		local along = math.clamp((point - segment.From):Dot(segment.Direction), 0, segment.Length)
		best = math.min(best, (point - (segment.From + segment.Direction * along)).Magnitude)
	end
	return best
end

return Path

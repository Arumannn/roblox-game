--!strict
-- Hitungan ruang di lantai datar (x, z): jarak antarjalur dan rute yang memutari batang pohon.
local Plan = require(game:GetService("ReplicatedStorage").Makhluk.Plan)

type Point = Plan.Point
export type Circle = { x: number, z: number, radius: number }

local Space = {}

function Space.distance(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

function Space.pointToSegment(point: Point, a: Point, b: Point): (number, number)
	local dx, dz = b.x - a.x, b.z - a.z
	local lengthSquared = dx * dx + dz * dz
	local along = if lengthSquared > 0
		then math.clamp(((point.x - a.x) * dx + (point.z - a.z) * dz) / lengthSquared, 0, 1)
		else 0
	return Space.distance(point, { x = a.x + dx * along, z = a.z + dz * along }), along
end

local function cross(o: Point, a: Point, b: Point): number
	return (a.x - o.x) * (b.z - o.z) - (a.z - o.z) * (b.x - o.x)
end

function Space.segmentDistance(a: Point, b: Point, c: Point, d: Point): number
	if cross(a, b, c) * cross(a, b, d) < 0 and cross(c, d, a) * cross(c, d, b) < 0 then
		return 0
	end
	return math.min(
		(Space.pointToSegment(a, c, d)),
		(Space.pointToSegment(b, c, d)),
		(Space.pointToSegment(c, a, b)),
		(Space.pointToSegment(d, a, b))
	)
end

-- Jarak terdekat dua jalur. Jalur satu titik berarti diam di tempat.
function Space.pathDistance(first: { Point }, second: { Point }): number
	local nearest = math.huge
	for i = 1, math.max(#first - 1, 1) do
		for j = 1, math.max(#second - 1, 1) do
			nearest = math.min(
				nearest,
				Space.segmentDistance(first[i], first[i + 1] or first[i], second[j], second[j + 1] or second[j])
			)
		end
	end
	return nearest
end

-- `others` = jalur makhluk lain beserta jari-jarinya; `radius` = jari-jari makhluk ini.
export type Occupied = { path: { Point }, radius: number }
function Space.pathClear(path: { Point }, others: { Occupied }, radius: number): boolean
	for _, other in others do
		if Space.pathDistance(path, other.path) < radius + other.radius then
			return false
		end
	end
	return true
end

local function firstHit(a: Point, b: Point, circles: { Circle }, margin: number): Circle?
	local hit, hitAlong = nil :: Circle?, math.huge
	for _, circle in circles do
		local distance, along = Space.pointToSegment(circle, a, b)
		if distance < circle.radius + margin and along < hitAlong then
			hit, hitAlong = circle, along
		end
	end
	return hit
end

-- Rute dari `from` ke `to` yang selalu berjarak `margin` dari tiap lingkaran; nil kalau tidak ketemu.
function Space.route(from: Point, to: Point, circles: { Circle }, margin: number, depth: number?): { Point }?
	local circle = firstHit(from, to, circles, margin)
	if not circle then
		return { from, to }
	end
	local level = depth or 4
	if level <= 0 then
		return nil
	end
	local dx, dz = to.x - from.x, to.z - from.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 0.01 then
		return nil
	end
	local best, bestLength = nil :: { Point }?, math.huge
	for _, side in { 1, -1 } do
		local reach = (circle.radius + margin) * 1.25
		local via = { x = circle.x - dz / length * side * reach, z = circle.z + dx / length * side * reach }
		local first = Space.route(from, via, circles, margin, level - 1)
		local second = if first then Space.route(via, to, circles, margin, level - 1) else nil
		if first and second then
			local path = table.clone(first)
			for index = 2, #second do
				table.insert(path, second[index])
			end
			local total = Plan.length(path)
			if total < bestLength then
				best, bestLength = path, total
			end
		end
	end
	return best
end

function Space.nearest(point: Point, others: { Point }): (Point?, number)
	local nearest, distance = nil :: Point?, math.huge
	for _, other in others do
		local gap = Space.distance(point, other)
		if gap < distance then
			nearest, distance = other, gap
		end
	end
	return nearest, distance
end

function Space.randomIn(zone: Circle, random: Random): Point
	local angle, reach = random:NextNumber(0, 2 * math.pi), zone.radius * math.sqrt(random:NextNumber())
	return { x = zone.x + math.cos(angle) * reach, z = zone.z + math.sin(angle) * reach }
end

return Space

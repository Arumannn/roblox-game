--!strict
-- Rencana gerak satu makhluk: "lewat titik ini, mulai jam segini, secepat ini".
-- Server cuma mengirim teks pendek ini saat rencananya berubah; tiap HP menghitung posisinya sendiri.

export type Point = { x: number, z: number }
export type Plan = {
	mode: string,
	start: number, -- jam server
	speed: number, -- stud per detik
	fromHeight: number, -- tinggi saat berangkat
	cruise: number, -- tinggi terbang, 0 kalau di tanah
	toHeight: number, -- tinggi saat sampai
	points: { Point },
}
export type Sample = {
	x: number,
	z: number,
	height: number,
	dirX: number,
	dirZ: number,
	travelled: number,
	remaining: number,
	moving: boolean,
	arrived: boolean,
}

local Plan = {}

local CLIMB = 12 -- jarak mendatar untuk naik dan untuk turun

function Plan.encode(plan: Plan): string
	local fields = {
		plan.mode,
		string.format("%.3f", plan.start),
		string.format("%.2f", plan.speed),
		string.format("%.2f", plan.fromHeight),
		string.format("%.2f", plan.cruise),
		string.format("%.2f", plan.toHeight),
	}
	for _, point in plan.points do
		table.insert(fields, string.format("%.2f,%.2f", point.x, point.z))
	end
	return table.concat(fields, ";")
end

function Plan.decode(text: string): Plan
	local fields = string.split(text, ";")
	local points = {}
	for index = 7, #fields do
		local pair = string.split(fields[index], ",")
		table.insert(points, { x = tonumber(pair[1]) :: number, z = tonumber(pair[2]) :: number })
	end
	return {
		mode = fields[1],
		start = tonumber(fields[2]) :: number,
		speed = tonumber(fields[3]) :: number,
		fromHeight = tonumber(fields[4]) :: number,
		cruise = tonumber(fields[5]) :: number,
		toHeight = tonumber(fields[6]) :: number,
		points = points,
	}
end

function Plan.length(points: { Point }): number
	local total = 0
	for index = 2, #points do
		total += math.sqrt((points[index].x - points[index - 1].x) ^ 2 + (points[index].z - points[index - 1].z) ^ 2)
	end
	return total
end

local function smooth(value: number): number
	local clamped = math.clamp(value, 0, 1)
	return clamped * clamped * (3 - 2 * clamped)
end

local function heightAt(plan: Plan, travelled: number, total: number): number
	if plan.cruise <= 0 then
		return 0
	elseif total <= 0 then
		return plan.toHeight
	end
	local climb = math.min(CLIMB, total / 2)
	local up = plan.fromHeight + (plan.cruise - plan.fromHeight) * smooth(travelled / climb)
	return plan.toHeight + (up - plan.toHeight) * smooth((total - travelled) / climb)
end

function Plan.sample(plan: Plan, now: number): Sample
	local points = plan.points
	local total = Plan.length(points)
	local travelled = math.clamp((now - plan.start) * plan.speed, 0, total)
	local x, z, dirX, dirZ = points[1].x, points[1].z, 0, 0
	local left = travelled
	for index = 2, #points do
		local from, to = points[index - 1], points[index]
		local dx, dz = to.x - from.x, to.z - from.z
		local length = math.sqrt(dx * dx + dz * dz)
		if length > 1e-6 then
			local along = math.min(left / length, 1)
			x, z = from.x + dx * along, from.z + dz * along
			dirX, dirZ = dx / length, dz / length
			if left < length then
				break
			end
			left -= length
		end
	end
	local arrived = total <= 0 or travelled >= total
	return {
		x = x,
		z = z,
		height = heightAt(plan, travelled, total),
		dirX = dirX,
		dirZ = dirZ,
		travelled = travelled,
		remaining = total - travelled,
		moving = now >= plan.start and not arrived,
		arrived = arrived,
	}
end

-- Sisa jalur dari posisi sekarang; dipakai supaya jalur makhluk lain tidak menyentuhnya.
function Plan.remainingPath(plan: Plan, now: number): { Point }
	local here = Plan.sample(plan, now)
	local path = { { x = here.x, z = here.z } }
	local passed = 0
	for index = 2, #plan.points do
		passed += Plan.length({ plan.points[index - 1], plan.points[index] })
		if passed > here.travelled then
			table.insert(path, plan.points[index])
		end
	end
	return path
end

return Plan

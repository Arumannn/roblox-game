--!strict
-- Sifat bersama makhluk darat. sikap: "cuek" (jalan sendiri), "pemalu" (lari menjauh), "penasaran" (mendekat lalu melihat),
-- "membeku" (berhenti dan pura-pura diam selama ada pemain dekat).
local Lighting = game:GetService("Lighting")
local Plan = require(game:GetService("ReplicatedStorage").Makhluk.Plan)
local Space = require(script.Parent.Space)

type Point = Plan.Point
export type Config = {
	radius: number,
	sikap: string,
	walkSpeed: number,
	runSpeed: number?,
	notice: number?, -- jarak pemain yang ditanggapi
	close: number?, -- penasaran: berhenti sejauh ini dari pemain
	kawanan: boolean?, -- bergerak di sekitar titik kumpul yang sama
	pause: { number }?,
	melayang: number?, -- berenang setinggi ini dari dasar
	belok: number?, -- radian per detik; makhluk berat berputar dulu di tempat, baru berjalan
	malam: boolean?, -- hanya bergerak saat malam, siang tidur di tempat
}

return function(config: Config)
	local Darat = { radius = config.radius }
	local pause = config.pause or { 1.5, 4 }
	local notice = config.notice or 14
	local height = config.melayang or 0

	local function set(creature: any, now: number, mode: string, points: { Point }, speed: number, delay: number)
		creature.plan = {
			mode = mode,
			start = now + delay,
			speed = speed,
			fromHeight = height,
			cruise = height,
			toHeight = height,
			points = points,
		}
	end

	local function rest(creature: any, now: number, mode: string, position: Point, seconds: number)
		set(creature, now, mode, { position }, 0, 0)
		creature.waitUntil = now + seconds
	end

	function Darat.start(creature: any, now: number)
		rest(creature, now, "diam", creature.home, creature.random:NextNumber(0.5, 2.5))
	end

	-- sudut antara arah hadap terakhir dan awal jalur, 0..pi
	local function turnTo(creature: any, first: Point, second: Point): number
		local facing = creature.facing
		if not facing then
			return math.pi
		end
		local angle = math.atan2(second.x - first.x, second.z - first.z) - facing
		return math.abs((angle + math.pi) % (2 * math.pi) - math.pi)
	end

	local function walkTo(
		creature: any,
		now: number,
		mode: string,
		from: Point,
		target: Point,
		speed: number,
		delay: number,
		habitat: any,
		others: { Space.Occupied }
	): boolean
		if Space.distance(target, habitat.zone) > habitat.zone.radius then
			return false
		end
		local path = Space.route(from, target, habitat.trees, config.radius)
		if path and Space.pathClear(path, others, config.radius) then
			if config.belok then
				delay += turnTo(creature, path[1], path[2]) / config.belok * 0.8
				local before, last = path[#path - 1], path[#path]
				creature.facing = math.atan2(last.x - before.x, last.z - before.z)
			end
			set(creature, now, mode, path, speed, delay)
			return true
		end
		return false
	end

	function Darat.think(creature: any, now: number, habitat: any, players: { Point }, others: { Space.Occupied })
		local plan = creature.plan
		local here = Plan.sample(plan, now)
		local position = { x = here.x, z = here.z }
		local watcher, threat = Space.nearest(position, players)

		if config.malam then
			local clock = Lighting.ClockTime
			if clock > 6 and clock < 18.4 then
				-- selesaikan dulu langkahnya, baru tidur
				if here.arrived and plan.mode ~= "tidur" then
					rest(creature, now, "tidur", position, 0)
				end
				return
			elseif plan.mode == "tidur" then
				rest(creature, now, "diam", position, creature.random:NextNumber(0.5, 2.5))
				return
			end
		end
		if config.sikap == "membeku" then
			if threat < notice then
				if plan.mode ~= "membeku" then
					rest(creature, now, "membeku", position, 2)
				end
				creature.waitUntil = now + 2
				return
			elseif plan.mode == "membeku" and now >= creature.waitUntil then
				rest(creature, now, "diam", position, 0.6)
			end
		elseif config.sikap == "pemalu" and plan.mode ~= "kabur" and threat < notice and watcher then
			-- tujuan paling jauh dari pemain yang jalurnya kosong
			local best, bestGap = nil :: Point?, threat
			for _ = 1, 14 do
				local target = Space.randomIn(habitat.zone, creature.random)
				local _, gap = Space.nearest(target, players)
				local path = Space.route(position, target, habitat.trees, config.radius)
				if
					gap > bestGap
					and path
					and Space.pathDistance(path, { watcher }) > threat * 0.6
					and Space.pathClear(path, others, config.radius)
				then
					best, bestGap = target, gap
				end
			end
			if
				best
				and walkTo(
					creature,
					now,
					"kabur",
					position,
					best,
					config.runSpeed or config.walkSpeed * 3,
					0.15,
					habitat,
					others
				)
			then
				return
			end
		elseif config.sikap == "penasaran" and plan.mode ~= "dekati" and threat < notice and watcher then
			local close = config.close or 7
			if threat < close + 1.5 then
				if plan.mode ~= "lihat" then
					rest(creature, now, "lihat", position, 3)
				end
				return
			elseif now >= (creature.curiousAfter or 0) then
				local reach = (threat - close) / threat
				local target = {
					x = position.x + (watcher.x - position.x) * reach,
					z = position.z + (watcher.z - position.z) * reach,
				}
				if walkTo(creature, now, "dekati", position, target, config.walkSpeed * 1.3, 0, habitat, others) then
					return
				end
				creature.curiousAfter = now + 1.5
			end
		end

		if plan.mode ~= "diam" and plan.mode ~= "membeku" then
			if here.arrived and now >= (creature.waitUntil or 0) then
				local mode = if plan.mode == "dekati" then "lihat" else "diam"
				rest(creature, now, mode, position, creature.random:NextNumber(pause[1], pause[2]))
				creature.curiousAfter = now + 4
			end
		elseif plan.mode == "diam" and now >= creature.waitUntil then
			for attempt = 1, 10 do
				local target
				if config.kawanan then
					local group = creature.group
					if not group.gather or now > group.gatherUntil then
						group.gather, group.gatherUntil = Space.randomIn(habitat.zone, creature.random), now + 22
					end
					target = Space.randomIn(
						{ x = group.gather.x, z = group.gather.z, radius = config.radius * 4 },
						creature.random
					)
				else
					target = Space.randomIn(habitat.zone, creature.random)
				end
				local distance = Space.distance(position, target)
				if
					distance > 5
					and distance < 24
					-- yang berat lebih suka maju daripada berbalik arah
					and not (config.belok and attempt < 8 and creature.facing and turnTo(creature, position, target) > 1.9)
					and walkTo(creature, now, "jalan", position, target, config.walkSpeed, 0, habitat, others)
				then
					creature.waitUntil = 0
					return
				end
			end
			creature.waitUntil = now + 1
		end
	end

	return Darat
end

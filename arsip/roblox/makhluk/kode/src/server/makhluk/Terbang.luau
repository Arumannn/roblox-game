--!strict
-- Sifat bersama makhluk terbang dan berenang. `mendarat` = turun di antara penerbangan; selain itu melayang terus.
local Plan = require(game:GetService("ReplicatedStorage").Makhluk.Plan)
local Space = require(script.Parent.Space)

type Point = Plan.Point
export type Config = {
	radius: number, -- setengah bentang sayap
	speed: number,
	cruise: number,
	mendarat: boolean,
	opening: number?, -- waktu bersiap sebelum naik
	closing: number?, -- waktu melipat sayap setelah turun
	avoid: number?, -- jarak pemain yang bikin terbang
	walkSpeed: number?, -- nil = tidak jalan di tanah
	rest: { number }?, -- lama istirahat sebelum terbang lagi
	reach: number?, -- jarak terbang paling pendek
	barisan: { Point }?, -- kawanan: letak pengikut dari pemimpinnya, jalurnya selalu sejajar
	treeGap: number?, -- terbang di bawah tajuk: jarak terdekat ke tengah batang pohon
}

return function(config: Config)
	local Terbang = { radius = config.radius }
	local opening, closing = config.opening or 0, config.closing or 0
	local rest = config.rest or { 9, 16 }

	local function set(
		creature: any,
		now: number,
		mode: string,
		points: { Point },
		speed: number,
		delay: number,
		from: number,
		to: number
	)
		creature.plan = {
			mode = mode,
			start = now + delay,
			speed = speed,
			fromHeight = from,
			cruise = if mode == "terbang" or to > 0 then config.cruise else 0,
			toHeight = to,
			points = points,
		}
	end

	function Terbang.start(creature: any, now: number, habitat: any)
		local offset = config.barisan and config.barisan[creature.index - 1]
		if offset then
			local leader = creature.group.leader
			creature.offset = offset
			creature.home = { x = leader.home.x + offset.x, z = leader.home.z + offset.z }
		else
			creature.group.leader = creature
		end
		local perch = habitat.perches and habitat.perches[creature.index]
		local height = if not config.mendarat then config.cruise elseif perch then perch.height else 0
		creature.perch = perch
		set(creature, now, "diam", { perch or creature.home }, 0, 0, height, height)
		creature.waitUntil = now + creature.random:NextNumber(1, 3)
		creature.flyAfter = now + (if config.mendarat then creature.random:NextNumber(3, 7) else 0)
	end

	-- Jalur melengkung. Yang sedang terbang meneruskan arahnya; yang berangkat dari diam boleh belok ke samping.
	local function curve(from: Point, to: Point, along: Point?, bend: number): { Point }
		local middle
		if along then
			local reach = Space.distance(from, to) * 0.5
			middle = { x = from.x + along.x * reach, z = from.z + along.z * reach }
		else
			middle = {
				x = (from.x + to.x) / 2 - (to.z - from.z) * bend,
				z = (from.z + to.z) / 2 + (to.x - from.x) * bend,
			}
		end
		local points = {}
		for step = 0, 8 do
			local t = step / 8
			local a, b, c = (1 - t) ^ 2, 2 * t * (1 - t), t ^ 2
			table.insert(points, { x = a * from.x + b * middle.x + c * to.x, z = a * from.z + b * middle.z + c * to.z })
		end
		return points
	end

	-- ruang yang dipakai seluruh barisan di sekitar pemimpinnya
	local spread = 0
	for _, offset in config.barisan or {} do
		spread = math.max(spread, math.sqrt(offset.x ^ 2 + offset.z ^ 2))
	end

	local function insideZone(path: { Point }, zone: any): boolean
		for _, point in path do
			if Space.distance(point, zone) > zone.radius - spread * 0.6 then
				return false
			end
		end
		return true
	end

	local function clearOfTrees(path: { Point }, habitat: any): boolean
		if config.treeGap then
			for _, tree in habitat.trees do
				if not tree.post and Space.pathDistance(path, { tree }) < config.treeGap then
					return false
				end
			end
		end
		return true
	end

	local function tryFly(
		creature: any,
		now: number,
		height: number,
		habitat: any,
		players: { Point },
		others: { Space.Occupied },
		delay: number
	): boolean
		local here = Plan.sample(creature.plan, now)
		local from, along = { x = here.x, z = here.z }, nil :: Point?
		if height > 0 and (here.dirX ~= 0 or here.dirZ ~= 0) and not creature.perch then
			along = { x = here.dirX, z = here.dirZ }
			if not config.mendarat then
				from = creature.plan.points[#creature.plan.points]
			end
		end
		for attempt = 1, 30 do
			local perch = nil :: any
			local target
			if creature.perch then
				perch = habitat.perches[math.floor(creature.random:NextNumber(1, #habitat.perches + 0.99))]
				target = perch
			else
				target = Space.randomIn(habitat.zone, creature.random)
			end
			local _, threat = Space.nearest(target, players)
			if
				Space.distance(from, target) < (config.reach or 16) or (config.mendarat and threat < 15 and not perch)
			then
				continue
			end
			-- kalau arah terusannya mentok di tepi, percobaan akhir boleh berbelok lebih tajam
			local path =
				curve(from, target, if attempt <= 18 then along else nil, creature.random:NextNumber(-0.5, 0.5))
			if
				insideZone(path, habitat.zone)
				and clearOfTrees(path, habitat)
				and Space.pathClear(path, others, config.radius + spread)
			then
				local to = if not config.mendarat then config.cruise elseif perch then perch.height else 0
				set(creature, now, "terbang", path, config.speed, delay, height, to)
				creature.perch = perch or creature.perch
				return true
			end
		end
		return false
	end

	function Terbang.think(creature: any, now: number, habitat: any, players: { Point }, others: { Space.Occupied })
		if creature.offset then
			local lead = creature.group.leader.plan
			if creature.following ~= lead then
				creature.following = lead
				creature.plan = table.clone(lead)
				creature.plan.points = {}
				for index, point in lead.points do
					creature.plan.points[index] = { x = point.x + creature.offset.x, z = point.z + creature.offset.z }
				end
			end
			return
		end
		local plan = creature.plan
		local here = Plan.sample(plan, now)
		local position = { x = here.x, z = here.z }
		local _, threat = Space.nearest(position, players)

		if plan.mode == "terbang" then
			if not config.mendarat then
				if here.remaining < config.speed * 0.12 then
					if
						not tryFly(creature, now, here.height, habitat, players, others, here.remaining / config.speed)
						and here.arrived
					then
						set(creature, now, "diam", { position }, 0, 0, config.cruise, config.cruise)
					end
				end
			elseif here.arrived then
				set(creature, now, "diam", { position }, 0, 0, plan.toHeight, plan.toHeight)
				creature.waitUntil = now + closing + creature.random:NextNumber(1, 3)
				creature.flyAfter = now + creature.random:NextNumber(rest[1], rest[2])
			elseif not creature.perch and here.moving and here.remaining < 18 and here.travelled > 8 then
				-- ada pemain di tempat mendarat: belok ke tempat lain
				local _, blocked = Space.nearest(plan.points[#plan.points], players)
				if blocked < 7 then
					tryFly(creature, now, here.height, habitat, players, others, 0)
				end
			end
			return
		end

		if threat < (config.avoid or 0) or now >= creature.flyAfter then
			if tryFly(creature, now, here.height, habitat, players, others, opening) then
				return
			end
		end
		if not config.walkSpeed then
			return
		end

		if plan.mode == "jalan" and here.arrived then
			set(creature, now, "diam", { position }, 0, 0, 0, 0)
			creature.waitUntil = now + creature.random:NextNumber(2, 4)
		elseif plan.mode == "diam" and now >= creature.waitUntil then
			for _ = 1, 8 do
				local target = Space.randomIn(habitat.zone, creature.random)
				local distance = Space.distance(position, target)
				if distance > 4 and distance < 12 and Space.pathClear({ position, target }, others, config.radius) then
					set(creature, now, "jalan", { position, target }, config.walkSpeed :: number, 0, 0, 0)
					return
				end
			end
			creature.waitUntil = now + 1
		end
	end

	return Terbang
end

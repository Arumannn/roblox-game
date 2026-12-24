--!strict
-- Sifat tunas kecil: pemalu. Jalan santai, kabur ke balik pohon kalau pemain dekat, keluar lagi setelah sepi.
local Plan = require(game:GetService("ReplicatedStorage").Makhluk.Plan)
local Space = require(script.Parent.Space)

type Point = Plan.Point

local WALK_SPEED = 3.2
local RUN_SPEED = 21 -- pemain lari 16
local AFRAID = 16 -- jarak pemain yang bikin kabur
local TOO_CLOSE = 8 -- sudah ngumpet, tapi pemain sedekat ini bikin pindah pohon
local CALM = 22 -- pemain harus sejauh ini supaya tunas berani keluar
local CALM_SECONDS = 2.5
local STARTLE = 0.2 -- kaget sebentar sebelum lari
local BODY = 1.6 -- jari-jari tubuh termasuk kaki

local TunasKecil = { radius = BODY + 0.2 }

local function set(creature: any, now: number, mode: string, points: { Point }, speed: number, delay: number)
	creature.plan =
		{ mode = mode, start = now + delay, speed = speed, fromHeight = 0, cruise = 0, toHeight = 0, points = points }
end

function TunasKecil.start(creature: any, now: number)
	set(creature, now, "diam", { creature.home }, 0, 0)
	creature.waitUntil = now + creature.random:NextNumber(0.5, 2)
end

-- Tempat ngumpet: sisi pohon yang berlawanan dengan pemain.
local function findHiding(here: Point, habitat: any, players: { Point }, others: { Space.Occupied }): { Point }?
	local best, bestScore = nil :: { Point }?, math.huge
	for _, tree in habitat.trees do
		local _, threat = Space.nearest(tree, players)
		if threat < 9 or tree.post then -- tonggak terlalu kurus untuk ngumpet
			continue
		end
		local watcher = Space.nearest(here, players) :: Point
		local gap = Space.distance(tree, watcher)
		local reach = tree.radius + BODY + 0.5
		local spot = {
			x = tree.x + (tree.x - watcher.x) / gap * reach,
			z = tree.z + (tree.z - watcher.z) / gap * reach,
		}
		if Space.distance(spot, habitat.zone) > habitat.zone.radius then
			continue
		end
		local path = Space.route(here, spot, habitat.trees, BODY)
		if not path or not Space.pathClear(path, others, TunasKecil.radius) then
			continue
		end
		local passes = math.huge
		for _, player in players do
			passes = math.min(passes, Space.pathDistance(path, { player }))
		end
		-- jalur yang mendekati pemain dihindari, kecuali memang sudah sedekat itu
		local _, already = Space.nearest(here, players)
		local score = Plan.length(path) + math.max(0, math.min(already, 9) - passes) * 12
		if score < bestScore then
			best, bestScore = path, score
		end
	end
	return best
end

-- Semua pohon terhalang: lari ke tempat kosong yang paling jauh dari pemain.
local function findFar(
	creature: any,
	here: Point,
	habitat: any,
	players: { Point },
	others: { Space.Occupied }
): { Point }?
	local best = nil :: { Point }?
	local watcher, bestGap = Space.nearest(here, players)
	bestGap += 5
	for _ = 1, 16 do
		local target = Space.randomIn(habitat.zone, creature.random)
		local _, gap = Space.nearest(target, players)
		local path = if gap > bestGap then Space.route(here, target, habitat.trees, BODY) else nil
		if
			path
			and Space.pathDistance(path, { watcher :: Point }) > 7
			and Space.pathClear(path, others, TunasKecil.radius)
		then
			best, bestGap = path, gap
		end
	end
	return best
end

function TunasKecil.think(creature: any, now: number, habitat: any, players: { Point }, others: { Space.Occupied })
	local plan = creature.plan
	local here = Plan.sample(plan, now)
	local position = { x = here.x, z = here.z }
	local _, threat = Space.nearest(position, players)

	if plan.mode == "kabur" or plan.mode == "ngumpet" then
		if plan.mode == "kabur" and not here.arrived then
			return
		end
		if threat < TOO_CLOSE then
			local path = findHiding(position, habitat, players, others)
			if path and Plan.length(path) > 3 then
				set(creature, now, "kabur", path, RUN_SPEED, 0.1)
			end
			creature.calmSince = nil
		elseif threat < CALM then
			creature.calmSince = nil
		else
			creature.calmSince = creature.calmSince or now
			if now - creature.calmSince > CALM_SECONDS then
				set(creature, now, "diam", { position }, 0, 0)
				creature.waitUntil = now + creature.random:NextNumber(1.5, 3)
			end
		end
		return
	end

	if threat < AFRAID then
		creature.calmSince = nil
		local path = findHiding(position, habitat, players, others)
			or findFar(creature, position, habitat, players, others)
		if path then
			set(creature, now, "kabur", path, RUN_SPEED, STARTLE)
		else
			-- terkepung: kuncup di tempat
			set(creature, now, "ngumpet", { position }, 0, 0)
		end
		return
	end

	if plan.mode == "jalan" and here.arrived then
		set(creature, now, "diam", { position }, 0, 0)
		creature.waitUntil = now + creature.random:NextNumber(1.5, 4)
	elseif plan.mode == "diam" and now >= creature.waitUntil then
		for _ = 1, 8 do
			local target = Space.randomIn(habitat.zone, creature.random)
			local distance = Space.distance(position, target)
			local path = if distance > 5 and distance < 22
				then Space.route(position, target, habitat.trees, BODY)
				else nil
			if path and Space.pathClear(path, others, TunasKecil.radius) then
				set(creature, now, "jalan", path, WALK_SPEED, 0)
				return
			end
		end
		creature.waitUntil = now + 1
	end
end

return TunasKecil

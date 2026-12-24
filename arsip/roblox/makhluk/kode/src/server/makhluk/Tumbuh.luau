--!strict
-- Sifat bersama tumbuhan hidup yang tidak pindah: membuka dan menutup karena pemain dekat atau karena waktu.
local Space = require(script.Parent.Space)

export type Config = {
	radius: number,
	notice: number?, -- pemain sedekat ini mengganti keadaan ke `dekat`
	dekat: string?,
	serentak: number?, -- semua berganti bersama, hanya selisih sekian detik antartanaman
	siklus: { { mode: string, seconds: number } }?, -- berganti sendiri menurut waktu
}

return function(config: Config)
	local Tumbuh = { radius = config.radius }

	local function set(creature: any, now: number, mode: string)
		creature.plan = {
			mode = mode,
			start = now,
			speed = 0,
			fromHeight = 0,
			cruise = 0,
			toHeight = 0,
			points = { creature.home },
		}
	end

	function Tumbuh.start(creature: any, now: number)
		creature.step = 1
		local cycle = config.siklus
		set(creature, now, if cycle then cycle[1].mode else "diam")
		creature.waitUntil = now
			+ (
				if cycle
					then (if config.serentak
						then cycle[1].seconds * 0.4 + creature.index * config.serentak
						else cycle[1].seconds * creature.random:NextNumber(0.3, 1))
					else 0
			)
	end

	function Tumbuh.think(creature: any, now: number, _habitat: any, players: { any })
		local _, threat = Space.nearest(creature.home, players)
		local near = threat < (config.notice or 0)
		if near then
			creature.calmAt = now + 2
			if creature.plan.mode ~= config.dekat then
				set(creature, now, config.dekat :: string)
			end
			return
		elseif config.dekat and creature.plan.mode == config.dekat and now < (creature.calmAt or 0) then
			return
		end
		local cycle = config.siklus
		if cycle then
			if now >= creature.waitUntil then
				creature.step = creature.step % #cycle + 1
				set(creature, now, cycle[creature.step].mode)
				creature.waitUntil = now + cycle[creature.step].seconds
			end
		elseif creature.plan.mode ~= "diam" then
			set(creature, now, "diam")
		end
	end

	return Tumbuh
end

--!strict
-- Kaki dua ruas: telapak menempel di tanah selama melangkah, lutut dihitung dari panjang ruas.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any

local Ik = {}

local DUTY = 0.62 -- bagian langkah saat telapak menapak
Ik.DUTY = DUTY

-- Geseran telapak terhadap posisi diamnya. `cycle` = jarak badan per satu putaran langkah.
function Ik.step(phase: number, cycle: number, lift: number): Vector3
	local at = phase % 1
	local reach = cycle * DUTY / 2
	if at < DUTY then
		return Vector3.new(0, 0, -reach + at / DUTY * 2 * reach)
	end
	local swing = (at - DUTY) / (1 - DUTY)
	return Vector3.new(0, math.sin(swing * math.pi) * lift, reach - (1 - math.cos(swing * math.pi)) * reach)
end

-- Bingkai ruas atas dan bawah; sumbu Y keduanya mengikuti ruasnya.
function Ik.solve(hip: Vector3, foot: Vector3, upper: number, lower: number, pole: Vector3): (CFrame, CFrame)
	local reach = foot - hip
	local distance = math.clamp(reach.Magnitude, math.abs(upper - lower) + 0.01, upper + lower - 0.01)
	local along = reach.Unit
	local side = pole - along * pole:Dot(along)
	side = side.Unit
	local cosine = (upper * upper + distance * distance - lower * lower) / (2 * upper * distance)
	local knee = hip + along * (upper * cosine) + side * (upper * math.sqrt(math.max(0, 1 - cosine * cosine)))
	local finish = hip + along * distance
	return Shapes.frame(hip, knee - hip, side), Shapes.frame(knee, finish - knee, side)
end

return Ik

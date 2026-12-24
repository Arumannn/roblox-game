--!strict
-- Burung layang ekor pita: terbang berkawanan, sayap panjang, dua pita ekor yang melambai. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local RED = { color = Color3.fromRGB(206, 62, 44) }
local RED_DARK = { color = Color3.fromRGB(150, 38, 40) }
local ORANGE = { color = Color3.fromRGB(240, 140, 58) }
local TEAL_GLOW = {
	color = Color3.fromRGB(70, 226, 232),
	day = Color3.fromRGB(30, 104, 128),
	material = Enum.Material.Neon,
	shadow = false,
}
local GOLD = { color = Color3.fromRGB(255, 200, 108) }
local BROWN = { color = Color3.fromRGB(96, 62, 58) }
local TEAL = { color = Color3.fromRGB(30, 104, 128) }
local EYE = { color = Color3.fromRGB(255, 250, 235), material = Enum.Material.Neon, shadow = false }

local WING = {
	arm = 1.35,
	hand = 2.3,
	inner = 4,
	outer = 6,
	innerLength = 1.05,
	outerLength = 1.4,
	width = 0.42,
	thickness = 0.05,
	top = GOLD,
	cover = RED,
	tip = ORANGE,
}
local SEGMENTS, LONG = 7, 0.62
local RIBBON = { Color3.fromRGB(240, 120, 52), Color3.fromRGB(255, 200, 108), Color3.fromRGB(40, 150, 160) }

local BurungLayang = { scale = 1, turnSpeed = 2.2 }

function BurungLayang.build(size: number?): any
	local rig = Rig.new("BurungLayang", BurungLayang.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(
		body,
		{
			{ center = V(0, 0, 1.25), wide = 0.12, deep = 0.08 },
			{ center = V(0, 0, 0.3), wide = 0.38, deep = 0.3 },
			{ center = V(0, 0.02, -0.55), wide = 0.4, deep = 0.32 },
			{ center = V(0, 0.08, -1.05), wide = 0.26, deep = 0.24 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.08,
		function(_, face)
			return if face == 5 then RED_DARK elseif face == 2 then GOLD else RED
		end
	)
	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0, 0.1), wide = 0.26, deep = 0.24 },
			{ center = V(0, 0.03, -0.32), wide = 0.3, deep = 0.27 },
			{ center = V(0, -0.02, -0.72), wide = 0.1, deep = 0.09 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.07,
		function(_, face)
			return if face == 2 then GOLD elseif face == 5 or face == 0 or face == 4 then TEAL else RED
		end
	)
	Shapes.taper(head, V(0, -0.02, -0.7), V(0, -0.05, -1.25), 0.15, 0.04, 0.09, GOLD)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.25, 0.05, -0.38), V(0.1, 0.14, 0.16), EYE)
		-- jambul menyapu ke belakang
		local crest = Shapes.frame(V(side * 0.1, 0.24, -0.25), V(side * 0.12, 0.32, 1), V(side * 0.5, 1, 0))
		Shapes.leaf(head, crest, 0.95, 0.24, 0.35, 0, 0.05, TEAL)
	end
	Shapes.leaf(head, Shapes.frame(V(0, 0.28, -0.35), V(0, 0.42, 1), UP), 1.1, 0.24, 0.35, 0, 0.05, TEAL)

	-- ekor pendek di antara dua pita
	local tail = rig:bone("Ekor")
	for index = -1, 1 do
		local at = Shapes.frame(V(index * 0.07, index * index * 0.02, 0), V(index * 0.3, 0, 1), UP)
		Shapes.leaf(tail, at, 1.1 - math.abs(index) * 0.2, 0.26, 0.6, 0, 0.05, if index == 0 then RED else RED_DARK)
	end
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		Gerak.wing(rig, name, side, WING)
		for index = 1, SEGMENTS do
			local t = (index - 1) / (SEGMENTS - 1) * 2
			local color = if t < 1 then RIBBON[1]:Lerp(RIBBON[2], t) else RIBBON[2]:Lerp(RIBBON[3], t - 1)
			local ribbon = rig:bone("Pita" .. name .. index)
			ribbon(
				"Part",
				V(0.3 - index * 0.015, 0.05, LONG),
				CFrame.new(0, 0, LONG / 2),
				if index % 2 == 0
					then { color = color, day = color, material = Enum.Material.Neon, shadow = false }
					else { color = color }
			)
			if index == SEGMENTS then
				Shapes.leaf(
					ribbon,
					Shapes.frame(V(0, 0, LONG - 0.02), V(0, 0, 1), UP),
					0.75,
					0.42,
					0.4,
					0,
					0.07,
					TEAL_GLOW
				)
			end
		end
	end
	return rig
end

function BurungLayang.blend(state: any, _plan: any, _sample: any, now: number, deltaTime: number)
	-- beberapa kepakan, lalu meluncur
	local burst = math.sin(now % 3600 * 0.9 + state.seed * 1.7)
	state:approach("effort", if burst > -0.1 then 1 else 0.12, 1.6, deltaTime)
	state.wingClock += deltaTime * (0.7 + 1.1 * state.effort)
end

function BurungLayang.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.7
	local flap = state.wingClock * 2 * PI
	local beat = 0.1 + 0.48 * state.effort
	local turning = math.clamp(state.turning, -1, 1)
	local pose = {}
	local body = CFrame.new(0, -math.sin(flap - 0.5) * 0.16 * beat + math.sin(time * 0.7 + seed) * 0.35, 0)
		* CFrame.Angles(0.06 + 0.05 * math.sin(time * 0.7 + seed), 0, -turning * 0.75)
	pose.Badan = body
	pose.Kepala = body * CFrame.new(0, 0.1, -1.08) * CFrame.Angles(-0.05, state.gaze * 0.5, turning * 0.35)
	pose.Ekor = body * CFrame.new(0, 0.1, 1.15) * CFrame.Angles(-0.12 + 0.05 * math.sin(flap - 1.2), -turning * 0.15, 0)
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		local shoulder = body * CFrame.new(side * 0.44, 0.16, -0.55)
		Gerak.poseWing(pose, name, side, WING, {
			root = shoulder * CFrame.Angles(0, -side * 0.12, 0),
			rest = shoulder,
			flap = 0.14 + math.sin(flap) * beat,
			bend = -0.12 + math.sin(flap - 1) * beat * 0.65,
			fold = 0,
			slant = 0,
		})
		-- tiap ruas pita menyusul ruas di depannya, jadi gelombangnya berjalan ke ujung
		local joint = body * CFrame.new(side * 0.22, -0.06, 1) * CFrame.Angles(0.1, side * 0.24, 0)
		for index = 1, SEGMENTS do
			local wave = time * 4.2 - index * 0.85 + seed + side * 0.6
			joint *= CFrame.Angles(math.sin(wave) * 0.16, -turning * 0.09 + math.cos(wave * 0.6) * 0.05, 0)
			pose["Pita" .. name .. index] = joint
			joint *= CFrame.new(0, 0, LONG * 0.97)
		end
	end
	return pose
end

return BurungLayang

--!strict
-- Kadal pasir: berjalan meliuk dengan kaki melebar, lari cepat kalau didekati, dan push-up saat santai. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local SAND = { color = Color3.fromRGB(232, 158, 92) }
local SAND_LIGHT = { color = Color3.fromRGB(246, 196, 138) }
local SAND_DARK = { color = Color3.fromRGB(200, 116, 68) }
local RED = { color = Color3.fromRGB(176, 72, 58) }
local TEAL = {
	color = Color3.fromRGB(60, 220, 206),
	day = Color3.fromRGB(46, 158, 150),
	material = Enum.Material.Neon,
	shadow = false,
}
local TEAL_DARK = { color = Color3.fromRGB(34, 118, 122) }
local CREAM = { color = Color3.fromRGB(250, 232, 206) }
local CLAW = { color = Color3.fromRGB(62, 40, 42) }
local EYE = { color = Color3.fromRGB(255, 226, 110), material = Enum.Material.Neon, shadow = false }
local GLOW = { color = Color3.fromRGB(176, 250, 244), material = Enum.Material.Neon, shadow = false }

local CHEST = {
	{ center = V(0, 0, 0.75), wide = 0.56, deep = 0.4 },
	{ center = V(0, 0.03, -0.2), wide = 0.68, deep = 0.46 },
	{ center = V(0, 0.08, -1.05), wide = 0.46, deep = 0.36 },
	{ center = V(0, 0.12, -1.5), wide = 0.32, deep = 0.28 },
}
local HIP = {
	{ center = V(0, -0.02, 1.35), wide = 0.4, deep = 0.32 },
	{ center = V(0, 0, 0.7), wide = 0.56, deep = 0.4 },
	{ center = V(0, 0, -0.1), wide = 0.54, deep = 0.39 },
}
local TAIL, TAIL_LONG = 6, 0.72
local LEGS = {
	{
		hip = V(0.5, -0.05, -0.5),
		foot = V(1.45, 0, -0.7),
		upper = 0.8,
		lower = 0.95,
		ankle = 0.1,
		pole = V(0.3, 1, 0.2),
		phase = 0,
	},
	{
		hip = V(-0.5, -0.05, -0.5),
		foot = V(-1.45, 0, -0.7),
		upper = 0.8,
		lower = 0.95,
		ankle = 0.1,
		pole = V(-0.3, 1, 0.2),
		phase = 0.5,
	},
	{
		hip = V(0.42, -0.05, 0.75),
		foot = V(1.35, 0, 1.3),
		upper = 0.85,
		lower = 0.95,
		ankle = 0.1,
		pole = V(0.3, 1, -0.2),
		phase = 0.5,
		frame = "Pinggul",
	},
	{
		hip = V(-0.42, -0.05, 0.75),
		foot = V(-1.35, 0, 1.3),
		upper = 0.85,
		lower = 0.95,
		ankle = 0.1,
		pole = V(-0.3, 1, -0.2),
		phase = 0,
		frame = "Pinggul",
	},
}
local STRIDE, HEIGHT = 2.1, 0.95

local Kadal = { scale = 1.1, turnSpeed = 5 }

local function skin(_: number, face: number): any
	return if face == 5 then SAND_DARK elseif face == 2 then CREAM elseif face == 1 or face == 3 then SAND_LIGHT else SAND
end

-- dua baris sirip punggung berwarna toska
local function spikes(add: any, y: number, from: number, to: number, count: number, tall: number)
	for index = 0, count - 1 do
		local z = from + (to - from) * index / math.max(1, count - 1)
		for _, side in { 1, -1 } do
			local base = V(side * 0.13, y, z)
			Shapes.triangle(
				add,
				base + V(0, 0, 0.17),
				base - V(0, 0, 0.17),
				base + V(side * 0.1, tall, 0.24),
				0.07,
				if index % 2 == 0 then TEAL else TEAL_DARK
			)
		end
	end
end

function Kadal.build(size: number?): any
	local rig = Rig.new("KadalPasir", Kadal.scale * (size or 1))
	local chest = rig:bone("Badan")
	Shapes.loft(chest, CHEST, 6, PI / 6, X, UP, 0.08, skin)
	spikes(chest, 0.38, -1.05, 0.55, 5, 0.34)
	local hips = rig:bone("Pinggul")
	Shapes.loft(hips, HIP, 6, PI / 6, X, UP, 0.08, skin)
	spikes(hips, 0.32, 0.1, 1.1, 3, 0.32)
	for _, side in { 1, -1 } do
		for index = 0, 1 do
			local z = -0.35 + index * 0.5
			Shapes.rod(chest, V(side * 0.6, 0.18, z), V(side * 0.655, -0.04, z + 0.12), 0.06, GLOW)
		end
	end
	for index = 1, TAIL do
		local add = rig:bone("Ekor" .. index)
		local wide = 0.36 * (1 - (index - 1) / TAIL * 0.86)
		for turn = 0, 2 do
			add(
				"Part",
				V(wide * 1.155, wide * 1.75, TAIL_LONG * 1.12),
				CFrame.new(0, 0, TAIL_LONG / 2) * CFrame.Angles(0, 0, turn * PI / 3),
				if turn == 0 then SAND_DARK else SAND
			)
		end
		if index < TAIL then
			spikes(add, wide * 0.84, 0.2, 0.5, if index < 4 then 2 else 1, 0.3 - index * 0.03)
		end
	end

	local head = rig:bone("Kepala")
	Shapes.loft(head, {
		{ center = V(0, 0, 0.15), wide = 0.34, deep = 0.3 },
		{ center = V(0, 0.06, -0.4), wide = 0.48, deep = 0.36 },
		{ center = V(0, 0, -0.95), wide = 0.32, deep = 0.22 },
		{ center = V(0, -0.03, -1.35), wide = 0.18, deep = 0.13 },
	}, 6, PI / 6, X, UP, 0.07, skin)
	for _, side in { 1, -1 } do
		Shapes.rod(head, V(side * 0.42, -0.1, -0.55), V(side * 0.17, -0.09, -1.32), 0.05, CLAW)
		Shapes.ellipsoid(head, V(side * 0.36, 0.2, -0.55), V(0.2, 0.24, 0.3), SAND_DARK)
		Shapes.ellipsoid(head, V(side * 0.42, 0.2, -0.57), V(0.13, 0.16, 0.2), EYE)
		Shapes.ellipsoid(head, V(side * 0.47, 0.2, -0.58), V(0.06, 0.13, 0.06), CLAW)
		-- tanduk pipih menyapu ke belakang
		for index = 0, 2 do
			local at = Shapes.frame(
				V(side * (0.14 + index * 0.14), 0.3 - index * 0.12, -0.05),
				V(side * (0.2 + index * 0.28), 0.75 - index * 0.32, 1),
				V(side, 1, 0)
			)
			Shapes.leaf(head, at, 1 - index * 0.16, 0.2, 0.25, 0, 0.07, if index == 1 then CREAM else TEAL)
		end
	end

	for index, leg in LEGS do
		Shapes.taper(rig:bone("Paha" .. index), V(0, 0, 0), V(0, leg.upper, 0), 0.38, 0.26, 0.3, SAND)
		local shin = rig:bone("Betis" .. index)
		Shapes.ellipsoid(shin, V(0, 0, 0), V(0.3, 0.3, 0.3), SAND_DARK)
		Shapes.taper(shin, V(0, 0, 0), V(0, leg.lower, 0), 0.26, 0.16, 0.2, SAND_LIGHT)
		local foot = rig:bone("Telapak" .. index)
		for toe = -1, 1 do
			local along = V(math.sin(toe * 0.55), 0, -math.cos(toe * 0.55))
			Shapes.triangle(
				foot,
				along * 0.52 + V(0, 0.09, 0),
				V(0.1, 0.09, 0.06),
				V(-0.1, 0.09, 0.06),
				0.07,
				if toe == 0 then SAND_DARK else RED,
				UP
			)
		end
	end
	return rig
end

function Kadal.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
end

function Kadal.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 2.3, state.walk
	local steps, gait = Gerak.plant(state, LEGS, STRIDE, 0.32, time)
	local beat = gait * 2 * PI
	local turning = math.clamp(state.turning, -1.2, 1.2)
	-- push-up: empat kali turun naik, lalu diam lama
	local cycle = (time + seed * 2) % 9
	local push = (if cycle < 2.6 then math.sin(cycle / 2.6 * 4 * PI) ^ 2 else 0) * (1 - walk) * (1 - state.startle)
	-- badan depan dan pinggul berbelok berlawanan, jadi jalannya meliuk
	local bend = math.sin(beat) * 0.2 * walk
	local pose = {}
	local body = CFrame.new(0, HEIGHT - 0.16 * (1 - walk) + 0.26 * push + math.sin(time * 1.8 + seed) * 0.012, 0)
		* CFrame.Angles(0.14 * push, bend, 0)
	pose.Badan = body
	pose.Pinggul = body * CFrame.new(0, -0.01, 0.6) * CFrame.Angles(-0.16 * push, -bend * 2 - turning * 0.08, 0)
	pose.Kepala = body
		* CFrame.new(0, 0.16, -1.5)
		* CFrame.Angles(0.1 + 0.18 * push, -bend * 0.9 + turning * 0.08 + state.gaze * 0.5 * (1 - walk), 0)
	local joint = pose.Pinggul * CFrame.new(0, -0.02, 1.25)
	for index = 1, TAIL do
		local wave = beat - index * 0.75 - 0.6
		local idle = math.sin(time * 1.1 + seed - index * 0.6) * 0.09 * (1 - walk)
		joint *= CFrame.Angles(
			if index < 3 then 0.09 elseif index < 5 then -0.04 else -0.1,
			math.sin(wave) * 0.24 * walk + idle - turning * 0.05,
			0
		)
		pose["Ekor" .. index] = joint
		joint *= CFrame.new(0, 0, TAIL_LONG)
	end
	Gerak.feet(pose, body, steps, LEGS)
	for index = 1, 4 do
		pose["Telapak" .. index] *= CFrame.Angles(
			0,
			(if index % 2 == 1 then -1 else 1) * (if index > 2 then 0.75 else 0.4),
			0
		)
	end
	return pose
end

return Kadal

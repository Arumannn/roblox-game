--!strict
-- Beruang kutub: jalan berat empat ketukan, kristal es di punggung, sesekali mengibaskan bulu. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local WHITE = { color = Color3.fromRGB(240, 245, 252) }
local SNOW = { color = Color3.fromRGB(216, 228, 244) }
local SHADE = { color = Color3.fromRGB(180, 198, 224) }
local BLACK = { color = Color3.fromRGB(28, 32, 46) }
local ICE = { color = Color3.fromRGB(150, 212, 248) }
local ICE_LIGHT = {
	color = Color3.fromRGB(120, 214, 255),
	day = Color3.fromRGB(196, 236, 255),
	material = Enum.Material.Neon,
	shadow = false,
}
local GLOW = { color = Color3.fromRGB(140, 244, 255), material = Enum.Material.Neon, shadow = false }

local BODY = {
	{ center = V(0, 2.75, 2.7), wide = 0.95, deep = 0.85 },
	{ center = V(0, 2.95, 1.7), wide = 1.65, deep = 1.45 },
	{ center = V(0, 3, 0.1), wide = 1.62, deep = 1.4 },
	{ center = V(0, 3.3, -1.5), wide = 1.65, deep = 1.6 },
	{ center = V(0, 3.45, -2.5), wide = 1.15, deep = 1.15 },
}
local LEGS = {
	{
		hip = V(1, 2.45, -1.45),
		foot = V(1.08, 0, -1.6),
		upper = 1.15,
		lower = 1.15,
		ankle = 0.3,
		pole = V(0, 0, 1),
		phase = 0.75,
	},
	{
		hip = V(-1, 2.45, -1.45),
		foot = V(-1.08, 0, -1.6),
		upper = 1.15,
		lower = 1.15,
		ankle = 0.3,
		pole = V(0, 0, 1),
		phase = 0.25,
	},
	{
		hip = V(1, 2.4, 1.6),
		foot = V(1.06, 0, 1.6),
		upper = 1.3,
		lower = 1.05,
		ankle = 0.3,
		pole = V(0.45, 0, -1),
		phase = 0.5,
	},
	{
		hip = V(-1, 2.4, 1.6),
		foot = V(-1.06, 0, 1.6),
		upper = 1.3,
		lower = 1.05,
		ankle = 0.3,
		pole = V(-0.45, 0, -1),
		phase = 0,
	},
}
local STRIDE = 2.3

local Beruang = { scale = 1, turnSpeed = 2.4, turnMost = 1 }

function Beruang.build(size: number?): any
	local rig = Rig.new("BeruangKutub", Beruang.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, BODY, 6, PI / 6, X, UP, 0.12, function(_, face)
		return if face == 5 then WHITE elseif face == 2 then SHADE elseif face == 1 or face == 3 then SNOW else WHITE
	end)
	Shapes.loft(body, { { center = V(0, 2.75, 3.05), wide = 0, deep = 0 }, BODY[1] }, 6, PI / 6, X, UP, 0.1, function()
		return SNOW
	end)
	-- bulu tipis rebah ke belakang, cukup beberapa helai per sisi
	for _, side in { 1, -1 } do
		for row = 0, 2 do
			for column = 0, 4 do
				local at = 4.7 - column * 0.76 - row % 2 * 0.36
				local base, normal = Shapes.onLoft(BODY, X, UP, at, side * (0.6 + row * 0.5), 0.05)
				local along = V(normal.X * 0.3, -0.9, 0.7).Unit
				local across = along:Cross(normal).Unit * 0.8 * side
				local style = if (row + column) % 2 == 0 then WHITE else SNOW
				Shapes.triangle(body, base, base + across, base + along * 1.15, 0.08, style)
			end
		end
	end
	-- deretan kristal es, paling tinggi di pundak
	for index = 0, 6 do
		local z = -1.7 + index * 0.64
		local tall = 2.2 - math.abs(index - 1) * 0.25
		local lean = V((index % 2 - 0.5) * 0.35, 1, 0.35 + index * 0.06)
		local from = V((index % 2 - 0.5) * 0.4, 4.1 + (if index < 3 then 0.3 else 0), z)
		Shapes.taper(
			body,
			from,
			from + lean.Unit * tall,
			0.72,
			0.06,
			0.34,
			if index % 2 == 0 then ICE else ICE_LIGHT,
			V(1, 0, 0)
		)
	end
	Shapes.ellipsoid(body, V(0, 2.95, 2.95), V(0.7, 0.7, 0.7), WHITE)

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0.05, 0.35), wide = 0.85, deep = 0.8 },
			{ center = V(0, 0.15, -0.5), wide = 1.02, deep = 0.92 },
			{ center = V(0, -0.18, -1.15), wide = 0.56, deep = 0.48 },
			{ center = V(0, -0.24, -1.65), wide = 0.42, deep = 0.36 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.1,
		function(_, face)
			return if face == 2 then SHADE elseif face == 1 or face == 3 then SNOW else WHITE
		end
	)
	Shapes.ellipsoid(head, V(0, 0, -1.66), V(0.5, 0.34, 0.3), BLACK)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.72, 0.86, -0.2), V(0.52, 0.52, 0.28), SNOW)
		Shapes.ellipsoid(head, V(side * 0.72, 0.84, -0.3), V(0.3, 0.32, 0.14), SHADE)
		Shapes.ellipsoid(head, V(side * 0.5, 0.3, -0.92), V(0.24, 0.2, 0.2), BLACK)
		Shapes.ellipsoid(head, V(side * 0.52, 0.31, -0.98), V(0.13, 0.11, 0.11), GLOW)
		-- tanda bercahaya di dahi
		Shapes.rod(head, V(side * 0.16, 0.72, -0.78), V(side * 0.32, 0.97, -0.44), 0.06, GLOW)
		for index = 0, 2 do
			local base = V(side * (0.96 - index * 0.06), 0.3 - index * 0.32, -0.3)
			local along = V(side * 0.28, -0.2 - index * 0.1, 1).Unit * 0.85
			Shapes.triangle(head, base, base + V(0, -0.32, 0), base + along, 0.07, if index == 1 then SNOW else WHITE)
		end
	end
	Shapes.rod(head, V(0, 0.74, -0.78), V(0, 0.99, -0.44), 0.06, GLOW)

	for index, leg in LEGS do
		Shapes.taper(rig:bone("Paha" .. index), V(0, -0.2, 0), V(0, leg.upper + 0.1, 0), 1.25, 0.95, 1.05, WHITE)
		local shin = rig:bone("Betis" .. index)
		Shapes.taper(shin, V(0, -0.1, 0), V(0, leg.lower, 0), 0.94, 0.8, 0.86, SNOW)
		local foot = rig:bone("Telapak" .. index)
		foot("Part", V(1, 0.38, 1.05), CFrame.new(0, 0.19, -0.02), WHITE)
		Shapes.triangle(foot, V(0.5, 0.36, -0.54), V(-0.5, 0.36, -0.54), V(0, 0.24, -0.84), 0.3, WHITE, UP)
		for toe = -1, 1 do
			Shapes.taper(
				foot,
				V(toe * 0.32, 0.13, -0.62 - (1 - math.abs(toe)) * 0.16),
				V(toe * 0.36, 0.05, -1.02),
				0.14,
				0.04,
				0.1,
				BLACK,
				UP
			)
		end
	end
	return rig
end

function Beruang.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
end

function Beruang.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 2.7, state.walk
	local breath = math.sin(time * 1.3 + seed)
	local steps, gait = Gerak.plant(state, LEGS, STRIDE, 0.36, time)
	local beat = gait * 2 * PI
	-- tiap belasan detik saat diam: kibaskan bulu
	local cycle = (time + seed * 3) % 13
	local shake = (if cycle < 1.6 then math.sin(cycle / 1.6 * PI) else 0)
		* (1 - walk)
		* math.max(0, 1 - math.abs(state.turning) * 3)
	local sniff = math.max(0, math.sin(time * 0.35 + seed)) * (1 - walk) * (1 - shake)
	local pose = {}
	local body = CFrame.new(math.sin(beat) * 0.07 * walk, breath * 0.02 + math.cos(beat * 2) * 0.05 * walk - 0.02, 0)
		* CFrame.new(0, 2.4, 0)
		* CFrame.Angles(0, 0, math.sin(beat) * 0.035 * walk + math.sin(time * 21) * 0.09 * shake)
		* CFrame.new(0, -2.4, 0)
	pose.Badan = body
	pose.Kepala = body
		* CFrame.new(0, 3.65, -2.85)
		* CFrame.Angles(
			-0.12 - 0.22 * sniff + math.sin(beat * 2) * 0.04 * walk,
			state.gaze * 0.6 + math.sin(time * 0.4 + seed) * 0.25 * (1 - walk) * (1 - state.watch),
			math.sin(time * 21 - 0.9) * 0.28 * shake
		)
	Gerak.feet(pose, body, steps, LEGS)
	return pose
end

return Beruang

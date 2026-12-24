--!strict
-- Mamut berbulu: berjalan berkawanan, belalai berayun beruas, gading melengkung. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local BROWN = { color = Color3.fromRGB(116, 62, 46) }
local BROWN_DARK = { color = Color3.fromRGB(86, 44, 38) }
local RUST = { color = Color3.fromRGB(152, 84, 56) }
local GOLD = { color = Color3.fromRGB(186, 116, 72) }
local SKIN = { color = Color3.fromRGB(104, 62, 54) }
local IVORY = { color = Color3.fromRGB(238, 230, 212) }
local BAND = {
	color = Color3.fromRGB(130, 214, 255),
	day = Color3.fromRGB(120, 178, 224),
	material = Enum.Material.Neon,
	shadow = false,
}
local NAIL = { color = Color3.fromRGB(62, 50, 58) }
local GLOW = { color = Color3.fromRGB(190, 246, 255), material = Enum.Material.Neon, shadow = false }

local BODY = {
	{ center = V(0, 3.5, 2.7), wide = 0.9, deep = 0.95 },
	{ center = V(0, 3.75, 1.6), wide = 1.6, deep = 1.55 },
	{ center = V(0, 4.1, 0), wide = 1.75, deep = 1.75 },
	{ center = V(0, 4.55, -1.5), wide = 1.6, deep = 1.75 },
	{ center = V(0, 4.75, -2.4), wide = 1.05, deep = 1.15 },
}
local LEGS = {
	{
		hip = V(0.98, 3, -1.5),
		foot = V(1.05, 0, -1.5),
		upper = 1.35,
		lower = 1.35,
		ankle = 0.35,
		pole = V(0, 0, 1),
		phase = 0.75,
	},
	{
		hip = V(-0.98, 3, -1.5),
		foot = V(-1.05, 0, -1.5),
		upper = 1.35,
		lower = 1.35,
		ankle = 0.35,
		pole = V(0, 0, 1),
		phase = 0.25,
	},
	{
		hip = V(0.95, 2.95, 1.65),
		foot = V(1.02, 0, 1.6),
		upper = 1.33,
		lower = 1.33,
		ankle = 0.35,
		pole = V(0, 0, -1),
		phase = 0.5,
	},
	{
		hip = V(-0.95, 2.95, 1.65),
		foot = V(-1.02, 0, 1.6),
		upper = 1.33,
		lower = 1.33,
		ankle = 0.35,
		pole = V(0, 0, -1),
		phase = 0,
	},
}
local STRIDE = 2.9
local TRUNK, TRUNK_LONG = 6, 0.62

local Mamut = { scale = 1.2, turnSpeed = 1.6, turnMost = 0.7 }

function Mamut.build(size: number?): any
	local rig = Rig.new("Mamut", Mamut.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, BODY, 6, PI / 6, X, UP, 0.12, function(_, face)
		return if face == 5 then RUST elseif face == 2 then BROWN_DARK else BROWN
	end)
	Shapes.loft(body, { { center = V(0, 3.45, 3.1), wide = 0, deep = 0 }, BODY[1] }, 6, PI / 6, X, UP, 0.1, function()
		return BROWN_DARK
	end)
	-- rambut panjang menggantung: tiga baris per sisi, yang bawah paling panjang
	for _, side in { 1, -1 } do
		for row = 0, 2 do
			for column = 0, 5 do
				local at = 4.7 - column * 0.62 - row % 2 * 0.3
				local base, normal = Shapes.onLoft(BODY, X, UP, at, side * (0.55 + row * 0.55), 0.05)
				local along = (V(normal.X * 0.28, -1, 0.4 + row * 0.05)).Unit
				local across = along:Cross(normal).Unit * 0.72 * side
				local style = ({ RUST, BROWN, GOLD, BROWN_DARK })[(row * 3 + column) % 4 + 1]
				Shapes.triangle(body, base, base + across, base + along * (1.15 + row * 0.2), 0.08, style)
			end
		end
	end
	-- tanda bercahaya di pundak, di sela rambut
	for _, side in { 1, -1 } do
		for index = 0, 2 do
			local base = Shapes.onLoft(BODY, X, UP, 4.3 - index * 0.3, side * 0.42, 0.06)
			local tip = Shapes.onLoft(BODY, X, UP, 4.1 - index * 0.3, side * 0.12, 0.06)
			Shapes.rod(body, base, tip, 0.1, GLOW)
		end
	end
	local tail = rig:bone("Ekor")
	Shapes.taper(tail, V(0, 0, 0), V(0, -1.3, 0.1), 0.24, 0.14, 0.18, BROWN_DARK)
	Shapes.leaf(tail, Shapes.frame(V(0, -1.2, 0.1), V(0, -1, 0), X), 0.7, 0.34, 0.4, 0, 0.1, RUST)

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0.1, 0.35), wide = 0.86, deep = 0.95 },
			{ center = V(0, 0.35, -0.5), wide = 1.02, deep = 1.15 },
			{ center = V(0, 0.05, -1.35), wide = 0.62, deep = 0.72 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.12,
		function(_, face)
			return if face == 5 then RUST elseif face == 2 then BROWN_DARK else BROWN
		end
	)
	head("Part", V(0.62, 1.1, 0.14), CFrame.new(0, 0.05, -1.32), SKIN)
	-- jambul di ubun-ubun
	for index = -2, 2 do
		local base = V(index * 0.24, 1.36 - math.abs(index) * 0.08, -0.35)
		local along = V(index * 0.12, 0.28, 1).Unit * (1.2 - math.abs(index) * 0.12)
		Shapes.triangle(
			head,
			base + V(0.15, 0, 0),
			base - V(0.15, 0, 0),
			base + along,
			0.08,
			if index % 2 == 0 then GOLD else RUST,
			UP
		)
	end
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.84, 0.3, -0.86), V(0.16, 0.2, 0.24), NAIL)
		Shapes.ellipsoid(head, V(side * 0.88, 0.32, -0.88), V(0.1, 0.11, 0.14), GLOW)
		Shapes.rod(head, V(side * 0.14, 1.02, -1.02), V(side * 0.22, 1.24, -0.72), 0.07, GLOW)
		-- gading: keluar, turun, lalu melengkung naik ke dalam
		local curve = {
			V(side * 0.52, -0.42, -1.2),
			V(side * 0.86, -1.1, -1.75),
			V(side * 1.1, -1.65, -2.5),
			V(side * 1.12, -1.8, -3.35),
			V(side * 0.92, -1.45, -4.1),
			V(side * 0.6, -0.8, -4.5),
		}
		for index = 1, #curve - 1 do
			Shapes.taper(
				head,
				curve[index],
				curve[index + 1],
				0.37 - index * 0.055,
				0.34 - index * 0.06,
				0.34 - index * 0.055,
				IVORY,
				X
			)
		end
		Shapes.rod(head, curve[2]:Lerp(curve[3], 0.3), curve[2]:Lerp(curve[3], 0.5), 0.36, BAND, X)
		local ear = rig:bone(if side > 0 then "TelingaKanan" else "TelingaKiri")
		local at = Shapes.frame(V(0, 0, 0), V(side * 0.35, -1, 0.1), V(side, 0.25, 0))
		Shapes.leaf(ear, at, 1.15, 0.8, 0.45, 0, 0.1, BROWN_DARK, SKIN)
	end
	for index = 1, TRUNK do
		local wide = 0.56 - index * 0.055
		local add = rig:bone("Belalai" .. index)
		for turn = 0, 2 do
			add(
				"Part",
				V(wide, TRUNK_LONG * 1.1, wide * 0.577),
				CFrame.new(0, -TRUNK_LONG / 2, 0) * CFrame.Angles(0, turn * PI / 3, 0),
				if index % 2 == 0 then SKIN else BROWN
			)
		end
	end

	for index, leg in LEGS do
		local thigh = rig:bone("Paha" .. index)
		Shapes.taper(thigh, V(0, -0.1, 0), V(0, leg.upper + 0.05, 0), 1.15, 0.86, 1, BROWN)
		local shin = rig:bone("Betis" .. index)
		Shapes.taper(shin, V(0, 0, 0), V(0, leg.lower, 0), 0.88, 0.76, 0.84, BROWN_DARK)
		-- rumbai bulu di betis, menggantung dari lutut
		for tuft = 0, 3 do
			local angle = tuft * PI / 2 + PI / 4
			local out = V(math.sin(angle), 0, math.cos(angle))
			local across = V(out.Z, 0, -out.X) * 0.3
			local base = out * 0.56 + V(0, 0.15, 0)
			Shapes.triangle(
				shin,
				base + across,
				base - across,
				base + out * 0.06 + V(0, 0.95, 0),
				0.07,
				if tuft % 2 == 0 then RUST else BROWN,
				out
			)
		end
		local foot = rig:bone("Telapak" .. index)
		for turn = 0, 2 do
			foot("Part", V(0.56, 0.4, 0.97), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, turn * PI / 3, 0), BROWN_DARK)
		end
		for toe = -1, 1 do
			Shapes.ellipsoid(foot, V(toe * 0.24, 0.12, -0.44 + math.abs(toe) * 0.07), V(0.22, 0.24, 0.16), NAIL)
		end
	end
	return rig
end

function Mamut.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
end

function Mamut.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 2.2, state.walk
	local steps, gait = Gerak.plant(state, LEGS, STRIDE, 0.5, time)
	local beat = gait * 2 * PI
	local breath = math.sin(time * 1 + seed)
	local pose = {}
	local body = CFrame.new(math.sin(beat) * 0.09 * walk, breath * 0.02 + math.cos(beat * 2) * 0.05 * walk - 0.17, 0)
		* CFrame.new(0, 3, 0)
		* CFrame.Angles(0, 0, math.sin(beat) * 0.03 * walk)
		* CFrame.new(0, -3, 0)
	pose.Badan = body
	pose.Ekor = body * CFrame.new(0, 3.95, 3.05) * CFrame.Angles(-0.12, 0, math.sin(time * 1.7 + seed) * 0.22)
	local head = body
		* CFrame.new(0, 5, -2.85)
		* CFrame.Angles(
			math.sin(beat * 2) * 0.035 * walk + math.sin(time * 0.6 + seed) * 0.05,
			state.gaze * 0.18 + math.sin(time * 0.3 + seed) * 0.08 * (1 - walk),
			math.sin(beat) * 0.03 * walk
		)
	pose.Kepala = head
	for _, side in { 1, -1 } do
		local flick = 0.1 + 0.28 * math.max(0, math.sin(time * 0.9 + seed + side)) ^ 3
		pose[if side > 0 then "TelingaKanan" else "TelingaKiri"] = head
			* CFrame.new(side * 1.02, 0.6, -0.35)
			* CFrame.Angles(0, 0, side * flick)
	end
	-- belalai: menggulung ke dalam saat diam, sesekali terangkat
	local raise = math.max(0, math.sin(time * 0.42 + seed)) ^ 4 * (1 - walk)
	local joint = head * CFrame.new(0, -0.45, -1.42)
	for index = 1, TRUNK do
		local wave = time * 1.1 + seed - index * 0.55
		local curl = 0.02 - 0.1 * index * 0.35 + raise * (if index < 3 then 0.32 else 0.36)
		joint *= CFrame.Angles(
			curl + math.sin(wave) * 0.05 + math.sin(beat - index * 0.4) * 0.04 * walk,
			0,
			math.sin(wave * 0.7) * 0.07 + math.sin(beat - index * 0.5) * 0.04 * walk
		)
		pose["Belalai" .. index] = joint
		joint *= CFrame.new(0, -TRUNK_LONG, 0)
	end
	Gerak.feet(pose, body, steps, LEGS)
	return pose
end

return Mamut

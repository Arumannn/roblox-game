--!strict
-- Burung hantu bercahaya. Badan tegak saat bertengger, rebah saat terbang. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, FRONT = V(1, 0, 0), V(0, 0, -1)

local DARK = { color = Color3.fromRGB(30, 52, 104) }
local BLUE = { color = Color3.fromRGB(48, 92, 158) }
local PALE = { color = Color3.fromRGB(196, 226, 238) }
local PALE_BLUE = { color = Color3.fromRGB(150, 192, 222) }
local GOLD = { color = Color3.fromRGB(196, 190, 120) }
local GLOW = { color = Color3.fromRGB(120, 246, 236), material = Enum.Material.Neon, shadow = false }

local WING = {
	arm = 1.25,
	hand = 1.7,
	inner = 4,
	outer = 6,
	innerLength = 1.45,
	outerLength = 1.75,
	width = 0.4,
	thickness = 0.05,
	top = BLUE,
	cover = DARK,
	tip = DARK,
	line = GLOW,
}

local BODY = {
	{ center = V(0, 0.45, 0.05), wide = 0.42, deep = 0.38 },
	{ center = V(0, 1.15, 0), wide = 0.8, deep = 0.72 },
	{ center = V(0, 2.0, 0), wide = 0.86, deep = 0.74 },
	{ center = V(0, 2.66, 0), wide = 0.52, deep = 0.48 },
}

local function outward(face: number): Vector3
	return V(math.sin(face * PI / 3), 0, -math.cos(face * PI / 3))
end

-- Titik di sisi badan: `face` -1..1 = kiri depan, depan, kanan depan; `along` -0.5..0.5 melintang sisi itu.
local function onBody(face: number, along: number, y: number, out: number): Vector3
	local at = math.max(y, 0.5)
	local band = 1
	while band < #BODY - 1 and at > BODY[band + 1].center.Y do
		band += 1
	end
	local low, high = BODY[band], BODY[band + 1]
	local t = math.clamp((at - low.center.Y) / (high.center.Y - low.center.Y), 0, 1)
	local wide, deep = low.wide + (high.wide - low.wide) * t, low.deep + (high.deep - low.deep) * t
	local a, b, mix = face * PI / 3 - PI / 6, face * PI / 3 + PI / 6, along + 0.5
	local x = (math.sin(a) * (1 - mix) + math.sin(b) * mix) * wide
	local z = -(math.cos(a) * (1 - mix) + math.cos(b) * mix) * deep
	return V(x, y, z) + outward(face) * out
end

local BurungHantu = { scale = 1, turnSpeed = 3 }

function BurungHantu.build(size: number?): any
	local rig = Rig.new("BurungHantu", BurungHantu.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, BODY, 6, PI / 6, X, FRONT, 0.1, function(_, face)
		return if face == 5 then PALE elseif face == 0 or face == 4 then PALE_BLUE elseif face == 2 then DARK else BLUE
	end)
	-- bulu dada: segitiga berlapis yang menempel di sisi depan dan samping
	for row = 0, 4 do
		for face = -1, 1 do
			for column = 0, 1 do
				local shift = (column - 0.5) * 0.5 + (if row % 2 == 0 then 0.12 else -0.12)
				local y = 2.48 - row * 0.4 + face * column * 0.05
				local left, right = onBody(face, shift - 0.24, y, 0.02), onBody(face, shift + 0.24, y, 0.02)
				local tip = onBody(face, shift, y - 0.58, 0.12)
				local style = if (row + column + face) % 2 == 0 then PALE else PALE_BLUE
				Shapes.triangle(body, left, right, tip, 0.05, style, outward(face))
			end
		end
	end

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0, 0), wide = 0.56, deep = 0.5 },
			{ center = V(0, 0.44, -0.02), wide = 0.78, deep = 0.7 },
			{ center = V(0, 0.94, 0), wide = 0.42, deep = 0.4 },
		},
		6,
		PI / 6,
		X,
		FRONT,
		0.1,
		function(_, face)
			return if face == 5 then PALE elseif face == 0 or face == 4 then PALE_BLUE else BLUE
		end
	)
	head("Part", V(0.44, 0.1, 0.68), CFrame.new(0, 0.9, 0), DARK)
	for _, side in { 1, -1 } do
		-- mata miring di muka, alis gelapnya menyambung ke jambul
		local eye = Shapes.frame(V(side * 0.08, 0.36, -0.63), V(side, 0.5, 0.12), V(side * 0.12, 0.1, -1))
		Shapes.leaf(head, eye * CFrame.new(0, -0.02, 0.02), 0.5, 0.36, 0.5, 0, 0.05, DARK)
		Shapes.leaf(head, eye * CFrame.new(0, 0.05, 0.06), 0.36, 0.24, 0.5, 0, 0.05, GLOW)
		local tuft = Shapes.frame(V(side * 0.3, 0.78, -0.12), V(side * 0.5, 1, 0.3), V(side * 0.4, 0.1, -1))
		Shapes.leaf(head, tuft, 1.05, 0.36, 0.3, 0.3, 0.06, DARK, BLUE)
	end
	Shapes.taper(head, V(0, 0.4, -0.62), V(0, 0.08, -0.76), 0.2, 0.05, 0.14, GOLD)

	local tail = rig:bone("Ekor")
	for index = -2, 2 do
		local at = CFrame.new(index * 0.12, 0, math.abs(index) * 0.02) * CFrame.Angles(0, 0, PI + index * 0.13)
		Shapes.leaf(
			tail,
			at,
			1.25 - math.abs(index) * 0.1,
			0.3,
			0.7,
			0,
			0.05,
			if index % 2 == 0 then DARK else BLUE,
			nil,
			0.16
		)
	end
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		Gerak.wing(rig, name, side, WING)
		local leg = rig:bone("Kaki" .. name)
		Shapes.taper(leg, V(0, 0, 0), V(0, -0.5, 0), 0.36, 0.2, 0.26, PALE_BLUE)
		for toe = -1, 1 do
			local along = V(math.sin(toe * 0.6), 0, -math.cos(toe * 0.6))
			Shapes.triangle(
				leg,
				V(0, -0.5, 0) + along * 0.42,
				V(0.07, -0.5, 0),
				V(-0.07, -0.5, 0),
				0.08,
				GOLD,
				V(0, 1, 0)
			)
		end
	end
	return rig
end

function BurungHantu.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	-- mengepak kuat saat naik dan mau hinggap, melayang di tengah
	local effort = if sample.travelled < 14 or sample.remaining < 8 then 1 else 0.35
	state:approach("effort", effort, 1.5, deltaTime)
	state.wingClock += deltaTime * (1.3 + 1.5 * state.effort)
end

function BurungHantu.pose(_rig: any, state: any, time: number): any
	local fly, seed = Gerak.ease(state.fly), state.seed * 1.9
	local breath = math.sin(time * 1.5 + seed)
	local flap = state.wingClock * 2 * PI
	local beat = 0.18 + 0.5 * state.effort
	local pitch = -1.0 * fly
	local lift = (0.35 - math.sin(flap - 0.6) * 0.12 * beat) * fly
	local pose = {}
	-- berputar di pangkal kaki, jadi cakarnya tetap di dahan waktu bersiap
	local body = CFrame.new(0, lift + breath * 0.015 * (1 - fly), 0)
		* CFrame.new(0, 0.6 + 0.6 * fly, 0)
		* CFrame.Angles(pitch, 0, -math.clamp(state.turning, -1, 1) * 0.35 * fly)
		* CFrame.new(0, -0.6, 0)
	pose.Badan = body
	-- kepala selalu mendatar dan menoleh jauh seperti burung hantu asli
	local glance = math.sin(time * 0.45 + seed) * 0.9 * (1 - fly) * (1 - state.watch)
	pose.Kepala = body
		* CFrame.new(0, 2.6, 0)
		* CFrame.Angles(-pitch * 0.92, 0, 0)
		* CFrame.new(0, 0, -0.32 * fly)
		* CFrame.Angles(0, glance + state.gaze * 1.2, math.sin(time * 0.6 + seed) * 0.1 * (1 - fly))
	pose.Ekor = body * CFrame.new(0, 0.62, 0.36) * CFrame.Angles(-0.75 + 0.4 * fly + breath * 0.03, 0, 0)
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		Gerak.poseWing(pose, name, side, WING, {
			root = body * CFrame.new(side * 0.86, 2.2, 0.12) * CFrame.Angles(PI / 2 - 0.5, 0, 0),
			rest = body * CFrame.new(side * 1.13, 2.32, 0.56) * CFrame.Angles(0, side * 0.12, side * 0.12),
			flap = 0.1 + math.sin(flap) * beat,
			bend = math.sin(flap - 0.9) * beat * 0.7 - 0.05,
			fold = 1 - fly,
			slant = 0.15,
			spread = 0.85 + 0.15 * math.cos(flap),
		})
		pose["Kaki" .. name] = body * CFrame.new(side * 0.26, 0.62, 0) * CFrame.Angles(0.35 * fly, 0, 0)
	end
	return pose
end

return BurungHantu

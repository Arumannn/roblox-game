--!strict
-- Naga awan kecil: badan panjang bergelombang mengikuti kepalanya, surai tipis, tanduk emas. Tenang, tidak menyerang.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local PURPLE = { color = Color3.fromRGB(104, 74, 206) }
local PURPLE_DARK = { color = Color3.fromRGB(78, 52, 168) }
local CREAM = { color = Color3.fromRGB(236, 226, 206) }
local GOLD = { color = Color3.fromRGB(226, 180, 84) }
local MANE = { color = Color3.fromRGB(240, 242, 255) }
local MANE_BLUE = {
	color = Color3.fromRGB(150, 176, 255),
	day = Color3.fromRGB(206, 212, 242),
	material = Enum.Material.Neon,
	shadow = false,
}
local EYE = { color = Color3.fromRGB(255, 214, 110), material = Enum.Material.Neon, shadow = false }
local DARK = { color = Color3.fromRGB(44, 30, 84) }

local SEGMENTS, LONG = 16, 0.95
local LEGS = { [3] = true, [9] = true }

local Naga = { scale = 1, turnSpeed = 0.9 }

local function width(index: number): number
	-- leher ramping, dada penuh, lalu mengecil ke ekor
	return if index <= 2 then 0.52 + index * 0.06 else 0.66 * (1 - ((index - 3) / SEGMENTS) ^ 1.6 * 0.95)
end

-- segitiga siku di permukaan: satu part untuk tiap helai
local function spike(add: any, base: Vector3, across: Vector3, along: Vector3, style: any)
	Shapes.triangle(add, base, base + across, base + along, 0.06, style)
end

function Naga.build(size: number?): any
	local rig = Rig.new("NagaAwan", Naga.scale * (size or 1))
	for index = 1, SEGMENTS do
		local add = rig:bone(if index == 3 then "Badan" else "Ruas" .. index)
		local wide = width(index)
		-- prisma segi enam dari tiga balok; ujungnya sedikit masuk ke ruas berikutnya
		for turn = 0, 2 do
			add(
				"Part",
				V(wide * 1.155, wide * 2, LONG * 1.18),
				CFrame.new(0, 0, LONG / 2) * CFrame.Angles(0, 0, turn * PI / 3),
				if index % 2 == 0 then PURPLE else PURPLE_DARK
			)
		end
		add("Part", V(wide * 1.05, 0.12, LONG * 1.02), CFrame.new(0, -wide * 0.99, LONG / 2), CREAM)
		if index < SEGMENTS then
			Shapes.triangle(
				add,
				V(0, wide * 0.96, 0.05),
				V(0, wide * 0.96, LONG * 0.85),
				V(0, wide + 0.42, LONG * 0.95),
				0.09,
				MANE_BLUE
			)
		else
			-- ekor berujung bulu
			for tuft = 0, 5 do
				local angle = tuft / 6 * 2 * PI
				local out = V(math.cos(angle), math.sin(angle), 0)
				spike(
					add,
					V(0, 0, LONG),
					out * 0.34,
					V(0, 0, 1.9 - tuft % 2 * 0.5),
					if tuft % 2 == 0 then MANE else MANE_BLUE
				)
			end
		end
	end

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0.1, 0.35), wide = 0.5, deep = 0.46 },
			{ center = V(0, 0.16, -0.25), wide = 0.6, deep = 0.5 },
			{ center = V(0, 0.06, -0.85), wide = 0.4, deep = 0.3 },
			{ center = V(0, 0.02, -1.55), wide = 0.3, deep = 0.2 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.1,
		function(_, face)
			return if face == 5 then PURPLE_DARK else PURPLE
		end
	)
	Shapes.ellipsoid(head, V(0, 0.1, -1.55), V(0.56, 0.34, 0.34), PURPLE_DARK)
	local jaw = rig:bone("Rahang")
	Shapes.taper(jaw, V(0, 0, 0), V(0, 0, -1.25), 0.62, 0.34, 0.14, CREAM, UP)
	for _, side in { 1, -1 } do
		Shapes.taper(head, V(side * 0.32, 0.6, -0.05), V(side * 0.4, 0.42, -0.72), 0.16, 0.08, 0.16, PURPLE_DARK)
		Shapes.ellipsoid(head, V(side * 0.46, 0.27, -0.42), V(0.2, 0.2, 0.3), DARK)
		Shapes.ellipsoid(head, V(side * 0.51, 0.27, -0.44), V(0.14, 0.14, 0.2), EYE)
		Shapes.ellipsoid(head, V(side * 0.16, 0.2, -1.68), V(0.1, 0.1, 0.1), DARK)
		-- tanduk rusa: satu batang melengkung, tiga cabang
		local points =
			{ V(side * 0.3, 0.55, 0.1), V(side * 0.5, 1.15, 0.45), V(side * 0.72, 1.7, 0.6), V(side * 0.78, 2.3, 0.95) }
		for index = 1, 3 do
			Shapes.rod(head, points[index], points[index + 1], 0.15 - index * 0.03, GOLD)
		end
		Shapes.rod(head, points[2], points[2] + V(side * 0.12, 0.5, -0.35), 0.08, GOLD)
		Shapes.rod(head, points[3], points[3] + V(side * 0.4, 0.42, -0.1), 0.07, GOLD)
		-- surai tipis di belakang rahang
		for index = 0, 6 do
			local angle = -0.75 + index * 0.36
			local out = V(side * math.cos(angle), math.sin(angle), 0)
			local along = (out * 0.75 + V(0, 0, 1)).Unit
			local long = 1.95 - math.abs(index - 3) * 0.16
			Shapes.leaf(
				head,
				Shapes.frame(out * 0.5 + V(0, 0.1, 0.2), along, out),
				long,
				0.42,
				0.4,
				0,
				0.06,
				if index % 2 == 0 then MANE else MANE_BLUE
			)
		end
		local name = if side > 0 then "Kanan" else "Kiri"
		for index = 1, 5 do
			Shapes.rod(rig:bone("Kumis" .. name .. index), V(0, 0, 0), V(0, 0, 0.55), 0.09 - index * 0.008, GOLD)
		end
	end
	for place in LEGS do
		for _, side in { 1, -1 } do
			local name = (if side > 0 then "Kanan" else "Kiri") .. place
			Shapes.taper(rig:bone("Lengan" .. name), V(0, 0, 0), V(0, 0.75, 0), 0.34, 0.2, 0.26, PURPLE)
			local claw = rig:bone("Cakar" .. name)
			Shapes.taper(claw, V(0, 0, 0), V(0, 0.65, 0), 0.22, 0.14, 0.18, PURPLE_DARK)
			for toe = -1, 1 do
				Shapes.taper(claw, V(toe * 0.07, 0.62, 0), V(toe * 0.24, 0.98, 0.1), 0.1, 0.03, 0.08, GOLD)
			end
		end
	end
	return rig
end

function Naga.blend(state: any, _plan: any, _sample: any, _now: number, deltaTime: number)
	-- lengkung badan menyusul arah belok kepalanya
	state.curve += (math.clamp(state.turning, -0.9, 0.9) - state.curve) * (1 - math.exp(-1.2 * deltaTime))
end

function Naga.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 2.1
	-- arah tulang punggung sejauh `s` di belakang kepala: gelombang berjalan, makin besar ke ekor
	local function slope(s: number): Vector3
		local grow = math.min(1, 0.25 + s / 9)
		local wave = s * 0.62 - time * 1.35 + seed
		return V(math.cos(wave) * 0.62 * grow + state.curve * s * 0.075, math.cos(wave * 0.8 + 1.1) * 0.56 * grow, 1).Unit
	end
	local pose = {}
	local from = V(math.sin(seed - time * 1.35) * 0.3, math.sin(time * 1.08) * 0.3, 0)
	for index = 1, SEGMENTS do
		local back = slope((index - 0.5) * LONG)
		local right = UP:Cross(back).Unit
		pose[if index == 3 then "Badan" else "Ruas" .. index] = CFrame.fromMatrix(from, right, back:Cross(right), back)
		from += back * LONG
	end
	local neck = pose.Ruas1
	local head = neck
		* CFrame.new(0, 0.08, -0.32)
		* CFrame.Angles(
			-0.12 + math.sin(time * 0.8 + seed) * 0.08,
			state.gaze * 0.5 + math.sin(time * 0.5 + seed) * 0.12,
			-state.curve * 0.3
		)
	pose.Kepala = head
	pose.Rahang = head * CFrame.new(0, -0.3, -0.3) * CFrame.Angles(-0.1 - 0.06 * math.sin(time * 0.9), 0, 0)
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		local joint = head * CFrame.new(side * 0.32, 0.02, -1.45) * CFrame.Angles(-0.1, side * 1.15, 0)
		for index = 1, 5 do
			local wave = time * 2.2 - index * 0.9 + side
			joint *= CFrame.Angles(math.sin(wave) * 0.14, -side * 0.12 + math.cos(wave) * 0.06, 0)
			pose["Kumis" .. name .. index] = joint
			joint *= CFrame.new(0, 0, 0.53)
		end
		for place in LEGS do
			local bone = pose[if place == 3 then "Badan" else "Ruas" .. place]
			local wide = width(place)
			local paddle = math.sin(time * 1.6 + place + side * 1.2) * 0.28
			local arm = bone
				* CFrame.new(side * wide * 0.86, -wide * 0.5, 0.45)
				* CFrame.Angles(0, 0, side * 0.95)
				* CFrame.Angles(PI - 0.75 + paddle, 0, 0)
			pose["Lengan" .. name .. place] = arm
			pose["Cakar" .. name .. place] = arm
				* CFrame.new(0, 0.72, 0)
				* CFrame.Angles(-0.35 - paddle * 0.5, 0, side * 0.35)
		end
	end
	return pose
end

return Naga

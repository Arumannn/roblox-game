--!strict
-- Tubuh dan gerak kumbang emas. Satuan mengikuti gambar referensi; depan = -Z.
-- Urutan sayap: tutup keras terangkat dulu, baru sayap tipis keluar dan mengepak. Mendarat kebalikannya.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Ik = require(script.Parent.Ik) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI = math.pi
local V = Vector3.new

local METAL = Enum.Material.Metal
local GOLD = { color = Color3.fromRGB(236, 172, 58), material = METAL }
local GOLD_DARK = { color = Color3.fromRGB(190, 118, 38), material = METAL }
local DARK = { color = Color3.fromRGB(66, 40, 56), material = METAL }
local GLOW = { color = Color3.fromRGB(111, 255, 232), material = Enum.Material.Neon, shadow = false }
local WING = { color = Color3.fromRGB(150, 236, 226), transparency = 0.35, shadow = false }
local WING_LIGHT = { color = Color3.fromRGB(196, 250, 242), transparency = 0.35, shadow = false }
local RIB = { color = Color3.fromRGB(150, 92, 34), shadow = false }

local HEIGHT = 0.88 -- tinggi badan saat berdiri
local PANELS = 5
local PANEL_ANGLE = math.rad(13.5)
local WING_LENGTH = { 1.6, 1.8, 1.88, 1.88, 1.82, 1.68 } -- tulang sayap dari belakang ke depan

local LEGS = { -- { z pangkal, z lutut, z telapak, x telapak }
	{ -0.72, -1.1, -1.32, 0.95 },
	{ -0.3, -0.36, -0.36, 1.12 },
	{ 0.12, 0.5, 0.78, 1.02 },
}
local THIGH, SHIN = 0.55, 1.0
local CYCLE = 0.95 -- jarak satu putaran langkah
local STEPS = {} :: { any }
for index = 1, 6 do
	local side = if index <= 3 then 1 else -1
	local leg = LEGS[(index - 1) % 3 + 1]
	-- tiga kaki menapak, tiga melangkah
	local tripod = if ((index - 1) % 3 + (if side > 0 then 0 else 1)) % 2 == 0 then 0 else 0.5
	STEPS[index] = { foot = V(side * leg[4], 0, leg[3]), phase = tripod }
end

local KumbangEmas = { scale = 1.4, turnSpeed = 3.2 }

-- Penampang tutup sayap sebelah kanan saat tertutup, dari pangkal ke ujung.
local COVER = {
	{ z = 0.0, points = { V(0.035, 0.58, 0), V(0.32, 0.54, 0), V(0.58, 0.3, 0) } },
	{ z = 0.75, points = { V(0.035, 0.63, 0), V(0.5, 0.56, 0), V(0.75, 0.2, 0) } },
	{ z = 1.85, points = { V(0.035, 0.5, 0), V(0.42, 0.46, 0), V(0.58, 0.14, 0) } },
	{ z = 2.5, points = { V(0.04, 0.2, 0) } },
}
local HINGE = V(0.16, 0.46, 0)
local WING_ROOT = V(0.21, 0.36, 0.1)

local function mirror(point: Vector3, side: number): Vector3
	return V(point.X * side, point.Y, point.Z)
end

local function buildCover(add: any, side: number)
	local function at(row: number, column: number): Vector3
		local points = COVER[row].points
		return mirror(points[math.min(column, #points)] + V(0, 0, COVER[row].z) - HINGE, side)
	end
	for row = 1, 3 do
		for column = 1, 2 do
			local style = if column == 1 then GOLD else GOLD_DARK
			local facing = V(side * (column - 0.8), 1.6 - column * 0.5, 0)
			local a, b, c, d = at(row, column), at(row, column + 1), at(row + 1, column), at(row + 1, column + 1)
			Shapes.triangle(add, a, b, c, 0.045, style, facing)
			if row < 3 then
				Shapes.triangle(add, b, d, c, 0.045, style, facing)
			end
		end
	end
	-- garis menyala di punggung tutup
	for row = 1, 2 do
		local lift = V(side * 0.004, 0.006, 0)
		Shapes.rod(add, at(row, 2) + lift, at(row + 1, 2) + lift, 0.04, GLOW)
	end
end

function KumbangEmas.build(size: number?): any
	local rig = Rig.new("KumbangEmas", KumbangEmas.scale * (size or 1))

	local body = rig:bone("Badan")
	Shapes.ellipsoid(body, V(0, 0.04, -0.6), V(1.3, 0.98, 1.06), GOLD)
	Shapes.ellipsoid(body, V(0, 0.06, -0.2), V(1.24, 1.0, 0.36), GOLD_DARK)
	Shapes.leaf(body, Shapes.frame(V(0, 0.34, -0.78), V(0, 1, -0.75), V(0, 0.4, 1)), 0.5, 0.2, 0.15, 0, 0.12, GOLD)

	-- perut beruas, sedikit naik turun saat bernapas
	local belly = rig:bone("Perut")
	for index = 0, 3 do
		local t = index / 3
		Shapes.ellipsoid(
			belly,
			V(0, -0.03 * t, 0.1 + t * 1.05),
			V(1.12 - 0.42 * t, 0.68 - 0.24 * t, 0.72),
			if index % 2 == 0 then DARK else GOLD_DARK
		)
	end

	local head = rig:bone("Kepala")
	Shapes.ellipsoid(head, V(0, 0, 0), V(0.6, 0.48, 0.56), DARK)
	Shapes.ellipsoid(head, V(0, -0.03, -0.22), V(0.48, 0.18, 0.34), GOLD)
	-- tanduk besar melengkung, bercabang dua, dengan kristal di antaranya
	local horn = { V(0, 0.08, -0.12), V(0, 0.36, -0.37), V(0, 0.68, -0.52), V(0, 1.02, -0.55), V(0, 1.36, -0.45) }
	for index = 1, 4 do
		local wide, narrow = 0.225 - index * 0.03, 0.195 - index * 0.03
		local reach = (horn[index + 1] - horn[index]).Unit * 0.02
		Shapes.taper(head, horn[index] - reach, horn[index + 1] + reach, wide, narrow, narrow, GOLD)
	end
	for _, side in { 1, -1 } do
		Shapes.leaf(
			head,
			Shapes.frame(V(side * 0.03, 1.3, -0.45), V(side * 0.55, 1, 0.12), V(0, 0, -1)),
			0.52,
			0.11,
			0.25,
			0,
			0.07,
			GOLD
		)
		local eye = Shapes.frame(V(side * 0.235, 0.0, -0.17), V(side * 0.1, 0.35, -1), V(side, 0.3, -0.4))
		Shapes.leaf(head, eye * CFrame.new(0, -0.07, 0.01), 0.16, 0.08, 0.5, 0, 0.05, GLOW)
		local feeler = rig:bone(if side > 0 then "SungutKanan" else "SungutKiri")
		Shapes.rod(feeler, V(0, 0, 0), V(0, 0.46, 0), 0.04, GOLD_DARK)
		for index = -1, 1 do
			Shapes.leaf(
				feeler,
				CFrame.new(0, 0.44, 0) * CFrame.Angles(0, 0, index * 0.55),
				0.2,
				0.07,
				0.4,
				0,
				0.04,
				GOLD
			)
		end
	end
	Shapes.gem(head, CFrame.new(0, 1.68, -0.46), 0.22, 0.12, GLOW)

	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		buildCover(rig:bone("Tutup" .. name), side)
		-- sayap tipis: lima bilah yang bisa dikuncupkan seperti kipas
		for index = 1, PANELS do
			local add = rig:bone(`Sayap{name}{index}`)
			local rear = V(0, 0, WING_LENGTH[index])
			local front = V(side * math.sin(PANEL_ANGLE), 0, math.cos(PANEL_ANGLE)) * WING_LENGTH[index + 1]
			Shapes.triangle(add, V(0, 0, 0), rear, front, 0.012, if index % 2 == 0 then WING else WING_LIGHT)
			Shapes.rod(add, V(0, 0, 0), front, 0.036, if index == PANELS then GOLD else RIB)
		end
	end

	for index = 1, 6 do
		local thigh = rig:bone("Paha" .. index)
		Shapes.rod(thigh, V(0, 0, 0), V(0, THIGH, 0), 0.13, DARK)
		local shin = rig:bone("Betis" .. index)
		Shapes.ellipsoid(shin, V(0, 0, 0), V(0.21, 0.21, 0.21), GOLD)
		Shapes.taper(shin, V(0, 0, 0), V(0, SHIN * 0.74, 0), 0.14, 0.085, 0.09, GOLD_DARK)
		Shapes.leaf(shin, CFrame.new(0, SHIN * 0.7, 0), SHIN * 0.3, 0.1, 0.15, 0, 0.07, DARK)
	end
	return rig
end

function KumbangEmas.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	local flying = plan.mode == "terbang" and not sample.arrived
	-- terbang dimulai sebelum badan naik: `start` di depan memberi waktu membuka sayap
	state:approach("cover", if flying or state.wing > 0.02 then 1 else 0, if flying then 2.4 else 1.9, deltaTime)
	state:approach("wing", if flying and state.cover > 0.75 then 1 else 0, if flying then 2.6 else 1.7, deltaTime)
	local airborne = flying and sample.moving
	state:approach(
		"beat",
		if airborne then 1 elseif flying and state.wing > 0.8 then 0.55 else 0,
		if flying then 3 else 4,
		deltaTime
	)
	state:approach("legs", if sample.height > 1.2 then 1 else 0, 2, deltaTime)
	state:approach("walk", if plan.mode == "jalan" and sample.moving then 1 else 0, 5, deltaTime)
	state.wingClock += deltaTime * (4.2 + 1.3 * math.clamp(1 - sample.height / 9, 0, 1))
end

function KumbangEmas.pose(rig: any, state: any, time: number): any
	local ease = function(value: number): number
		return value * value * (3 - 2 * value)
	end
	local cover, wing, beat, legs, walk = ease(state.cover), ease(state.wing), state.beat, ease(state.legs), state.walk
	local seed = state.seed * 2.3
	local pose = {}

	-- di udara tidak ada yang menapak; hitungan kaki mulai lagi waktu mendarat
	if legs > 0.6 and state.feet ~= 0 then
		state.feet = 0
	end
	local steps, phase = Gerak.plant(state, STEPS, CYCLE, 0.16, time)
	local breath = math.sin(time * 1.6 + seed)
	local flap = state.wingClock * 2 * PI

	local lift = math.sin(flap + PI / 2) * 0.045 * beat * wing
		+ breath * 0.012
		+ math.abs(math.sin(phase * 2 * PI)) * 0.02 * walk
	local body = CFrame.new(0, HEIGHT + lift, 0)
		* CFrame.Angles(
			0.16 * legs,
			0,
			math.clamp(state.turning, -1, 1) * 0.3 * legs + math.sin(phase * 2 * PI) * 0.02 * walk
		)
	pose.Badan = body
	pose.Perut = body * CFrame.Angles(-0.06 * legs + breath * 0.012, 0, 0)
	pose.Kepala = body
		* CFrame.new(0, -0.12, -1.16)
		* CFrame.Angles(-0.12 * legs + breath * 0.03, math.sin(time * 0.6 + seed) * 0.14 * (1 - legs), 0)

	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		pose["Sungut" .. name] = pose.Kepala
			* Rig.frame(
				V(side * 0.17, 0.09, -0.19),
				V(side * 0.75, 0.55 + math.sin(time * 1.9 + side + seed) * 0.12, -0.7 + 0.5 * legs),
				V(0, 1, 0)
			)

		-- tutup keras: naik dulu, lalu melebar
		local shake = math.sin(flap) * 0.012 * beat
		pose["Tutup" .. name] = body
			* CFrame.new(mirror(HINGE, side))
			* CFrame.Angles(0, side * 0.62 * cover * cover, 0)
			* CFrame.Angles(-(0.95 + shake) * cover, 0, side * 0.45 * cover ^ 3)

		-- kepakan: mengayun di pangkal, bilah belakang tertinggal sedikit supaya terlihat lentur
		local root = body * CFrame.new(mirror(WING_ROOT, side))
		for index = 1, PANELS do
			local delay = (PANELS - index) * 0.06
			local swing = (0.22 + math.sin(flap - delay) * 0.44) * beat * wing
			local spread = side * (math.rad(34) + (index - 1) * PANEL_ANGLE * 0.98)
			-- terlipat: kuncup ke arah tengah punggung, di bawah tutup keras
			local folded = -side * PANEL_ANGLE * 0.55
			local fan = folded + (spread - folded) * wing
			-- sayap kanan terlipat di atas sayap kiri
			local stack = ((index - 1) * 0.008 + (if side > 0 then 0.05 else 0)) * (1 - wing)
			pose[`Sayap{name}{index}`] = root
				* CFrame.new(0, stack, 0)
				* CFrame.Angles(0, 0, side * swing)
				* CFrame.Angles(0, fan, 0)
				* CFrame.Angles(0.135 * (1 - wing), 0, 0)
		end
	end

	for index = 1, 6 do
		local side = if index <= 3 then 1 else -1
		local leg = LEGS[(index - 1) % 3 + 1]
		local hip = body * V(side * 0.4, -0.16, leg[1])
		local ground = steps[index].spot
		-- di udara kaki menggantung ke belakang
		local hanging = body * V(side * 0.72, -0.78 + math.sin(time * 2.2 + index) * 0.03, leg[1] + 0.55)
		local foot = ground:Lerp(hanging, legs)
		pose["Paha" .. index], pose["Betis" .. index] =
			Ik.solve(hip, foot, THIGH, SHIN, V(side, 0.6, (leg[2] - leg[1]) * 0.6))
	end
	return pose
end

return KumbangEmas

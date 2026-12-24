--!strict
-- Tubuh dan gerak tunas kecil. Satuan mengikuti gambar referensi; depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Ik = require(script.Parent.Ik) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI = math.pi
local V = Vector3.new

local LEAF = { color = Color3.fromRGB(112, 192, 82) }
local LEAF_LIGHT = { color = Color3.fromRGB(140, 212, 98) }
local DARK = { color = Color3.fromRGB(44, 120, 74) }
local DARK_LIGHT = { color = Color3.fromRGB(62, 142, 82) }
local PALE = { color = Color3.fromRGB(182, 212, 134) }
local PALE_LIGHT = { color = Color3.fromRGB(196, 222, 150) }
local WOOD = { color = Color3.fromRGB(122, 86, 66) }
local STEM = { color = Color3.fromRGB(134, 200, 90), shadow = false }
local GLOW = { color = Color3.fromRGB(236, 255, 170), material = Enum.Material.Neon, shadow = false }

-- Kaki keluar di sela ujung daun lapis bawah (daunnya tiap 60 derajat mulai dari depan).
local LEGS = { PI / 6, -PI / 6, 5 * PI / 6, -5 * PI / 6 }
local LEG_PHASE = { 0, 0.5, 0.5, 0 } -- kaki silang melangkah bareng
local UPPER, LOWER = 0.27, 0.53
local STAND, TUCKED = 0.52, -0.03 -- tinggi badan
local STEM_LENGTH = { 0.21, 0.2, 0.19, 0.16 }

-- Daun disusun berlapis. Dalam satu lapis tiap daun punya jatah sudut sendiri, dan lapis luar selalu
-- lebih miring dari lapis dalam, jadi tidak ada yang saling tembus walau bergerak.
local SKIRT = {
	{
		name = "Bawah",
		turn = 0,
		ring = 0.112,
		top = 0.53,
		length = 0.57,
		width = 0.178,
		root = 0,
		open = 0.38,
		closed = 0.33,
	},
	{
		name = "Atas",
		turn = PI / 6,
		ring = 0.155,
		top = 0.56,
		length = 0.42,
		width = 0.238,
		root = 0.15,
		open = 0.62,
		closed = 0.45,
	},
}
local HOOD = {
	{ angle = 2.36, ring = 0.188, length = 0.52, dark = true },
	{ angle = -2.36, ring = 0.188, length = 0.52, dark = true },
	{ angle = 1.5, ring = 0.222, length = 0.58, dark = false },
	{ angle = -1.5, ring = 0.222, length = 0.58, dark = false },
	{ angle = PI, ring = 0.222, length = 0.54, dark = false },
}

local TunasKecil = { scale = 2.2, turnSpeed = 9 }

local function outward(angle: number): Vector3
	return V(math.sin(angle), 0, -math.cos(angle))
end

-- tempat telapak waktu diam; kaki belakang sedikit lebih lebar, jadi tidak bersilang waktu lari
local STEPS = {} :: { any }
for index, angle in LEGS do
	local out = outward(angle)
	STEPS[index] = {
		foot = V(out.X * (if out.Z > 0 then 0.54 else 0.32), 0, out.Z * 0.44),
		phase = LEG_PHASE[index],
	}
end

function TunasKecil.build(size: number?): any
	local rig = Rig.new("TunasKecil", TunasKecil.scale * (size or 1))

	local body = rig:bone("Badan")
	Shapes.ellipsoid(body, V(0, 0.28, 0), V(0.25, 0.6, 0.25), DARK)
	Shapes.ellipsoid(body, V(0, 0.0, 0), V(0.2, 0.2, 0.2), WOOD)

	-- jubah daun dua lapis
	for _, layer in SKIRT do
		local dark = layer.name == "Bawah"
		for index = 0, 5 do
			Shapes.leaf(
				rig:bone(layer.name .. index),
				CFrame.identity,
				layer.length * (1 + 0.05 * math.sin(index * 2.1)),
				layer.width,
				0.45,
				0.3,
				0.024,
				if dark then DARK else LEAF,
				if dark then DARK_LIGHT else LEAF_LIGHT,
				layer.root
			)
		end
	end

	-- kepala bersegi enam yang meruncing ke tangkai; mata menempel rata di dua sisi depan
	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, -0.19, 0), wide = 0.09, deep = 0.09 },
			{ center = V(0, -0.07, 0), wide = 0.16, deep = 0.16 },
			{ center = V(0, 0.38, 0), wide = 0, deep = 0 },
		},
		6,
		0,
		V(1, 0, 0),
		V(0, 0, -1),
		0.03,
		function(_, face)
			return if face % 2 == 0 then PALE else PALE_LIGHT
		end
	)
	for _, side in { 1, -1 } do
		local out = outward(side * PI / 6)
		local up = (V(0, 0.45, 0) - out * 0.1386).Unit
		local across = up:Cross(out)
		local normal = across:Cross(up)
		local eye = Shapes.frame(out * 0.1386 + V(0, -0.07, 0) + up * 0.015, up + across * side * -0.22, normal)
		Shapes.leaf(head, eye * CFrame.new(0, 0, 0.004), 0.15, 0.076, 0.5, 0, 0.024, DARK)
		Shapes.leaf(head, eye * CFrame.new(0, 0.022, 0.012), 0.106, 0.046, 0.5, 0, 0.024, GLOW)
	end

	for index, leaf in HOOD do
		Shapes.leaf(
			rig:bone("Tudung" .. index),
			CFrame.identity,
			leaf.length,
			0.26,
			0.4,
			0.38,
			0.024,
			if leaf.dark then DARK else LEAF,
			if leaf.dark then DARK_LIGHT else LEAF_LIGHT,
			0.12
		)
	end
	-- kerah pendek yang membungkus dagu
	for index = 1, 2 do
		Shapes.leaf(rig:bone("Kerah" .. index), CFrame.identity, 0.2, 0.17, 0.5, 0.36, 0.024, LEAF, LEAF_LIGHT, 0.1)
	end

	for index, length in STEM_LENGTH do
		local stem = rig:bone("Tangkai" .. index)
		local wide, narrow = 0.054 - index * 0.006, 0.048 - index * 0.006
		Shapes.rod(stem, V(0, -0.008, 0), V(0, length + 0.008, 0), (wide + narrow) / 2, STEM)
	end
	local tip = rig:bone("Pucuk")
	Shapes.gem(tip, CFrame.new(0, -0.075, 0), 0.2, 0.1, GLOW)
	for index = 0, 2 do
		local out = outward(index * 2 * PI / 3 + PI)
		Shapes.leaf(
			tip,
			Shapes.frame(V(0, 0.045, 0), out - V(0, 0.5, 0), V(0, 1, 0)),
			0.19,
			0.09,
			0.4,
			0.3,
			0.024,
			STEM
		)
	end
	rig:light("Pucuk", GLOW.color, 10, 1)

	for index = 1, 4 do
		Shapes.rod(rig:bone("Paha" .. index), V(0, 0, 0), V(0, UPPER, 0), 0.066, WOOD)
		local shin = rig:bone("Betis" .. index)
		Shapes.ellipsoid(shin, V(0, 0, 0), V(0.088, 0.088, 0.088), WOOD)
		Shapes.taper(shin, V(0, 0, 0), V(0, LOWER, 0), 0.07, 0.036, 0.05, WOOD)
		-- tiga jari akar yang rebah di tanah
		local foot = rig:bone("Telapak" .. index)
		for toe = -1, 1 do
			local along = V(math.sin(toe * 0.75), 0, -math.cos(toe * 0.75))
			local wide = V(-along.Z, 0, along.X) * 0.02
			Shapes.triangle(
				foot,
				along * 0.13 + V(0, 0.028, 0),
				wide + V(0, 0.028, 0),
				V(0, 0.028, 0) - wide,
				0.024,
				WOOD,
				V(0, 1, 0)
			)
		end
	end
	return rig
end

-- Campuran gerak 0..1 dari keadaan rencana.
function TunasKecil.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	local running = plan.mode == "kabur"
	local hiding = plan.mode == "ngumpet" or (running and sample.arrived)
	local startled = running and now < plan.start
	state:approach("walk", if sample.moving then 1 else 0, 8, deltaTime)
	state:approach("run", if running and sample.moving then 1 else 0, 9, deltaTime)
	state:approach("tuck", if hiding then 1 else 0, if hiding then 3.2 else 1.1, deltaTime)
	state:approach("startle", if startled then 1 else 0, 14, deltaTime)
end

function TunasKecil.pose(rig: any, state: any, time: number): any
	local ease = function(value: number): number
		return value * value * (3 - 2 * value)
	end
	local tuck, walk, run, startle = ease(state.tuck), state.walk, state.run, state.startle
	local seed = state.seed * 1.7
	local pose = {}

	-- satu putaran langkah menempuh `cycle` satuan, jadi kaki tidak menggeser tanah
	local cycle = 0.62 + 0.46 * run
	local steps, phase = Gerak.plant(state, STEPS, cycle, 0.12 + 0.08 * run, time)
	local breath = math.sin(time * 1.9 + seed)

	-- saat ngumpet, sesekali mengintip
	local wave = math.sin(time * 0.9 + seed)
	local peek = ease(math.clamp((wave - 0.72) / 0.2, 0, 1)) * tuck

	local height = STAND + (TUCKED - STAND) * tuck
	local bob = math.abs(math.sin(phase * 2 * PI)) * (0.022 * walk + 0.05 * run)
		+ breath * 0.006
		+ startle * 0.07
		+ peek * 0.05
	local sway = math.sin(phase * 2 * PI) * 0.05 * walk
	local lean = -0.26 * run * (1 - tuck) + startle * 0.14
	local body = CFrame.new(0, height + bob, 0) * CFrame.Angles(lean, 0, sway)
	pose.Badan = body

	for _, layer in SKIRT do
		for index = 0, 5 do
			local angle = index / 6 * 2 * PI + layer.turn
			local out = outward(angle)
			-- gelombangnya sama untuk kedua lapis, jadi jaraknya terjaga
			local flutter = math.sin(time * (2.1 + run * 9) + angle * 1.2 + seed) * (0.03 + 0.05 * run + 0.02 * walk)
			-- lari: daun belakang tertiup, daun depan menempel
			local blown = flutter + run * 0.4 * math.max(0, out.Z) + startle * 0.26
			local tilt = layer.open + math.max(blown, layer.closed - layer.open)
			tilt += (layer.closed - tilt) * tuck
			pose[layer.name .. index] = body
				* Rig.frame(
					out * layer.ring + V(0, layer.top, 0),
					V(0, -math.cos(tilt), 0) + out * math.sin(tilt),
					out * math.cos(tilt) + V(0, math.sin(tilt), 0)
				)
		end
	end

	local look = math.sin(time * 0.7 + seed) * 0.35 * (1 - run) * (1 - tuck) + peek * 0.5 * math.sin(time * 2.3)
	local head = body
		* CFrame.new(0, 0.77, 0)
		* CFrame.Angles(-lean * 0.8 - 0.05 * walk + breath * 0.02, look, math.sin(time * 1.1 + seed) * 0.04)
	pose.Kepala = head

	for index, leaf in HOOD do
		local out = outward(leaf.angle)
		local flutter = math.sin(time * (1.7 + run * 8) + leaf.angle + seed) * (0.025 + 0.04 * run)
		local open = 0.24 + flutter + startle * 0.3 + run * 0.12
		local tilt = open + (0.01 - open) * tuck + peek * 0.06
		pose["Tudung" .. index] = head
			* Rig.frame(
				out * leaf.ring + V(0, -0.15, 0),
				V(0, math.cos(tilt), 0) + out * math.sin(tilt),
				out * math.cos(tilt) - V(0, math.sin(tilt), 0)
			)
	end
	-- dua daun kerah membungkus dagu, dan naik menutup mata saat ngumpet
	for index = 1, 2 do
		local out = outward(if index == 1 then 0.46 else -0.46)
		local raised = tuck - peek * 0.8
		local tilt = 0.1 + startle * 0.12 + breath * 0.015 - 0.08 * raised
		pose["Kerah" .. index] = head
			* Rig.frame(
				out * 0.196 + V(0, -0.2 + 0.12 * raised, 0),
				V(0, math.cos(tilt), 0) + out * math.sin(tilt),
				out * math.cos(tilt) - V(0, math.sin(tilt), 0)
			)
	end

	-- tangkai melengkung ke depan, tertinggal saat lari, dan layu sedikit saat ngumpet
	local joint = head * CFrame.new(0, 0.35, 0)
	for index = 1, 4 do
		local lag = math.sin(time * (1.5 + run * 7) - index * 0.8 + seed) * (0.05 + 0.04 * run)
		local bend = ({ 0.24, -0.12, -0.36, -0.62 })[index] + run * 0.22 - tuck * 0.08 + lag
		joint *= CFrame.Angles(bend, 0, math.sin(time * 1.2 - index * 0.7 + seed) * 0.05)
		pose["Tangkai" .. index] = joint
		joint *= CFrame.new(0, STEM_LENGTH[index], 0)
	end
	-- pucuk selalu menggantung lurus
	local base = joint.Position
	pose.Pucuk = CFrame.new(base)
		* CFrame.Angles(math.sin(time * 2 + seed) * 0.15, 0, math.sin(time * 1.6 + seed) * 0.12)

	for index, angle in LEGS do
		local out = outward(angle)
		local hip = body * (out * 0.055 + V(0, -0.02, 0))
		local foot = steps[index].spot
		-- saat ngumpet, akar masuk ke tanah
		foot = foot:Lerp(out * 0.05 + V(0, -0.8, 0), tuck)
		pose["Paha" .. index], pose["Betis" .. index] = Ik.solve(hip, foot, UPPER, LOWER, out + V(0, 0.55, 0))
		pose["Telapak" .. index] = CFrame.new(foot) * CFrame.Angles(0, -angle, 0)
	end

	local glow = (1.5 + 0.35 * math.sin(time * 2.4 + seed)) * (1 - 0.8 * tuck + 0.3 * peek)
	rig.lights[1].light.Brightness = glow * (rig.night or 1)
	return pose
end

return TunasKecil

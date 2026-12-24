--!strict
-- Bunga es: menguncup lama, lalu mekar bersama-sama saat aurora. Kelopak luar selalu lebih miring dari yang dalam.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local UP = V(0, 1, 0)

local STEM = { color = Color3.fromRGB(96, 168, 224) }
local STEM_LIGHT = { color = Color3.fromRGB(142, 204, 244) }
local CORE = { color = Color3.fromRGB(226, 216, 255), material = Enum.Material.Neon, shadow = false }
local PETALS = {
	{
		color = Color3.fromRGB(176, 150, 255),
		day = Color3.fromRGB(168, 158, 246),
		material = Enum.Material.Neon,
		shadow = false,
	},
	{
		color = Color3.fromRGB(140, 190, 255),
		day = Color3.fromRGB(170, 190, 250),
		material = Enum.Material.Neon,
		shadow = false,
	},
	{ color = Color3.fromRGB(164, 216, 252) },
	{ color = Color3.fromRGB(206, 238, 255) },
}
-- tiap lapis empat kelopak: jarak dari sumbu, miring saat kuncup, miring saat mekar, panjang, lebar
local LAYERS = {
	{ 0.2, 0.05, 0.38, 1.5, 0.34 },
	{ 0.34, 0.09, 0.72, 1.8, 0.56 },
	{ 0.48, 0.13, 1.02, 2.05, 0.8 },
	{ 0.62, 0.17, 1.28, 2.25, 0.98 },
}
local STALK = { V(0, 0, 0), V(0.12, 1.5, 0.06), V(-0.02, 3, 0), V(0, 4.3, 0) }

local BungaEs = { scale = 1.1, turnSpeed = 1 }

function BungaEs.build(size: number?): any
	local rig = Rig.new("BungaEs", BungaEs.scale * (size or 1))
	local base = rig:bone("Badan")
	for index = 0, 4 do
		-- kristal kecil di pangkal
		local angle = index / 5 * 2 * PI
		local out = V(math.sin(angle), 0, math.cos(angle))
		local tall = 0.6 + index % 2 * 0.35
		Shapes.taper(
			base,
			out * 0.42 - V(0, 0.1, 0),
			out * 0.62 + V(0, tall, 0),
			0.32,
			0.05,
			0.16,
			if index % 2 == 0 then STEM else STEM_LIGHT
		)
	end
	for index = 1, #STALK - 1 do
		local long = (STALK[index + 1] - STALK[index]).Magnitude
		local stalk = rig:bone("Tangkai" .. index)
		local wide = 0.36 - index * 0.04
		for turn = 0, 2 do
			stalk(
				"Part",
				V(wide, long + 0.06, wide * 0.577),
				CFrame.new(0, long / 2, 0) * CFrame.Angles(0, turn * PI / 3, 0),
				if turn == 1 then STEM_LIGHT else STEM
			)
		end
		if index < 3 then
			local side = if index == 1 then 1 else -1
			local at = Shapes.frame(V(side * 0.12, long * 0.55, 0), V(side * 0.75, 1, 0.2), UP)
			Shapes.leaf(stalk, at, 1.35, 0.4, 0.4, 0.3, 0.06, STEM_LIGHT, STEM)
		end
	end
	local head = rig:bone("Bunga")
	Shapes.ellipsoid(head, V(0, 0, 0), V(1.35, 0.4, 1.35), STEM)
	Shapes.leaf(head, CFrame.new(0, 0.12, 0.08), 1.15, 0.3, 0.45, 0, 0.16, CORE)
	for layer, shape in LAYERS do
		for petal = 0, 3 do
			local add = rig:bone("Kelopak" .. ((layer - 1) * 4 + petal + 1))
			-- lipatan ke arah sumbu bunga, jadi kelopaknya cekung
			Shapes.leaf(
				add,
				CFrame.new(),
				shape[4],
				shape[5],
				0.5,
				0.42,
				0.05,
				PETALS[layer],
				if layer == 4 then PETALS[3] else PETALS[4]
			)
		end
	end
	rig:light("Bunga", Color3.fromRGB(170, 210, 255), 12, 0.8)
	return rig
end

function BungaEs.blend(state: any, plan: any, _sample: any, _now: number, deltaTime: number)
	state:approach("open", if plan.mode == "mekar" then 1 else 0, 0.3, deltaTime)
end

function BungaEs.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.7
	local pose = { Badan = CFrame.new() }
	local joint = CFrame.new()
	for index = 1, #STALK - 1 do
		local along = STALK[index + 1] - STALK[index]
		joint *= CFrame.Angles(math.sin(time * 0.8 + seed - index * 0.4) * 0.02, 0, math.sin(time * 0.6 + seed) * 0.025)
		pose["Tangkai" .. index] = joint * Shapes.frame(Vector3.zero, along, V(0, 0, 1))
		joint *= CFrame.new(along)
	end
	local head = joint * CFrame.new(0, 0.1, 0) * CFrame.Angles(0.12 * (1 - state.open), 0, 0)
	pose.Bunga = head
	for layer, shape in LAYERS do
		-- kelopak luar membuka lebih dulu
		local lead = (layer - 1) * 0.12
		local open = Gerak.ease((state.open * 1.36 - (0.36 - lead)) / 1)
		local tilt = shape[2] + (shape[3] - shape[2]) * open + math.sin(time * 1.2 + seed + layer) * 0.012
		for petal = 0, 3 do
			local turn = petal * PI / 2 + layer * PI / 4
			pose["Kelopak" .. ((layer - 1) * 4 + petal + 1)] = head
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(0, 0.14 - layer * 0.02, shape[1])
				* CFrame.Angles(tilt, 0, 0)
		end
	end
	return pose
end

return BungaEs

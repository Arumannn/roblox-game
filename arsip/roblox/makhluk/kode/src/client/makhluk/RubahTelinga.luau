--!strict
-- Rubah telinga besar: berlari kecil, telinganya berputar mencari suara. Kalau melihat pemain ia memiringkan kepala dan mengangkat satu kaki.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Ik = require(script.Parent.Ik) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP, FRONT = V(1, 0, 0), V(0, 1, 0), V(0, 0, -1)

local FUR = { color = Color3.fromRGB(240, 184, 118) }
local FUR_DARK = { color = Color3.fromRGB(206, 138, 82) }
local CREAM = { color = Color3.fromRGB(252, 236, 216) }
local CREAM_DARK = { color = Color3.fromRGB(236, 208, 182) }
local SOCK = { color = Color3.fromRGB(92, 52, 50) }
local INNER = { color = Color3.fromRGB(150, 52, 52) }
local TIP = { color = Color3.fromRGB(78, 46, 62) }
local EYE = { color = Color3.fromRGB(224, 214, 110) }
local BLACK = { color = Color3.fromRGB(34, 26, 34) }
local GLOW = { color = Color3.fromRGB(190, 250, 240), material = Enum.Material.Neon, shadow = false }

local BODY = {
	{ center = V(0, 2.15, 1.55), wide = 0.3, deep = 0.32 },
	{ center = V(0, 2.2, 0.95), wide = 0.5, deep = 0.52 },
	{ center = V(0, 2.25, 0), wide = 0.46, deep = 0.48 },
	{ center = V(0, 2.4, -0.85), wide = 0.5, deep = 0.58 },
	{ center = V(0, 2.85, -1.4), wide = 0.3, deep = 0.36 },
}
local LEGS = {
	{
		hip = V(0.34, 2.1, -0.85),
		foot = V(0.36, 0, -0.95),
		upper = 1,
		lower = 1.02,
		ankle = 0.14,
		pole = V(0, 0, 1),
		phase = 0,
	},
	{
		hip = V(-0.34, 2.1, -0.85),
		foot = V(-0.36, 0, -0.95),
		upper = 1,
		lower = 1.02,
		ankle = 0.14,
		pole = V(0, 0, 1),
		phase = 0.5,
	},
	{
		hip = V(0.34, 2.1, 1),
		foot = V(0.38, 0, 1.2),
		upper = 1.05,
		lower = 1.05,
		ankle = 0.14,
		pole = V(0, 0, -1),
		phase = 0.5,
	},
	{
		hip = V(-0.34, 2.1, 1),
		foot = V(-0.38, 0, 1.2),
		upper = 1.05,
		lower = 1.05,
		ankle = 0.14,
		pole = V(0, 0, -1),
		phase = 0,
	},
}
local STRIDE = 1.85
local TAIL, TAIL_LONG = 4, 0.62

local Rubah = { scale = 1, turnSpeed = 4 }

local function coat(_: number, face: number): any
	return if face == 5 then FUR_DARK elseif face == 2 then CREAM else FUR
end

function Rubah.build(size: number?): any
	local rig = Rig.new("RubahTelinga", Rubah.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, BODY, 6, PI / 6, X, UP, 0.09, coat)
	-- bulu dada berlapis dan garis cahaya di rusuk
	for row = 0, 3 do
		for column = 0, 1 + row % 2 do
			local x = (column - (1 + row % 2) / 2) * 0.3
			local top = V(x, 2.92 - row * 0.24, -1.62 + row * 0.1 + math.abs(x) * 0.3)
			Shapes.triangle(
				body,
				top + V(-0.17, 0, 0),
				top + V(0.17, 0, 0),
				top + V(0, -0.56, -0.02),
				0.06,
				if (row + column) % 2 == 0 then CREAM else CREAM_DARK,
				FRONT
			)
		end
	end
	for _, side in { 1, -1 } do
		for index = 0, 2 do
			local z = -0.25 + index * 0.36
			Shapes.rod(body, V(side * 0.43, 2.44, z), V(side * 0.475, 2.22, z + 0.1), 0.05, GLOW)
		end
	end

	local head = rig:bone("Kepala")
	Shapes.loft(head, {
		{ center = V(0, 0.06, 0.46), wide = 0, deep = 0 },
		{ center = V(0, 0.08, 0.3), wide = 0.3, deep = 0.3 },
		{ center = V(0, 0.16, -0.12), wide = 0.48, deep = 0.42 },
		{ center = V(0, 0.02, -0.62), wide = 0.22, deep = 0.2 },
		{ center = V(0, -0.05, -1.12), wide = 0.09, deep = 0.08 },
	}, 6, PI / 6, X, UP, 0.07, coat)
	Shapes.ellipsoid(head, V(0, -0.03, -1.13), V(0.17, 0.14, 0.14), BLACK)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.34, 0.2, -0.35), V(0.16, 0.26, 0.28), BLACK)
		Shapes.ellipsoid(head, V(side * 0.37, 0.2, -0.37), V(0.14, 0.18, 0.2), EYE)
		Shapes.ellipsoid(head, V(side * 0.42, 0.2, -0.39), V(0.06, 0.14, 0.07), BLACK)
		-- pipi berbulu
		Shapes.triangle(
			head,
			V(side * 0.42, 0.18, 0.02),
			V(side * 0.36, -0.1, -0.1),
			V(side * 0.66, -0.14, 0.3),
			0.06,
			CREAM
		)
		local ear = rig:bone(if side > 0 then "TelingaKanan" else "TelingaKiri")
		Shapes.leaf(ear, CFrame.new(), 1.9, 0.95, 0.42, 0.4, 0.07, FUR, FUR_DARK)
		Shapes.leaf(ear, CFrame.new(0, 0.16, -0.11) * CFrame.Angles(0, PI, 0), 1.55, 0.7, 0.42, -0.36, 0.05, INNER)
	end
	Shapes.rod(head, V(0, 0.44, -0.4), V(0, 0.585, -0.1), 0.05, GLOW)

	for index = 1, TAIL do
		local add = rig:bone("Ekor" .. index)
		local wide = ({ 0.3, 0.48, 0.5, 0.36 })[index]
		local style = if index == TAIL then TIP elseif index % 2 == 0 then FUR_DARK else FUR
		if index < TAIL then
			for turn = 0, 2 do
				add(
					"Part",
					V(wide, wide * 1.5, TAIL_LONG * 1.14),
					CFrame.new(0, 0, TAIL_LONG / 2) * CFrame.Angles(0, 0, turn * PI / 3),
					style
				)
			end
		else
			Shapes.loft(
				add,
				{
					{ center = V(0, 0, -0.05), wide = 0.42, deep = 0.42 },
					{ center = V(0, 0, 1.15), wide = 0, deep = 0 },
				},
				6,
				0,
				X,
				UP,
				0.08,
				function()
					return TIP
				end
			)
		end
		if index > 1 and index < TAIL then
			for tuft = 0, 5 do
				local angle = tuft / 6 * 2 * PI + index
				local out = V(math.cos(angle), math.sin(angle), 0)
				local across = V(-math.sin(angle), math.cos(angle), 0) * 0.3
				Shapes.triangle(
					add,
					out * wide * 0.74,
					out * wide * 0.74 + across,
					out * (wide * 0.74 + 0.16) + V(0, 0, 0.8),
					0.06,
					if tuft % 2 == 0 then FUR else CREAM_DARK
				)
			end
		end
	end

	for index, leg in LEGS do
		Shapes.taper(
			rig:bone("Paha" .. index),
			V(0, -0.05, 0),
			V(0, leg.upper, 0),
			if index > 2 then 0.5 else 0.4,
			0.2,
			0.34,
			FUR
		)
		Shapes.taper(rig:bone("Betis" .. index), V(0, -0.04, 0), V(0, leg.lower, 0), 0.2, 0.15, 0.18, SOCK)
		local foot = rig:bone("Telapak" .. index)
		foot("Part", V(0.26, 0.16, 0.36), CFrame.new(0, 0.08, -0.06), SOCK)
	end
	return rig
end

function Rubah.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	state:approach("paw", if plan.mode == "lihat" then 1 else 0, 1.8, deltaTime)
end

function Rubah.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 1.6, state.walk
	local steps, gait = Gerak.plant(state, LEGS, STRIDE, 0.36, time)
	local beat = gait * 2 * PI
	local breath = math.sin(time * 2 + seed)
	local paw = Gerak.ease(state.paw) * (1 - walk)
	local pose = {}
	local body = CFrame.new(0, math.abs(math.sin(beat)) * 0.09 * walk + breath * 0.012 - 0.05 - 0.05 * walk, 0)
		* CFrame.Angles(0.02 * math.sin(beat * 2) * walk, 0, 0)
	pose.Badan = body
	-- memiringkan kepala bergantian saat penasaran
	local tilt = math.sin(time * 1.1 + seed) * 0.32 * paw
	pose.Kepala = body
		* CFrame.new(0, 3.12, -1.55)
		* CFrame.Angles(
			-0.06 + 0.05 * math.sin(beat * 2) * walk,
			state.gaze * 0.7 + math.sin(time * 0.5 + seed) * 0.35 * (1 - state.watch) * (1 - walk),
			tilt
		)
	for _, side in { 1, -1 } do
		-- tiap telinga berputar sendiri-sendiri
		local search = math.sin(time * 0.9 + side * 1.3 + seed) * 0.35 * (1 - 0.6 * walk)
		pose[if side > 0 then "TelingaKanan" else "TelingaKiri"] = pose.Kepala
			* CFrame.new(side * 0.3, 0.48, 0.08)
			* CFrame.Angles(0.12 + 0.1 * walk, 0, -side * 0.34)
			* CFrame.Angles(0, -side * 0.25 + search * 0.5, 0)
	end
	local joint = body * CFrame.new(0, 2.22, 1.5)
	for index = 1, TAIL do
		joint *= CFrame.Angles(
			(if index == 1 then -0.15 else -0.26) + 0.05 * math.sin(beat * 2 - index) * walk,
			math.sin(time * 1.5 + seed - index * 0.6) * (0.12 + 0.1 * paw),
			0
		)
		pose["Ekor" .. index] = joint
		joint *= CFrame.new(0, 0, TAIL_LONG)
	end
	Gerak.feet(pose, body, steps, LEGS)
	if paw > 0 then
		-- kaki depan kanan terangkat
		local leg = LEGS[1]
		local foot = leg.foot:Lerp(V(0.34, 1.05, -1.35), paw)
		pose.Paha1, pose.Betis1 = Ik.solve(
			body * leg.hip,
			foot + V(0, leg.ankle, 0),
			leg.upper,
			leg.lower,
			V(0, 0, 1):Lerp(V(0, 0.4, -1), paw)
		)
		pose.Telapak1 = CFrame.new(foot) * CFrame.Angles(-0.7 * paw, 0, 0)
	end
	return pose
end

return Rubah

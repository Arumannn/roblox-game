--!strict
-- Katak jamur. Jalan dengan melompat: kaki diam menapak, lalu seluruh badan melayang ke titik berikutnya.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Ik = require(script.Parent.Ik) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local BACK = { color = Color3.fromRGB(58, 158, 142) }
local SIDE = { color = Color3.fromRGB(72, 178, 156) }
local BELLY = { color = Color3.fromRGB(186, 232, 200) }
local LEG = { color = Color3.fromRGB(62, 164, 146) }
local STEM = { color = Color3.fromRGB(214, 232, 226) }
local CAP = { color = Color3.fromRGB(150, 70, 214) }
local CAP_LIGHT = { color = Color3.fromRGB(176, 96, 232) }
local CAP_BLUE = { color = Color3.fromRGB(108, 82, 206) }
local GLOW = { color = Color3.fromRGB(130, 250, 226), material = Enum.Material.Neon, shadow = false }
local AMBER = { color = Color3.fromRGB(255, 206, 96), material = Enum.Material.Neon, shadow = false }
local LID = { color = Color3.fromRGB(18, 66, 72) }

-- { x, z, tinggi, lebar tudung, miring ke samping, miring ke belakang }
local MUSHROOMS = {
	{ 0, 0.05, 1.75, 0.74, 0, 0.12 },
	{ 0.34, 0.62, 1.15, 0.46, -0.35, 0.42 },
	{ -0.36, 0.55, 1.3, 0.5, 0.36, 0.36 },
	{ 0, 1.08, 0.78, 0.36, 0, 0.72 },
}
local HOP = 3.4 -- jarak satu lompatan
local THIGH, SHIN, UPPER, FORE = 1.0, 1.05, 0.62, 0.66

local KatakJamur = { scale = 1, turnSpeed = 4 }

function KatakJamur.build(size: number?): any
	local rig = Rig.new("KatakJamur", KatakJamur.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(
		body,
		{
			{ center = V(0, 0.72, 1.44), wide = 0, deep = 0 },
			{ center = V(0, 0.78, 1.25), wide = 0.3, deep = 0.18 },
			{ center = V(0, 0.98, 0.5), wide = 0.78, deep = 0.46 },
			{ center = V(0, 1.12, -0.45), wide = 0.86, deep = 0.46 },
			{ center = V(0, 1.1, -1.15), wide = 0.72, deep = 0.32 },
			{ center = V(0, 1.02, -1.75), wide = 0.3, deep = 0.14 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.1,
		function(_, face)
			return if face == 5 then BACK elseif face == 2 then BELLY else SIDE
		end
	)
	Shapes.triangle(body, V(-0.26, 1.08, -1.76), V(0.26, 1.08, -1.76), V(0, 0.98, -1.86), 0.1, BACK, UP)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(body, V(side * 0.46, 1.36, -1.08), V(0.42, 0.36, 0.5), BACK)
		local eye = Shapes.frame(V(side * 0.67, 1.36, -1.12), V(side * -0.1, 0.12, -1), V(side, 0.12, 0))
		Shapes.leaf(body, eye * CFrame.new(0, -0.2, 0), 0.4, 0.22, 0.5, 0, 0.05, LID)
		Shapes.leaf(body, eye * CFrame.new(0, -0.15, 0.03), 0.3, 0.14, 0.5, 0, 0.05, AMBER)
		-- garis cahaya di lambung
		Shapes.rod(body, V(side * 0.845, 1.1, -0.2), V(side * 0.765, 1.0, 0.5), 0.06, GLOW)
	end
	Shapes.ellipsoid(rig:bone("Tenggorokan"), V(0, 0, 0), V(0.95, 0.44, 0.75), BELLY)

	for index, mushroom in MUSHROOMS do
		local add = rig:bone("Jamur" .. index)
		local tall, wide = mushroom[3], mushroom[4]
		Shapes.taper(add, V(0, -0.2, 0), V(0, tall, 0), wide * 0.34, wide * 0.2, wide * 0.24, STEM)
		local rings = { { center = V(0, tall - 0.06, 0), wide = wide, deep = wide } }
		if index == 1 then
			table.insert(rings, { center = V(0, tall + wide * 0.42, 0), wide = wide * 0.5, deep = wide * 0.5 })
		end
		table.insert(rings, { center = V(0, tall + wide * 1.35, 0), wide = 0, deep = 0 })
		Shapes.loft(add, rings, 6, 0, X, V(0, 0, 1), 0.06, function(_, face)
			return if index % 2 == 0
				then (if face % 2 == 0 then CAP_BLUE else CAP)
				else (if face % 2 == 0 then CAP else CAP_LIGHT)
		end)
		for spoke = 0, 2 do
			add(
				"Part",
				V(wide * 1.5, 0.05, wide * 0.1),
				CFrame.new(0, tall - 0.02, 0) * CFrame.Angles(0, spoke * PI / 3, 0),
				GLOW
			)
		end
	end

	for index = 1, 4 do
		local rear = index > 2
		local a, b = if rear then THIGH else UPPER, if rear then SHIN else FORE
		Shapes.taper(
			rig:bone("Paha" .. index),
			V(0, 0, 0),
			V(0, a, 0),
			if rear then 0.46 else 0.3,
			if rear then 0.3 else 0.24,
			if rear then 0.34 else 0.24,
			LEG
		)
		local shin = rig:bone("Betis" .. index)
		Shapes.ellipsoid(shin, V(0, 0, 0), V(1, 1, 1) * (if rear then 0.34 else 0.28), LEG)
		Shapes.taper(shin, V(0, 0, 0), V(0, b, 0), if rear then 0.27 else 0.22, 0.15, 0.18, LEG)
		local foot = rig:bone("Telapak" .. index)
		local long = if rear then 0.85 else 0.5
		for toe = -1, 1 do
			local along = V(math.sin(toe * 0.45), 0, -math.cos(toe * 0.45))
			local wideToe = V(-along.Z, 0, along.X) * 0.08
			Shapes.triangle(
				foot,
				along * long + V(0, 0.1, 0),
				wideToe + V(0, 0.1, 0),
				V(0, 0.1, 0) - wideToe,
				0.08,
				LEG,
				UP
			)
			Shapes.ellipsoid(foot, along * long + V(0, 0.08, 0), V(0.13, 0.12, 0.13), GLOW)
		end
	end
	return rig
end

function KatakJamur.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	Gerak.hopBlend(state, plan, sample, HOP)
end

function KatakJamur.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 2.1
	local walk = state.walk
	local hop = Gerak.hop(state, 1.15, 0.4)
	local air, tilt, flying = hop.air, hop.tilt, hop.arc
	local ground = CFrame.new(0, 0, hop.shift.Z)
	local breath = math.sin(time * 2.2 + seed)
	local pose = {}

	local body = hop.shift
		* CFrame.new(0, -hop.crouch + breath * 0.02 - 0.05 * state.look, 0)
		* CFrame.new(0, 1, 0)
		* CFrame.Angles(tilt + 0.08 * state.look, state.gaze * 0.25 * (1 - walk), 0)
		* CFrame.new(0, -1, 0)
	pose.Badan = body
	-- tenggorokan mengembang waktu bernyanyi
	local sing = math.max(0, math.sin(time * 0.8 + seed)) ^ 2 * (1 - walk)
	pose.Tenggorokan = body * CFrame.new(0, 0.86 - 0.16 * sing * (0.7 + 0.3 * math.sin(time * 7)), -0.98 - 0.05 * sing)
	for index, mushroom in MUSHROOMS do
		local sway = math.sin(time * 1.7 + index * 1.4 + seed) * 0.05
			+ (tilt * 0.45 + math.sin(air * 2 * PI) * 0.12 * walk)
		pose["Jamur" .. index] = body
			* CFrame.new(mushroom[1], 1.42 - math.max(0, mushroom[2] - 0.2) * 0.36, mushroom[2])
			* CFrame.Angles(mushroom[6] + sway, 0, mushroom[5] + math.sin(time * 1.3 + index) * 0.03)
	end

	for index = 1, 4 do
		local rear, side = index > 2, if index % 2 == 1 then 1 else -1
		if rear then
			local hip = body * V(side * 0.52, 0.82, 0.62)
			local rest = ground * V(side * 1.15, 0, 0.55)
			-- mendorong ke belakang di awal lompatan, lalu ditarik ke depan
			local trail = body * V(side * (0.75 + 0.25 * air), 0.1 + 0.25 * air, 2.1 - 1.5 * air)
			local foot = rest:Lerp(trail, flying)
			local pole = V(side * 0.9, 0.7, 0.2 - 0.9)
			pose["Paha" .. index], pose["Betis" .. index] = Ik.solve(hip, foot, THIGH, SHIN, pole)
			pose["Telapak" .. index] = CFrame.new(foot) * CFrame.Angles(-1.5 * flying * (1 - air), -side * 0.45, 0)
		else
			local hip = body * V(side * 0.68, 0.9, -0.75)
			local rest = ground * V(side * 1.02, 0, -1.2)
			local reach = body * V(side * 0.85, 0.05 + 0.1 * air, -0.7 - 0.9 * air)
			local foot = rest:Lerp(reach, flying)
			pose["Paha" .. index], pose["Betis" .. index] = Ik.solve(hip, foot, UPPER, FORE, V(side * 1, 0.4, 0.6))
			pose["Telapak" .. index] = CFrame.new(foot) * CFrame.Angles(-0.7 * flying, -side * 0.35, 0)
		end
	end
	return pose
end

return KatakJamur

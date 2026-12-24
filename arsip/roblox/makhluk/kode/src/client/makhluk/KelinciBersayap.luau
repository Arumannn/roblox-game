--!strict
-- Kelinci bersayap: melompat santai dengan sayap terlipat, membuka sayap untuk lompatan jauh saat kabur.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Ik = require(script.Parent.Ik) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP, FRONT = V(1, 0, 0), V(0, 1, 0), V(0, 0, -1)

local WHITE = { color = Color3.fromRGB(244, 242, 252) }
local LILAC = { color = Color3.fromRGB(216, 212, 238) }
local SHADE = { color = Color3.fromRGB(188, 186, 222) }
local PINK = { color = Color3.fromRGB(236, 170, 164) }
local BLUE = { color = Color3.fromRGB(118, 142, 218) }
local BLUE_DARK = { color = Color3.fromRGB(78, 98, 184) }
local EYE = { color = Color3.fromRGB(58, 36, 44) }
local EYE_RING = {
	color = Color3.fromRGB(255, 196, 96),
	day = Color3.fromRGB(240, 180, 84),
	material = Enum.Material.Neon,
	shadow = false,
}
local LINE = {
	color = Color3.fromRGB(150, 196, 255),
	day = Color3.fromRGB(176, 196, 240),
	material = Enum.Material.Neon,
	shadow = false,
}
local SHINE = { color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon, shadow = false }

local WING = {
	arm = 0.85,
	hand = 1.75,
	inner = 3,
	outer = 6,
	innerLength = 1.25,
	outerLength = 1.6,
	width = 0.4,
	thickness = 0.05,
	top = BLUE,
	cover = WHITE,
	tip = BLUE_DARK,
	line = LINE,
}
local THIGH, SHIN, UPPER, FORE = 0.85, 0.85, 0.78, 0.8

local Kelinci = { scale = 1, turnSpeed = 5 }

function Kelinci.build(size: number?): any
	local rig = Rig.new("KelinciBersayap", Kelinci.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(
		body,
		{
			{ center = V(0, 0.95, 1.15), wide = 0.26, deep = 0.26 },
			{ center = V(0, 1.12, 0.6), wide = 0.66, deep = 0.64 },
			{ center = V(0, 1.4, -0.25), wide = 0.62, deep = 0.62 },
			{ center = V(0, 1.86, -0.78), wide = 0.4, deep = 0.42 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.1,
		function(_, face)
			return if face == 5 then WHITE elseif face == 2 then SHADE else LILAC
		end
	)
	-- bulu dada berlapis, menggantung lurus di depan badan
	for row = 0, 3 do
		for column = 0, 1 + row % 2 do
			local x = (column - (1 + row % 2) / 2) * 0.32
			local top = V(x, 2.06 - row * 0.24, -1.12 + row * 0.07 + math.abs(x) * 0.25)
			local style = if (row + column) % 2 == 0 then WHITE else LILAC
			Shapes.triangle(
				body,
				top + V(-0.17, 0, 0),
				top + V(0.17, 0, 0),
				top + V(0, -0.5, -0.04),
				0.05,
				style,
				FRONT
			)
		end
	end

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0.26, 0.64), wide = 0, deep = 0 },
			{ center = V(0, 0.28, 0.5), wide = 0.26, deep = 0.26 },
			{ center = V(0, 0.36, 0.06), wide = 0.54, deep = 0.52 },
			{ center = V(0, 0.24, -0.46), wide = 0.4, deep = 0.36 },
			{ center = V(0, 0.16, -0.76), wide = 0.17, deep = 0.15 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.08,
		function(_, face)
			return if face == 5 then WHITE elseif face == 2 then SHADE else LILAC
		end
	)
	Shapes.ellipsoid(head, V(0, 0.26, -0.77), V(0.17, 0.12, 0.12), PINK)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.41, 0.4, -0.2), V(0.16, 0.38, 0.38), EYE_RING)
		Shapes.ellipsoid(head, V(side * 0.44, 0.4, -0.21), V(0.14, 0.3, 0.3), EYE)
		Shapes.ellipsoid(head, V(side * 0.495, 0.47, -0.28), V(0.05, 0.08, 0.08), SHINE)
		local name = if side > 0 then "Kanan" else "Kiri"
		local ear = rig:bone("Telinga" .. name)
		Shapes.leaf(ear, CFrame.new(), 1.7, 0.5, 0.5, 0.35, 0.06, WHITE, LILAC)
		Shapes.leaf(ear, CFrame.new(0, 0.14, -0.1) * CFrame.Angles(0, PI, 0), 1.4, 0.32, 0.5, -0.3, 0.05, PINK)
		Gerak.wing(rig, name, side, WING)
	end
	local tail = rig:bone("Ekor")
	Shapes.ellipsoid(tail, V(0, 0, 0.2), V(0.56, 0.6, 0.6), WHITE)
	Shapes.ellipsoid(tail, V(0, 0.16, 0.34), V(0.36, 0.4, 0.4), LILAC)

	for index = 1, 4 do
		local rear = index > 2
		local a, b = if rear then THIGH else UPPER, if rear then SHIN else FORE
		local thigh = rig:bone("Paha" .. index)
		if rear then
			Shapes.ellipsoid(thigh, V(0, 0.3, 0), V(0.42, 1.1, 0.86), LILAC)
		else
			Shapes.taper(thigh, V(0, 0, 0), V(0, a, 0), 0.34, 0.24, 0.28, LILAC)
		end
		Shapes.taper(rig:bone("Betis" .. index), V(0, 0, 0), V(0, b, 0), if rear then 0.28 else 0.23, 0.17, 0.2, WHITE)
		local foot = rig:bone("Telapak" .. index)
		local long = if rear then 0.95 else 0.42
		Shapes.taper(foot, V(0, 0.09, 0.14), V(0, 0.09, -long), 0.3, 0.2, 0.18, WHITE, UP)
	end
	return rig
end

function Kelinci.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	Gerak.hopBlend(state, plan, sample, if plan.mode == "kabur" then 6 else 3)
	state:approach("open", if plan.mode == "kabur" and not sample.arrived then 1 else 0, 3, deltaTime)
	state.wingClock += deltaTime * 2.1
end

function Kelinci.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.9
	local walk, run, open = state.walk, state.run, Gerak.ease(state.open)
	-- langkah lari lebih panjang dan lebih tinggi
	local hop = Gerak.hop(state, 0.75 + 0.9 * run, 0.32)
	local breath = math.sin(time * 2.4 + seed)
	-- duduk tegak dan mengendus waktu diam
	local sniff = math.max(0, math.sin(time * 0.5 + seed)) * (1 - walk)
	local pose = {}
	local body = hop.shift
		* CFrame.new(0, -hop.crouch + breath * 0.012, 0)
		* CFrame.new(0, 1, 0.7)
		* CFrame.Angles(hop.tilt * 0.9 + 0.1 * sniff, 0, 0)
		* CFrame.new(0, -1, -0.7)
	pose.Badan = body
	pose.Kepala = body
		* CFrame.new(0, 1.98, -1)
		* CFrame.Angles(-hop.tilt * 0.6 + sniff * 0.12, state.gaze * 0.8 * (1 - walk * 0.5), 0)
		* CFrame.new(0, 0, breath * 0.01)
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		-- telinga berkedut bergantian, tertarik ke belakang saat lari
		local twitch = math.max(0, math.sin(time * 1.3 + side * 1.6 + seed)) ^ 8
		pose["Telinga" .. name] = pose.Kepala
			* CFrame.new(side * 0.22, 0.76, 0.16)
			* CFrame.Angles(0.22 + 0.75 * run + hop.arc * 0.25, 0, -side * (0.16 + twitch * 0.3))
		local flap = state.wingClock * 2 * PI
		Gerak.poseWing(pose, name, side, WING, {
			root = body * CFrame.new(side * 0.56, 1.95, -0.3) * CFrame.Angles(0.25, 0, 0),
			rest = body * CFrame.new(side * 0.9, 2.36, -0.32),
			flap = 0.35 + math.sin(flap) * 0.55,
			bend = math.sin(flap - 0.9) * 0.4,
			fold = 1 - open,
			slant = 1.4,
		})
	end
	pose.Ekor = body
		* CFrame.new(0, 1.1, 1.12)
		* CFrame.Angles(0.35 + hop.arc * 0.3, math.sin(time * 9) * 0.12 * sniff, 0)

	for index = 1, 4 do
		local rear, side = index > 2, if index % 2 == 1 then 1 else -1
		local ground = hop.shift - V(0, hop.shift.Y, 0)
		if rear then
			local hip = body * V(side * 0.68, 1.1, 0.62)
			local rest = ground * V(side * 0.72, 0, 0.62)
			local trail = body * V(side * 0.72, 0.1 + 0.3 * hop.air, 2 - 2 * hop.air)
			local foot = rest:Lerp(trail, hop.arc)
			pose["Paha" .. index], pose["Betis" .. index] =
				Ik.solve(hip, foot + V(0, 0.12, 0), THIGH, SHIN, V(side * 0.3, 0.1, -1))
			pose["Telapak" .. index] = CFrame.new(foot) * CFrame.Angles(-1.3 * hop.arc * (1 - hop.air), 0, 0)
		else
			local shoulder = body * V(side * 0.34, 1.42, -0.72)
			local rest = ground * V(side * 0.36, 0, -0.95)
			local reach = body * V(side * 0.36, 0.25 + 0.1 * hop.air, -0.7 - 1.1 * hop.air)
			local foot = rest:Lerp(reach, hop.arc)
			pose["Paha" .. index], pose["Betis" .. index] =
				Ik.solve(shoulder, foot + V(0, 0.1, 0), UPPER, FORE, V(side * 0.2, 0, 1))
			pose["Telapak" .. index] = CFrame.new(foot) * CFrame.Angles(-0.5 * hop.arc, 0, 0)
		end
	end
	return pose
end

return Kelinci

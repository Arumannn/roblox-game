--!strict
-- Pari manta: sayapnya tiga ruas dan mengalun dari pangkal ke ujung. Punggung biru, perut pucat. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local BLUE = { color = Color3.fromRGB(54, 118, 208) }
local BLUE_DARK = { color = Color3.fromRGB(38, 86, 172) }
local BLUE_LIGHT = { color = Color3.fromRGB(86, 152, 228) }
local PALE = { color = Color3.fromRGB(214, 230, 246) }
local BLACK = { color = Color3.fromRGB(20, 28, 58) }
local GLOW = {
	color = Color3.fromRGB(150, 246, 255),
	day = Color3.fromRGB(150, 200, 244),
	material = Enum.Material.Neon,
	shadow = false,
}

-- tepi sayap di tiap sambungan: jarak ke samping, depan, belakang
local EDGE = { { 0.75, -1.35, 1.55 }, { 2.5, -1.25, 1.35 }, { 4.2, -0.35, 1.5 }, { 5.9, 1.75, 2.15 } }
local TAIL, TAIL_LONG = 6, 0.75

local Manta = { scale = 1, turnSpeed = 1.1 }

function Manta.build(size: number?): any
	local rig = Rig.new("PariManta", Manta.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(
		body,
		{
			{ center = V(0, 0, 2.1), wide = 0.16, deep = 0.12 },
			{ center = V(0, 0.02, 1.2), wide = 0.75, deep = 0.34 },
			{ center = V(0, 0.05, -0.6), wide = 0.95, deep = 0.46 },
			{ center = V(0, 0, -1.7), wide = 0.8, deep = 0.3 },
			{ center = V(0, 0, -1.95), wide = 0.6, deep = 0.14 },
		},
		6,
		PI / 6,
		X,
		UP,
		0.08,
		function(_, face)
			return if face == 5 then BLUE_DARK elseif face == 0 or face == 4 then BLUE else PALE
		end
	)
	Shapes.leaf(body, Shapes.frame(V(0, 0.3, 1.2), V(0, 1, 0.8), X), 0.7, 0.5, 0.4, 0, 0.08, BLUE_DARK)
	for index = 0, 3 do
		for _, side in { 1, -1 } do
			Shapes.ellipsoid(
				body,
				V(side * (0.3 + index % 2 * 0.12), 0.4 - index * 0.02, -0.95 + index * 0.5),
				V(0.16, 0.1, 0.16),
				GLOW
			)
		end
	end
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(body, V(side * 0.8, 0.06, -1.42), V(0.18, 0.22, 0.26), BLACK)
		-- sirip kepala menggulung ke depan
		local horn = rig:bone(if side > 0 then "TandukKanan" else "TandukKiri")
		Shapes.taper(horn, V(0, 0, 0), V(0, 0, -0.95), 0.42, 0.2, 0.14, BLUE, UP)
		for part = 1, 3 do
			local name = (if side > 0 then "SayapKanan" else "SayapKiri") .. part
			local add = rig:bone(name)
			local from, to = EDGE[part], EDGE[part + 1]
			local reach = side * (to[1] - from[1])
			-- punggung dan perut dua lembar terpisah tipis
			local a, b = V(0, 0.03, from[2]), V(reach, 0.03, to[2])
			local c, d = V(reach, 0.03, to[3]), V(0, 0.03, from[3])
			local low = V(0, -0.09, 0)
			Shapes.quad(add, a, b, c, d, 0.09, if part == 2 then BLUE_LIGHT else BLUE, UP)
			Shapes.quad(add, a + low, b + low, c + low, d + low, 0.07, PALE, V(0, -1, 0))
			for line = 1, 2 do
				local t = line * 0.3
				Shapes.rod(add, a:Lerp(d, t) + V(0, 0.03, 0), b:Lerp(c, t) + V(0, 0.03, 0), 0.07, GLOW)
			end
		end
	end
	for index = 1, TAIL do
		local wide = 0.22 - index * 0.028
		Shapes.rod(
			rig:bone("Ekor" .. index),
			V(0, 0, 0),
			V(0, 0, TAIL_LONG * 1.03),
			wide,
			if index % 2 == 0 then BLUE else BLUE_DARK
		)
	end
	return rig
end

function Manta.blend(state: any, _plan: any, _sample: any, _now: number, deltaTime: number)
	state.wingClock += deltaTime * 0.36
end

function Manta.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 2.1
	local flap = state.wingClock * 2 * PI + seed
	local turning = math.clamp(state.turning, -1, 1)
	local pose = {}
	local body = CFrame.new(0, -math.sin(flap - 0.4) * 0.35 + math.sin(time * 0.4 + seed) * 0.4, 0)
		* CFrame.Angles(math.cos(flap - 0.4) * 0.06, 0, -turning * 0.5)
	pose.Badan = body
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		pose["Tanduk" .. name] = body
			* CFrame.new(side * 0.6, -0.02, -1.72)
			* CFrame.Angles(-0.25 + math.sin(time * 0.9 + seed) * 0.12, side * 0.12, side * -0.5)
		local joint = body * CFrame.new(side * EDGE[1][1], 0.02, 0)
		for part = 1, 3 do
			-- tiap ruas menyusul ruas di dalamnya
			local lift = math.sin(flap - (part - 1) * 0.75) * ({ 0.3, 0.3, 0.34 })[part] + ({ 0.05, 0, -0.04 })[part]
			joint *= CFrame.Angles(0, 0, side * lift)
			pose["Sayap" .. name .. part] = joint
			joint *= CFrame.new(side * (EDGE[part + 1][1] - EDGE[part][1]), 0, 0)
		end
	end
	local tail = body * CFrame.new(0, 0, 2)
	for index = 1, TAIL do
		local wave = flap - 1 - index * 0.55
		tail *= CFrame.Angles(
			math.sin(wave) * 0.07,
			math.sin(time * 0.8 + seed - index * 0.5) * 0.05 - turning * 0.09,
			0
		)
		pose["Ekor" .. index] = tail
		tail *= CFrame.new(0, 0, TAIL_LONG)
	end
	return pose
end

return Manta

--!strict
-- Ikan lentera: penasaran, membawa lentera yang berayun di depan kepalanya. Depan = -Z.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP = V(1, 0, 0), V(0, 1, 0)

local INDIGO = { color = Color3.fromRGB(62, 66, 176) }
local INDIGO_DARK = { color = Color3.fromRGB(42, 44, 132) }
local VIOLET = { color = Color3.fromRGB(112, 86, 206) }
local VIOLET_LIGHT = { color = Color3.fromRGB(148, 120, 228) }
local PALE = { color = Color3.fromRGB(150, 168, 226) }
local GREEN = { color = Color3.fromRGB(70, 156, 118) }
local BLACK = { color = Color3.fromRGB(26, 22, 48) }
local EYE = { color = Color3.fromRGB(255, 214, 96), material = Enum.Material.Neon, shadow = false }
local LAMP = {
	color = Color3.fromRGB(255, 232, 150),
	day = Color3.fromRGB(217, 181, 124),
	lamp = true,
	material = Enum.Material.Neon,
	shadow = false,
}
local GLOW = {
	color = Color3.fromRGB(130, 226, 255),
	day = Color3.fromRGB(140, 160, 230),
	material = Enum.Material.Neon,
	shadow = false,
}

local FRONT_BODY = {
	{ center = V(0, 0, 0.75), wide = 0.62, deep = 0.92 },
	{ center = V(0, 0, -0.3), wide = 0.78, deep = 1.1 },
	{ center = V(0, -0.05, -1.35), wide = 0.62, deep = 0.82 },
	{ center = V(0, -0.15, -2.1), wide = 0.3, deep = 0.32 },
}
local BACK_BODY = {
	{ center = V(0, 0.08, 1.75), wide = 0.13, deep = 0.24 },
	{ center = V(0, 0.04, 0.85), wide = 0.36, deep = 0.55 },
	{ center = V(0, 0, -0.1), wide = 0.6, deep = 0.9 },
}
local STALK, STALK_LONG = 5, 0.55

local Ikan = { scale = 1.1, turnSpeed = 2.6 }

local function scales(_: number, face: number): any
	return if face == 5 then INDIGO_DARK elseif face == 2 then PALE elseif face == 1 or face == 3 then VIOLET else INDIGO
end

-- sirip kipas dari titik-titik ujung, dengan tulang di antaranya
local function fan(add: any, root: Vector3, step: Vector3, tips: { Vector3 }, styles: { any })
	for index = 1, #tips - 1 do
		local a, b = root + step * (index - 1), root + step * index
		Shapes.triangle(add, a, b, tips[index], 0.06, styles[1])
		Shapes.triangle(add, b, tips[index], tips[index + 1], 0.06, styles[2])
	end
	for index, tip in tips do
		Shapes.rod(add, root + step * (index - 1), tip, 0.085, GLOW)
	end
end

function Ikan.build(size: number?): any
	local rig = Rig.new("IkanLentera", Ikan.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, FRONT_BODY, 6, PI / 6, X, UP, 0.1, scales)
	Shapes.rod(body, V(0.24, -0.3, -2.06), V(0.5, -0.28, -1.4), 0.06, BLACK)
	Shapes.rod(body, V(-0.24, -0.3, -2.06), V(-0.5, -0.28, -1.4), 0.06, BLACK)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(body, V(side * 0.56, 0.2, -1.42), V(0.26, 0.42, 0.44), BLACK)
		Shapes.ellipsoid(body, V(side * 0.63, 0.2, -1.44), V(0.18, 0.3, 0.32), EYE)
		Shapes.ellipsoid(body, V(side * 0.71, 0.2, -1.46), V(0.06, 0.22, 0.1), BLACK)
		for index = 0, 1 do
			Shapes.ellipsoid(
				body,
				V(side * (0.7 - index * 0.02), -0.32, -0.95 + index * 0.32),
				V(0.1, 0.17, 0.17),
				GLOW
			)
		end
		local fin = rig:bone(if side > 0 then "SiripKanan" else "SiripKiri")
		fan(fin, V(0, 0.2, 0), V(0, -0.14, 0.06), {
			V(side * 0.25, 0.75, 1.15),
			V(side * 0.45, 0.25, 1.55),
			V(side * 0.42, -0.35, 1.45),
			V(side * 0.22, -0.8, 1.05),
		}, { VIOLET, VIOLET_LIGHT })
	end
	fan(
		body,
		V(0, 1.02, -0.65),
		V(0, -0.04, 0.42),
		{ V(0, 1.85, -0.25), V(0, 2.3, 0.45), V(0, 2.25, 1.15), V(0, 1.75, 1.65) },
		{ INDIGO_DARK, INDIGO }
	)
	local back = rig:bone("Belakang")
	Shapes.loft(back, BACK_BODY, 6, PI / 6, X, UP, 0.09, scales)
	Shapes.triangle(back, V(0, -0.72, 0.35), V(0, -0.36, 1.1), V(0, -1.25, 1.2), 0.07, VIOLET)
	local tail = rig:bone("Ekor")
	fan(
		tail,
		V(0, 0.2, 0),
		V(0, -0.13, 0),
		{ V(0, 1.15, 1.25), V(0, 0.42, 1), V(0, -0.36, 1), V(0, -1, 1.2) },
		{ VIOLET, INDIGO }
	)
	for index = 1, STALK do
		Shapes.rod(rig:bone("Tangkai" .. index), V(0, 0, 0), V(0, STALK_LONG * 1.05, 0), 0.15 - index * 0.012, VIOLET)
	end
	local lamp = rig:bone("Lentera")
	Shapes.gem(lamp, CFrame.new(0, -0.62, 0), 0.8, 0.42, LAMP)
	for index = 0, 3 do
		-- sangkar lentera
		local turn = CFrame.Angles(0, index * PI / 2, 0)
		Shapes.rod(lamp, turn * V(0.06, -0.08, 0), turn * V(0.4, -0.6, 0), 0.06, GREEN)
		Shapes.rod(lamp, turn * V(0.4, -0.6, 0), turn * V(0.06, -1.18, 0), 0.06, GREEN)
	end
	rig:light("Lentera", Color3.fromRGB(255, 226, 150), 16, 1.6)
	return rig
end

function Ikan.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	state.swim += deltaTime * (0.45 + 0.75 * state.walk)
end

function Ikan.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.7
	local beat = state.swim * 2 * PI
	local strong = 0.45 + 0.55 * state.walk
	local turning = math.clamp(state.turning, -1.5, 1.5)
	local pose = {}
	local body = CFrame.new(0, math.sin(time * 0.8 + seed) * 0.22, 0)
		* CFrame.Angles(
			math.sin(time * 0.6 + seed) * 0.05 + 0.08 * state.look,
			math.sin(beat) * 0.07 * strong,
			-turning * 0.12
		)
	pose.Badan = body
	pose.Belakang = body
		* CFrame.new(0, 0, 0.6)
		* CFrame.Angles(0, math.sin(beat - 0.9) * 0.24 * strong - turning * 0.16, 0)
	pose.Ekor = pose.Belakang
		* CFrame.new(0, 0.08, 1.7)
		* CFrame.Angles(0, math.sin(beat - 1.8) * 0.42 * strong - turning * 0.18, 0)
	for _, side in { 1, -1 } do
		local row = math.sin(time * 2.1 + side * 0.8 + seed)
		pose[if side > 0 then "SiripKanan" else "SiripKiri"] = body
			* CFrame.new(side * 0.76, -0.28, -0.35)
			* CFrame.Angles(0, side * (0.42 + row * 0.2), side * (0.25 + row * 0.12))
	end
	-- tangkai melengkung ke depan, lentera selalu menggantung lurus
	local joint = body * CFrame.new(0, 0.82, -1) * CFrame.Angles(-0.1, 0, 0)
	for index = 1, STALK do
		joint *= CFrame.Angles(
			-0.36 + math.sin(time * 1.3 + seed - index * 0.5) * 0.045,
			0,
			math.sin(time * 1 + seed - index * 0.4) * 0.05
		)
		pose["Tangkai" .. index] = joint
		joint *= CFrame.new(0, STALK_LONG, 0)
	end
	pose.Lentera = CFrame.new(joint.Position)
		* CFrame.Angles(math.sin(time * 1.7 + seed) * 0.12, 0, math.sin(time * 1.3 + seed) * 0.12)
	return pose
end

return Ikan

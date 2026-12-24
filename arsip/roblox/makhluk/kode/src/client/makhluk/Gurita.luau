--!strict
-- Gurita: berenang dengan mengembang dan menguncupkan lengannya, dan melesat mundur dengan lengan rapat saat kabur.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP, FRONT = V(1, 0, 0), V(0, 1, 0), V(0, 0, -1)

local CORAL = { color = Color3.fromRGB(226, 98, 72) }
local CORAL_LIGHT = { color = Color3.fromRGB(242, 136, 100) }
local CORAL_DARK = { color = Color3.fromRGB(184, 68, 62) }
local CREAM = { color = Color3.fromRGB(250, 222, 200) }
local BLACK = { color = Color3.fromRGB(38, 24, 36) }
local EYE = { color = Color3.fromRGB(255, 214, 92), material = Enum.Material.Neon, shadow = false }
local GLOW = {
	color = Color3.fromRGB(170, 255, 240),
	day = Color3.fromRGB(250, 196, 168),
	material = Enum.Material.Neon,
	shadow = false,
}

local MANTLE = {
	{ center = V(0, 0.1, 0), wide = 0.72, deep = 0.72 },
	{ center = V(0, 0.75, 0), wide = 0.95, deep = 0.9 },
	{ center = V(0, 1.35, 0.1), wide = 0.72, deep = 0.72 },
	{ center = V(0, 2.2, 0.35), wide = 0.92, deep = 0.95 },
	{ center = V(0, 3, 0.7), wide = 0.6, deep = 0.62 },
	{ center = V(0, 3.75, 1.05), wide = 0, deep = 0 },
}
local ARMS, PARTS = 8, 5
local LONGS = { 0.85, 0.85, 0.8, 0.7, 0.62 }

local Gurita = { scale = 1, turnSpeed = 2.4 }

function Gurita.build(size: number?): any
	local rig = Rig.new("Gurita", Gurita.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, MANTLE, 6, PI / 6, X, FRONT, 0.1, function(_, face)
		return if face == 5 then CORAL_LIGHT elseif face == 2 then CORAL_DARK else CORAL
	end)
	for _, side in { 1, -1 } do
		local eye = Shapes.frame(V(side * 0.62, 0.62, -0.68), V(side * 0.4, 0.9, 0.1), V(side * 0.62, 0, -1))
		Shapes.ellipsoid(body, V(side * 0.58, 0.8, -0.52), V(0.56, 0.6, 0.5), CORAL_DARK)
		Shapes.leaf(body, eye * CFrame.new(0, -0.06, 0.06), 0.46, 0.36, 0.5, 0, 0.06, BLACK)
		Shapes.leaf(body, eye * CFrame.new(0, 0.01, 0.1), 0.32, 0.24, 0.5, 0, 0.06, EYE)
		-- duri di sisi mantel dan garis cahaya di dahinya
		for index = 0, 3 do
			local at = 3.7 + index * 0.36
			local base, normal = Shapes.onLoft(MANTLE, X, FRONT, at, side * 1.75, -0.02)
			Shapes.triangle(
				body,
				base + V(0, 0.18, 0.08),
				base - V(0, 0.18, 0.08),
				base + normal * 0.45 + V(0, 0.2, 0.15),
				0.08,
				CORAL_DARK
			)
		end
		for index = 0, 2 do
			local low = Shapes.onLoft(MANTLE, X, FRONT, 3.72 + index * 0.36, side * 0.06, 0.04)
			local high = Shapes.onLoft(MANTLE, X, FRONT, 3.92 + index * 0.36, side * 0.5, 0.04)
			Shapes.rod(body, low, high, 0.07, GLOW)
		end
	end
	for arm = 1, ARMS do
		for part = 1, PARTS do
			local add = rig:bone("Lengan" .. (arm - 1) * PARTS + part)
			local wide, long = 0.48 - part * 0.068, LONGS[part]
			for turn = 0, 2 do
				add(
					"Part",
					V(wide, long * 1.12, wide * 0.577),
					CFrame.new(0, -long / 2, 0) * CFrame.Angles(0, turn * PI / 3, 0),
					if part % 2 == 0 then CORAL else CORAL_LIGHT
				)
			end
			-- pengisap di sisi dalam
			Shapes.ellipsoid(add, V(0, -long * 0.5, -wide * 0.52), V(wide * 0.6, wide * 0.6, 0.12), CREAM)
		end
	end
	return rig
end

function Gurita.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	state.pulse += deltaTime * (0.28 + 0.35 * state.walk + 0.9 * state.run)
end

function Gurita.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 2.2, state.walk
	local run = Gerak.ease(state.run)
	local pulse = math.sin(state.pulse * 2 * PI)
	local pose = {}
	-- mantel memimpin saat melesat, lengannya tertinggal di belakang
	local body = CFrame.new(
		0,
		0.25 + math.sin(time * 0.9 + seed) * 0.14 + pulse * 0.16 * walk * (1 - run) - 0.6 * run,
		0
	) * CFrame.Angles(
		-0.16 * walk * (1 - run) - 1.25 * run,
		state.gaze * 0.35 * (1 - run),
		math.sin(time * 0.7 + seed) * 0.05
	)
	pose.Badan = body
	for arm = 1, ARMS do
		local turn = (arm - 0.5) / ARMS * 2 * PI
		local spread = (0.95 + 0.2 * pulse * walk + 0.08 * math.sin(time * 1.1 + turn)) * (1 - run)
			+ (0.27 + 0.05 * pulse) * run
		local joint = body * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0.16, 0.6) * CFrame.Angles(-spread, 0, 0)
		for part = 1, PARTS do
			-- pangkal turun, ujung melingkar naik; gelombang menjalar ke ujung
			local wave = time * 1.25 + seed + turn * 1.7 - part * 0.8
			local curl = ({ 0, 0.34, 0.12, -0.42, -0.62 })[part] * (1 - run)
			joint *= CFrame.Angles(
				curl + math.sin(wave) * 0.1 * (1 - 0.6 * run) - pulse * 0.07 * walk * (1 - run),
				0,
				math.cos(wave * 0.7) * 0.03 * (1 - 0.7 * run)
			)
			pose["Lengan" .. (arm - 1) * PARTS + part] = joint
			joint *= CFrame.new(0, -LONGS[part], 0)
		end
	end
	return pose
end

return Gurita

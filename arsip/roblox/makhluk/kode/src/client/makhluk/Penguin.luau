--!strict
-- Penguin: berjalan mengayun ke kiri dan kanan, mendekati pemain karena penasaran. Anaknya memakai tubuh yang sama, lebih kecil.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, UP, FRONT = V(1, 0, 0), V(0, 1, 0), V(0, 0, -1)

local NAVY = { color = Color3.fromRGB(30, 46, 86) }
local NAVY_LIGHT = { color = Color3.fromRGB(48, 72, 122) }
local WHITE = { color = Color3.fromRGB(236, 242, 250) }
local PEARL = { color = Color3.fromRGB(208, 222, 240) }
local AMBER = { color = Color3.fromRGB(240, 176, 84) }
local GREY = { color = Color3.fromRGB(142, 158, 186) }
local BEAK = { color = Color3.fromRGB(38, 40, 58) }
local ICE = { color = Color3.fromRGB(164, 222, 252) }
local GLOW = { color = Color3.fromRGB(160, 248, 255), material = Enum.Material.Neon, shadow = false }

local BODY = {
	{ center = V(0, 0.42, 0.1), wide = 0.5, deep = 0.46 },
	{ center = V(0, 1.1, 0), wide = 0.86, deep = 0.78 },
	{ center = V(0, 2.1, 0), wide = 0.82, deep = 0.74 },
	{ center = V(0, 2.95, 0.02), wide = 0.42, deep = 0.4 },
}
local STRIDE = 1.3
local LEGS = { { foot = V(0.34, 0, -0.12), phase = 0.25 }, { foot = V(-0.34, 0, -0.12), phase = 0.75 } }

local Penguin = { scale = 1.15, turnSpeed = 3 }

function Penguin.build(size: number?): any
	local young = (size or 1) < 0.8
	local rig = Rig.new("Penguin", Penguin.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(body, BODY, 6, PI / 6, X, FRONT, 0.1, function(_, face)
		return if face == 5
			then WHITE
			elseif face == 0 or face == 4 then PEARL
			elseif young then GREY
			elseif face == 2 then NAVY_LIGHT
			else NAVY
	end)
	if not young then
		-- leher keemasan dan tiga tanda bercahaya di dada
		for _, side in { 1, -1 } do
			Shapes.triangle(
				body,
				V(side * 0.05, 2.92, -0.42),
				V(side * 0.32, 2.86, -0.3),
				V(side * 0.05, 2.2, -0.69),
				0.05,
				AMBER,
				FRONT
			)
			for index = 0, 2 do
				local y = 2.02 - index * 0.24
				Shapes.rod(body, V(0, y - 0.1, -0.69), V(side * 0.2, y + 0.04, -0.69), 0.05, GLOW)
			end
		end
	end
	for index = -1, 1 do
		Shapes.leaf(
			body,
			Shapes.frame(V(index * 0.12, 0.6, 0.4), V(index * 0.2, -0.55, 1), UP),
			0.7,
			0.24,
			0.5,
			0,
			0.06,
			if young then GREY else NAVY
		)
	end

	local head = rig:bone("Kepala")
	Shapes.loft(
		head,
		{
			{ center = V(0, 0, 0), wide = 0.42, deep = 0.42 },
			{ center = V(0, 0.42, -0.04), wide = 0.5, deep = 0.54 },
			{ center = V(0, 0.86, 0), wide = 0.24, deep = 0.26 },
		},
		6,
		PI / 6,
		X,
		FRONT,
		0.09,
		function(band, face)
			if young then
				return if face == 5 then WHITE else GREY
			end
			return if band == 1 and (face == 0 or face == 4) then AMBER elseif face == 2 then NAVY_LIGHT else NAVY
		end
	)
	head("Part", V(0.24, 0.08, 0.42), CFrame.new(0, 0.84, 0), if young then GREY else NAVY)
	Shapes.taper(head, V(0, 0.4, -0.44), V(0, 0.32, -0.98), 0.24, 0.05, 0.16, BEAK, UP)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.32, 0.5, -0.33), V(0.14, 0.18, 0.16), if young then BEAK else GLOW)
		local flipper = rig:bone(if side > 0 then "SiripKanan" else "SiripKiri")
		local at = Shapes.frame(V(0, 0, 0), V(0, -1, 0), V(side, 0, 0))
		Shapes.leaf(
			flipper,
			at,
			1.75,
			0.56,
			0.45,
			0,
			0.1,
			if young then GREY else NAVY,
			if young then GREY else NAVY_LIGHT,
			0.24
		)
	end
	if not young then
		-- jambul es
		for index = -2, 2 do
			local base = V(index * 0.07, 0.86, 0.02 + math.abs(index) * 0.04)
			Shapes.taper(head, base, base + V(index * 0.2, 0.62 - math.abs(index) * 0.1, 0.34), 0.1, 0.03, 0.05, ICE)
		end
	end
	for index = 1, 2 do
		local leg = rig:bone("Paha" .. index)
		Shapes.taper(leg, V(0, -0.75, 0), V(0, 0, 0), 0.34, 0.22, 0.26, if young then GREY else NAVY)
		local foot = rig:bone("Telapak" .. index)
		for toe = -1, 1 do
			local along = V(math.sin(toe * 0.42), 0, -math.cos(toe * 0.42))
			Shapes.triangle(
				foot,
				along * 0.62 + V(0, 0.1, 0),
				V(0.12 + toe * 0.02, 0.1, 0.1),
				V(-0.12 + toe * 0.02, 0.1, 0.1),
				0.09,
				BEAK,
				UP
			)
		end
	end
	return rig
end

function Penguin.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
end

function Penguin.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 2.4, state.walk
	local steps, phase = Gerak.plant(state, LEGS, STRIDE, 0.22, time)
	local sway = math.sin(phase * 2 * PI)
	local breath = math.sin(time * 1.6 + seed)
	-- sesekali mengepakkan sirip sambil mendongak
	local cycle = (time + seed * 2.6) % 9
	local cheer = (if cycle < 2 then math.sin(cycle / 2 * PI) else 0) * (1 - walk)
	local pose = {}
	local body = CFrame.new(-sway * 0.1 * walk, breath * 0.012 + math.abs(sway) * 0.05 * walk, 0)
		* CFrame.Angles(-0.05 * walk + 0.05 * cheer, sway * 0.12 * walk, sway * 0.13 * walk)
	pose.Badan = body
	pose.Kepala = body
		* CFrame.new(0, 2.92, 0)
		* CFrame.Angles(
			0.35 * cheer - 0.14 * state.look,
			state.gaze * 0.9 + math.sin(time * 0.6 + seed) * 0.35 * (1 - state.watch) * (1 - walk),
			-sway * 0.12 * walk + 0.2 * state.look * math.sin(time * 0.7 + seed)
		)
	for _, side in { 1, -1 } do
		local flap = 0.16
			+ 0.12 * walk
			+ 0.05 * breath
			+ cheer * (0.75 + 0.35 * math.sin(time * 13))
			- side * sway * 0.1 * walk
		pose[if side > 0 then "SiripKanan" else "SiripKiri"] = body
			* CFrame.new(side * 0.86, 2.4, 0.04)
			* CFrame.Angles(0.12 + 0.2 * cheer, 0, side * flap)
	end
	for index = 1, 2 do
		local side = if index == 1 then 1 else -1
		local step = steps[index]
		local foot = step.spot
		local hip = body * V(side * 0.34, 0.75, 0)
		-- pangkalnya di telapak, ujung atasnya tersembunyi di dalam badan
		pose["Paha" .. index] = Shapes.frame(foot + V(0, 0.08, 0), foot - hip, V(0, 0, 1))
		pose["Telapak" .. index] = CFrame.new(foot)
			* CFrame.Angles(0, step.yaw, 0)
			* CFrame.Angles(-step.high * 0.18, -side * 0.18, 0)
	end
	return pose
end

return Penguin

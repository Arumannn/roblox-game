--!strict
-- Anemon: tentakelnya mengalun, lalu cepat menutup kalau pemain dekat dan membuka lagi pelan-pelan.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local X, FRONT = V(1, 0, 0), V(0, 0, -1)

local PINK = { color = Color3.fromRGB(196, 78, 140) }
local PLUM = { color = Color3.fromRGB(150, 58, 128) }
local ROSE = { color = Color3.fromRGB(224, 116, 164) }
local MOUTH = { color = Color3.fromRGB(110, 44, 104) }
local GLOW = {
	color = Color3.fromRGB(120, 255, 238),
	day = Color3.fromRGB(190, 232, 226),
	material = Enum.Material.Neon,
	shadow = false,
}

local OUTER, INNER = 8, 5
local LONG = 0.85

local Anemon = { scale = 1.25, turnSpeed = 1 }

function Anemon.build(size: number?): any
	local rig = Rig.new("Anemon", Anemon.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.loft(
		body,
		{
			{ center = V(0, 0, 0), wide = 1.15, deep = 1.15 },
			{ center = V(0, 0.55, 0), wide = 0.82, deep = 0.82 },
			{ center = V(0, 1.35, 0), wide = 0.86, deep = 0.86 },
			{ center = V(0, 1.75, 0), wide = 1.12, deep = 1.12 },
		},
		6,
		PI / 6,
		X,
		FRONT,
		0.12,
		function(band, face)
			return if (band + face) % 2 == 0 then PINK else PLUM
		end
	)
	-- rusuk tegak di badan
	for index = 0, 5 do
		local angle = index * PI / 3 + PI / 6
		local out = V(math.sin(angle), 0, math.cos(angle))
		Shapes.rod(body, out * 0.84 + V(0, 0.55, 0), out * 0.88 + V(0, 1.35, 0), 0.14, ROSE)
	end
	Shapes.ellipsoid(body, V(0, 1.6, 0), V(1.75, 0.36, 1.75), MOUTH)
	for index = 1, OUTER + INNER do
		for part = 1, 3 do
			local add = rig:bone("Tentakel" .. (index - 1) * 3 + part)
			local wide = 0.27 - part * 0.045
			local style = if index > OUTER then ROSE elseif index % 2 == 0 then PINK else PLUM
			for turn = 0, 1 do
				add(
					"Part",
					V(wide, LONG * 1.05, wide),
					CFrame.new(0, LONG / 2, 0) * CFrame.Angles(0, turn * PI / 4, 0),
					style
				)
			end
			if part == 3 then
				Shapes.gem(add, CFrame.new(0, LONG + 0.12, 0), 0.36, 0.24, GLOW)
			end
		end
	end
	rig:light("Badan", Color3.fromRGB(120, 240, 230), 12, 0.9)
	return rig
end

function Anemon.blend(state: any, plan: any, _sample: any, _now: number, deltaTime: number)
	local shut = plan.mode == "kuncup"
	state:approach("shut", if shut then 1 else 0, if shut then 3 else 0.6, deltaTime)
end

function Anemon.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.9
	local shut = Gerak.ease(state.shut)
	local pose = { Badan = CFrame.new() }
	for index = 1, OUTER + INNER do
		local inner = index > OUTER
		local ring = if inner then INNER else OUTER
		local turn = (if inner then index - OUTER else index) / ring * 2 * PI + (if inner then 0.3 else 0)
		-- saat menutup, tentakel tegak lalu ditarik masuk ke badan
		local radius = if inner then 0.36 else 0.8 - 0.08 * shut
		local open = if inner then 0.22 else 0.55
		local joint = CFrame.Angles(0, turn, 0)
			* CFrame.new(0, 1.62 - 2.25 * shut, radius)
			* CFrame.Angles(open * (1 - shut) + (if inner then 0 else 0.02) * shut, 0, 0)
		for part = 1, 3 do
			local wave = time * 1.5 + seed + turn * 1.3 - part * 0.7
			local calm = 1 - 0.9 * shut
			joint *= CFrame.Angles(
				math.sin(wave) * 0.1 * calm + (if inner then 0.05 else 0.17) * (1 - shut) * (if part > 1 then 1 else 0),
				0,
				math.cos(wave * 0.8) * 0.07 * calm
			)
			pose["Tentakel" .. (index - 1) * 3 + part] = joint
			joint *= CFrame.new(0, LONG, 0)
		end
	end
	return pose
end

return Anemon

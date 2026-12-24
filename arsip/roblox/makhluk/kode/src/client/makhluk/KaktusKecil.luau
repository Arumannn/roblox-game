--!strict
-- Kaktus kecil: siang berdiri seperti kaktus biasa, malam berjalan. Kalau didekati ia duduk dan pura-pura jadi tanaman.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new

local GREEN = { color = Color3.fromRGB(52, 128, 104) }
local GREEN_DARK = { color = Color3.fromRGB(36, 98, 88) }
local GREEN_LIGHT = { color = Color3.fromRGB(82, 160, 118) }
local PINK = { color = Color3.fromRGB(232, 66, 132) }
local PINK_LIGHT = { color = Color3.fromRGB(255, 130, 172) }
local THORN = { color = Color3.fromRGB(240, 230, 206), shadow = false }
local EYE = { color = Color3.fromRGB(255, 236, 140), material = Enum.Material.Neon, shadow = false }
local BUD = { color = Color3.fromRGB(255, 190, 220), material = Enum.Material.Neon, shadow = false }

local TALL, WIDE = 2.5, 1.25
local STRIDE = 1.2
local LEGS = 3

local STEPS = {} :: { any }
for index = 1, LEGS do
	local angle = PI + (index - 2) * 2 * PI / 3
	STEPS[index] = { foot = V(math.sin(angle), 0, math.cos(angle)) * 0.62, phase = index / LEGS }
end

local Kaktus = { scale = 1.3, turnSpeed = 3 }

-- kolom bersirip: empat papan bersilang jadi delapan rusuk
local function column(add: any, at: CFrame, tall: number, wide: number)
	for turn = 0, 3 do
		local style = if turn % 2 == 0 then GREEN else GREEN_DARK
		local across = at * CFrame.Angles(0, turn * PI / 4, 0)
		add("Part", V(wide, tall, wide * 0.2), across * CFrame.new(0, tall / 2, 0), style)
		add("Part", V(wide * 0.72, wide * 0.22, wide * 0.19), across * CFrame.new(0, tall + wide * 0.1, 0), style)
		add("Part", V(wide * 0.4, wide * 0.16, wide * 0.18), across * CFrame.new(0, tall + wide * 0.27, 0), GREEN_LIGHT)
	end
end

function Kaktus.build(size: number?): any
	local rig = Rig.new("KaktusKecil", Kaktus.scale * (size or 1))
	local body = rig:bone("Badan")
	column(body, CFrame.new(0, 0, 0), TALL, WIDE)
	for index = 0, 13 do
		-- duri di punggung rusuk
		local angle = (index * 3 % 8) * PI / 4 + PI / 2
		local y = 0.35 + index * 0.15
		local out = V(math.sin(angle), 0, math.cos(angle))
		Shapes.rod(body, out * WIDE * 0.48 + V(0, y, 0), out * WIDE * 0.7 + V(0, y + 0.1, 0), 0.05, THORN)
	end
	local flower = rig:bone("Bunga")
	for ring = 0, 1 do
		for index = 0, 5 do
			local turn = CFrame.Angles(0, (index + ring * 0.5) * PI / 3, 0)
			local at = turn * CFrame.new(0, 0, 0.1 + ring * 0.08) * CFrame.Angles(0.55 + ring * 0.6, 0, 0)
			local tip = at * V(0, 0.62, 0)
			Shapes.triangle(
				flower,
				at * V(-0.12, 0.05, 0),
				at * V(0.12, 0.05, 0),
				tip,
				0.06,
				if ring == 0 then PINK_LIGHT else PINK
			)
		end
	end
	local eyes = rig:bone("Mata")
	for _, side in { 1, -1 } do
		Shapes.leaf(eyes, CFrame.new(side * 0.27, -0.18, 0) * CFrame.Angles(0, PI, 0), 0.36, 0.22, 0.5, 0, 0.08, EYE)
	end
	for _, side in { 1, -1 } do
		local arm = rig:bone(if side > 0 then "LenganKanan" else "LenganKiri")
		Shapes.rod(arm, V(0, 0, 0), V(side * 0.55, 0.05, 0), 0.4, GREEN)
		local at = CFrame.new(side * 0.58, -0.1, 0)
		for turn = 0, 1 do
			arm(
				"Part",
				V(0.52, 0.95, 0.2),
				at * CFrame.Angles(0, turn * PI / 2, 0) * CFrame.new(0, 0.47, 0),
				if turn == 0 then GREEN else GREEN_DARK
			)
			arm("Part", V(0.32, 0.16, 0.19), at * CFrame.Angles(0, turn * PI / 2, 0) * CFrame.new(0, 1, 0), GREEN_LIGHT)
		end
		Shapes.gem(arm, at * CFrame.new(0, 1.2, 0), 0.28, 0.18, BUD)
	end
	for index = 1, LEGS do
		Shapes.taper(rig:bone("Paha" .. index), V(0, 0, 0), V(0, 0.95, 0), 0.12, 0.4, 0.3, GREEN_DARK)
	end
	return rig
end

function Kaktus.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	Gerak.blend(state, plan, sample, now, deltaTime)
	-- `still` 1 = duduk, mata tertutup
	state:approach("still", if plan.mode == "membeku" or plan.mode == "tidur" then 1 else 0, 2.6, deltaTime)
end

function Kaktus.pose(_rig: any, state: any, time: number): any
	local seed, walk = state.seed * 1.8, state.walk
	local still = Gerak.ease(state.still)
	local steps, phase = Gerak.plant(state, STEPS, STRIDE, 0.2, time)
	local sway = math.sin(phase * 2 * PI)
	local alive = 1 - still
	local pose = {}
	local body = CFrame.new(
		sway * 0.05 * walk,
		0.72 * alive + (math.abs(sway) * 0.08 * walk + math.sin(time * 2 + seed) * 0.02) * alive - 0.04 * still,
		0
	) * CFrame.Angles(-0.05 * walk, sway * 0.12 * walk, sway * 0.1 * walk + math.sin(time * 1.1 + seed) * 0.03 * alive)
	pose.Badan = body
	pose.Bunga = body
		* CFrame.new(0, TALL + WIDE * 0.36, 0)
		* CFrame.Angles(math.sin(time * 1.4 + seed) * 0.05, 0, sway * 0.12 * walk)
	-- mata masuk ke dalam badan saat pura-pura jadi tanaman; berkedip sesekali
	local blink = if (time + seed) % 3.7 < 0.14 then 1 else 0
	pose.Mata = body
		* CFrame.new(0, 1.85, -0.66 + 0.42 * math.max(still, blink))
		* CFrame.Angles(0, state.gaze * 0.08, 0)
	for _, side in { 1, -1 } do
		local swing = sway * 0.3 * walk * side + math.sin(time * 1.7 + seed + side) * 0.08 * alive
		pose[if side > 0 then "LenganKanan" else "LenganKiri"] = body
			* CFrame.new(side * 0.52, if side > 0 then 1.25 else 0.95, 0)
			* CFrame.Angles(swing, 0, side * (0.1 * alive + 0.06 * math.sin(time * 2.1 + side) * alive))
	end
	for index = 1, LEGS do
		local angle = PI + (index - 2) * 2 * PI / 3
		local out = V(math.sin(angle), 0, math.cos(angle))
		local foot = steps[index].spot:Lerp(V(0, 0.15, 0) + out * 0.2, still)
		local hip = body * (out * 0.3 + V(0, 0.25 + 0.7 * still, 0))
		pose["Paha" .. index] = Shapes.frame(foot, hip - foot, out)
	end
	return pose
end

return Kaktus

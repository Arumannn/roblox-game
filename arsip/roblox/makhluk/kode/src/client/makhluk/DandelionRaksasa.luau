--!strict
-- Dandelion raksasa: bergoyang pelan. Kalau pemain mendekat, beberapa bijinya lepas dan melayang pergi.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new
local UP = V(0, 1, 0)

local STEM = { color = Color3.fromRGB(126, 164, 88) }
local STEM_LIGHT = { color = Color3.fromRGB(150, 186, 104) }
local LEAF = { color = Color3.fromRGB(74, 130, 66) }
local LEAF_LIGHT = { color = Color3.fromRGB(104, 158, 78) }
local CORE = {
	color = Color3.fromRGB(255, 216, 120),
	day = Color3.fromRGB(240, 206, 120),
	material = Enum.Material.Neon,
	shadow = false,
}
local DOWN = { color = Color3.fromRGB(240, 236, 252), shadow = false }
local DOWN_BLUE = {
	color = Color3.fromRGB(170, 176, 255),
	day = Color3.fromRGB(208, 208, 242),
	material = Enum.Material.Neon,
	shadow = false,
}
local SEED = { color = Color3.fromRGB(176, 84, 52) }

local STALK = { V(0, 0, 0), V(0.05, 2.2, 0.1), V(0.12, 4.4, 0.05), V(0.1, 6.4, -0.1), V(0, 8, -0.3) }
local FLOWERS = 40 -- titik di bola bunga
local LOOSE = { 5, 12, 18, 23, 30, 9 } -- yang bisa lepas
local RADIUS = 2.1

local Dandelion = { scale = 1.15, turnSpeed = 1 }

-- arah titik ke-i yang tersebar rata di bola
local function direction(index: number): Vector3
	local y = 1 - (index - 0.5) / FLOWERS * 1.86
	local around = index * PI * (3 - math.sqrt(5))
	local wide = math.sqrt(math.max(0, 1 - y * y))
	return V(math.cos(around) * wide, y, math.sin(around) * wide)
end

-- tangkai halus dengan payung bulu di ujungnya; titik nol di pangkal tangkai
local function flower(add: any, long: number, open: number, style: any, other: any)
	Shapes.rod(add, V(0, 0, 0), V(0, long, 0), 0.05, style)
	for petal = 0, 4 do
		local turn = CFrame.Angles(0, petal / 5 * 2 * PI, 0)
		local base = V(0, long - 0.12, 0)
		local out = turn * V(0.6 * open, 0.4, 0)
		local wide = turn * V(0, 0, 0.26 * open)
		Shapes.triangle(add, base + out, base, base + out + wide, 0.04, if petal % 2 == 0 then style else other)
	end
end

function Dandelion.build(size: number?): any
	local rig = Rig.new("DandelionRaksasa", Dandelion.scale * (size or 1))
	local base = rig:bone("Badan")
	Shapes.ellipsoid(base, V(0, 0.05, 0), V(1.1, 0.7, 1.1), LEAF)
	for index = 0, 9 do
		local inner = index % 2 == 0
		local angle = index / 10 * 2 * PI
		local out = V(math.sin(angle), if inner then 0.55 else 0.16, math.cos(angle))
		local at = Shapes.frame(V(math.sin(angle), 0.3, math.cos(angle)) * 0.4 + V(0, 0.08, 0), out, UP)
		Shapes.leaf(base, at, if inner then 1.9 else 2.7, 0.8, 0.55, 0.3, 0.07, if inner then LEAF_LIGHT else LEAF)
	end
	for index = 1, #STALK - 1 do
		local long = (STALK[index + 1] - STALK[index]).Magnitude
		local wide = 0.44 - index * 0.05
		local stalk = rig:bone("Tangkai" .. index)
		for turn = 0, 2 do
			stalk(
				"Part",
				V(wide, long + 0.12, wide * 0.577),
				CFrame.new(0, long / 2, 0) * CFrame.Angles(0, turn * PI / 3, 0),
				if turn == 1 then STEM_LIGHT else STEM
			)
		end
	end
	local head = rig:bone("Bunga")
	Shapes.ellipsoid(head, V(0, 0, 0), V(0.95, 0.95, 0.95), CORE)
	for index = 1, FLOWERS do
		local loose = table.find(LOOSE, index)
		if loose then
			local seed = rig:bone("Biji" .. loose)
			flower(seed, RADIUS - 0.62, 0.75, DOWN, DOWN_BLUE)
			Shapes.gem(seed, CFrame.new(0, 0.05, 0), 0.34, 0.16, SEED)
		else
			local at = Shapes.frame(direction(index) * 0.42, direction(index), V(0.3, 1, 0.2))
			flower(function(class: any, size: any, cframe: any, style: any)
				return head(class, size, at * cframe, style)
			end, RADIUS - 0.42, 1, if index % 3 == 0 then DOWN_BLUE else DOWN, DOWN)
		end
	end
	return rig
end

function Dandelion.blend(state: any, plan: any, _sample: any, _now: number, deltaTime: number)
	-- `lepas` = detik sejak biji mulai terbang; tumbuh lagi setelah semuanya jauh dan pemain pergi
	if state.lepas > 0 or plan.mode == "lepas" then
		state.lepas += deltaTime
		if state.lepas > 14 and plan.mode ~= "lepas" then
			state.lepas = 0
		end
	end
	state:approach("sway", if plan.mode == "lepas" then 1 else 0, 0.8, deltaTime)
end

function Dandelion.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 2.3
	local pose = {}
	pose.Badan = CFrame.new()
	local wind = 1 + state.sway * 1.2
	local joint = CFrame.new()
	for index = 1, #STALK - 1 do
		local along = STALK[index + 1] - STALK[index]
		joint *= CFrame.Angles(
			math.sin(time * 0.9 + seed - index * 0.35) * 0.018 * wind,
			0,
			math.sin(time * 0.7 + seed - index * 0.3) * 0.024 * wind
		)
		pose["Tangkai" .. index] = joint * Shapes.frame(Vector3.zero, along, V(0, 0, 1))
		joint *= CFrame.new(along)
	end
	local head = joint * CFrame.new(0, 0.35, 0) * CFrame.Angles(math.sin(time * 1.1 + seed) * 0.03 * wind, 0, 0)
	pose.Bunga = head
	for index, slot in LOOSE do
		local out = direction(slot)
		local home = head * Shapes.frame(out * 0.62, out, V(0.3, 1, 0.2))
		local flight = state.lepas - 0.25 - index * 0.55
		if flight <= 0 then
			pose["Biji" .. index] = home
		elseif flight > 11 then
			pose["Biji" .. index] = Rig.HIDDEN
		else
			-- keluar lurus dari bola dulu, lalu tegak dan terbawa angin sambil naik
			local leave = Gerak.ease(flight / 1.4)
			local drift = math.max(0, flight - 0.9)
			local from = head * (out * (0.62 + 2.6 * leave))
			local at = from
				+ V(
					drift * 1.5 + math.sin(flight * 0.9 + index) * 0.5 * leave,
					1.7 * (1 - math.exp(-drift * 0.6)) + math.sin(flight * 1.7 + index) * 0.25 * leave,
					-drift * (0.4 + index * 0.18)
				)
			local upright = CFrame.new(at)
				* CFrame.Angles(
					math.sin(flight * 1.3 + index) * 0.22,
					flight * 0.5,
					math.cos(flight * 1.1 + index) * 0.22
				)
			pose["Biji" .. index] = (home.Rotation + at):Lerp(upright, Gerak.ease((flight - 0.9) / 1.6))
		end
	end
	return pose
end

return Dandelion

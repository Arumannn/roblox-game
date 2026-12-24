--!strict
-- Ngengat raksasa: badan agak tegak, empat sayap lebar yang mengepak pelan. Sayap belakang tertinggal sedikit.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any
local Rig = require(script.Parent.Rig) :: any
local Gerak = require(script.Parent.Gerak) :: any

local PI, V = math.pi, Vector3.new

local PALE = { color = Color3.fromRGB(204, 224, 232) }
local PALE_BLUE = { color = Color3.fromRGB(160, 186, 214) }
local VEIN = { color = Color3.fromRGB(150, 176, 130), shadow = false }
local GLOW = { color = Color3.fromRGB(130, 250, 240), material = Enum.Material.Neon, shadow = false }
local INNER = { { color = Color3.fromRGB(40, 118, 156) }, { color = Color3.fromRGB(48, 96, 164) } }
local OUTER = { { color = Color3.fromRGB(64, 62, 160) }, { color = Color3.fromRGB(116, 84, 206) } }
local EDGE = { color = Color3.fromRGB(26, 32, 86) }

-- ujung tiap tulang sayap di bidang sayap: { sudut dari samping, panjang }
local FORE = { { 58, 5.6 }, { 42, 6.3 }, { 22, 5.6 }, { 2, 4.6 } }
local HIND = { { -8, 4.4 }, { -32, 4.6 }, { -54, 4.6 }, { -74, 6.4 } }

local Ngengat = { scale = 1, turnSpeed = 1.2 }

local function point(bone: { number }, reach: number, side: number): Vector3
	local angle = math.rad(bone[1])
	return V(side * math.cos(angle) * bone[2] * reach, 0, -math.sin(angle) * bone[2] * reach)
end

local function wing(add: any, bones: { { number } }, side: number, mark: number)
	local up = V(0, 1, 0)
	for index = 1, #bones - 1 do
		local a, b = bones[index], bones[index + 1]
		local shade = index % 2 + 1
		Shapes.triangle(add, V(0, 0, 0), point(a, 0.55, side), point(b, 0.55, side), 0.06, INNER[shade], up)
		Shapes.quad(
			add,
			point(a, 0.55, side),
			point(b, 0.55, side),
			point(b, 0.84, side),
			point(a, 0.84, side),
			0.06,
			OUTER[shade],
			up
		)
		Shapes.quad(
			add,
			point(a, 0.84, side),
			point(b, 0.84, side),
			point(b, 1, side),
			point(a, 1, side),
			0.06,
			EDGE,
			up
		)
	end
	for index, bone in bones do
		-- tulang dan permata tembus ke dua sisi, jadi terlihat juga dari bawah
		Shapes.rod(add, V(0, -0.03, 0), point(bone, 1, side) + V(0, -0.03, 0), if index == 1 then 0.14 else 0.1, VEIN)
		Shapes.ellipsoid(add, point(bone, 0.98, side) + V(0, 0.04, 0), V(0.16, 0.16, 0.16), GLOW)
	end
	local spot = (point(bones[mark], 0.66, side) + point(bones[mark + 1], 0.66, side)) / 2
	local gem = Shapes.frame(spot + V(0, 0.03, 0), spot, up) * CFrame.new(0, -0.35, 0)
	Shapes.leaf(add, gem, 0.8, 0.46, 0.5, 0, 0.12, GLOW)
end

function Ngengat.build(size: number?): any
	local rig = Rig.new("NgengatRaksasa", Ngengat.scale * (size or 1))
	local body = rig:bone("Badan")
	Shapes.ellipsoid(body, V(0, 0, -0.2), V(0.95, 0.9, 1.5), PALE)
	-- kerah bulu
	for index = 0, 6 do
		local angle = index / 7 * 2 * PI
		local out = V(math.sin(angle), math.cos(angle), 0)
		local across = V(math.cos(angle), -math.sin(angle), 0) * 0.2
		local base = out * 0.44 + V(0, 0, -0.62)
		Shapes.triangle(
			body,
			base + across,
			base - across,
			out * 0.6 + V(0, 0, 0.2),
			0.05,
			if index % 2 == 0 then PALE else PALE_BLUE,
			out
		)
	end
	local head = rig:bone("Kepala")
	Shapes.ellipsoid(head, V(0, 0, -0.28), V(0.62, 0.56, 0.62), PALE_BLUE)
	for _, side in { 1, -1 } do
		Shapes.ellipsoid(head, V(side * 0.24, 0.02, -0.4), V(0.26, 0.32, 0.3), GLOW)
		local feeler = rig:bone(if side > 0 then "SungutKanan" else "SungutKiri")
		local path = { V(0, 0, 0), V(side * 0.3, 0.3, -0.85), V(side * 0.62, 0.5, -1.6), V(side * 1.05, 0.55, -2.2) }
		for index = 1, 3 do
			Shapes.rod(feeler, path[index], path[index + 1], 0.09 - index * 0.015, VEIN)
			-- sisir sungut
			for tooth = 0, 2 do
				local at = path[index]:Lerp(path[index + 1], (tooth + 0.5) / 3)
				local along = (path[index + 1] - path[index]).Unit
				local across = along:Cross(V(0, 1, 0)).Unit * ({ 0.16, 0.34, 0.3 })[index]
				Shapes.rod(feeler, at - across + along * 0.16, at + across + along * 0.16, 0.05, PALE_BLUE)
			end
		end
	end
	for index = 1, 3 do
		local part = rig:bone("Perut" .. index)
		Shapes.ellipsoid(
			part,
			V(0, 0, 0.42),
			V(0.74 - index * 0.13, 0.7 - index * 0.13, 1.1),
			if index % 2 == 0 then PALE_BLUE else INNER[2]
		)
	end
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		wing(rig:bone("SayapDepan" .. name), FORE, side, 2)
		wing(rig:bone("SayapBelakang" .. name), HIND, side, 2)
	end
	rig:light("Badan", GLOW.color, 14, 1.2)
	return rig
end

function Ngengat.blend(state: any, _plan: any, _sample: any, _now: number, deltaTime: number)
	state.wingClock += deltaTime * 0.62
end

function Ngengat.pose(_rig: any, state: any, time: number): any
	local seed = state.seed * 1.3
	local flap = state.wingClock * 2 * PI
	local pose = {}
	-- badan naik saat sayap turun
	local rise = -math.sin(flap - 0.5) * 0.75 + math.sin(time * 0.5 + seed) * 0.5
	local body = CFrame.new(math.sin(time * 0.37 + seed) * 0.6, rise, 0)
		* CFrame.Angles(0.62 + math.sin(flap) * 0.07, 0, -math.clamp(state.turning, -1, 1) * 0.35)
	pose.Badan = body
	pose.Kepala = body * CFrame.new(0, 0.02, -0.86) * CFrame.Angles(-0.35 + math.sin(time * 0.8 + seed) * 0.06, 0, 0)
	for _, side in { 1, -1 } do
		local name = if side > 0 then "Kanan" else "Kiri"
		pose["Sungut" .. name] = pose.Kepala
			* CFrame.new(side * 0.17, 0.18, -0.48)
			* CFrame.Angles(0.5 + math.sin(flap - 1.2) * 0.12, 0, side * math.sin(time * 1.1 + side) * 0.05)
		local root = body * CFrame.new(side * 0.34, 0.24, -0.25)
		local swing = 0.3 + math.sin(flap) * 0.62
		local late = 0.26 + math.sin(flap - 0.55) * 0.55
		pose["SayapDepan" .. name] = root
			* CFrame.Angles(0, 0, side * swing)
			* CFrame.Angles(math.cos(flap) * 0.12, 0, 0)
		pose["SayapBelakang" .. name] = root
			* CFrame.new(0, -0.14, 0.3)
			* CFrame.Angles(0, 0, side * late)
			* CFrame.Angles(math.cos(flap - 0.55) * 0.1 - 0.05, 0, 0)
	end
	local joint = body * CFrame.new(0, -0.05, 0.38)
	for index = 1, 3 do
		joint *= CFrame.Angles(-0.12 - math.sin(flap - 0.6 - index * 0.5) * 0.09, 0, 0)
		pose["Perut" .. index] = joint
		joint *= CFrame.new(0, 0, 0.68)
	end
	return pose
end

return Ngengat

--!strict
-- Tempat uji di sekeliling spawn, satu lingkaran untuk tiap dunia. Gunung tidak disentuh.
local Makhluk = game:GetService("ReplicatedStorage").Makhluk
local Shapes = require(Makhluk.Shapes)
local newPart = require(Makhluk.Instances)

local BARK = { color = Color3.fromRGB(78, 68, 104) }
local BARK_DARK = { color = Color3.fromRGB(58, 52, 84) }
local LEAF = { color = Color3.fromRGB(38, 122, 100) }
local LEAF_LIGHT = { color = Color3.fromRGB(66, 158, 116) }
local SHELF = { color = Color3.fromRGB(150, 100, 220) }
local ROCK = { color = Color3.fromRGB(168, 96, 66) }
local ROCK_LIGHT = { color = Color3.fromRGB(204, 132, 86) }

local DARK_ROCK = { color = Color3.fromRGB(62, 74, 108) }
local ICE = { color = Color3.fromRGB(150, 206, 240) }
local ICE_LIGHT = { color = Color3.fromRGB(196, 230, 250) }
local SEA_ROCK = { color = Color3.fromRGB(58, 92, 122) }
local CORAL = { color = Color3.fromRGB(222, 92, 84) }
local KELP = { color = Color3.fromRGB(58, 138, 104) }
local CLOUD = { color = Color3.fromRGB(246, 244, 255) }

local TREE_RADIUS = 2.5 -- sampai ujung akar

local Habitat = {}
Habitat.places = {} :: { [string]: any }

Habitat.places.hutan = {
	zone = { x = 50, z = -24, radius = 22 },
	ground = 0,
	trees = {
		{ x = 40, z = -30, radius = TREE_RADIUS },
		{ x = 47, z = -14, radius = TREE_RADIUS },
		{ x = 53, z = -36, radius = TREE_RADIUS },
		{ x = 56, z = -23, radius = TREE_RADIUS },
		{ x = 62, z = -11, radius = TREE_RADIUS },
		{ x = 66, z = -31, radius = TREE_RADIUS },
	},
	-- tonggak untuk burung hantu
	perches = {
		{ x = 48, z = -25, height = 5 },
		{ x = 38, z = -20, height = 4 },
		{ x = 54, z = -7, height = 5.6 },
		{ x = 66, z = -21, height = 4.4 },
		{ x = 60, z = -30, height = 6 },
	},
	homes = {
		TunasKecil = { { x = 42, z = -23 }, { x = 51, z = -28 }, { x = 57, z = -16 } },
		KatakJamur = { { x = 48, z = -19.5 }, { x = 61, z = -25 } },
		BurungHantu = { { x = 48, z = -25 } },
		NgengatRaksasa = { { x = 52, z = -28 } },
	},
}

local PERCH_RADIUS = 0.7
local PERCH_ROOM = 1.5 -- jarak lewat, supaya tidak menyenggol burung yang bertengger
for _, perch in Habitat.places.hutan.perches do
	-- makhluk darat memutari tonggak seperti memutari pohon
	table.insert(Habitat.places.hutan.trees, { x = perch.x, z = perch.z, radius = PERCH_ROOM, post = perch.height })
end

Habitat.places.laut = {
	zone = { x = 0, z = 86, radius = 27 },
	ground = 0.05,
	trees = {
		{ x = -8, z = 72, radius = 1.8, flower = true },
		{ x = -13, z = 77, radius = 1.8, flower = true },
		{ x = 12, z = 98, radius = 1.8, flower = true },
	},
	homes = {
		Anemon = { { x = -8, z = 72 }, { x = -13, z = 77, size = 0.7 }, { x = 12, z = 98 } },
		Gurita = { { x = 8, z = 78 } },
		IkanLentera = { { x = -6, z = 92 }, { x = 16, z = 86, size = 0.7 } },
		PariManta = { { x = -4, z = 86 }, { x = 6, z = 91, size = 0.6 } },
	},
}

Habitat.places.gurun = {
	zone = { x = -56, z = -21, radius = 26 },
	ground = 0.05,
	trees = {},
	homes = {
		KumbangEmas = { { x = -44, z = -14 }, { x = -70, z = -34 } },
		KadalPasir = { { x = -56, z = -26 }, { x = -72, z = -14 } },
		KaktusKecil = { { x = -50, z = -4 }, { x = -56, z = -36, size = 0.8 }, { x = -63, z = -8, size = 0.7 } },
		RubahTelinga = { { x = -62, z = -20 } },
	},
}

Habitat.places.langit = {
	zone = { x = 60, z = 54, radius = 28 },
	ground = 0.05,
	trees = { { x = 52, z = 46, radius = 1.2, flower = true }, { x = 72, z = 66, radius = 1.2, flower = true } },
	homes = {
		DandelionRaksasa = { { x = 52, z = 46 }, { x = 72, z = 66 } },
		KelinciBersayap = { { x = 62, z = 44 }, { x = 56, z = 64 } },
		BurungLayang = { { x = 58, z = 50 }, { x = 65, z = 55 }, { x = 51, z = 55 } },
		NagaAwan = { { x = 64, z = 60 } },
	},
}

Habitat.places.es = {
	zone = { x = -62, z = 58, radius = 32 },
	ground = 0.05,
	trees = {
		{ x = -48, z = 40, radius = 1.3, flower = true },
		{ x = -52.5, z = 42, radius = 1.3, flower = true },
		{ x = -49, z = 45, radius = 1.3, flower = true },
	},
	homes = {
		BungaEs = { { x = -48, z = 40 }, { x = -52.5, z = 42, size = 0.72 }, { x = -49, z = 45, size = 0.6 } },
		BeruangKutub = { { x = -78, z = 50 } },
		Mamut = { { x = -55, z = 76 }, { x = -77, z = 68 } },
		Penguin = { { x = -60, z = 48 }, { x = -64, z = 45 }, { x = -61.5, z = 44, size = 0.6 } },
	},
}

local function collector(parent: Instance, base: CFrame, solid: boolean): Shapes.Add
	return function(class, size, cframe, style)
		local part = newPart(class, size, base * cframe, style)
		part.Anchored = true
		part.CanCollide = solid
		part.CanQuery = solid
		part.Parent = parent
	end
end

local function hexagon(add: Shapes.Add, at: CFrame, radius: number, height: number, style: Shapes.Style)
	for turn = 0, 2 do
		add(
			"Part",
			Vector3.new(radius, height, radius * math.sqrt(3)),
			at * CFrame.Angles(0, turn * math.pi / 3, 0) * CFrame.new(0, height / 2, 0),
			style
		)
	end
end

local function buildTree(parent: Instance, tree: any, random: Random)
	local base = CFrame.new(tree.x, 0, tree.z) * CFrame.Angles(0, random:NextNumber(0, 6), 0)
	local solid, soft = collector(parent, base, true), collector(parent, base, false)
	hexagon(solid, CFrame.new(0, -0.5, 0), 1.25, 8.5, BARK)
	local bend = CFrame.new(0, 7.6, 0) * CFrame.Angles(math.rad(random:NextNumber(4, 7)), 0, 0)
	hexagon(solid, bend, 0.95, 10.5, BARK_DARK)
	-- akar penopang: segitiga tegak di sekeliling batang
	for index = 0, 4 do
		local turn = CFrame.Angles(0, index / 5 * 2 * math.pi, 0)
		local height, reach = random:NextNumber(3.4, 5), TREE_RADIUS - 1
		solid(
			"WedgePart",
			Vector3.new(0.7, height, reach),
			turn * CFrame.new(0, height / 2 - 0.3, -1 - reach / 2),
			BARK_DARK
		)
	end
	-- jamur rak
	for index = 1, 3 do
		local turn = CFrame.Angles(0, random:NextNumber(0, 6), 0) * CFrame.new(0, 2.6 + index * 1.2, -1)
		Shapes.leaf(soft, turn * CFrame.Angles(math.rad(-90), 0, 0), 1, 1.2, 0.45, 0.2, 0.15, SHELF)
	end
	-- tajuk: lempeng daun bertingkat, makin ke atas makin kecil
	for layer = 0, 2 do
		local count = 6
		for index = 0, count - 1 do
			local angle = (index + layer * 0.5) / count * 2 * math.pi
			local outward = Vector3.new(math.sin(angle), 0, -math.cos(angle))
			local lift = -0.12 + layer * 0.22
			local direction = outward + Vector3.new(0, lift, 0)
			local at = Shapes.frame(Vector3.new(0, 13.9 + layer * 1.9, 0) + outward * 0.5, direction, Vector3.yAxis)
			local length = 7 - layer * 1.5
			Shapes.leaf(
				soft,
				bend * CFrame.new(0, -7.6, 0) * at,
				length,
				length * 0.62,
				0.5,
				0.28,
				0.16,
				if layer == 1 then LEAF_LIGHT else LEAF
			)
		end
	end
end

local function buildPost(parent: Instance, post: any)
	local solid = collector(parent, CFrame.new(post.x, 0, post.z), true)
	hexagon(solid, CFrame.new(0, -0.5, 0), 0.45, post.post, BARK)
	hexagon(solid, CFrame.new(0, post.post - 0.5, 0), PERCH_RADIUS, 0.5, BARK_DARK)
end

local function buildRocks(parent: Instance, x: number, z: number, random: Random)
	local add = collector(parent, CFrame.new(x, -0.4, z), true)
	for index = 1, 4 do
		local height, width = random:NextNumber(1.5, 5), random:NextNumber(0.9, 1.6)
		local at = CFrame.Angles(0, index * 1.7, 0) * CFrame.new(0, 0, -1) * CFrame.Angles(math.rad(-12), 0, 0)
		local style = if index % 2 == 0 then ROCK else ROCK_LIGHT
		add("Part", Vector3.new(width, height, width), at * CFrame.new(0, height / 2, 0), style)
		add("WedgePart", Vector3.new(width, width * 1.3, width), at * CFrame.new(0, height + width * 0.65, 0), style)
	end
end

local function buildGround(parent: Instance, place: any, color: Color3, material: Enum.Material)
	local zone = place.zone
	local disk = newPart(
		"Part",
		Vector3.new(1, zone.radius * 2 + 8, zone.radius * 2 + 8),
		CFrame.new(zone.x, place.ground - 0.5, zone.z) * CFrame.Angles(0, 0, math.rad(90)),
		{ color = color, material = material }
	) :: Part
	disk.Shape = Enum.PartType.Cylinder
	disk.Anchored = true
	disk.CanCollide = true
	disk.CanQuery = true
	disk.Parent = parent
end

function Habitat.build(): Instance
	local folder = Instance.new("Folder")
	folder.Name = "HabitatUji"
	local random = Random.new(7)
	for _, tree in Habitat.places.hutan.trees do
		if tree.post then
			buildPost(folder, tree)
		else
			buildTree(folder, tree, random)
		end
	end

	local sand = Habitat.places.gurun.zone
	buildGround(folder, Habitat.places.gurun, Color3.fromRGB(214, 150, 92), Enum.Material.Sand)
	buildGround(folder, Habitat.places.langit, Color3.fromRGB(126, 172, 104), Enum.Material.Grass)
	buildGround(folder, Habitat.places.es, Color3.fromRGB(226, 236, 248), Enum.Material.Snow)
	local ice = Habitat.places.es.zone
	for index = 0, 8 do
		-- batu gelap dan kristal es di tepi
		local angle = math.rad(20 + index * 30)
		local add = collector(
			folder,
			CFrame.new(ice.x + math.cos(angle) * (ice.radius + 9), -0.3, ice.z + math.sin(angle) * (ice.radius + 9)),
			true
		)
		if index % 3 == 1 then
			Shapes.taper(add, Vector3.zero, Vector3.new(1, 11, 0), 6, 1.4, 4, DARK_ROCK)
			Shapes.taper(add, Vector3.new(4, 0, 1.5), Vector3.new(5, 6, 1.5), 4, 0.8, 3, DARK_ROCK)
		else
			for shard = 0, 3 do
				local from = Vector3.new(shard * 1.5 - 2.2, 0, shard % 2 * 1.4)
				local lean = Vector3.new((shard - 1.5) * 0.7, random:NextNumber(3, 6.5), 0)
				Shapes.taper(add, from, from + lean, 1.3, 0.12, 0.8, if shard % 2 == 0 then ICE else ICE_LIGHT)
			end
		end
	end
	buildGround(folder, Habitat.places.laut, Color3.fromRGB(108, 158, 164), Enum.Material.Sand)
	local sea = Habitat.places.laut.zone
	for index = 0, 9 do
		-- karang merah, rumput laut, dan batu di tepi
		local angle = math.rad(-60 + index * 33)
		local at = CFrame.new(sea.x + math.cos(angle) * (sea.radius + 6), 0, sea.z + math.sin(angle) * (sea.radius + 6))
		if index % 3 == 0 then
			Shapes.taper(collector(folder, at, true), Vector3.zero, Vector3.new(0.5, 9, 0), 5, 1, 3, SEA_ROCK)
		elseif index % 3 == 1 then
			local add = collector(folder, at, false)
			for branch = 0, 4 do
				local lean = Vector3.new(math.sin(branch * 2.4) * 1.5, 2.6 + branch % 2, math.cos(branch * 2.4) * 1.5)
				Shapes.taper(add, Vector3.zero, lean, 0.5, 0.3, 0.4, CORAL)
				Shapes.taper(add, lean, lean * 1.45 + Vector3.new(0.5, 0, 0), 0.34, 0.1, 0.3, CORAL)
			end
		else
			local add = collector(folder, at, false)
			for blade = 0, 2 do
				for joint = 0, 4 do
					local from =
						Vector3.new(blade * 1.3 + math.sin(joint * 1.2) * 0.4, joint * 1.9, math.cos(blade * 2) * 0.8)
					local to = Vector3.new(
						blade * 1.3 + math.sin(joint * 1.2 + 1.2) * 0.4,
						joint * 1.9 + 1.95,
						math.cos(blade * 2) * 0.8
					)
					Shapes.taper(add, from, to, 0.62 - joint * 0.09, 0.5 - joint * 0.09, 0.12, KELP)
				end
			end
		end
	end
	local sky = Habitat.places.langit.zone
	for index = 0, 8 do
		-- pagar awan di tepi, sisi yang menghadap spawn dibiarkan terbuka
		local angle = math.rad(-75 + index * 30)
		local add = collector(
			folder,
			CFrame.new(sky.x + math.cos(angle) * (sky.radius + 9), 0, sky.z + math.sin(angle) * (sky.radius + 9)),
			false
		)
		for puff = 0, 2 do
			local wide = random:NextNumber(8, 12) - puff * 1.5
			Shapes.ellipsoid(
				add,
				Vector3.new(random:NextNumber(-4, 4), 0.5 + puff * 1.8, random:NextNumber(-4, 4)),
				Vector3.new(wide, wide * 0.55, wide),
				CLOUD
			)
		end
	end
	for index = 0, 4 do
		-- di luar zona terbang, sisi yang menghadap spawn dibiarkan terbuka
		local angle = math.rad(110 + index * 42)
		buildRocks(
			folder,
			sand.x + math.cos(angle) * (sand.radius + 7),
			sand.z + math.sin(angle) * (sand.radius + 7),
			random
		)
	end
	return folder
end

return Habitat

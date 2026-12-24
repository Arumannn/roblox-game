--!strict
-- Server cuma menentukan niat makhluk (mau ke mana, kapan). Tubuh dan geraknya dibuat di HP pemain.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Plan = require(ReplicatedStorage.Makhluk.Plan)
local Habitat = require(script.Habitat)

local THINK_EVERY = 0.1

local groups = {}
for _, entry in require(script.Daftar) do
	local mind = script:FindFirstChild(entry.kind) :: ModuleScript
	local habitat = Habitat.places[entry.place]
	table.insert(groups, {
		kind = entry.kind,
		space = `{entry.place}/{entry.layer}`,
		habitat = habitat,
		mind = require(mind) :: any,
	})
end

Habitat.build().Parent = workspace

local folder = Instance.new("Folder")
folder.Name = "MakhlukHidup"

local creatures = {}

local function publish(creature: any)
	creature.sent = creature.plan
	creature.record:SetAttribute("Rencana", Plan.encode(creature.plan))
end

for _, group in groups do
	for index, home in group.habitat.homes[group.kind] do
		local record = Instance.new("Configuration")
		record.Name = `{group.kind}{index}`
		record:SetAttribute("Jenis", group.kind)
		record:SetAttribute("Tanah", group.habitat.ground)
		record:SetAttribute("Benih", index)
		record:SetAttribute("Ukuran", home.size or 1)
		local creature = {
			record = record,
			group = group,
			index = index,
			home = home,
			random = Random.new(index * 97 + #group.kind),
			plan = nil :: any,
			sent = nil :: any,
		}
		group.mind.start(creature, workspace:GetServerTimeNow(), group.habitat)
		publish(creature)
		record.Parent = folder
		table.insert(creatures, creature)
	end
end
folder.Parent = ReplicatedStorage

local function playerPoints(): { Plan.Point }
	local points = {}
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			table.insert(points, { x = root.Position.X, z = root.Position.Z })
		end
	end
	return points
end

local elapsed = 0
RunService.Heartbeat:Connect(function(deltaTime: number)
	elapsed += deltaTime
	if elapsed < THINK_EVERY then
		return
	end
	elapsed = 0
	local now = workspace:GetServerTimeNow()
	local players = playerPoints()
	for _, creature in creatures do
		-- jalur makhluk lain di tempat yang sama dianggap terpakai, jadi tidak pernah bertabrakan
		local others = {}
		for _, other in creatures do
			-- pengikut barisan sudah menjaga jaraknya sendiri
			local ally = other.offset ~= nil and other.group == creature.group
			if other ~= creature and not ally and other.group.space == creature.group.space then
				table.insert(others, { path = Plan.remainingPath(other.plan, now), radius = other.group.mind.radius })
			end
		end
		creature.group.mind.think(creature, now, creature.group.habitat, players, others)
		if creature.plan ~= creature.sent then
			publish(creature)
		end
	end
end)

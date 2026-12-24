--!strict
-- Membuat tubuh makhluk di HP pemain dan menggerakkannya tiap frame. Yang jauh tidak dibuat sama sekali.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Plan = require(ReplicatedStorage:WaitForChild("Makhluk"):WaitForChild("Plan")) :: any
local SHOW = 130 -- stud dari kamera
local HIDE = 145
local MOST = 12 -- paling banyak tubuh sekaligus, supaya ringan di HP
local GAZE = 26 -- makhluk menoleh ke pemain sedekat ini
local FULL_RATE = 90 -- lebih jauh dari ini cukup digerakkan tiap dua frame
local SMOOTHING = 14 -- makin besar makin cepat mengejar rencana server

local Cahaya = require(script:WaitForChild("Cahaya")) :: any

local living = workspace:FindFirstChild("MakhlukTampil") or Instance.new("Folder")
living.Name = "MakhlukTampil"
living.Parent = workspace

local State = {}
State.__index = function(_, key)
	return State[key] or 0 -- angka yang belum pernah diisi dianggap 0
end

function State.approach(self: any, key: string, target: number, rate: number, deltaTime: number)
	local value = self[key]
	local step = rate * deltaTime
	self[key] = value + math.clamp(target - value, -step, step)
end

local creatures: { [Instance]: any } = {}

local function add(record: Instance)
	local module = script:FindFirstChild(record:GetAttribute("Jenis") :: string)
	if not module or creatures[record] then
		return
	end
	local creature = {
		name = record.Name,
		kind = require(module) :: any,
		ground = record:GetAttribute("Tanah"),
		seed = record:GetAttribute("Benih"),
		size = record:GetAttribute("Ukuran") or 1,
		plan = nil :: any,
		rig = nil :: any,
		state = nil :: any,
	}
	local function read()
		creature.plan = Plan.decode(record:GetAttribute("Rencana"))
	end
	read()
	record:GetAttributeChangedSignal("Rencana"):Connect(read)
	creatures[record] = creature
end

local function remove(record: Instance)
	local creature = creatures[record]
	if creature and creature.rig then
		creature.rig.model:Destroy()
	end
	creatures[record] = nil
end

local function newState(creature: any, sample: any): any
	return setmetatable({
		seed = creature.seed,
		position = Vector3.new(sample.x, creature.ground + sample.height, sample.z),
		heading = creature.seed * 2,
		scale = creature.rig.scale,
	}, State)
end

local function update(creature: any, now: number, deltaTime: number)
	local state, kind = creature.state, creature.kind
	local sample = Plan.sample(creature.plan, now)

	-- mengejar titik rencana dengan halus, jadi ganti rencana tidak membuatnya meloncat
	local goal = Vector3.new(sample.x, creature.ground + sample.height, sample.z)
	local before = state.position
	state.position = before:Lerp(goal, 1 - math.exp(-SMOOTHING * deltaTime))
	local moved = state.position - before
	state.distance += Vector3.new(moved.X, 0, moved.Z).Magnitude / creature.size

	local turned = 0
	if (sample.moving or now < creature.plan.start) and (sample.dirX ~= 0 or sample.dirZ ~= 0) then
		local wanted = math.atan2(-sample.dirX, -sample.dirZ)
		local difference = (wanted - state.heading + math.pi) % (2 * math.pi) - math.pi
		turned = difference * (1 - math.exp(-kind.turnSpeed * deltaTime))
		if kind.turnMost then
			turned = math.clamp(turned, -kind.turnMost * deltaTime, kind.turnMost * deltaTime)
		end
		state.heading += turned
	end
	local turning = if deltaTime > 0 then turned / deltaTime else 0
	state.turning += (turning - state.turning) * (1 - math.exp(-5 * deltaTime))

	-- arah kepala ke pemain, -1..1, dan seberapa ia memperhatikan
	local gaze, watch = 0, 0
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and (root.Position - state.position).Magnitude < GAZE then
		local toward = root.Position - state.position
		local angle = (math.atan2(-toward.X, -toward.Z) - state.heading + math.pi) % (2 * math.pi) - math.pi
		if math.abs(angle) < 2.2 then
			gaze, watch = math.clamp(angle, -1, 1), 1
		end
	end
	state:approach("gaze", gaze, 2.5, deltaTime)
	state:approach("watch", watch, 2.5, deltaTime)

	kind.blend(state, creature.plan, sample, now, deltaTime)
	local base = CFrame.new(state.position) * CFrame.Angles(0, state.heading, 0)
	creature.rig:pose(base, kind.pose(creature.rig, state, now % 3600))
end

local frame = 0
RunService.PreRender:Connect(function(deltaTime: number)
	frame += 1
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = workspace:GetServerTimeNow()
	local eye = camera.CFrame.Position
	local night = Cahaya.level()
	local near = {}
	for _, creature in creatures do
		local sample = Plan.sample(creature.plan, now)
		creature.sample = sample
		creature.away = (Vector3.new(sample.x, creature.ground, sample.z) - eye).Magnitude
		if creature.away < (if creature.rig then HIDE else SHOW) then
			table.insert(near, creature)
		elseif creature.rig then
			creature.rig.model:Destroy()
			creature.rig = nil
		end
	end
	if #near > MOST then
		-- yang sudah tampil sedikit diutamakan, supaya tidak hilang timbul
		table.sort(near, function(a, b)
			return a.away - (if a.rig then 8 else 0) < b.away - (if b.rig then 8 else 0)
		end)
	end
	for rank, creature in near do
		if rank > MOST then
			if creature.rig then
				creature.rig.model:Destroy()
				creature.rig = nil
			end
		elseif not creature.rig then
			creature.rig = creature.kind.build(creature.size)
			creature.rig.model.Name = creature.name
			creature.state = newState(creature, creature.sample)
			creature.pending = 0
			-- masuk ke dunia dulu: las baru menarik part lain setelah modelnya ada di workspace
			creature.rig.model.Parent = living
			Cahaya.apply(creature.rig, night)
			update(creature, now, 0)
		else
			creature.pending += deltaTime
			if creature.away < FULL_RATE or (frame + creature.seed) % 2 == 0 then
				update(creature, now, creature.pending)
				creature.pending = 0
			end
			Cahaya.apply(creature.rig, night)
		end
	end
end)

local folder = ReplicatedStorage:WaitForChild("MakhlukHidup")
folder.ChildAdded:Connect(add)
folder.ChildRemoved:Connect(remove)
for _, record in folder:GetChildren() do
	add(record)
end

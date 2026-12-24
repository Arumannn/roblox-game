-- lune run tests/run <file.rbxl> [server|client|tubuh] [tempat atau jenis]   (buat filenya dulu dengan `rojo build`)
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local Clip = require("./clip")
local Pose = require("./pose")
local tembus = require("./tembus")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local place, only = process.args[1] or "game.rbxl", process.args[2]
local failures = 0

local function check(name, ok, detail)
	if not ok then
		failures += 1
	end
	print(`{if ok then "LULUS" else "GAGAL"}  {name}{if detail then "  (" .. detail .. ")" else ""}`)
end

local function round(value)
	return string.format("%.2f", value)
end

local function start(seed, withClient)
	local h = Harness.new(place, seed)
	h.look(CFrame.new(0, 12, -12))
	h.run(h.game:GetService("ServerScriptService").Makhluk)
	if withClient then
		h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
	end
	local replicated = h.game:GetService("ReplicatedStorage")
	h.Plan = h.require(replicated.Makhluk.Plan)
	h.Habitat = h.require(h.game:GetService("ServerScriptService").Makhluk.Habitat)
	h.records = replicated.MakhlukHidup:GetChildren()
	local server = h.game:GetService("ServerScriptService").Makhluk
	function h.info(record)
		for _, entry in h.require(server.Daftar) do
			if entry.kind == record:GetAttribute("Jenis") then
				local radius = h.require(server[entry.kind]).radius * record:GetAttribute("Ukuran")
				return {
					kind = entry.kind,
					place = entry.place,
					layer = entry.layer,
					space = `{entry.place}/{entry.layer}`,
					habitat = h.Habitat.places[entry.place],
					radius = radius,
					bodyRadius = if entry.kind == "TunasKecil" then 1.45 else radius,
				}
			end
		end
		error(`{record.Name} tidak ada di Daftar`)
	end
	function h.sample(record)
		local plan = h.Plan.decode(record:GetAttribute("Rencana"))
		return h.Plan.sample(plan, h.clock), plan
	end
	return h
end

local function gap(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

if not only or only == "server" then
	local h = start(0)
	local Plan = h.Plan
	local plan = {
		mode = "terbang",
		start = 5,
		speed = 2,
		fromHeight = 0,
		cruise = 9,
		toHeight = 3,
		points = { { x = 0, z = 0 }, { x = 20, z = 0 }, { x = 20, z = 20 } },
	}
	local copy = Plan.decode(Plan.encode(plan))
	check(
		"rencana utuh setelah dikirim sebagai teks",
		copy.mode == "terbang" and copy.toHeight == 3 and #copy.points == 3 and copy.points[3].z == 20
	)
	check("belum berangkat sebelum waktunya", not Plan.sample(plan, 4).moving and Plan.sample(plan, 4).x == 0)
	check("di tengah jalur", Plan.sample(plan, 15).x == 20 and math.abs(Plan.sample(plan, 15).height - 9) < 0.01)
	check("hinggap di ujung jalur", Plan.sample(plan, 99).arrived and Plan.sample(plan, 99).height == 3)

	-- 6 pemain-uji berbeda, masing-masing 5 menit; ada yang mengejar terus, ada yang keluar masuk
	local tightest, tightestPair = math.huge, ""
	local nearestTree, farthest = math.huge, 0
	local changes, seconds, bytes = 0, 0, 0
	local seen, info = {}, {}
	for seed = 1, 6 do
		local sim = start(seed)
		for _, record in sim.records do
			info[record] = sim.info(record)
		end
		sim.game:GetService("Lighting").ClockTime = if seed <= 3 then 14 else 22
		local target, player = seed * 11 % #sim.records + 1, Vector3.new(0, 3, 0)
		local last = {}
		for step = 1, 3000 do
			local samples = {}
			for index, record in sim.records do
				local sample, current = sim.sample(record)
				local own = info[record]
				samples[index] = sample
				seen[own.kind] = seen[own.kind] or {}
				seen[own.kind][current.mode] = true
				local text = record:GetAttribute("Rencana")
				if last[index] ~= text then
					changes += 1
					bytes = math.max(bytes, #text)
					last[index] = text
				end
				farthest = math.max(farthest, gap(sample, own.habitat.zone) - own.habitat.zone.radius)
				if own.layer == "darat" and sample.height < 1 then
					for _, tree in own.habitat.trees do
						if gap(sample, tree) < 0.01 then
							continue -- tumbuhan itu sendiri
						end
						nearestTree = math.min(nearestTree, gap(sample, tree) - tree.radius - own.bodyRadius)
					end
				end
			end
			for i = 1, #samples do
				for j = i + 1, #samples do
					local a, b = info[sim.records[i]], info[sim.records[j]]
					if a.space == b.space then
						local spare = gap(samples[i], samples[j]) - a.radius - b.radius
						if spare < tightest then
							tightest, tightestPair = spare, `{a.kind} dan {b.kind}`
						end
					end
				end
			end
			if step % 150 == 0 then
				target = target % #sim.records + 1
			end
			local chase = seed % 2 == 1 or step % 600 < 300
			local goal = if chase then Vector3.new(samples[target].x, 3, samples[target].z) else Vector3.new(0, 3, 40)
			local away = goal - player
			if away.Magnitude > 1.6 then
				player += away.Unit * 1.6 -- lari 16 stud per detik
			end
			sim.players = { player }
			sim.stepServer(0.1)
			seconds += 0.1
		end
	end
	check("makhluk tidak saling tabrak", tightest > -0.35, `sisa {round(tightest)} stud, {tightestPair}`)
	check("tidak masuk batang atau akar", nearestTree >= -0.05, `sisa {round(nearestTree)} stud`)
	check("makhluk tetap di tempatnya", farthest < 5, `paling jauh {round(farthest)} stud di luar lingkaran`)
	for kind, modes in Pose.modes do
		local missing = {}
		for _, mode in modes do
			if not (seen[kind] and seen[kind][mode]) then
				table.insert(missing, mode)
			end
		end
		check(
			`{kind}: semua kelakuannya muncul`,
			#missing == 0,
			table.concat(if #missing > 0 then missing else modes, ", ")
		)
	end
	print(
		`INFO   kiriman server {round(changes / seconds)} kali per detik untuk {#h.records} makhluk, paling besar {bytes} huruf`
	)

	-- satu kali didekati dari jauh: kabur, ada pohon di antara, lalu keluar lagi setelah pemain pergi
	local fled, covered, returned, tried, reacted = 0, 0, 0, 0, 0
	for seed = 10, 21 do
		local sim = start(seed)
		for _ = 1, 40 do
			sim.stepServer(0.1)
		end
		local sample = sim.sample(sim.records[1])
		local toward = Vector3.new(-sample.x, 0, -sample.z).Unit
		sim.players = { Vector3.new(sample.x, 3, sample.z) + toward * 14 }
		local after, plan2
		for _ = 1, 60 do
			sim.stepServer(0.1)
			after, plan2 = sim.sample(sim.records[1])
			if plan2.mode == "kabur" and after.arrived then
				break
			end
		end
		tried += 1
		reacted += if plan2.mode == "kabur" or plan2.mode == "ngumpet" then 1 else 0
		if plan2.mode == "kabur" and after.arrived then
			fled += 1
			local eye = { x = sim.players[1].X, z = sim.players[1].Z }
			for _, tree in sim.Habitat.places.hutan.trees do
				local dx, dz = after.x - eye.x, after.z - eye.z
				local along = ((tree.x - eye.x) * dx + (tree.z - eye.z) * dz) / (dx * dx + dz * dz)
				if along > 0 and along < 1 and gap(tree, { x = eye.x + dx * along, z = eye.z + dz * along }) < 1 then
					covered += 1
					break
				end
			end
		end
		sim.players = {}
		for _ = 1, 90 do
			sim.stepServer(0.1)
		end
		local _, plan3 = sim.sample(sim.records[1])
		if plan3.mode == "diam" or plan3.mode == "jalan" then
			returned += 1
		end
	end
	check(
		"tunas selalu kabur atau menguncup saat didekati",
		reacted == tried and fled >= tried * 0.75,
		`{fled} dari {tried}`
	)
	check("biasanya ada batang di antara tunas dan pemain", covered >= fled * 0.6, `{covered} dari {fled}`)
	check("tunas keluar lagi setelah sepi", returned == tried, `{returned} dari {tried}`)
end

if not only or only == "client" then
	-- satu tempat demi satu tempat: 26 detik, 60 frame per detik, pemain mendatangi makhluknya bergantian lalu pergi
	local rng = 0
	for place, habitat in start(0).Habitat.places do
		rng += 1
		if process.args[3] and process.args[3] ~= place then
			continue
		end
		local h = start(rng, true)
		local zone = habitat.zone
		h.look(CFrame.new(zone.x, 14, zone.z))
		h.stepClient(1 / 60)
		local own, shown = {}, {}
		for _, record in h.records do
			if h.info(record).place == place then
				table.insert(own, record)
				table.insert(shown, h.workspace.MakhlukTampil:FindFirstChild(record.Name))
			end
		end
		check(`{place}: {#own} makhluk tampil di HP pemain`, #shown == #own)
		local rel, blocking = {}, 0
		for index, model in shown do
			-- Lune tidak menggerakkan part yang dilas, jadi letaknya terhadap jangkar diambil dari tubuh yang baru dibuat
			local kind = own[index]:GetAttribute("Jenis")
			local fresh = h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk[kind])
				.build(own[index]:GetAttribute("Ukuran")).model
				:GetChildren()
			local anchors = 0
			for number, part in model:GetChildren() do
				anchors += if part.Anchored then 1 else 0
				blocking += if part.CanCollide or part.CanTouch or part.CanQuery then 1 else 0
				local weld = part:FindFirstChildOfClass("Weld")
				if weld then
					local original = fresh[number]
					local root = original:FindFirstChildOfClass("Weld").Part0
					rel[part] = { root = weld.Part0, offset = root.CFrame:Inverse() * original.CFrame }
				end
			end
			if model.Name:match("%d+$") == "1" then
				print(`INFO   {kind}: {#model:GetChildren()} part, {anchors} sendi`)
			end
		end
		check(`{place}: tubuhnya tidak menghalangi pemain`, blocking == 0)
		local solids = {}
		for _, part in h.workspace.HabitatUji:GetDescendants() do
			if
				part:IsA("BasePart")
				and not part:FindFirstChildOfClass("SpecialMesh")
				and (part.ClassName == "WedgePart" or part.Shape.Name == "Block")
			then
				table.insert(solids, Clip.solid(part))
			end
		end
		local jump, jumper, depth, deepest = 0, "", 0, ""
		local touch, touching = 0, ""
		local previous = {}
		for step = 1, 26 * 60 do
			local second = step / 60
			if second > 3 and second < 20 then
				local sample = h.sample(own[math.floor((second - 3) / 17 * #own) + 1])
				local eye = h.players[1] or Vector3.new(0, 3, 0)
				local away = Vector3.new(sample.x, 3, sample.z) - eye
				h.players = { if away.Magnitude > 4 then eye + away.Unit * (16 / 60) else eye }
			elseif second >= 20 then
				h.players = { Vector3.new(0, 3, 0) }
			end
			h.stepServer(1 / 60)
			h.stepClient(1 / 60)
			for index, model in shown do
				local body = model:FindFirstChild("Badan")
				local old = previous[model]
				if old then
					local moved = (body.CFrame.Position - old).Magnitude
					if moved > jump then
						local _, plan = h.sample(own[index])
						jump, jumper = moved, `{model.Name} {plan.mode} detik {round(second)}`
					end
				end
				previous[model] = body.CFrame.Position
				if step % 15 == 0 then
					local near = {}
					for _, other in solids do
						if (other.center - body.CFrame.Position).Magnitude < other.radius + 8 then
							table.insert(near, other)
						end
					end
					for _, part in if #near > 0 then model:GetChildren() else {} do
						local link = rel[part]
						if link then
							part.CFrame = link.root.CFrame * link.offset
						end
						local solid
						for _, other in near do
							if (other.center - part.CFrame.Position).Magnitude < other.radius + 3 then
								solid = solid or Clip.solid(part)
								local found = Clip.depth(solid, other)
								if found > depth then
									depth, deepest = found, `{model.Name} {part.Name} detik {round(second)}`
								end
							end
						end
					end
				end
			end
			if step % 30 == 0 then
				-- makhluk yang berpapasan, juga yang di darat dengan yang di udara
				local solidsOf = {}
				for index, model in shown do
					solidsOf[index] = {}
					for _, part in model:GetChildren() do
						local link = rel[part]
						if link then
							part.CFrame = link.root.CFrame * link.offset
						end
						table.insert(solidsOf[index], Clip.solid(part))
					end
				end
				for i = 1, #shown do
					for j = i + 1, #shown do
						if (previous[shown[i]] - previous[shown[j]]).Magnitude > 20 then
							continue
						end
						for _, one in solidsOf[i] do
							if (one.center - previous[shown[j]]).Magnitude > 14 then
								continue
							end
							for _, two in solidsOf[j] do
								if (one.center - two.center).Magnitude < one.radius + two.radius then
									local found = Clip.depth(one, two)
									if found > touch then
										touch, touching =
											found, `{shown[i].Name} dan {shown[j].Name} detik {round(second)}`
									end
								end
							end
						end
					end
				end
			end
		end
		check(`{place}: gerak tidak meloncat`, jump < 0.6, `paling jauh {round(jump)} stud per frame, {jumper}`)
		check(`{place}: makhluk tidak saling tembus`, touch == 0, `{round(touch)} stud {touching}`)
		check(`{place}: tidak menembus pohon atau batu`, depth < 0.05, `{round(depth)} stud {deepest}`)
	end

	local h = start(3, true)
	local lighting = h.game:GetService("Lighting")
	local function neon(clock)
		lighting.ClockTime = clock
		h.stepClient(1 / 60)
		local parts, lamps = 0, 0
		for _, item in h.workspace.MakhlukTampil:GetDescendants() do
			if item:IsA("BasePart") and item.Material.Name == "Neon" then
				parts += 1
			elseif item.ClassName == "PointLight" and item.Brightness > 0.01 then
				lamps += 1
			end
		end
		return parts + lamps
	end
	local noon, night, morning = neon(14), neon(22), neon(9)
	check(
		"siang tidak ada yang menyala, malam menyala",
		noon == 0 and night > 0 and morning == 0,
		`{noon}, {night}, {morning}`
	)
	check("paling banyak 12 tubuh sekaligus", #h.workspace.MakhlukTampil:GetChildren() <= 12)
	-- kamera jauh: tubuh dibuang, lalu dibuat lagi
	h.look(CFrame.new(0, 10, 900))
	h.stepClient(1 / 60)
	check("yang jauh tidak digambar", #h.workspace.MakhlukTampil:GetChildren() == 0)
	h.look(CFrame.new(0, 10, 0))
	h.stepClient(1 / 60)
	check("muncul lagi saat didekati", #h.workspace.MakhlukTampil:GetChildren() > 0)
end

if not only or only == "tubuh" then
	local h = Harness.new(place)
	-- telapak diam di tanah selama menapak, walau badannya maju
	for name, length in { TunasKecil = 0.53 * 2.2, KumbangEmas = 1.4 } do
		local walker = h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk[name])
		local body = walker.build()
		local state = setmetatable({ seed = 1, distance = 0, walk = 1, scale = body.scale }, {
			__index = function()
				return 0
			end,
		})
		local slide, planted, before = 0, 0, nil
		for step = 1, 120 do
			state.distance += 0.05
			body:pose(CFrame.new(0, 0, -state.distance), walker.pose(body, state, step / 60))
			local shin = body.bones.Betis1
			local foot = shin.root.CFrame * shin.offset:Inverse() * Vector3.new(0, length, 0)
			if before and foot.Y < 0.001 and before.Y < 0.001 then
				slide = math.max(slide, (foot - before).Magnitude)
				planted += 1
			end
			before = foot
		end
		check(
			`telapak {name} tidak menggeser tanah`,
			planted > 50 and slide < 0.001,
			`{string.format("%.4f", slide)} stud`
		)
	end

	-- tidak ada bagian tubuh yang menusuk bagian lain, diam maupun bergerak
	for name, entry in Pose do
		if not entry.poses or (process.args[3] and process.args[3] ~= name) then
			continue
		end
		local kind = h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk[name])
		local deepest, where = 0, ""
		for pair, found in tembus(kind, kind.build(), entry.poses, entry.joined, entry.chain) do
			if found[1] > deepest then
				deepest, where = found[1], `{pair}, {found[2]}`
			end
		end
		check(
			`{name}: tidak ada bagian yang menusuk`,
			deepest < 0.035,
			`paling dalam {string.format("%.3f", deepest)} stud, {where}`
		)
	end
end

print(if failures == 0 then "SEMUA LULUS" else `{failures} GAGAL`)
process.exit(if failures == 0 then 0 else 1)

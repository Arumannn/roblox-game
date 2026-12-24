--!strict
-- Arena skill: menghubungkan pemain, saluran jaringan, dan dunia skill. Aturannya ada di Dunia dan Cast.
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Data = require(bersama:WaitForChild("Data")) :: any
local Arena = require(bersama:WaitForChild("Arena")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local Cast = require(script.Cast) :: any
local Dunia = require(script.Dunia) :: any
local Periksa = require(script.Periksa) :: any

local LANGKAH = 1 / 30
local kini = function(): number
	return Workspace:GetServerTimeNow()
end

-- ---------- saluran ----------
local saluran = Instance.new("Folder")
saluran.Name = Skill.SALURAN
local function buat(kelas: string, nama: string): any
	local s = Instance.new(kelas)
	s.Name = nama
	s.Parent = saluran
	return s
end
local Minta = buat("RemoteEvent", "Minta") :: RemoteEvent
local Kabar = buat("RemoteEvent", "Kabar") :: RemoteEvent
local Bidik = buat("UnreliableRemoteEvent", "Bidik") :: UnreliableRemoteEvent
local Goyang = buat("UnreliableRemoteEvent", "Goyang") :: UnreliableRemoteEvent
saluran.Parent = ReplicatedStorage

-- ---------- dunia ----------
local dunia = Dunia.baru(Arena.tinggi, Arena.penghalang())
local pembatas = Instance.new("Folder")
pembatas.Name = "SkillPembatas"
for _, b in Arena.BONEKA do
	local p = Arena.dunia(b.x, b.z)
	local jalan = nil
	if b.jalan then
		local a, z = Arena.dunia(b.jalan[1], b.jalan[2]), Arena.dunia(b.jalan[3], b.jalan[4])
		jalan = { a.X, a.Z, z.X, z.Z }
	end
	dunia:tambahSasaran({ id = b.id, jenis = b.jenis, x = p.X, z = p.Z, r = Arena.R_BONEKA * b.skala, tinggi = Arena.T_BONEKA * b.skala, darah = b.darah, jalan = jalan })
end
do
	local p = Arena.dunia(Arena.UNGGUN.x, Arena.UNGGUN.z)
	dunia:bendaDunia("api", p.X, p.Z, Arena.UNGGUN.r)
	-- supaya pemain tidak berdiri di tengah kayu bakarnya
	local part = Instance.new("Part")
	part.Name = "Unggun"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(2, 2.6, 2.6)
	part.CFrame = CFrame.new(p + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Anchored = true
	part.Transparency = 1
	part.CastShadow = false
	part.Parent = pembatas
end
pembatas.Parent = Workspace

-- ---------- pemain ----------
type Pemain = { cast: any, tuju: Vector3?, siap: boolean }
local pemain: { [Player]: Pemain } = {}
local batasMinta = Periksa.pembatas(8, 8)
local batasBidik = Periksa.pembatas(20, 20)
local batasPotret = Periksa.pembatas(2, 0.2)

local function badan(player: Player): (BasePart?, Humanoid?)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and h.Health > 0 and r and r:IsA("BasePart") then
		return r, h
	end
	return nil, nil
end

local function masuk(player: Player)
	if pemain[player] then
		return
	end
	pemain[player] = { cast = Cast.baru(), siap = false }
	player.CharacterRemoving:Connect(function()
		local d = pemain[player]
		if d and d.cast.racik then
			d.cast:batal()
			Kabar:FireAllClients({ { j = "batal", p = player.UserId } })
		end
	end)
end

Players.PlayerAdded:Connect(masuk)
for _, player in Players:GetPlayers() do
	masuk(player)
end
Players.PlayerRemoving:Connect(function(player)
	pemain[player] = nil
	batasMinta.lupa(player)
	batasBidik.lupa(player)
	batasPotret.lupa(player)
	dunia:pemainPergi(player.UserId, kini())
end)

Minta.OnServerEvent:Connect(function(player: Player, perintah: any, elemen: any, peran: any, tuju: any)
	local d, t = pemain[player], kini()
	if not d then
		return
	end
	if perintah == "potret" then
		if batasPotret.boleh(player, t) then
			d.siap = true
			Kabar:FireClient(player, dunia:potret())
		end
		return
	end
	if not batasMinta.boleh(player, t) then
		return
	end
	if perintah == "gambar" then
		if d.cast:tahan(t) then
			local r = d.cast.racik
			Kabar:FireAllClients({ { j = "racik", p = player.UserId, k = r.skill, t = r.mulai, u = r.keluar, lanjut = true } })
		end
		return
	elseif perintah ~= "tekan" then
		return
	end
	local e, p = Periksa.tekan(elemen, peran)
	local akar = badan(player)
	if not e or not p or not akar then
		return
	end
	local titik = Periksa.titik(tuju, akar.Position)
	if not titik then
		return
	end
	d.tuju = titik
	local jadi, alasan = d.cast:tekan(e, p, t)
	if jadi then
		local r = d.cast.racik
		Kabar:FireAllClients({ { j = "racik", p = player.UserId, k = r.skill, t = r.mulai, u = r.keluar } })
	else
		Kabar:FireClient(player, { { j = "tolak", e = e, s = alasan, u = d.cast.siap[e] } })
	end
end)

Bidik.OnServerEvent:Connect(function(player: Player, tuju: any)
	local d = pemain[player]
	local akar = badan(player)
	if d and akar and d.cast.racik and batasBidik.boleh(player, kini()) then
		d.tuju = Periksa.titik(tuju, akar.Position) or d.tuju
	end
end)

-- ---------- jalan terus ----------
local sisa, giliran = 0, 0
local letakLama: { [number]: Vector3 } = {}

local function langkah(t: number)
	for player, d in pemain do
		local akar = badan(player)
		dunia.pemain[player.UserId] = if akar then akar.Position else nil
		if not akar then
			continue
		end
		local isi = d.cast.racik
		local hasil = d.cast:maju(t)
		if hasil then
			local siap = {}
			for _, e in isi.elemen do
				siap[e] = d.cast.siap[e]
			end
			dunia:kirim({ j = "lepas", p = player.UserId, k = hasil.kode, siap = siap })
			local r = d.cast.racik
			if r then
				-- skill yang menunggu giliran mulai diracik
				dunia:kirim({ j = "racik", p = player.UserId, k = r.skill, t = r.mulai, u = r.keluar })
			end
			dunia:lepas(hasil, player.UserId, akar.Position, d.tuju or (akar.Position + akar.CFrame.LookVector * 30), akar.CFrame.LookVector, t)
		end
	end
	dunia:maju(LANGKAH, t)
end

local function kirimGoyang()
	-- hanya boneka yang bergeser; HP menghaluskan geraknya sendiri
	local isi = {}
	for _, s in dunia.sasaran do
		local p = Vector3.new(s.x, 0, s.z)
		if not letakLama[s.id] or (letakLama[s.id] - p).Magnitude > 0.05 then
			letakLama[s.id] = p
			table.insert(isi, Vector3.new(s.id, s.x, s.z))
		end
	end
	if #isi > 0 then
		Goyang:FireAllClients(isi)
	end
end

RunService.Heartbeat:Connect(function(dt: number)
	-- kalau server tersendat, sisanya dibuang supaya tidak menumpuk
	sisa = math.min(sisa + dt, LANGKAH * 4)
	local t = kini()
	while sisa >= LANGKAH do
		sisa -= LANGKAH
		langkah(t - sisa)
		giliran += 1
		if giliran % 2 == 0 then
			kirimGoyang()
		end
	end
	local kabar = dunia:ambilKabar()
	if #kabar > 0 then
		for _, k in kabar do
			if k.j == "lukaPemain" then
				local player = Players:GetPlayerByUserId(k.p)
				local _, h = nil, nil
				if player then
					_, h = badan(player)
				end
				-- latihan: panah boneka tidak pernah menumbangkan pemain
				if h and h.Health > k.l + 1 then
					h:TakeDamage(k.l)
				end
			end
		end
		Kabar:FireAllClients(kabar)
	end
end)

-- ---------- aset ----------
ReplicatedStorage:SetAttribute(Skill.STATUS, "memuat")
local function muat(): (Instance?, string)
	if Nomor.model == 0 then
		return nil, "belum diunggah"
	end
	for coba = 1, 5 do
		local ok, hasil = pcall(InsertService.LoadAsset, InsertService, Nomor.model)
		if ok then
			return hasil, "siap"
		end
		warn("Skill: gagal memuat bentuk, percobaan", coba, hasil)
		task.wait(coba * 2)
	end
	return nil, "gagal dimuat"
end
local aset, status = muat()
if aset then
	local wadah = Instance.new("Folder")
	wadah.Name = Skill.WADAH
	for _, anak in aset:GetChildren() do
		anak.Parent = wadah
	end
	aset:Destroy()
	wadah:SetAttribute("Jumlah", #wadah:GetDescendants())
	wadah.Parent = ReplicatedStorage
end
ReplicatedStorage:SetAttribute(Skill.STATUS, status)

--!strict
-- Menghubungkan pemain, saluran jaringan, dan ruang bertarung. Aturannya ada di Ruang, Dunia, dan Cast.
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Medan = require(bersama:WaitForChild("Medan")) :: any
local Nomor = require(bersama:WaitForChild("Nomor")) :: any
local Arena = require(ReplicatedStorage:WaitForChild("Arena")) :: any
local Ruang = require(script.Ruang) :: any
local Periksa = require(script.Periksa) :: any
local Laga = require(script.Laga) :: any
local Bot = require(script.Bot) :: any
local BotBadan = require(script.BotBadan) :: any

local LANGKAH = 1 / 30
local PERIKSA_BATAS = 0.25 -- detik antar pemeriksaan pemain keluar arena
local function kini(): number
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

-- ---------- aset arena, dimuat saat pertama dipakai ----------
local function muatArena(nama: string)
	local kunci = Skill.STATUS_ARENA .. nama
	if ReplicatedStorage:GetAttribute(kunci) then
		return
	end
	ReplicatedStorage:SetAttribute(kunci, "memuat")
	task.spawn(function()
		local wadah, status = Arena.muat(nama)
		if wadah then
			wadah.Parent = ReplicatedStorage
		else
			warn("Arena", nama, status)
		end
		ReplicatedStorage:SetAttribute(kunci, status)
	end)
end

-- ---------- ruang ----------
-- letak = tempat mulai tiap petarung; bot = badan bot menurut nomornya; setuju = yang sudah menekan main lagi
type Isi = { ruang: any, fisik: Model, pemain: { [Player]: boolean }, letak: { [number]: CFrame }, bot: { [number]: any }, setuju: { [Player]: boolean } }
local semua: { [number]: Isi } = {}
local latihan: { [string]: number } = {} -- nama arena -> nomor ruang latihannya

local function buatRuang(nama: string, untukLatihan: boolean): number
	local n = 0
	while semua[n] do
		n += 1
	end
	muatArena(nama)
	local ruang = Ruang.baru(n, nama, untukLatihan)
	local fisik = Arena.fisik(nama, ruang.medan.cf)
	fisik.Name = "Ruang" .. n
	-- dikirim utuh ke HP sejak awal, supaya lantainya sudah ada saat pemain dipindah ke sini
	fisik.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	if untukLatihan then
		local p = ruang.medan.dunia(Medan.UNGGUN.x, Medan.UNGGUN.z)
		local part = Instance.new("Part")
		part.Name = "Unggun"
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(2, 2.6, 2.6)
		part.CFrame = CFrame.new(p + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part.Anchored = true
		part.Transparency = 1
		part.CastShadow = false
		part.Parent = fisik
	end
	fisik.Parent = Workspace
	semua[n] = { ruang = ruang, fisik = fisik, pemain = {}, letak = {}, bot = {}, setuju = {} }
	return n
end

-- Ruang pertandingan yang sudah kosong dibongkar; ruang latihan tetap
local function rapikan(n: number)
	local isi = semua[n]
	if isi and not isi.ruang.latihan and not next(isi.pemain) then
		for _, b in isi.bot do
			b:buang()
		end
		isi.fisik:Destroy()
		semua[n] = nil
	end
end

local function ruangLatihan(nama: string): number
	latihan[nama] = latihan[nama] or buatRuang(nama, true)
	return latihan[nama]
end

local function kirim(isi: Isi, kabar: { any })
	for player in isi.pemain do
		Kabar:FireClient(player, kabar)
	end
end

-- ---------- pemain ----------
-- sibuk = pertandingannya sedang disiapkan; bekal = simbol yang dibawanya ke pertandingan
type Pemain = { n: number?, siap: boolean, sibuk: boolean?, bekal: { [string]: boolean } }
local pemain: { [Player]: Pemain } = {}
local batasMinta = Periksa.pembatas(8, 8)
local batasBidik = Periksa.pembatas(20, 20)
local batasPindah = Periksa.pembatas(2, 0.5)

local function badan(player: Player): (BasePart?, Humanoid?)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and h.Health > 0 and r and r:IsA("BasePart") then
		return r, h
	end
	return nil, nil
end

local function taruh(player: Player, cf: CFrame)
	local c = player.Character
	local akar = badan(player)
	if c and akar then
		c:PivotTo(cf)
		akar.AssemblyLinearVelocity = Vector3.zero
	end
end

local function pindah(player: Player, n: number, tim: string, cf: CFrame)
	local d = pemain[player]
	local lama = d.n and semua[d.n]
	if lama then
		lama.pemain[player] = nil
		lama.setuju[player] = nil
		if lama.ruang.laga then
			lama.ruang.laga:keluar(player.UserId, kini())
		end
		lama.ruang:keluar(player.UserId, kini())
		rapikan(d.n :: number)
	end
	local isi = semua[n]
	d.n = n
	isi.ruang:masuk(player.UserId, tim).bekal = d.bekal
	isi.pemain[player] = true
	isi.letak[player.UserId] = cf
	taruh(player, cf)
	if d.siap then
		Kabar:FireClient(player, isi.ruang:potret())
	end
end

local function keLatihan(player: Player, nama: string)
	local n = ruangLatihan(nama)
	pindah(player, n, "latihan", semua[n].ruang.medan.mulai("A", 1)[1])
end

local function masuk(player: Player)
	if pemain[player] then
		return
	end
	pemain[player] = { n = nil, siap = false, bekal = Ruang.BEKAL_AWAL }
	keLatihan(player, Medan.DAFTAR[1])
	local function badanBaru(c: Model)
		c:WaitForChild("HumanoidRootPart", 10)
		local d = pemain[player]
		local isi = d and d.n and semua[d.n]
		if isi then
			taruh(player, isi.letak[player.UserId])
		end
	end
	player.CharacterAdded:Connect(badanBaru)
	if player.Character then
		task.spawn(badanBaru, player.Character)
	end
	player.CharacterRemoving:Connect(function()
		local d = pemain[player]
		local isi = d and d.n and semua[d.n]
		if isi then
			isi.ruang:batal(player.UserId)
		end
	end)
end

Players.PlayerAdded:Connect(masuk)
for _, player in Players:GetPlayers() do
	masuk(player)
end
Players.PlayerRemoving:Connect(function(player)
	local d = pemain[player]
	local isi = d and d.n and semua[d.n]
	pemain[player] = nil
	batasMinta.lupa(player)
	batasBidik.lupa(player)
	batasPindah.lupa(player)
	if isi then
		isi.pemain[player] = nil
		isi.setuju[player] = nil
		if isi.ruang.laga then
			isi.ruang.laga:keluar(player.UserId, kini())
		end
		isi.ruang:keluar(player.UserId, kini())
		rapikan(d.n :: number)
	end
end)

-- ---------- pertandingan ----------
local nomorBot = -1000
local TIM = { "A", "B" }

-- orang = pemain tiap tim; tempat yang kosong diisi bot sampai per orang. Menunggu selama tokoh bot dibuat.
local function mulaiLaga(orang: { [string]: { Player } }, per: number, nama: string)
	for _, tim in TIM do
		for _, player in orang[tim] do
			pemain[player].sibuk = true
		end
	end
	local n = buatRuang(nama, false)
	local isi = semua[n]
	local ruang = isi.ruang
	local badanBot: { [string]: { any } } = { A = {}, B = {} }
	local utuh = true
	for _, tim in TIM do
		for i = #orang[tim] + 1, per do
			nomorBot -= 1
			local b = BotBadan.baru(nomorBot, orang.A[(i - 1) % #orang.A + 1])
			if b then
				isi.bot[b.id] = b
				table.insert(badanBot[tim], b)
			else
				utuh = false
			end
		end
	end
	task.wait(0.5) -- lantai ruangnya sampai dulu di HP

	local sisi, namaPetarung, adaOrang = { A = {}, B = {} } :: { [string]: { number } }, {}, false
	for _, tim in TIM do
		local tempat = ruang.medan.mulai(tim, per)
		for i, b in badanBot[tim] do
			local cf = tempat[#tempat - i + 1]
			isi.letak[b.id] = cf
			b:taruh(cf)
			local a = ruang:masuk(b.id, tim)
			a.bot = Bot.baru(b.id, -b.id)
			a.bekal = Ruang.bekal(a.bot.bawa)
			table.insert(sisi[tim], b.id)
			namaPetarung[b.id] = if per > 1 then `Bot {i}` else "Bot"
		end
	end
	for _, tim in TIM do
		local tempat = ruang.medan.mulai(tim, per)
		for i, player in orang[tim] do
			local d = pemain[player]
			if d then
				d.sibuk = nil
				if utuh then
					pindah(player, n, tim, tempat[i])
					table.insert(sisi[tim], 1, player.UserId)
					namaPetarung[player.UserId] = player.DisplayName
					adaOrang = true
				else
					Kabar:FireClient(player, { { j = "gagal" } })
				end
			end
		end
	end
	if not adaOrang then
		rapikan(n)
		return
	end
	Laga.baru(ruang, sisi, namaPetarung, function()
		table.clear(isi.setuju)
		for _, b in isi.bot do
			b:taruh(isi.letak[b.id])
		end
		for player in isi.pemain do
			taruh(player, isi.letak[player.UserId])
			Kabar:FireClient(player, { { j = "kembali" } })
		end
	end, kini())
end

-- ---------- permintaan dari HP ----------
local Perintah: { [string]: (Player, any, any, any, any) -> () } = {}

function Perintah.potret(player, d)
	if not d.siap and semua[d.n] then
		d.siap = true
		Kabar:FireClient(player, semua[d.n].ruang:potret())
	end
end

function Perintah.tekan(player, d, elemen, peran, tuju)
	local e, p = Periksa.tekan(elemen, peran)
	local akar = badan(player)
	local isi = semua[d.n]
	if not e or not p or not akar or not isi then
		return
	end
	local titik = Periksa.titik(tuju, akar.Position)
	if titik then
		local tolak = isi.ruang:tekan(player.UserId, e, p, titik, kini())
		if tolak then
			Kabar:FireClient(player, { tolak })
		end
	end
end

-- memilih elemen berikutnya untuk digambar: racikannya ditahan sebentar
function Perintah.gambar(player, d, tumpuk)
	semua[d.n].ruang:tahan(player.UserId, kini(), tumpuk == true)
end

function Perintah.arena(player, d, nama)
	if type(nama) == "string" and table.find(Medan.DAFTAR, nama) and semua[d.n].ruang.latihan and not d.sibuk and batasPindah.boleh(player, kini()) then
		keLatihan(player, nama)
	end
end

-- mengganti enam simbol yang dibawa; hanya di luar pertandingan
function Perintah.bekal(player, d, nilai)
	local ruang = semua[d.n].ruang
	local daftar, peran = Periksa.bekal(nilai)
	if not daftar then
		return
	end
	if d.sibuk or (ruang.laga and ruang.laga.fase ~= "selesai") then
		Kabar:FireClient(player, { { j = "bekal", tolak = true } })
		return
	end
	d.bekal = Ruang.bekal(peran)
	ruang.anggota[player.UserId].bekal = d.bekal
	Kabar:FireClient(player, { { j = "bekal", d = daftar } })
end

-- bertanding melawan bot di arena yang sedang dipakai latihan
function Perintah.duel(player, d, per)
	local ruang = semua[d.n].ruang
	if (per == 1 or per == 2) and ruang.latihan and not d.sibuk and batasPindah.boleh(player, kini()) then
		mulaiLaga({ A = { player }, B = {} }, per, ruang.nama)
	end
end

function Perintah.latihan(player, d)
	local ruang = semua[d.n].ruang
	if not ruang.latihan then
		keLatihan(player, ruang.nama)
	end
end

-- main lagi begitu semua pemain di ruang ini mau
function Perintah.lagi(player, d)
	local isi = semua[d.n]
	local laga = isi.ruang.laga
	if not laga or laga.fase ~= "selesai" or #laga.sisi.A == 0 or #laga.sisi.B == 0 then
		return
	end
	isi.setuju[player] = true
	for lain in isi.pemain do
		if not isi.setuju[lain] then
			Kabar:FireClient(player, { { j = "tunggu" } })
			return
		end
	end
	laga:ulang(kini())
end

Minta.OnServerEvent:Connect(function(player: Player, perintah: any, a: any, b: any, c: any)
	local d = pemain[player]
	local f = if type(perintah) == "string" then Perintah[perintah] else nil
	if d and f and batasMinta.boleh(player, kini()) then
		f(player, d, a, b, c)
	end
end)

Bidik.OnServerEvent:Connect(function(player: Player, tuju: any)
	local d = pemain[player]
	local isi = d and d.n and semua[d.n]
	local a = isi and isi.ruang.anggota[player.UserId]
	local akar = badan(player)
	if a and akar and a.cast.racik and batasBidik.boleh(player, kini()) then
		a.tuju = Periksa.titik(tuju, akar.Position) or a.tuju
	end
end)

-- ---------- jalan terus ----------
local sisa, giliran, periksaLalu = 0, 0, 0

-- Pemain yang menembus batas atau jatuh ke bawah lantai dikembalikan ke tempat aman
local function jagaBatas()
	for player, d in pemain do
		local isi = d.n and semua[d.n]
		local akar = badan(player)
		if isi and akar and not isi.ruang.medan.didalam(akar.Position) then
			taruh(player, isi.ruang.medan.aman(akar.Position))
			-- badannya digerakkan HP-nya sendiri, jadi kecepatannya juga dihentikan di sana
			Kabar:FireClient(player, { { j = "kembali" } })
		end
	end
end

RunService.Heartbeat:Connect(function(dt: number)
	-- kalau server tersendat, sisanya dibuang supaya tidak menumpuk
	sisa = math.min(sisa + dt, LANGKAH * 4)
	local t = kini()
	if t - periksaLalu >= PERIKSA_BATAS then
		periksaLalu = t
		jagaBatas()
	end
	while sisa >= LANGKAH do
		sisa -= LANGKAH
		giliran += 1
		for _, isi in semua do
			if not next(isi.pemain) then
				continue
			end
			for player in isi.pemain do
				local a = isi.ruang.anggota[player.UserId]
				local akar = badan(player)
				a.letak = if akar then akar.Position else nil
				a.hadap = if akar then akar.CFrame.LookVector else nil
			end
			for id, b in isi.bot do
				local a = isi.ruang.anggota[id]
				a.letak, a.hadap = b.akar.Position, b.akar.CFrame.LookVector
			end
			isi.ruang:langkah(LANGKAH, t - sisa)
			for _, b in isi.bot do
				b:langkah(isi.ruang, t - sisa)
			end
			if giliran % 2 == 0 then
				local goyang = isi.ruang:goyang()
				if #goyang > 0 then
					for player in isi.pemain do
						Goyang:FireClient(player, goyang)
					end
				end
			end
		end
	end
	for _, isi in semua do
		local kabar = isi.ruang.dunia:ambilKabar()
		if #kabar > 0 then
			kirim(isi, kabar)
		end
	end
end)

-- ---------- aset skill ----------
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

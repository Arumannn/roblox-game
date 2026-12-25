--!strict
-- Arena skill di HP: menerima kabar server, menggambar semua jurus, dan mengirim tombol yang ditekan.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Data = require(bersama:WaitForChild("Data")) :: any
local Medan = require(bersama:WaitForChild("Medan")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Kit = require(script.Kit) :: any
local Efek = require(script.efek) :: any
local Hiasan = require(script.efek.Hiasan) :: any
local Status = require(script.efek.Status) :: any
local Boneka = require(script.Boneka) :: any
local Petarung = require(script.Petarung) :: any
local Pentas = require(script.Pentas) :: any
local Penanda = require(script.Penanda) :: any
local Tokoh = require(script.Tokoh) :: any
local Racikan = require(script.Racikan) :: any
local Irama = require(script.Irama) :: any
local Laju = require(bersama:WaitForChild("Laju")) :: any
local Papan = require(script.Papan) :: any
local LagaPapan = require(script.LagaPapan) :: any
local Kendali = require(script.Kendali) :: any
local Lukis = require(script.Lukis) :: any
local Bekal = require(script.Bekal) :: any

local SAYA = Players.LocalPlayer
local saluran = ReplicatedStorage:WaitForChild(Skill.SALURAN)
local Minta = saluran:WaitForChild("Minta") :: RemoteEvent
local Kabar = saluran:WaitForChild("Kabar") :: RemoteEvent
local Bidik = saluran:WaitForChild("Bidik") :: UnreliableRemoteEvent
local Goyang = saluran:WaitForChild("Goyang") :: UnreliableRemoteEvent

local function waktu(): number
	return Workspace:GetServerTimeNow()
end

-- gambar dan gerak badan memakai waktu yang bisa berhenti sekejap saat hantaman
local irama = Irama.baru()
local function waktuGambar(): number
	return irama:kini(waktu())
end

local kit = Kit.baru()
kit.irama = irama
kit:muat(nil)
local tokoh = Tokoh.baru(waktuGambar)
local boneka: any = { daftar = {} }
local efek = Efek.baru(kit, function(id: number): CFrame?
	local _, akar = Tokoh.badan(id)
	return if akar then akar.CFrame else nil
end)
local petarung = Petarung.baru(SAYA.UserId)
efek.seteru = function(id: number): boolean
	local dia, saya = petarung.daftar[id], petarung.daftar[SAYA.UserId]
	return dia ~= nil and saya ~= nil and dia.tim ~= saya.tim
end
efek.letakSasaran = function(id: number): Vector3?
	local b = boneka.daftar[id]
	if b then
		return boneka:kepala(b) - Vector3.new(0, 3, 0)
	end
	local _, akar = Tokoh.badan(id)
	return if akar then akar.Position else nil
end
local laju = Laju.baru()
local papan = Papan.baru()
local penanda = Penanda.baru(papan.gui)
local lagaPapan = LagaPapan.baru(papan.gui.Parent, SAYA.UserId, function(perintah: string)
	Minta:FireServer(perintah)
end)

-- ---------- ruang ----------
-- medan nil berarti server belum memberi tahu sedang di arena mana
local medan: any = nil
local kendali: any
local lapor: (string) -> () = function() end
local pentas = Pentas.baru(function(teks: string)
	lapor(teks)
end)

-- ---------- membidik ----------
local SUDUT = math.cos(math.rad(32))
local incaran: any = nil
local JAUH_BIDIK = 130
local function bidikan(): Vector3?
	incaran = nil
	local _, akar = Tokoh.badan(SAYA.UserId)
	if not akar or not medan then
		return nil
	end
	local kamera = Workspace.CurrentCamera.CFrame
	local pandang = Vector3.new(kamera.LookVector.X, 0, kamera.LookVector.Z)
	pandang = if pandang.Magnitude > 0.01 then pandang.Unit else akar.CFrame.LookVector
	local dari = akar.Position
	local pilih, nilai = nil, math.huge
	local function timbang(titik: Vector3, r: number)
		local ke = Vector3.new(titik.X - dari.X, 0, titik.Z - dari.Z)
		local jauh = ke.Magnitude
		if jauh < JAUH_BIDIK and jauh > 1 then
			local lurus = ke.Unit:Dot(pandang)
			if lurus > SUDUT then
				-- yang paling dekat ke tengah layar menang; jarak hanya pemecah seri
				local v = (1 - lurus) * 260 + jauh * 0.25
				if v < nilai then
					pilih, nilai = { p = titik, r = r }, v
				end
			end
		end
	end
	for _, b in boneka.daftar do
		if not b.jatuh then
			timbang(Vector3.new(b.x, medan.tinggi(b.x, b.z) + 3 * b.skala, b.z), 2.6 * b.skala)
		end
	end
	for _, b in petarung:lawan() do
		local p = if b.jatuh then nil else Petarung.letak(b)
		if p then
			timbang(p, 2.8)
		end
	end
	incaran = pilih
	if pilih then
		return pilih.p
	end
	local p = medan.batasi(dari + pandang * 45, 2)
	return Vector3.new(p.X, medan.tinggi(p.X, p.Z) + 3, p.Z)
end

kendali = Kendali.baru(function(elemen: string, peran: string)
	local tuju = bidikan()
	if tuju then
		Minta:FireServer("tekan", table.find(Data.ELEMEN, elemen), table.find(Data.PERAN, peran), tuju)
	end
end, waktu)
-- mantra yang digambar memakai pesan yang sama, ditambah "gambar" untuk menahan racikan selama menggambar elemen berikutnya
local lukis = Lukis.baru(kendali, function(perintah: string, elemen: string?, peran: string?)
	if perintah == "gambar" or perintah == "tumpuk" then
		Minta:FireServer("gambar", perintah == "tumpuk")
		return
	end
	peran = peran or kendali.bekal[1] -- mengetuk bola elemennya
	local tuju = bidikan()
	if tuju then
		Minta:FireServer("tekan", table.find(Data.ELEMEN, elemen), table.find(Data.PERAN, peran), tuju)
	end
end, waktu)
local function pakaiGambar(ya: boolean)
	lukis:pakai(ya)
	kendali:sembunyi(ya, function(i: number)
		lukis:pilih(i)
	end)
end
pakaiGambar(true)

-- ---------- kabar dari server ----------
lapor = function(teks: string)
	kendali:beriPesan(teks)
end
local ALASAN = { ["tidak dibawa"] = "tidak memakai simbol itu sekarang", ["tidak bisa"] = "tidak bisa sekarang", ["belum mulai"] = "menunggu ronde mulai", ["isi ulang"] = "masih mengisi ulang", ["sudah dipakai"] = "sudah ada di racikan", ["penuh"] = "racikan sudah penuh", ["tidak ada resep"] = "belum bisa digabung", ["gema"] = "butuh lebih banyak Gema", ["sunyi"] = "dibungkam Segel Sunyi" }

local function nama(id: number): string
	local p = Players:GetPlayerByUserId(id)
	return if p then p.DisplayName elseif id < 0 then "Bot" else "teman"
end

-- dinding es dan batu benar-benar menahan pemain, dan batu bisa dipijak; tiap HP memasang penahannya sendiri
local penahan: { [number]: { wadah: Model, tempat: CFrame, isi: { any }, potong: { [number]: BasePart } } } = {}
-- q = { lebar, tinggi, tebal, mundur, samping, putar, melayang }; u = 0 di dalam tanah sampai 1 berdiri penuh
local function letakIsi(tempat: CFrame, q: any, u: number): CFrame
	return tempat * CFrame.new(q[5] or 0, (q[7] or 0) * u + q[2] * (u - 0.5) - (1 - u) * q[2] * 0.5, q[4]) * CFrame.Angles(0, math.rad(q[6] or 0), 0)
end
local function pasangPenahan(e: any, kini: number)
	local a = e.angka
	local isi = a.padat or (if e.bentuk == "tembok" and table.find(e.elemen, "es") then { { a.lebar, a.tinggi - 1, 2, 0 } } else nil)
	if not isi then
		return
	end
	local wadah = Instance.new("Model")
	wadah.Name = "SkillPenahan"
	local datar = Vector3.new(e.arah.X, 0, e.arah.Z)
	local tempat = CFrame.lookAt(e.asal, e.asal + (if datar.Magnitude > 0.01 then datar else Vector3.zAxis))
	-- tumbuh dari tanah selama 0,25 detik, jadi yang berdiri di atasnya ikut terangkat, bukan terjepit di dalamnya
	local mulai = os.clock() + math.max(0, (a.tunda or 0) - (kini - e.mulai))
	local potong: { [number]: BasePart } = {}
	for i, q in isi do
		local p = Instance.new("Part")
		potong[i] = p
		p.Name = "Isi"
		p.Anchored = true
		p.Transparency = 1
		p.CastShadow = false
		p.Size = Vector3.new(q[1], q[2], q[3])
		-- lapis yang lebih rendah ada di sisi pemiliknya, jadi tangga untuk naik
		p.CFrame = letakIsi(tempat, q, 0)
		p.Parent = wadah
	end
	wadah.Parent = Workspace
	local di = { wadah = wadah, tempat = tempat, isi = isi, potong = potong }
	penahan[e.id] = di
	task.spawn(function()
		local u = 0
		while u < 1 and wadah.Parent do
			u = math.clamp((os.clock() - mulai) / 0.25, 0, 1)
			for i, p in potong do
				p.CFrame = letakIsi(di.tempat, isi[i], u)
			end
			task.wait()
		end
	end)
	-- jaga-jaga kalau kabar habisnya hilang di jalan; waktunya bisa dipanjangkan Pasir Waktu
	local function periksa()
		local sisa = e.mulai + e.angka.lama + 1.5 - waktu()
		if sisa > 0.05 and wadah.Parent then
			task.delay(sisa, periksa)
			return
		end
		wadah:Destroy()
		if penahan[e.id] == di then
			penahan[e.id] = nil
		end
	end
	task.delay(a.lama + 1.5, periksa)
end

-- satu bagian tidak ada lagi: batu yang ditendang, lapis gletser yang pecah
local function copotIsi(id: number, i: number)
	local di = penahan[id]
	local p = di and di.potong[i]
	if p then
		p:Destroy()
		di.potong[i] = nil
	end
end

-- Pindah ruang: semua yang tergambar dari ruang lama dibuang
local panah: { [number]: any } = {}
local function gantiRuang(k: any)
	medan = Medan.baru(k.n, k.a)
	kit:pakaiMedan(medan)
	efek:kosong()
	petarung:kosong()
	tokoh:kosong()
	boneka = Boneka.baru(kit, medan, k.latihan)
	table.clear(panah)
	for id, p in penahan do
		p.wadah:Destroy()
		penahan[id] = nil
	end
	kendali.racik, kendali.ulang = nil, nil
	table.clear(kendali.siap)
	laju:henti()
	papan:isiGema(0, -9)
	kendali.gema = 0
	lagaPapan:kosong()
	pentas:ganti(medan, k.r)
end

type Panah = { a: Vector3, d: Vector3, t: number, l: number, b: boolean? }
local Aksi: { [string]: (any, number) -> () } = {}

-- server mengembalikan badan ke dalam arena
function Aksi.kembali()
	laju:henti()
end

function Aksi.laga(k)
	lagaPapan:kabar(k)
end
function Aksi.tunggu()
	lagaPapan:menunggu()
end
function Aksi.gagal()
	lapor("Bot gagal dibuat, coba lagi")
end

function Aksi.lahir(k, kini)
	local e = efek:lahir(k, kini)
	if not e then
		return
	end
	pasangPenahan(e, kini)
	if e.bentuk == "terjang" and k.p == SAYA.UserId then
		laju:terjang(e, kini)
	end
	if e.angka.kedip then
		tokoh:hilang(k.p, kini + e.angka.lama)
	end
	if #e.elemen > 1 then
		papan:combo(e.hasil.nama, if k.q then `{nama(k.p)} dan {nama(k.q)}` else nama(k.p), kini)
	end
end

function Aksi.habis(k, kini)
	efek:habis(k, kini)
	if penahan[k.id] then
		penahan[k.id].wadah:Destroy()
		penahan[k.id] = nil
	end
end

function Aksi.racik(k, kini)
	tokoh:racik(k.p, k.k, k.t, k.u)
	local _, akar = Tokoh.badan(k.p)
	if akar and not k.lanjut then
		kit:bunyi("racik", akar.Position, 0.6)
	end
	if k.p == SAYA.UserId then
		local elemen = {}
		for _, kunci in k.k do
			table.insert(elemen, Data.SKILL[kunci].elemen)
		end
		kendali.racik = { k = k.k, u = k.u, elemen = elemen }
	end
end

function Aksi.lepas(k, kini)
	tokoh:lepas(k.p, k.k)
	if k.p == SAYA.UserId then
		kendali.racik = nil
		for e, t in k.siap do
			kendali.siap[e] = t
		end
	end
end

function Aksi.batal(k)
	tokoh:batal(k.p)
	if k.p == SAYA.UserId then
		kendali.racik = nil
	end
end

function Aksi.tolak(k)
	if k.u then
		kendali.siap[k.e] = k.u
	end
	kendali:beriPesan(`{Data.NAMA_ELEMEN[k.e] or "Skill"} {ALASAN[k.s] or "belum bisa"}`)
end

function Aksi.kena(k, kini)
	local letak: Vector3? = nil
	local b = boneka.daftar[k.s]
	if b then
		boneka:kabar(k, kini)
		letak = boneka:kepala(b) - Vector3.new(0, 3, 0)
	else
		petarung:kabar(k, kini)
		local _, akar = Tokoh.badan(k.s)
		letak = if akar then akar.Position else nil
		if k.s == SAYA.UserId and table.find(k.st, "Terpental") then
			laju:lontar(Vector3.new(k.x, 0, k.z), kini, k.g)
		end
		if k.s == SAYA.UserId and k.y then
			laju:angkat(k.y)
		end
		if k.s == SAYA.UserId and k.i then
			laju:ikat(k.i, kini)
		end
	end
	if letak and k.l > 0 then
		papan:luka(letak + Vector3.new(0, 3, 0), k.l, kini)
		efek:kena(k.e, letak, k.l, k.s)
	end
end

-- diseret, diikat ke pemilik rantai, ditandai, dan menghilang
function Aksi.seret(k, kini)
	if k.s == SAYA.UserId then
		laju:seret(k.a, k.l, kini)
	end
end
function Aksi.ikat(k, kini)
	if k.s == SAYA.UserId then
		laju:ikat(k.i, kini)
	end
end
function Aksi.tanda(k, kini)
	local b = boneka.daftar[k.s]
	if b then
		Status.tandai(b, k)
	else
		petarung:kabar(k, kini)
	end
end
-- Kepala Dingin menghapus status buruk, Pusar Bara mencabut apinya
function Aksi.bersih(k)
	local b = boneka.daftar[k.s] or petarung.daftar[k.s]
	for _, nama in if b then k.d else {} do
		b.status[nama] = nil
	end
end
-- skill dua babak: selama masih boleh, mengetuk elemennya lagi menjalankan babak keduanya
function Aksi.gratis(k)
	if k.s == SAYA.UserId then
		kendali:pakaiUlang(k.k, k.u)
	end
end
function Aksi.hilang(k)
	tokoh:hilang(k.s, k.u)
end
function Aksi.geser(k, kini)
	efek:geser(k, kini)
	local di = penahan[k.id]
	if di then
		di.tempat = di.tempat.Rotation + k.a
		for i, p in di.potong do
			p.CFrame = letakIsi(di.tempat, di.isi[i], 1)
		end
	end
end
function Aksi.belok(k)
	efek:belok(k)
end
function Aksi.bara(k, kini)
	efek:bara(k, kini)
end
function Aksi.cermin(k, kini)
	efek:cermin(k, kini)
end
function Aksi.perisai(k)
	petarung:perisai(k)
end
function Aksi.gema(k, kini)
	if k.s == SAYA.UserId then
		papan:isiGema(k.n, kini)
		kendali.gema = k.n
	end
end

function Aksi.panah(k)
	panah[k.id] = { a = k.a, d = k.d, t = k.t, l = k.l, b = k.b }
end
function Aksi.panahHabis(k)
	panah[k.id] = nil
	kit:partikel("debu", k.a, 3, Vector3.yAxis)
	if k.s == "tembok" then
		kit:bunyi("kena", k.a, 0.6)
	end
end
function Aksi.tahan(k)
	efek:tahan(k)
end
for _, j in { "sambar", "titik", "jalur", "mendarat", "hirup", "jerat", "ketuk", "lama" } do
	Aksi[j] = function(k, kini)
		efek[j](efek, k, kini)
	end
end
local ketukEfek = Aksi.ketuk
function Aksi.ketuk(k, kini)
	ketukEfek(k, kini)
	local e = efek.jurus[k.id]
	if e and (e.angka.lapis or e.angka.tendang) then
		copotIsi(k.id, k.n)
	end
end
function Aksi.sisa(k)
	efek:tinggal(k)
end
function Aksi.putus(k, kini)
	local _, akar = Tokoh.badan(k.s)
	if akar then
		efek:putus(akar.Position, kini)
	end
	if k.s == SAYA.UserId then
		lapor(if k.l then "Racikanmu putus kena serangan" else "Mantramu putus tersetrum")
	end
end
-- isi ulang yang dipercepat Cakar Kilat
function Aksi.siap(k)
	if k.s == SAYA.UserId then
		kendali.siap[k.e] = k.u
	end
end
for _, j in { "jatuh", "bangun", "pulih", "tembak", "boneka", "petarung", "pergi" } do
	Aksi[j] = function(k, kini)
		local b = boneka.daftar[k.s]
		if not b then
			petarung:kabar(k, kini)
			if j == "pergi" then
				tokoh:lupa(k.s)
			end
			return
		end
		boneka:kabar(k, kini)
		if j == "jatuh" then
			kit:partikel("debu", Vector3.new(b.x, medan.tinggi(b.x, b.z) + 0.5, b.z), 6, Vector3.yAxis)
		end
	end
end

Kabar.OnClientEvent:Connect(function(daftar: { any })
	local kini = waktuGambar()
	for _, k in daftar do
		local f = Aksi[k.j]
		-- kabar yang datang sebelum tahu ruangnya tidak bisa digambar
		if f and (medan or k.j == "ruang") then
			f(k, kini)
		end
	end
end)
Goyang.OnClientEvent:Connect(function(daftar: { Vector3 })
	for _, v in if boneka.geser then daftar else {} do
		boneka:geser(v.X, v.Y, v.Z)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	tokoh:lupa(player.UserId)
end)

-- ---------- menu kecil: arena, siang malam, getar, cara mantra, petunjuk ----------
local malam = 0
local fps: any = nil
do
	local buat = Papan.buat
	local gui = papan.gui
	-- satu tombol di pojok, supaya tengah layar tetap lega; isinya turun saat dibuka
	local menu = buat("TextButton", { Name = "Menu", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(76, 44), BackgroundColor3 = Color3.fromRGB(12, 20, 28), BackgroundTransparency = 0.3, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 15, Text = "Menu", ZIndex = 9 }, gui)
	buat("UICorner", { CornerRadius = UDim.new(0, 8) }, menu)
	fps = buat("TextLabel", { Name = "FPS", Position = UDim2.fromOffset(92, 8), Size = UDim2.fromOffset(64, 44), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.5, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium, TextSize = 14, Text = "" }, gui)
	local baris = buat("Frame", { Name = "IsiMenu", Position = UDim2.fromOffset(8, 58), Size = UDim2.fromOffset(306, 214), BackgroundTransparency = 1, Visible = false, ZIndex = 9 }, gui)
	-- dua kolom supaya semuanya muat di layar pendek
	buat("UIGridLayout", { CellSize = UDim2.fromOffset(150, 44), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, baris)
	menu.Activated:Connect(function()
		baris.Visible = not baris.Visible
	end)
	local function tombol(teks: string, urutan: number, tekan: (any) -> ())
		local t = buat("TextButton", { LayoutOrder = urutan, Size = UDim2.fromOffset(150, 44), BackgroundColor3 = Color3.fromRGB(12, 20, 28), BackgroundTransparency = 0.15, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14, Text = teks, ZIndex = 9 }, baris)
		buat("UICorner", { CornerRadius = UDim.new(0, 8) }, t)
		t.Activated:Connect(function()
			tekan(t)
		end)
		return t
	end
	local tDuel, tDuel2
	local function mintaDuel(per: number)
		baris.Visible = false
		lapor("Menyiapkan pertandingan...")
		Minta:FireServer("duel", per)
	end
	tDuel = tombol("Duel lawan bot", 1, function()
		mintaDuel(1)
	end)
	tDuel2 = tombol("2 lawan 2", 2, function()
		mintaDuel(2)
	end)
	local tPulang = tombol("Kembali latihan", 1, function()
		baris.Visible = false
		Minta:FireServer("latihan")
	end)
	tPulang.Visible = false
	local tArena = tombol("Arena", 3, function()
		if medan then
			local i = table.find(Medan.DAFTAR, medan.nama) or 0
			Minta:FireServer("arena", Medan.DAFTAR[i % #Medan.DAFTAR + 1])
		end
	end)
	Aksi.ruang = function(k)
		gantiRuang(k)
		tArena.Text = "Arena: " .. Medan.NAMA[k.n]
		tArena.Visible, tDuel.Visible, tDuel2.Visible, tPulang.Visible = k.latihan, k.latihan, k.latihan, not k.latihan
	end
	tombol("Siang", 4, function(t)
		malam = 1 - malam
		t.Text = if malam == 1 then "Malam" else "Siang"
		-- hanya di HP ini, untuk melihat skill dan arena di dua cahaya
		pentas:aturJam(if malam == 1 then 20 else 14)
		kit:aturMalam(malam)
	end)
	tombol("Getar: ya", 5, function(t)
		kit.bolehGetar = not kit.bolehGetar
		t.Text = if kit.bolehGetar then "Getar: ya" else "Getar: tidak"
	end)
	local depan = buat("ScreenGui", { Name = "SkillCara", ResetOnSpawn = false, DisplayOrder = 9, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets }, gui.Parent)
	local isi = buat("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -40, 0, 244), BackgroundColor3 = Color3.fromRGB(12, 20, 28), BackgroundTransparency = 0.08, AutoButtonColor = false,
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium, TextSize = 16, TextWrapped = true, LineHeight = 1.25, RichText = true,
		Text = "",
	}, depan)
	buat("UISizeConstraint", { MaxSize = Vector2.new(560, 244) }, isi)
	buat("UICorner", { CornerRadius = UDim.new(0, 12) }, isi)
	local CARA = {
		gambar = "<b>Cara main</b>\nPilih elemen, lalu gambar bentuknya di lingkaran kanan. Lupa bentuknya? Ketuk gambar kecil di atas lingkaran.\nPilih enam simbolmu lewat Menu. Simbol berbingkai kuning ditumpuk di atas yang baru kamu gambar.\n<b>Combo di tangan:</b> garis Api, ganti Es, gambar lagi sebelum titik putihnya habis. Bentuk terakhir menentukan jadinya.\n<b>Combo di arena:</b> pasang Tembok Api, lalu tebas dengan Slash Angin.\n\nKetuk untuk mulai",
		tombol = "<b>Cara main</b>\nKetuk elemen untuk menyerang.\nTahan tombolnya, geser ke pilihan, lalu lepas untuk skill lain.\n<b>Combo di tangan:</b> ketuk elemen lain sebelum lingkaran putih habis.\n<b>Combo di arena:</b> pasang Tembok Api, lalu tebas dengan Slash Angin.\nDi komputer: 1 sampai 5, atau tahan angka lalu Q, E, R, F, G.\n\nKetuk untuk mulai",
	}
	isi.Text = CARA.gambar
	isi.Activated:Connect(function()
		isi.Visible = false
	end)
	tombol("Mantra: gambar", 6, function(t)
		local ya = not lukis.aktif
		pakaiGambar(ya)
		t.Text = if ya then "Mantra: gambar" else "Mantra: tombol"
		isi.Text = if ya then CARA.gambar else CARA.tombol
	end)
	tombol("Cara main", 7, function()
		baris.Visible = false
		isi.Visible = not isi.Visible
	end)
	local bekal = Bekal.baru(gui.Parent, function(daftar)
		local kirim = {}
		for i, peran in daftar do
			kirim[i] = table.find(Data.PERAN, peran)
		end
		Minta:FireServer("bekal", kirim)
	end)
	tombol("Pilih simbol", 3, function()
		baris.Visible = false
		bekal:buka(kendali.bekal, Lukis.WARNA)
	end)
	-- jawaban server: d = simbol yang sekarang dibawa, tolak = sedang bertanding
	Aksi.bekal = function(k)
		if k.tolak then
			lapor("Simbol diganti setelah pertandingan")
			return
		end
		local daftar = {}
		for i, n in k.d do
			daftar[i] = Data.PERAN[n]
		end
		kendali.bekal = daftar
		lukis:bawa(daftar)
	end
end

-- ---------- tiap bingkai ----------
local bidikLalu = 0
local bingkai, lamaBingkai = 0, 0
local PANAH = Vector3.new(0.55, 0.8, 0.55)
RunService:BindToRenderStep("SkillGambar", Enum.RenderPriority.Camera.Value + 2, function(dt: number)
	bingkai += 1
	lamaBingkai += dt
	if lamaBingkai >= 0.5 then
		fps.Text = `{math.floor(bingkai / lamaBingkai + 0.5)} FPS`
		bingkai, lamaBingkai = 0, 0
	end
	if not medan then
		return
	end
	local kini = waktuGambar()
	kit:mulai(kini)
	boneka:gambar(kini, dt)
	petarung:gambar(kit, kini)
	efek:gambar(kini)
	for id, d in tokoh.isi do
		if d.racik then
			local _, akar = Tokoh.badan(id)
			if akar then
				Racikan.gambar(kit, d.racik, akar.CFrame, kini, id)
			end
		end
	end
	for id, p in panah do
		local umur = kini - p.t
		if umur > 4 then
			panah[id] = nil
		else
			kit:utuh("tombak", "panah", CFrame.lookAt(p.a + p.d * (p.l * umur), p.a + p.d * (p.l * umur + 1)), PANAH)
		end
	end
	local tuju = bidikan()
	if incaran then
		local r = incaran.r + 0.14 * math.sin(kini * 5)
		Hiasan.alas(kit, "lingkar_incar", incaran.p, r, kini, 1, 0.35)
	end
	kit:selesai()

	-- darah di atas kepala, penanda lawan di luar pandangan, dan kilau batas
	local saya = petarung.daftar[SAYA.UserId]
	local tertera, semuaLetak, lawan = {}, {}, {}
	for _, b in boneka.daftar do
		if not b.jatuh then
			table.insert(tertera, { b = b, p = boneka:kepala(b) })
		end
	end
	for id, b in petarung.daftar do
		local p = Petarung.letak(b)
		if p then
			table.insert(semuaLetak, p)
			if b ~= saya then
				-- yang kena Bisik Angin kita: mantra yang sedang disusunnya terbaca
				local bisik, r = Status.tanda(b, "bisik", kini), tokoh.isi[id] and tokoh.isi[id].racik
				local bocor = bisik and bisik.oleh == SAYA.UserId and r and Racik.campur(r.k)
				table.insert(tertera, { b = b, p = p + Vector3.new(0, 4.2, 0), nama = nama(id), bocor = bocor and bocor.nama })
				if saya and b.tim ~= saya.tim and not b.jatuh then
					table.insert(lawan, p)
				end
			end
		end
	end
	papan:gambar(kini, tertera, saya)
	lagaPapan:gambar(waktu())
	laju.boleh = lagaPapan:boleh()
	pentas:gambar(semuaLetak, waktu())
	kendali:gambar()
	lukis:gambar()

	local _, akar, h = Tokoh.badan(SAYA.UserId)
	local milik = tokoh.isi[SAYA.UserId]
	local r = milik and milik.racik
	if tuju and kini - bidikLalu > 0.1 and (r or efek:dikemudikan(SAYA.UserId)) then
		bidikLalu = kini
		Bidik:FireServer(tuju)
	end
	-- menghadap bidikan menjelang dan sesaat setelah jurus keluar
	local tegas = (r and r.u - kini < 0.35) or (milik and milik.jurus and kini - milik.jurus.t0 < 0.3)
	laju:menghadap(if tegas and tuju and akar then tuju - akar.Position else nil)
	penanda:gambar(lawan, if akar then akar.Position else nil)
	laju:maju(akar, h, kini, {
		medan = medan,
		beku = saya ~= nil and (Status.punya(saya, "Beku", kini) or Status.punya(saya, "Diam", kini)),
		berat = saya ~= nil and (Status.punya(saya, "Berat", kini) or Status.punya(saya, "Kukuh", kini)),
		lambat = saya ~= nil and Status.punya(saya, "Lambat", kini),
		tertahan = saya ~= nil and Status.punya(saya, "Tertahan", kini),
		licin = saya ~= nil and Status.punya(saya, "Licin", kini),
		gesit = saya ~= nil and Status.punya(saya, "Gesit", kini),
		melesat = saya ~= nil and Status.punya(saya, "Melesat", kini),
		tunggang = saya ~= nil and Status.punya(saya, "Menunggang", kini) and saya.jatuh == nil,
		terikat = saya ~= nil and Status.punya(saya, "Terikat", kini),
		jatuh = saya ~= nil and saya.jatuh ~= nil,
		tarik = if saya and akar and Status.punya(saya, "Tertarik", kini) then efek:tarikan(akar.Position, SAYA.UserId, kini) else nil,
	})

	if kit.guncang > 0.01 then
		if kit.bolehGetar then
			local g = kit.guncang * 0.45
			local k = Workspace.CurrentCamera
			k.CFrame *= CFrame.new((math.noise(kini * 23, 1) * 2) * g, (math.noise(kini * 23, 7) * 2) * g, 0)
		end
		kit.guncang *= math.exp(-dt * 9)
	end
end)

Minta:FireServer("potret")

-- ---------- bentuk skill ----------
while ReplicatedStorage:GetAttribute(Skill.STATUS) == nil or ReplicatedStorage:GetAttribute(Skill.STATUS) == "memuat" do
	ReplicatedStorage:GetAttributeChangedSignal(Skill.STATUS):Wait()
end
if ReplicatedStorage:GetAttribute(Skill.STATUS) == "siap" then
	local aset = ReplicatedStorage:WaitForChild(Skill.WADAH)
	local batas = os.clock() + 30
	while #aset:GetDescendants() < (aset:GetAttribute("Jumlah") or 0) and os.clock() < batas do
		task.wait(0.2)
	end
	local kurang = kit:muat(aset)
	if kurang > 0 then
		warn("Skill: bentuk tidak ketemu:", kurang)
		kendali:beriPesan(`{kurang} bentuk skill belum ketemu, dipakai bentuk sederhana`)
	end
else
	kendali:beriPesan("Bentuk skill " .. tostring(ReplicatedStorage:GetAttribute(Skill.STATUS)) .. ", dipakai bentuk sederhana")
end

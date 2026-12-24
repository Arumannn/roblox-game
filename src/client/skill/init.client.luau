--!strict
-- Arena skill di HP: menerima kabar server, menggambar semua jurus, dan mengirim tombol yang ditekan.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local bersama = ReplicatedStorage:WaitForChild("Skill")
local Skill = require(bersama) :: any
local Data = require(bersama:WaitForChild("Data")) :: any
local Arena = require(bersama:WaitForChild("Arena")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Kit = require(script.Kit) :: any
local Efek = require(script.efek) :: any
local Hiasan = require(script.efek.Hiasan) :: any
local Boneka = require(script.Boneka) :: any
local Tokoh = require(script.Tokoh) :: any
local Racikan = require(script.Racikan) :: any
local Irama = require(script.Irama) :: any
local Laju = require(script.Laju) :: any
local Papan = require(script.Papan) :: any
local Kendali = require(script.Kendali) :: any
local Lukis = require(script.Lukis) :: any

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
local efek = Efek.baru(kit, function(id: number): CFrame?
	local _, akar = Tokoh.badan(id)
	return if akar then akar.CFrame else nil
end)
local boneka = Boneka.baru(kit)
local laju = Laju.baru()
local papan = Papan.baru(boneka)

-- ---------- membidik ----------
local SUDUT = math.cos(math.rad(32))
local incaran: any = nil
local function bidikan(): Vector3?
	local _, akar = Tokoh.badan(SAYA.UserId)
	if not akar then
		return nil
	end
	local kamera = Workspace.CurrentCamera.CFrame
	local pandang = Vector3.new(kamera.LookVector.X, 0, kamera.LookVector.Z)
	pandang = if pandang.Magnitude > 0.01 then pandang.Unit else akar.CFrame.LookVector
	local dari = akar.Position
	local pilih, nilai = nil, math.huge
	for _, b in boneka.daftar do
		if b.jatuh then
			continue
		end
		local ke = Vector3.new(b.x - dari.X, 0, b.z - dari.Z)
		local jauh = ke.Magnitude
		if jauh < 75 and jauh > 1 then
			local lurus = ke.Unit:Dot(pandang)
			if lurus > SUDUT then
				-- yang paling dekat ke tengah layar menang; jarak hanya pemecah seri
				local v = (1 - lurus) * 260 + jauh * 0.35
				if v < nilai then
					pilih, nilai = b, v
				end
			end
		end
	end
	incaran = pilih
	if pilih then
		return Vector3.new(pilih.x, Arena.tinggi(pilih.x, pilih.z) + 3 * pilih.skala, pilih.z)
	end
	local p = dari + pandang * 32
	return Vector3.new(p.X, Arena.tinggi(p.X, p.Z) + 3, p.Z)
end

local kendali: any
kendali = Kendali.baru(function(elemen: string, peran: string)
	local tuju = bidikan()
	if tuju then
		Minta:FireServer("tekan", table.find(Data.ELEMEN, elemen), table.find(Data.PERAN, peran), tuju)
	end
end, waktu)
-- mantra yang digambar memakai pesan yang sama, ditambah "gambar" untuk menahan racikan selama menggambar elemen berikutnya
local lukis = Lukis.baru(kendali, function(perintah: string, elemen: string?, peran: string?)
	if perintah == "gambar" then
		Minta:FireServer("gambar")
		return
	end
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
local ALASAN = { ["isi ulang"] = "masih mengisi ulang", ["sudah dipakai"] = "sudah ada di racikan", ["penuh"] = "racikan sudah penuh", ["tidak ada resep"] = "belum bisa digabung" }

local function nama(id: number): string
	local p = Players:GetPlayerByUserId(id)
	return if p then p.DisplayName else "teman"
end

-- dinding es benar-benar menahan pemain; tiap HP memasang penahannya sendiri
local penahan: { [number]: BasePart } = {}
local function pasangPenahan(e: any)
	if e.bentuk ~= "tembok" or not table.find(e.elemen, "es") then
		return
	end
	local p = Instance.new("Part")
	p.Name = "SkillPenahan"
	p.Anchored = true
	p.Transparency = 1
	p.CastShadow = false
	p.Size = Vector3.new(e.angka.lebar, e.angka.tinggi, 2)
	p.CFrame = CFrame.lookAt(e.asal, e.asal + Vector3.new(e.arah.X, 0, e.arah.Z)) * CFrame.new(0, e.angka.tinggi / 2 - 1, 0)
	p.Parent = Workspace
	penahan[e.id] = p
	task.delay(e.angka.lama + 1, function()
		p:Destroy()
		penahan[e.id] = nil
	end)
end

type Panah = { a: Vector3, d: Vector3, t: number, l: number, b: boolean? }
local panah: { [number]: Panah } = {}
local Aksi: { [string]: (any, number) -> () } = {}

function Aksi.lahir(k, kini)
	local e = efek:lahir(k, kini)
	if not e then
		return
	end
	pasangPenahan(e)
	if e.bentuk == "terjang" and k.p == SAYA.UserId then
		laju:terjang(e, kini)
	end
	if #e.elemen > 1 then
		papan:combo(e.hasil.nama, if k.q then `{nama(k.p)} dan {nama(k.q)}` else nama(k.p), kini)
	end
end

function Aksi.habis(k, kini)
	efek:habis(k, kini)
	if penahan[k.id] then
		penahan[k.id]:Destroy()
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
	boneka:kabar(k, kini)
	local b = boneka.daftar[k.s]
	if b and k.l > 0 then
		papan:luka(boneka:kepala(b), k.l, kini)
		local p = boneka:kepala(b) - Vector3.new(0, 3, 0)
		efek:kena(k.e, p, k.l)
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
	kit:partikel("keping", k.a, 6, Vector3.yAxis)
end
for _, j in { "jatuh", "bangun", "pulih", "tembak", "boneka" } do
	Aksi[j] = function(k, kini)
		boneka:kabar(k, kini)
		if j == "jatuh" then
			local b = boneka.daftar[k.s]
			kit:partikel("debu", Vector3.new(b.x, Arena.tinggi(b.x, b.z) + 0.5, b.z), 6, Vector3.yAxis)
		end
	end
end

Kabar.OnClientEvent:Connect(function(daftar: { any })
	local kini = waktuGambar()
	for _, k in daftar do
		local f = Aksi[k.j]
		if f then
			f(k, kini)
		end
	end
end)
Goyang.OnClientEvent:Connect(function(daftar: { Vector3 })
	for _, v in daftar do
		boneka:geser(v.X, v.Y, v.Z)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	tokoh:lupa(player.UserId)
end)

-- ---------- tombol kecil: siang malam, getar, petunjuk ----------
local malam = 0
do
	local buat = Papan.buat
	local gui = papan.gui
	local baris = buat("Frame", { Position = UDim2.new(0, 8, 0, 62), Size = UDim2.fromOffset(440, 44), BackgroundTransparency = 1 }, gui)
	buat("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, baris)
	local function tombol(teks: string, urutan: number, tekan: (any) -> (), lebar: number?)
		local t = buat("TextButton", { LayoutOrder = urutan, Size = UDim2.fromOffset(lebar or 92, 44), BackgroundColor3 = Color3.fromRGB(12, 20, 28), BackgroundTransparency = 0.3, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14, Text = teks }, baris)
		buat("UICorner", { CornerRadius = UDim.new(0, 8) }, t)
		t.Activated:Connect(function()
			tekan(t)
		end)
		return t
	end
	tombol("Siang", 1, function(t)
		malam = 1 - malam
		t.Text = if malam == 1 then "Malam" else "Siang"
		-- hanya di HP ini, untuk melihat skill di dua cahaya
		Lighting.ClockTime = if malam == 1 then 21 else 14
		Lighting.Brightness = if malam == 1 then 1 else 2
		Lighting.Ambient = if malam == 1 then Color3.fromRGB(58, 74, 104) else Color3.fromRGB(128, 128, 128)
		Lighting.OutdoorAmbient = if malam == 1 then Color3.fromRGB(64, 84, 118) else Color3.fromRGB(128, 128, 128)
		kit:aturMalam(malam)
	end)
	tombol("Getar: ya", 2, function(t)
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
		gambar = "<b>Cara main</b>\nPilih Api, Angin, atau Es, lalu gambar bentuknya di lingkaran kanan.\nGaris menyerang, segitiga menahan, lingkaran untuk area, zigzag untuk bergerak.\n<b>Combo di tangan:</b> garis Api, ganti Es, garis lagi sebelum titik putihnya habis.\n<b>Combo di arena:</b> pasang Tembok Api, lalu tebas dengan Slash Angin.\nLupa bentuknya? Ketuk gambar kecil di atas lingkaran.\n\nKetuk untuk mulai",
		tombol = "<b>Cara main</b>\nKetuk Api, Angin, atau Es untuk menyerang.\nTahan tombolnya, geser ke pilihan, lalu lepas untuk skill lain.\n<b>Combo di tangan:</b> ketuk elemen lain sebelum lingkaran putih habis.\n<b>Combo di arena:</b> pasang Tembok Api, lalu tebas dengan Slash Angin.\nDi komputer: 1, 2, 3, atau tahan angka lalu Q, E, R.\n\nKetuk untuk mulai",
	}
	isi.Text = CARA.gambar
	isi.Activated:Connect(function()
		isi.Visible = false
	end)
	tombol("Mantra: gambar", 4, function(t)
		local ya = not lukis.aktif
		pakaiGambar(ya)
		t.Text = if ya then "Mantra: gambar" else "Mantra: tombol"
		isi.Text = if ya then CARA.gambar else CARA.tombol
	end, 128)
	tombol("Cara main", 3, function()
		isi.Visible = not isi.Visible
	end)
end

-- ---------- lapangan ----------
-- rumput dan bunga hutan di dalam lapangan disembunyikan, tanpa mengubah kode hutannya
task.spawn(function()
	local hutan = Workspace:WaitForChild("Hutan", 120)
	if not hutan then
		return
	end
	for _, n in { "rumput", "sebar" } do
		local f = hutan:WaitForChild(n)
		local function cek(p: Instance)
			if p:IsA("BasePart") and Arena.diLapang(p.Position.X, p.Position.Z) then
				p.Transparency = 1
			end
		end
		f.ChildAdded:Connect(cek)
		for _, p in f:GetChildren() do
			cek(p)
		end
	end
end)
-- baris tombol tes hutan disembunyikan supaya layarnya lega; angka FPS-nya tetap ada
task.spawn(function()
	local gui = SAYA:WaitForChild("PlayerGui"):WaitForChild("TesHutan", 120)
	local baris = gui and gui:FindFirstChildOfClass("Frame")
	if baris then
		baris.Visible = false
		baris:GetPropertyChangedSignal("Visible"):Connect(function()
			if baris.Visible then
				baris.Visible = false
			end
		end)
	end
end)

-- ---------- tiap bingkai ----------
local bidikLalu = 0
local PANAH = Vector3.new(0.55, 0.8, 0.55)
RunService:BindToRenderStep("SkillGambar", Enum.RenderPriority.Camera.Value + 2, function(dt: number)
	local kini = waktuGambar()
	kit:mulai(kini)
	boneka:gambar(kini, dt)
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
		local r = 2.6 * incaran.skala + 0.14 * math.sin(kini * 5)
		Hiasan.alas(kit, "lingkar_incar", Vector3.new(incaran.x, 0, incaran.z), r, kini, 1, 0.35)
	end
	kit:selesai()
	papan:gambar(kini)
	kendali:gambar()
	lukis:gambar()

	local _, akar, h = Tokoh.badan(SAYA.UserId)
	local milik = tokoh.isi[SAYA.UserId]
	local r = milik and milik.racik
	if r and tuju and kini - bidikLalu > 0.1 then
		bidikLalu = kini
		Bidik:FireServer(tuju)
	end
	-- menghadap bidikan menjelang dan sesaat setelah jurus keluar
	local tegas = (r and r.u - kini < 0.35) or (milik and milik.jurus and kini - milik.jurus.t0 < 0.3)
	laju:menghadap(if tegas and tuju and akar then tuju - akar.Position else nil)
	laju:maju(akar, h, kini)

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

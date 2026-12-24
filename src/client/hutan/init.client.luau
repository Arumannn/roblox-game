--!strict
-- Tes hutan di HP: menggambar hutan, menampilkan angka kelancaran, dan menjalankan tes otomatis.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local folder = ReplicatedStorage:WaitForChild("Hutan")
local Hutan = require(folder) :: any
local Letak = require(folder:WaitForChild("Letak")) :: any
local Atur = require(script.Atur) :: any
local Bangun = require(script.Bangun) :: any
local Layar = require(script.Layar) :: any
local Ukur = require(script.Ukur) :: any

local layar = Layar.baru()

while ReplicatedStorage:GetAttribute(Hutan.STATUS) == nil or ReplicatedStorage:GetAttribute(Hutan.STATUS) == "memuat" do
	ReplicatedStorage:GetAttributeChangedSignal(Hutan.STATUS):Wait()
end
local status = ReplicatedStorage:GetAttribute(Hutan.STATUS)
if status ~= "siap" then
	layar.angka.Text = "Hutan " .. status
	return
end

local aset = ReplicatedStorage:WaitForChild(Hutan.WADAH)
local batas = os.clock() + 30
while #aset:GetDescendants() < (aset:GetAttribute("Jumlah") or 0) and os.clock() < batas do
	task.wait(0.2)
end
local hasil, kurang = Bangun.mulai(aset, function(bagian)
	layar.angka.Text = `Menyusun hutan {math.floor(bagian * 100)}%`
end)
if not hasil then
	layar.angka.Text = "Hutan gagal: patokan ukuran tidak ketemu"
	return
end
layar.angka.Text = "Memuat gambar..."
pcall(function()
	ContentProvider:PreloadAsync({ hasil.kelompok.tetap, hasil.kelompok.pohon })
end)

local atur = Atur.baru(hasil)
local sedangTes = false

local JUDUL = { rumput = "Rumput", bayangan = "Bayangan", pohon = "Pohon" }
local function segarkan()
	for jenis, judul in JUDUL do
		layar.tombol[judul].Text = `{judul}: {atur.kini[jenis]}`
	end
end
for i, jenis in { "rumput", "bayangan", "pohon" } do
	layar.tambahTombol(JUDUL[jenis], i, nil, function()
		if not sedangTes then
			atur:ganti(jenis)
			segarkan()
		end
	end)
end

local function bulat(x: number?, bagi: number?): string
	return if x then tostring(math.round(x / (bagi or 1))) else "-"
end

-- Tiap babak: kamera diam di sudut yang sama dengan gambar perbandingan, tunggu sebentar, lalu ukur.
local BABAK = {
	{ "Penuh", "penuh", "nyala", "15" },
	{ "Rumput setengah", "setengah", "nyala", "15" },
	{ "Tanpa rumput", "mati", "nyala", "15" },
	{ "Tanpa bayangan", "penuh", "mati", "15" },
	{ "Pohon 30", "penuh", "nyala", "30" },
	{ "Paling ringan", "mati", "mati", "5" },
}

local function tesOtomatis()
	if sedangTes then
		return
	end
	sedangTes = true
	layar.baris.Visible = false
	local kamera = Workspace.CurrentCamera
	local tipeLama, sudutLama = kamera.CameraType, kamera.FieldOfView
	local v = function(t: { number }): Vector3
		return Hutan.ASAL + Vector3.new(t[1], t[2], t[3])
	end
	local semula = table.clone(atur.kini)
	local isi = { { "Keadaan", "FPS", "Terberat", "CPU ms", "GPU ms", "Gambar", "Segitiga" } }
	local kerja = function()
		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.FieldOfView = Letak.kamera.fov
		kamera.CFrame = CFrame.lookAt(v(Letak.kamera.dari), v(Letak.kamera.ke))
		local memori
		for i, b in BABAK do
			atur:pakai("rumput", b[2])
			atur:pakai("bayangan", b[3])
			atur:pakai("pohon", b[4])
			layar.angka.Text = `Tes {i} dari {#BABAK}: {b[1]}. Jangan sentuh layar dulu.`
			task.wait(3)
			local a = Ukur.selama(6)
			memori = memori or a.memori
			table.insert(isi, {
				b[1],
				bulat(a.fps),
				bulat(a.terberat),
				if a.cpu then string.format("%.1f", a.cpu) else "-",
				if a.gpu then string.format("%.1f", a.gpu) else "-",
				bulat(a.gambar),
				if a.segitiga then `{bulat(a.segitiga, 1000)} rb` else "-",
			})
		end
		local layarHp = kamera.ViewportSize
		layar.tabel(
			isi,
			`Ambil tangkapan layar ini, lalu kirim ke chat. Memori {bulat(memori)} MB, layar {bulat(layarHp.X)}x{bulat(layarHp.Y)}`
				.. (if #kurang > 0 then `, {#kurang} bagian tidak ketemu` else "")
		)
	end
	local ok, pesan = pcall(kerja)
	for jenis, nilai in semula do
		atur:pakai(jenis, nilai)
	end
	kamera.CameraType, kamera.FieldOfView = tipeLama, sudutLama
	layar.baris.Visible = true
	segarkan()
	sedangTes = false
	if not ok then
		warn("Tes hutan berhenti:", pesan)
		layar.angka.Text = "Tes berhenti di tengah jalan, coba sekali lagi"
	end
end

layar.tambahTombol("Tes otomatis", 4, Layar.HIJAU, tesOtomatis)
layar.baris.Visible = true
segarkan()

if #kurang > 0 then
	warn("Hutan: bagian tidak ketemu:", table.concat(kurang, ", "))
end

while true do
	if sedangTes then
		task.wait(0.5)
	else
		local a = Ukur.selama(1)
		if not sedangTes then
			layar.angka.Text = `{bulat(a.fps)} FPS, CPU {if a.cpu then string.format("%.1f", a.cpu) else "-"} ms, GPU {if a.gpu then string.format("%.1f", a.gpu) else "-"} ms, {bulat(a.gambar)} gambar, {bulat(a.segitiga, 1000)} rb segitiga`
				.. (if #kurang > 0 then `, {#kurang} bagian hilang` else "")
		end
	end
end

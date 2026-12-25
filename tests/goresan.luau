--!nocheck
-- Tes mantra yang digambar: lune run tests/goresan [tabel]
-- Bagian satu mengukur pengenal bentuk dengan ribuan gambar jempol BUATAN (tests/goresan-jempol.luau), bukan rekaman tangan orang.
-- Bagian dua memainkan game seutuhnya lewat layar sentuh tiruan.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local J = require("./goresan-jempol")
local Muat = require("./skill-muat")
local AKAR = if fs.isFile("default.project.json") then "." else ".."
local V2 = roblox.Vector2.new
local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama} ({tostring(pesan)})`, 2)
	end
	lulus += 1
	print("ok", nama)
end

local M = Muat.baru(AKAR)
local G = M.butuh(M.RS.Skill.Goresan)

-- ---------- pengenal ----------
local BENIH, N = 900000, if process.args[1] == "tabel" then 2000 else 300 -- benih lain dari yang dipakai saat menyetel
-- Di game yang dicari hanya goresan yang berguna untuk enam simbol yang dibawa. Bekalnya diacak dari semua simbol, tapi selalu memuat yang digambar.
local dasar = {}
for _, s in M.butuh(M.RS.Skill.Simbol) do
	table.insert(dasar, s)
end
local function bekalAcak(nama, i)
	local r = J.acak(i * 31 + 5)
	local bawa = {}
	for _, s in dasar do
		if not s.dari and s.tambah == nama then
			bawa[1] = s.peran
		end
	end
	while #bawa < 6 do
		local s = dasar[math.floor(r(1, #dasar + 0.99))]
		if not table.find(bawa, s.peran) then
			table.insert(bawa, s.peran)
		end
	end
	return G.boleh(bawa, nil)
end
local function ukur(daftar, tingkat, bekal)
	local hasil = {}
	for nama, f in daftar do
		local n = { benar = 0, salah = 0, gagal = 0, jadi = 0 }
		for i = 1, N do
			local h = G.kenali(f(J.acak(BENIH + i * 17 + #nama * 7001), J.TINGKAT[tingkat]), 92, if bekal then bekal(nama, i) else nil)
			if h.nama == nama then
				n.benar += 1
			elseif h.nama then
				n.salah += 1
			else
				n.gagal += 1
			end
			n.jadi += if h.nama then 1 else 0
		end
		for k in n do
			n[k] = math.floor(n[k] / N * 1000 + 0.5) / 10
		end
		hasil[nama] = n
	end
	return hasil
end
local BATAS = { rapi = 99.5, goyang = 98, kecil = 97, asal = 88 }
for _, t in { "rapi", "goyang", "kecil", "asal" } do
	local kurang, baris = {}, {}
	for nama, n in ukur(J.gambar, t, bekalAcak) do
		table.insert(baris, `{nama} {n.benar}% (jadi mantra lain {n.salah}%, ditolak {n.gagal}%)`)
		if n.benar < BATAS[t] or n.salah > (if t == "asal" then 7 else 4) then
			table.insert(kurang, `{nama} {n.benar} {n.salah}`)
		end
	end
	table.sort(baris)
	print("   " .. t .. ": " .. table.concat(baris, ", "))
	cek("gambar " .. t .. " dikenali", #kurang == 0, table.concat(kurang, ", "))
end
do
	local awal = G.boleh({ "serang", "tahan", "area", "gerak", "puncak", "silang" }, nil)
	local n = ukur(J.lain, "goyang", function()
		return awal
	end)
	local baris = {}
	for nama, x in n do
		table.insert(baris, `{nama} {x.jadi}%`)
	end
	print("   bukan mantra tapi jadi mantra: " .. table.concat(baris, ", "))
	-- sejak ada Puncak dan Lembah, siku L memang bisa terbaca sebagai salah satunya; angkanya hanya dicatat di atas
	cek("coretan acak jarang jadi mantra", n.coretan.jadi < 30, n.coretan.jadi)
	cek("ketukan dan titik ditolak halus", G.kenali({ V2(5, 5) }, 92).alasan == "kecil" and G.kenali({ V2(5, 5), V2(9, 7) }, 92).alasan == "kecil" and G.kenali({}, 92).alasan == "kecil")
	for bentuk, p in G.BENTUK do
		local balik, besar = {}, {}
		for i = #p, 1, -1 do
			table.insert(balik, p[i] * 60)
		end
		for i, q in p do
			besar[i] = q * 60
		end
		assert(G.kenali(besar, 92).nama == bentuk and G.kenali(balik, 92).nama == bentuk, `{bentuk} {G.kenali(besar, 92).nama} {G.kenali(balik, 92).nama}`)
	end
	cek("bentuk panduan sendiri dikenali dari dua arah", true)
end
if process.args[1] == "tabel" then
	return
end

-- ---------- lewat layar ----------
local U = require("./skill-utuh")
local T = U.T
local Data = M.butuh(M.RS.Skill.Data)
local a = U.pemain(101, "Satu", roblox.Vector3.new(-7, 3, 3040), false)
U.mulaiServer()
U.mulaiHP(a)
U.hp[a].ws.CurrentCamera.CFrame = roblox.CFrame.lookAt(roblox.Vector3.new(-5, 13, 3058), roblox.Vector3.new(-7, 3, 3019))
U.maju(2)
T.galat = {} -- arenanya belum diunggah di sini, jadi server memberi satu peringatan
a.Character:FindFirstChild("HumanoidRootPart").CFrame = roblox.CFrame.new(-7, 3, 3040)
local gui = a.PlayerGui.SkillLukis
local minta, kabar = {}, {}
T.siapa = a
U.RS.SkillSaluran.Kabar.OnClientEvent:Connect(function(daftar)
	table.move(daftar, 1, #daftar, #kabar + 1, kabar)
end)
T.siapa = nil
U.RS.SkillSaluran.Minta.OnServerEvent:Connect(function(_, ...)
	table.insert(minta, { ... })
end)
local function jempol(bentuk, benih, besar)
	-- jempol buatan ada di sekitar (120, 120); digeser ke pusat lingkaran
	local p = J.gambar[bentuk](J.acak(benih), J.TINGKAT[besar or "goyang"])
	for i, q in p do
		p[i] = q - V2(120, 120)
	end
	return p
end
local function terakhir()
	return minta[#minta] or {}
end
local bentukPeran = { garis = 1, segitiga = 2, lingkaran = 3, zigzag = 4, puncak = 5, lembah = 6 }
do
	local w, h = 873, 335
	local luar = {}
	local lompat = { 778 - 0, 303 - 58, 70 } -- kiri, atas, ukuran tombol lompat di dalam layar aman
	for _, x in gui:GetChildren() do
		if x:IsA("GuiObject") and x.Visible then
			local s, p, k = x.Size, x.Position, x.AnchorPoint
			local l, t = p.X.Offset - k.X * s.X.Offset, p.Y.Offset - k.Y * s.Y.Offset
			if l < 0 or t < 0 or l + s.X.Offset > w or t + s.Y.Offset > h then
				table.insert(luar, x.Name)
			end
			if l < lompat[1] + lompat[3] and l + s.X.Offset > lompat[1] and t + s.Y.Offset > lompat[2] then
				table.insert(luar, x.Name .. " menutupi tombol lompat")
			end
		end
	end
	cek("semua muat di layar HP dan tidak menutupi tombol lompat", #luar == 0, table.concat(luar, ", "))
	cek("lingkaran gambar dan tombolnya menahan sentuhan dari kamera", gui.Alas.ClassName == "TextButton" and gui.api.ClassName == "TextButton")
end
do
	-- bentuk yang sama, elemen berbeda, jurus berbeda
	for i, e in Data.ELEMEN do
		for bentuk, peran in bentukPeran do
			U.pilih(a, e)
			U.lukis(a, jempol(bentuk, 40 + i * 5 + peran))
			U.maju(0.2)
			local k = terakhir()
			assert(k[1] == "tekan" and k[2] == i and k[3] == peran, `{e} {bentuk}: {k[1]} {k[2]} {k[3]}, {gui.Ket.Text}`)
			U.maju(9)
		end
	end
	cek("6 simbol x 5 elemen mengeluarkan 30 skill yang benar", #T.galat == 0, T.galat[1])
end
do
	local n = #minta
	local coret = {}
	for i = 0, 60 do
		coret[i + 1] = V2(i / 60 * 60 * math.cos(i / 60 * 17), i / 60 * 60 * math.sin(i / 60 * 17))
	end
	U.lukis(a, coret)
	U.maju(0.1)
	cek("gambar tidak jelas tidak mengirim apa pun dan memberi tahu", #minta == n and gui.Ket.Visible and string.find(gui.Ket.Text, "Belum jelas"), gui.Ket.Text)
	U.lukis(a, { V2(0, 0), V2(4, 3), V2(8, 5) })
	U.maju(0.1)
	cek("gambar kekecilan diberi tahu", #minta == n and string.find(gui.Ket.Text, "Kekecilan"), gui.Ket.Text)
	U.lukis(a, jempol("sabit", 3, "rapi"))
	U.maju(0.1)
	cek("simbol yang tidak dibawa tidak mengeluarkan apa pun", #minta == n and string.find(gui.Ket.Text, "Belum jelas"), gui.Ket.Text)
	U.maju(6)
	-- Bintang selalu dibawa dan dibayar Gema, yang terisi sendiri di latihan
	U.pilih(a, "api")
	U.lukis(a, jempol("bintang", 3))
	U.maju(0.2)
	local k = terakhir()
	cek("menggambar bintang mengirim mantra Bintang", #minta > n and k[1] == "tekan" and Data.PERAN[k[3]] == Data.BINTANG, `{k[1]} {k[2]} {k[3]} {gui.Ket.Text}`)
	U.maju(12)
end
do
	-- simbol bertumpuk: goresan kedua di atas yang pertama mengganti skill yang sedang disusun
	local BARU = { "serang", "plus", "kotak", "sabit", "mata", "bidik" }
	U.maju(8)
	U.bawa(a, BARU)
	cek("keenam petunjuk berganti sesudah memilih simbol", gui.simbol1:FindFirstChildOfClass("TextLabel").Text ~= "")
	local no = {}
	for i, p in Data.PERAN do
		no[p] = i
	end
	local function lempar()
		for i = #kabar, 1, -1 do
			if kabar[i].j == "lahir" and kabar[i].p == a.UserId and string.sub(kabar[i].k, 1, 2) ~= "G." then
				return kabar[i].k
			end
		end
	end
	for i, e in Data.ELEMEN do
		for _, x in { { "plus", "garis", "garis" }, { "kotak", "kotak" }, { "sabit", "sabit" }, { "mata", "lingkaran", "garis" }, { "bidik", "lingkaran", "titik" } } do
			U.pilih(a, e)
			U.lukis(a, jempol(x[2], 60 + i * 3 + #x[1]))
			if x[3] then
				U.maju(0.35)
				U.lukis(a, if x[3] == "titik" then { V2(2, 1), V2(3, 1) } else jempol(x[3], 90 + i * 3 + #x[1]))
			end
			U.maju(0.1)
			local k = terakhir()
			assert(k[1] == "tekan" and k[2] == i and k[3] == no[x[1]], `{e} {x[1]}: {k[1]} {k[2]} {k[3]}, {gui.Ket.Text}`)
			U.maju(1.6)
			assert(lempar() == Data.kunci(e, x[1]), `{e} {x[1]} yang keluar {lempar()}`)
			U.maju(10)
		end
	end
	cek("5 simbol baru x 5 elemen digambar goresan demi goresan, 25 skillnya benar", #T.galat == 0, T.galat[1])
	-- induk yang tidak dibawa tidak pernah keluar sendiri
	local n = #minta
	U.pilih(a, "api")
	U.lukis(a, jempol("lingkaran", 75))
	U.maju(0.2)
	cek("lingkaran yang tidak dibawa menunggu goresan tambahannya", #minta == n and string.find(gui.Ket.Text, "satu goresan lagi"), gui.Ket.Text)
	U.maju(3)
	-- layar pilih simbol: tujuh ditolak, lima belum bisa dipakai
	U.tombolKecil(a, "Pilih simbol")
	local layar = a.PlayerGui.SkillBekal
	layar.Alas.Simbol.tahan.Activated:api()
	cek("simbol ketujuh ditolak", string.find(layar.Alas.Judul.Text, "Sudah enam"), layar.Alas.Judul.Text)
	layar.Alas.Simbol.bidik.Activated:api()
	layar.Alas.Pakai.Activated:api()
	cek("lima simbol belum bisa dipakai", layar.Enabled and string.find(layar.Alas.Judul.Text, "1 simbol lagi"), layar.Alas.Judul.Text)
	layar.Alas.Tutup.Activated:api()
	T.siapa = a
	for _, buruk in { 5, {}, { 1, 2, 3, 4, 5, 5 }, { 1, 2, 3, 4, 5, 99 }, { 1, 2, 3, 4, 5, 0 / 0 }, { "a", 2, 3, 4, 5, 6 } } do
		U.RS.SkillSaluran.Minta:FireServer("bekal", buruk)
	end
	T.siapa = nil
	U.maju(1)
	cek("daftar simbol yang rusak diabaikan server", #T.galat == 0 and gui.simbol2.Visible, T.galat[1])
	U.bawa(a, table.move(Data.PERAN, 1, Data.BEKAL, 1, {}))
	U.maju(8)
end
local function namaCombo()
	for _, x in a.PlayerGui.SkillPapan:GetChildren() do
		if x:IsA("TextLabel") and x.TextSize > 20 then
			return x.Text
		end
	end
end
do
	U.maju(8)
	-- combo dalam satu racikan: garis api, ganti es, garis. Menggambarnya pelan (0,9 detik)
	U.pilih(a, "api")
	U.lukis(a, jempol("garis", 5))
	U.maju(0.9)
	U.pilih(a, "es")
	U.maju(0.35)
	local garis = {}
	for i = 0, 54 do
		garis[i + 1] = V2(-50 + i * 1.8, 30 - i)
	end
	U.lukis(a, garis)
	U.maju(2)
	cek("combo dengan berganti elemen lalu menggambar lagi, walau gambarnya pelan", namaCombo() == "Retak Suhu", namaCombo())
	U.pilih(a, "api")
	U.lukis(a, jempol("garis", 7))
	U.maju(0.1)
	cek("isi ulang diberi tahu tanpa bertanya ke server", string.find(gui.Ket.Text, "mengisi ulang"), gui.Ket.Text)
	U.maju(9)
	-- tembok lalu slash digambar beruntun: temboknya berdiri dulu, Slash Api baru muncul saat ditebas
	U.pilih(a, "api")
	U.lukis(a, jempol("segitiga", 6))
	U.maju(0.3)
	U.pilih(a, "angin")
	local petunjuk = gui.simbol1:FindFirstChildOfClass("TextLabel")
	U.maju(0.1)
	cek("petunjuk tidak menjanjikan Slash Api dari tangan", petunjuk.Text == "Slash Angin", petunjuk.Text)
	U.lukis(a, jempol("garis", 8))
	U.maju(0.6)
	cek("belum ada Slash Api waktu temboknya baru berdiri", namaCombo() ~= "Slash Api", namaCombo())
	U.maju(1.8)
	cek("Slash Api muncul saat tembok yang berdiri kena Slash Angin", namaCombo() == "Slash Api", namaCombo())
	U.maju(9)
	U.pilih(a, "api")
	U.lukis(a, jempol("garis", 9))
	U.maju(0.4)
	U.pilih(a, "angin")
	U.lukis(a, jempol("zigzag", 10))
	U.maju(0.4)
	U.pilih(a, "es")
	U.lukis(a, jempol("garis", 11))
	U.maju(2.2)
	cek("tiga elemen digambar beruntun jadi Tornado Aurora", namaCombo() == "Tornado Aurora", namaCombo())
	U.maju(10)
end
do
	-- server: menahan racikan paling banyak sekali per elemen, jadi HP curang tidak bisa menggantungnya
	local Cast = M.butuh(M.server.Cast)
	local c = Cast.baru()
	cek("tidak ada yang ditahan sebelum meracik", c:tahan(0) == false)
	c:tekan("api", "serang", 0)
	local ya, lagi = c:tahan(1.0), c:tahan(1.5)
	cek("racikan ditahan sekali saja", ya and not lagi and c:maju(2.69) == nil and c:maju(2.7).nama == "Bola Api")
	c = Cast.baru()
	c:tekan("api", "serang", 0)
	c:tahan(1)
	c:tekan("angin", "serang", 2)
	c:tahan(2.1)
	c:tekan("es", "serang", 3)
	c:tahan(3.1)
	c:tekan("petir", "serang", 4)
	c:tahan(4.1)
	c:tekan("tanah", "serang", 5)
	local habis = c:tahan(5.1)
	local h = c:maju(6.2)
	cek("elemen kelima langsung menutup racikan", habis == false and h ~= nil and h.nama == "Hujan Bintang", h and h.nama)
	T.siapa = a
	local remote = U.RS.SkillSaluran.Minta
	for _ = 1, 100 do
		remote:FireServer("gambar", {}, 0 / 0)
	end
	T.siapa = nil
	U.maju(1)
	cek("pesan menahan yang dibanjiri tidak merusak server", #T.galat == 0)
end
do
	-- jempol kiri dan jari lain tidak ikut menggambar
	U.pilih(a, "es")
	local uis = U.hp[a].layanan.UserInputService
	local lain = T.baru("InputObject")
	lain.UserInputType = roblox.Enum.UserInputType.Touch
	U.lukis(a, jempol("lingkaran", 21), 1, function()
		lain.Position = roblox.Vector3.new(100, 300, 0)
		uis.InputChanged:api(lain, false)
	end)
	U.maju(0.2)
	cek("jari lain di layar tidak mengganggu gambar", terakhir()[2] == 3 and terakhir()[3] == 3)
	U.maju(8)
	U.kunci(a, "Two", true)
	U.maju(0.1)
	U.lukis(a, jempol("zigzag", 22))
	U.maju(0.2)
	cek("komputer: angka memilih elemen, tetikus menggambar", terakhir()[2] == 2 and terakhir()[3] == 4)
end
print(`{lulus} tes lulus`)

--!nocheck
-- Tes arena skill di luar Roblox: lune run tests/skill
-- Aturan diuji dengan kode server yang asli; bagian kedua menjalankan server dan dua HP bersama di atas Roblox tiruan.
-- TIDAK teruji di sini: rupa, kelancaran, fisika, animasi di badan sungguhan, suara, dan jaringan sungguhan.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local U = require("./skill-utuh")
local V = roblox.Vector3.new
local AKAR = if fs.isFile("default.project.json") then "." else ".."

local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama} ({tostring(pesan)})`, 2)
	end
	lulus += 1
	print("ok", nama)
end
local function dekat(a, b, beda)
	return math.abs(a - b) <= (beda or 0.05)
end

local P = Panggung.baru(AKAR)
local Data, Racik, Cast, Periksa = P.Data, P.Racik, P.Cast, P.Periksa

-- ---------- resep ----------
do
	local n = 0
	for kunci in Data.SKILL do
		assert(Racik.dariKode(kunci).kode == kunci)
		n += 1
	end
	cek("skill dasar: tiap simbol ada di tiap elemen", n == #Data.ELEMEN * #Data.PERAN, n)

	-- nama tiap pertemuan di arena menurut rancangan
	local harap = {
		{ "api:tahan", "angin:serang", "Slash Api" }, { "api:tahan", "angin:silang", "Slash Api" }, { "api:tahan", "angin:area", "Tornado Api" },
		{ "api:tahan", "es:area", "Kabut Panas" }, { "api:puncak", "es:puncak", "Kabut Panas" }, { "angin:area", "api:serang", "Tornado Api" },
		{ "angin:area", "es:serang", "Tornado Beku" }, { "es:tahan", "api:serang", "Air Bah" }, { "es:tahan", "api:silang", "Air Bah" },
		{ "es:tahan", "angin:serang", "Slash Serpihan" }, { "es:tahan", "angin:area", "Tornado Beku" }, { "api:area", "angin:gerak", "Terjang Api" },
		{ "api:tahan", "petir:area", "Api Biru" }, { "api:tahan", "tanah:serang", "Bola Lava" }, { "angin:area", "petir:serang", "Badai Petir" }, { "angin:area", "tanah:serang", "Badai Pasir" },
		{ "es:tahan", "petir:serang", "Prisma Kilat" }, { "es:tahan", "tanah:serang", "Bongkah Salju" }, { "petir:tahan", "api:area", "Kembang Ledak" }, { "petir:tahan", "es:area", "Petir Membeku" },
		{ "petir:tahan", "angin:serang", "Jaring Kilat" }, { "petir:puncak", "tanah:area", "Arus Tanah" }, { "tanah:tahan", "api:area", "Letusan Batu" }, { "tanah:tahan", "es:puncak", "Tembok Duri" },
		{ "tanah:tahan", "angin:serang", "Badai Kerikil" }, { "tanah:tahan", "petir:area", "Tembok Magnet" },
	}
	local salah = {}
	for _, h in harap do
		local x = Racik.temu(Racik.dasar(h[1]), Racik.dasar(h[2]))
		if not x or x.nama ~= h[3] then
			table.insert(salah, `{h[1]} kena {h[2]} = {x and x.nama}`)
		end
	end
	cek("combo arena sesuai rancangan", #salah == 0, table.concat(salah, "; "))

	-- setiap benda berdiri yang dikenai elemen lain menghasilkan sesuatu, dan kodenya bisa dibaca HP
	local jumlah, beda = 0, {}
	for a, x in Data.SKILL do
		for b, y in Data.SKILL do
			local h, lama = Racik.temu(Racik.dasar(a), Racik.dasar(b))
			local boleh = x.elemen ~= y.elemen and not x.utuh and not y.utuh and (Data.TINGGAL[x.bentuk] or Data.TINGGAL[y.bentuk])
			if not boleh then
				assert(not h, a .. " dan " .. b .. " seharusnya tidak bergabung")
			elseif h then
				local balik = Racik.dariKode(h.kode)
				assert(balik.nama == h.nama and balik.bentuk == h.bentuk and balik.elemen[1] == h.elemen[1], h.kode)
				assert(h.elemen[1] == (if lama then x.elemen else y.elemen), "yang berdiri selalu elemen pertama: " .. h.kode)
				jumlah += 1
				beda[h.nama] = true
			else
				-- simbol penahan dan pembantu tidak memicu
				assert(not Data.PEMICU[(if Data.TINGGAL[x.bentuk] and not (x.bentuk == "tornado" and y.bentuk ~= "tornado" and Data.TINGGAL[y.bentuk]) then y else x).peran], a .. " dan " .. b)
			end
		end
	end
	local k = 0
	for _ in beda do
		k += 1
	end
	cek("semua pertemuan benda berdiri punya jurusnya", jumlah > 300 and k == 64, `{jumlah} pertemuan, {k} jurus`)
	cek("dua yang sama-sama melesat tidak bergabung", Racik.temu(Racik.dasar("api:serang"), Racik.dasar("angin:serang")) == nil)
	cek("elemen sama tidak bergabung", Racik.temu(Racik.dasar("api:tahan"), Racik.dasar("api:serang")) == nil)

	-- simbol terakhir menentukan wujud racikan
	local function campur(...)
		local h = Racik.campur({ ... })
		return h and h.nama
	end
	local wujud = {
		{ "api:serang", "angin:serang", "Roda Api" }, { "angin:serang", "api:silang", "Roda Api" }, { "angin:serang", "api:tahan", "Gapura Kobar" }, { "angin:gerak", "api:area", "Hujan Percik" },
		{ "api:serang", "angin:gerak", "Sayap Bara" }, { "api:serang", "es:serang", "Retak Suhu" }, { "es:serang", "api:tahan", "Cermin Suhu" }, { "es:serang", "api:puncak", "Dua Musim" },
		{ "api:gerak", "es:gerak", "Langkah Kontras" }, { "angin:serang", "es:silang", "Kipas Salju" }, { "angin:serang", "es:tahan", "Tirai Salju" }, { "es:silang", "angin:area", "Pusar Salju" }, { "es:serang", "angin:gerak", "Luncur Angin" },
		{ "petir:serang", "api:serang", "Kilat Surya" }, { "api:serang", "petir:tahan", "Obor Badai" }, { "tanah:serang", "api:serang", "Bom Lava" }, { "api:serang", "tanah:tahan", "Tungku Lava" }, { "petir:serang", "es:tahan", "Tembok Prisma" },
		{ "es:serang", "tanah:tahan", "Benteng Es" }, { "angin:serang", "petir:silang", "Slash Kilat" }, { "petir:serang", "angin:area", "Awan Guntur" }, { "tanah:serang", "angin:tahan", "Batu Melayang" }, { "tanah:silang", "petir:gerak", "Kereta Magnet" },
	}
	salah = {}
	for _, w in wujud do
		if campur(w[1], w[2]) ~= w[3] then
			table.insert(salah, `{w[1]} lalu {w[2]} = {campur(w[1], w[2])}`)
		end
	end
	cek("simbol terakhir menentukan wujud racikan", #salah == 0, table.concat(salah, "; "))
	local sifat = {}
	for _, p in { "serang", "tahan", "area", "gerak" } do
		local h = Racik.campur({ "api:serang", "angin:serang", Data.kunci("es", p) })
		assert(h.nama == "Tornado Aurora" and Racik.dariKode(h.kode).sifat == h.sifat)
		table.insert(sifat, h.sifat)
	end
	cek("tiga elemen: jurusnya sama, sifatnya dari simbol terakhir", table.concat(sifat, " ") == "Tajam Terjaga Luas Lincah", table.concat(sifat, " "))

	-- total luka combo setara. Yang sengaja lebih kecil: uap yang menutup pandangan dan yang membuat terbang
	local aneh = {}
	for a, x in Data.SKILL do
		for b, y in Data.SKILL do
			for _, h in { Racik.temu(Racik.dasar(a), Racik.dasar(b)) or false, x.elemen ~= y.elemen and Racik.campur({ a, b }) or false } do
				if h and h.nama ~= "Kabut Panas" and h.nama ~= "Sayap Bara" then
					local c = h.angka
					local total = if c.nilai then 0 else c.luka + (c.akhir or 0) + (if c.detak then c.detak[2] * c.detak[3] else 0)
					for _, q in c.status do
						total += if q[1] == "Terbakar" then q[2] * (q[3] or 0) else 0
					end
					total = c.nilai or total
					if not dekat(total, if string.sub(h.kode, 1, 1) == "A" then 18 else 19) then
						aneh[h.nama] = total
					end
				end
			end
		end
	end
	local teks = {}
	for nama, v in aneh do
		table.insert(teks, `{nama} {v}`)
	end
	cek("luka combo dua elemen setara: 18 di arena, 19 diracik", #teks == 0, table.concat(teks, ", "))
end

-- ---------- meracik dan isi ulang ----------
do
	local A = Data.ATURAN
	local c = Cast.baru()
	cek("racikan mulai", c:tekan("api", "serang", 0) == "mulai")
	cek("belum keluar sebelum jendela habis", c:maju(1.19) == nil)
	cek("keluar sendiri kalau dibiarkan", c:maju(1.2).nama == "Bola Api")
	local ok, alasan = c:tekan("api", "tahan", 1.3)
	cek("isi ulang ditolak", ok == nil and alasan == "isi ulang")
	cek("elemen lain tetap siap", c:tekan("angin", "serang", 1.3) == "mulai")
	c:batal()
	cek("siap lagi setelah isi ulang", c:tekan("api", "tahan", 1.2 + A.KELAS.R) == "mulai")
	cek("yang akan berdiri keluar lebih cepat, isi ulangnya lebih lama", c:maju(5.2 + 0.69) == nil and c:maju(5.2 + A.SEGERA).nama == "Tembok Api" and dekat(c.siap.api, 5.2 + A.SEGERA + A.KELAS.S))

	c = Cast.baru()
	c:tekan("api", "serang", 0)
	cek("elemen kedua menambah", c:tekan("es", "serang", 1.0) == "tambah")
	cek("elemen yang sama ditolak", select(2, c:tekan("api", "serang", 1.1)) == "sudah dipakai")
	cek("jendela diperpanjang", c:maju(2.1) == nil and c:maju(2.2).nama == "Retak Suhu")
	cek("isi ulang racikan", dekat(c.siap.api, 2.2 + A.ISI_ULANG[2]) and dekat(c.siap.es, c.siap.api))

	c = Cast.baru()
	c:tekan("api", "serang", 0)
	c:tekan("angin", "gerak", 0.2)
	c:tekan("es", "serang", 0.4)
	cek("ketuk lagi: tetap ada waktu meracik paling singkat", c:tekan("es", "serang", 0.5) == "cepat" and c:maju(1.7) == nil and c:maju(1.8).nama == "Tornado Aurora")

	-- skill yang harus berdiri di arena hanya boleh jadi simbol terakhir
	local lolos, slash = {}, {}
	for a, x in Data.SKILL do
		for b, y in Data.SKILL do
			local h = x.elemen ~= y.elemen and Racik.campur({ a, b })
			if h and Data.TINGGAL[x.bentuk] then
				table.insert(lolos, a .. b)
			elseif h and h.nama ~= "Slash Kilat" and (h.bentuk == "slash" or string.find(h.nama, "Slash")) then
				table.insert(slash, a .. b)
			end
		end
	end
	cek("yang berdiri tidak pernah jadi bahan pertama di tangan", #lolos == 0 and Racik.campur({ "es:area", "api:serang", "angin:serang" }) == nil, table.concat(lolos, " "))
	cek("slash gabungan tidak pernah keluar langsung dari tangan, urutan mana pun", #slash == 0, table.concat(slash, " "))

	c = Cast.baru()
	c:tekan("api", "tahan", 0)
	cek("slash setelah tembok: temboknya dipasang dulu", c:tekan("angin", "serang", 0.2) == "sambung" and c:maju(0.39) == nil and c:maju(0.4).nama == "Tembok Api")
	cek("lalu slash-nya diracik sendiri", c.racik ~= nil and c:maju(1.5) == nil and c:maju(1.6).nama == "Slash Angin" and c.racik == nil)
	c = Cast.baru()
	c:tekan("angin", "serang", 0)
	c:tekan("api", "serang", 0.2)
	cek("tembok sebagai simbol terakhir ikut diracik", c:tekan("es", "tahan", 1.0) == "tambah" and c:maju(1.7) == nil and c:maju(1.8).sifat == "Terjaga")
	c = Cast.baru()
	c:tekan("api", "tahan", 0)
	c:tekan("angin", "serang", 0.1)
	cek("hanya satu yang bisa menunggu", select(2, c:tekan("es", "serang", 0.2)) == "penuh")
end

-- ---------- pemeriksa pesan ----------
do
	local buruk = { { nil, 1 }, { "api", 1 }, { 0, 1 }, { 6, 1 }, { 1.5, 1 }, { 0 / 0, 1 }, { math.huge, 1 }, { 1, 99 }, { 1, {} }, { true, 1 }, { -1, 1 }, { 1, nil } }
	for i = 1, 12 do
		local b = buruk[i]
		assert(Periksa.tekan(b[1], b[2]) == nil, "lolos: " .. i)
	end
	cek("pilihan rusak ditolak", true)
	local d = V(0, 0, 0)
	cek("titik rusak ditolak", not Periksa.titik("x", d) and not Periksa.titik(V(0 / 0, 0, 0), d) and not Periksa.titik(V(math.huge, 0, 0), d) and not Periksa.titik(V(5000, 0, 0), d) and Periksa.titik(V(30, 0, 5), d) ~= nil)
	local b = Periksa.pembatas(8, 8)
	local n = 0
	for _ = 1, 200 do
		if b.boleh("a", 10) then
			n += 1
		end
	end
	cek("pesan beruntun dibatasi", n == 8 and b.boleh("b", 10) and b.boleh("a", 10.2), n)
end

-- ---------- kena, tumbang, bangun ----------
local function tuju(p, id)
	local b = p.boneka.daftar[-100 - id]
	return V(b.x, p.medan.tinggi(b.x, b.z) + 3, b.z)
end
local function diam(p)
	for _, s in p.dunia.sasaran do
		if s.jenis == "penembak" then
			s.tembak = math.huge
		end
	end
end
local function jalan(p, detik)
	for _ = 1, detik * 30 do
		p:maju(1 / 30)
	end
end
local function luka(p, id)
	local n = 0
	for _, k in p.semua do
		if k[2].j == "kena" and k[2].s == -100 - id then
			n += k[2].l
		end
	end
	return n
end
do
	for kunci, s in Data.SKILL do
		if table.find(Data.PERAN, s.peran) > 6 then
			continue -- skill dari simbol bertumpuk punya tesnya sendiri: tests/skill-bab2 dan seterusnya
		end
		local p = Panggung.baru(AKAR)
		diam(p)
		p:tambahPemain(1, -7, if kunci == "api:gerak" then 24 elseif s.bentuk == "terjang" and not s.bebas then 33 elseif s.bentuk == "tembok" then 32 elseif s.bentuk == "kipas" then 34 else 48)
		p:tekan(1, s.elemen, s.peran, tuju(p, 2))
		jalan(p, 1.2 + s.lama + 4.5)
		local n = luka(p, 2)
		if s.luka > 0 or s.detak or s.akhir then
			assert(n > 0, kunci .. " tidak melukai boneka di depannya")
		else
			assert(n == 0, kunci)
		end
	end
	cek("30 skill pertama: yang menyerang kena, yang membantu tidak melukai", true)

	local p = Panggung.baru(AKAR)
	diam(p)
	p:tambahPemain(1, -7, 48)
	p:tekan(1, "angin", "serang", tuju(p, 2))
	jalan(p, 3)
	cek("Slash Angin kena sekali 7", luka(p, 2) == 7, luka(p, 2))
	cek("boneka di belakang pemain tidak kena", luka(p, 6) == 0)
	p:tekan(1, "api", "tahan")
	p:tekan(1, "es", "serang", tuju(p, 2))
	jalan(p, 6)
	local jatuh, bangun
	for _, k in p.semua do
		if k[2].s == -102 and k[2].j == "jatuh" then
			jatuh = k[1]
		elseif k[2].s == -102 and k[2].j == "bangun" then
			bangun = k[1]
		end
	end
	cek("boneka tumbang lalu berdiri lagi setelah 3 detik", jatuh and bangun and dekat(bangun - jatuh, 3, 0.1), tostring(jatuh) .. " " .. tostring(bangun))
	cek("darahnya penuh lagi", p.boneka.daftar[-102].darah == 18)

	p = Panggung.baru(AKAR)
	diam(p)
	p:tambahPemain(1, 0, 50)
	local x0, x1 = math.huge, -math.huge
	for _ = 1, 300 do
		p:maju(1 / 30)
		x0, x1 = math.min(x0, p.boneka.daftar[-105].x), math.max(x1, p.boneka.daftar[-105].x)
	end
	cek("ada boneka yang berjalan", x1 - x0 > 12, x1 - x0)
end

-- ---------- combo di dunia, sendiri dan berdua ----------
do
	local function coba(urutan)
		local p = Panggung.baru(AKAR)
		diam(p)
		p:tambahPemain(1, -7, 40)
		p:tambahPemain(2, -4, 46)
		p:tekan(urutan[1], "api", "tahan", tuju(p, 2))
		jalan(p, 1.6)
		p:tekan(urutan[2], "angin", "serang", tuju(p, 2))
		jalan(p, 5)
		local c
		for _, k in p.semua do
			if k[2].j == "lahir" and k[2].dari then
				c = k[2]
			end
		end
		return c, p
	end
	do
		-- langsung dari tangan: tembok berdiri, slash menyusul, dan baru di sana jadi Slash Api
		local p = Panggung.baru(AKAR)
		diam(p)
		p:tambahPemain(1, -11, 52)
		p:tekan(1, "api", "tahan", tuju(p, 2))
		jalan(p, 0.2)
		p:tekan(1, "angin", "serang", tuju(p, 2))
		jalan(p, 4)
		local urut = {}
		for _, k in p.semua do
			if k[2].j == "lahir" then
				table.insert(urut, Racik.dariKode(k[2].k).nama .. (if k[2].dari then "*" else ""))
			end
		end
		cek("tembok lalu slash beruntun: Slash Api lahir di temboknya, bukan di tangan", table.concat(urut, ", ") == "Tembok Api, Slash Angin, Slash Api*", table.concat(urut, ", "))
	end
	local c = coba({ 1, 1 })
	cek("sendiri: slash lewat tembok api jadi Slash Api", c and Racik.dariKode(c.k).nama == "Slash Api", c and c.k)
	c = coba({ 1, 2 })
	cek("berdua: tembok teman atau lawan ikut bergabung, dua nama tercatat", c and Racik.dariKode(c.k).nama == "Slash Api" and ((c.p == 1 and c.q == 2) or (c.p == 2 and c.q == 1)), c and `{c.k} {c.p} {c.q}`)
end

-- ---------- game seutuhnya: server dan dua HP ----------
local T = U.T
local Skill = U.RS
local a = U.pemain(101, "Satu", V(-7, 3, 3040), false)
local b = U.pemain(102, "Dua", V(-2, 3, 3046), true)
U.mulaiServer()
U.mulaiHP(a)
U.mulaiHP(b)
U.maju(2)
cek("arena yang belum diunggah hanya memberi peringatan", #T.galat == 1 and string.find(T.galat[1], "Arena hutan"), T.galat[1])
T.galat[1] = nil
do
	local lantai = U.hp[a].ws:FindFirstChild("Ruang0"):FindFirstChild("Lantai")
	cek("tanpa gambar arena, lantai polosnya terlihat dan pemain mulai di atasnya", lantai.Transparency == 0 and (a.Character:FindFirstChild("HumanoidRootPart").Position - V(0, 3, 3059.2)).Magnitude < 0.1)
	-- dipindah ke dekat boneka untuk tes berikutnya
	a.Character:FindFirstChild("HumanoidRootPart").CFrame = roblox.CFrame.new(-7, 3, 3040)
	b.Character:FindFirstChild("HumanoidRootPart").CFrame = roblox.CFrame.new(-2, 3, 3046)
end
local function semuaTeks(player)
	local t = {}
	for _, x in player.PlayerGui.SkillPapan:GetChildren() do
		if x:IsA("TextLabel") then
			table.insert(t, x.Text)
		end
	end
	return table.concat(t, "|")
end
cek("mulai dengan mode gambar, tombol tahan-geser disembunyikan", a.PlayerGui.SkillLukis.Enabled and a.PlayerGui.SkillTombol.api.Visible == false)
for _, p in { a, b } do
	U.tombolKecil(p, "Mantra")
end
cek("mode bisa ditukar ke tombol", a.PlayerGui.SkillLukis.Enabled == false and a.PlayerGui.SkillTombol.api.Visible)
-- kamera menghadap barisan boneka
for _, p in { a, b } do
	U.hp[p].ws.CurrentCamera.CFrame = roblox.CFrame.lookAt(V(-5, 13, 3058), V(-7, 3, 3019))
end
do
	local w = U.hp[a].ws
	U.sentuh(a, "api", roblox.Vector2.new(-60, 0)) -- geser ke kiri: Tembok Api
	U.maju(0.3)
	cek("dua HP melihat racikan", U.hp[a].ws:FindFirstChild("SkillGambar") ~= nil and T.dipindah > 5, T.dipindah)
	U.maju(1.6)
	U.sentuh(b, "angin")
	U.maju(1.7)
	cek("combo berdua tampil di dua HP dengan dua nama", string.find(semuaTeks(a), "Slash Api") and string.find(semuaTeks(a), "Satu") and string.find(semuaTeks(a), "Dua") and semuaTeks(a) == semuaTeks(b), semuaTeks(a) .. " / " .. semuaTeks(b))
	U.sentuh(a, "api")
	U.maju(0.3)
	cek("isi ulang ditolak dan diberi tahu", string.find(a.PlayerGui.SkillTombol.Pesan.Text, "isi ulang"), a.PlayerGui.SkillTombol.Pesan.Text)
	-- bentuk yang diimpor dengan skala dan arah lain kembali ke ukuran aslinya
	U.maju(8)
	local gambar = w:FindFirstChild("SkillGambar")
	local boneka = gambar:FindFirstChild("boneka")
	cek("bentuk hasil impor lurus dan pas ukurannya", boneka and boneka.ClassName == "MeshPart" and boneka.Size.Y > 5 and boneka.Size.Y < 12, boneka and tostring(boneka.Size))
end
do
	local minta = U.RS.SkillSaluran.Minta
	local bidik = U.RS.SkillSaluran.Bidik
	U.maju(8)
	local function jawab()
		return (T.jenis.racik or 0) + (T.jenis.tolak or 0) + (T.jenis.lepas or 0)
	end
	local turun = jawab()
	T.siapa = a
	local titik = V(-7, 3, 3019)
	local kiriman = {
		{}, { "tekan" }, { "tekan", "api", "serang", titik }, { "tekan", 1, 1 }, { "tekan", 1, 1, "x" }, { "tekan", 1, 1, V(0 / 0, 0, 0) }, { "tekan", 1, 1, V(9999, 0, 0) },
		{ "tekan", 9, 1, titik }, { "tekan", 1, 0 / 0, titik }, { "tekan", 1.5, 1, titik }, { {}, 1, 1, titik }, { "hapus", 1, 1, titik }, { 5 }, { "tekan", { 1 }, { 1 }, { 1 } }, { "tekan", minta, minta, minta },
	}
	for _, k in kiriman do
		minta:FireServer(table.unpack(k, 1, 4))
		bidik:FireServer(k[4])
		U.maju(0.3)
		T.siapa = a
	end
	cek("pesan rusak tidak menjalankan apa pun dan server tetap hidup", jawab() == turun and #T.galat == 0, jawab() - turun)
	for _ = 1, 300 do
		minta:FireServer("tekan", 1, 1, titik)
	end
	T.siapa = nil
	U.maju(0.1)
	cek("300 pesan sekaligus paling banyak dijawab 8 kali", (jawab() - turun) <= 8 * #T.players, jawab() - turun)
	U.maju(2)
	cek("server tetap jalan setelah dibanjiri", #T.galat == 0)
end
do
	U.maju(8)
	-- komputer: tahan 3 lalu E = Duri Es
	U.kunci(a, "Three", true)
	U.maju(0.1)
	U.kunci(a, "E", true)
	U.maju(0.2)
	U.kunci(a, "Three", false)
	cek("tombol komputer 3 + E", U.hp[a].butuh ~= nil and a.PlayerGui.SkillTombol.es:FindFirstChildOfClass("UIStroke").Thickness == 4)
	U.maju(9)
	-- semua skill dan beberapa combo lewat tombol, termasuk siang ke malam
	local maks = 0
	local bisa = {} -- Bintang selalu ada, jadi tidak dipilih di layar bekal
	for _, peran in Data.PERAN do
		if peran ~= Data.BINTANG then
			table.insert(bisa, peran)
		end
	end
	for i in bisa do
		local ke = (i - 1) % Data.BEKAL + 1
		if ke == 1 and i > 1 then
			local bawa = {}
			for j = i, i + Data.BEKAL - 1 do
				bawa[#bawa + 1] = bisa[(j - 1) % #bisa + 1]
			end
			U.bawa(a, bawa)
		end
		for _, e in Data.ELEMEN do
			U.sentuh(a, e, if ke > 1 then U.geser(e, ke) else nil)
			U.maju(1.5)
			maks = math.max(maks, T.dipindah)
			U.maju(6)
		end
		if i == 2 then
			for _, x in a.PlayerGui.SkillPapan:GetDescendants() do
				if x.ClassName == "TextButton" and x.Text == "Siang" then
					x.Activated:api()
				end
			end
		end
	end
	-- mantra Bintang tiap elemen lewat tombol komputer, dibayar dengan Gema yang terisi sendiri di latihan
	local banyak = 0
	for _, tombol in { "One", "Two", "Three", "Four", "Five" } do
		local tolak, lahir = T.jenis.tolak or 0, T.jenis.lahir or 0
		U.kunci(a, tombol, true)
		U.maju(0.1)
		U.kunci(a, "T", true)
		U.maju(0.1)
		U.kunci(a, "T", false)
		U.kunci(a, tombol, false)
		for _ = 1, 44 do
			U.maju(0.25)
			maks = math.max(maks, T.dipindah)
		end
		banyak += if (T.jenis.tolak or 0) == tolak and (T.jenis.lahir or 0) > lahir then 1 else 0
	end
	cek("lima mantra Bintang keluar lewat tombol", banyak == 5 and #T.galat == 0, T.galat[1] or banyak)
	U.bawa(a, table.move(Data.PERAN, 1, Data.BEKAL, 1, {}))
	U.sentuh(a, "api")
	U.maju(0.3)
	U.sentuh(a, "angin")
	U.maju(0.3)
	U.sentuh(a, "es")
	for _ = 1, 40 do
		U.maju(0.25)
		maks = math.max(maks, T.dipindah)
	end
	cek("semua skill dan combo tiga elemen jalan lewat tombol", #T.galat == 0 and string.find(semuaTeks(a), "Tornado Aurora") ~= nil, T.galat[1] or semuaTeks(a))
	cek("potongan yang digambar tetap sedikit", maks < 260, maks)
	print("   paling banyak potongan bergerak dalam satu bingkai:", maks)
end
do
	-- terjang memindahkan tokoh sendiri
	U.maju(8)
	local akar = a.Character:FindFirstChild("HumanoidRootPart")
	akar.CFrame = roblox.CFrame.new(-7, 3, 3044)
	local p0 = akar.Position
	U.sentuh(a, "es", U.geser("es", 4))
	U.maju(3)
	local d = (akar.Position - p0).Magnitude
	cek("Seluncur Es memindahkan pemain sekitar 65 stud", d > 58 and d < 70, d)
	-- pose terpasang di sendi lama dan baru, lalu lepas lagi
	U.maju(6)
	for _, p in { a, b } do
		U.sentuh(p, "angin")
	end
	U.maju(1.0)
	local nol = roblox.CFrame.identity
	local function lengan(p, kelas)
		return p.Character:FindFirstChild("RightUpperArm"):FindFirstChildOfClass(kelas).Transform
	end
	cek("pose jalan di sendi Motor6D dan AnimationConstraint", lengan(a, "Motor6D") ~= nol and lengan(b, "AnimationConstraint") ~= nol)
	-- tumbang di tengah meracik membatalkan racikan
	U.maju(8)
	U.sentuh(b, "angin")
	U.maju(0.3)
	T.players[2] = nil
	U.hp[b] = nil
	U.maju(3)
	cek("pemain pergi di tengah meracik tidak merusak server", #T.galat == 0, T.galat[1])
end
-- ---------- gambar: beban HP dan jeda hantaman ----------
do
	local ws = U.hp[a].ws
	local bergambar, pemancar, menyala = 0, 0, 0
	for _, p in ws.SkillGambar:GetChildren() do
		if p:FindFirstChildOfClass("SurfaceAppearance") then
			bergambar += 1
		end
		if p.Name == "Sembur" then
			pemancar += 1
			menyala += if p:FindFirstChildOfClass("ParticleEmitter").Enabled then 1 else 0
		end
	end
	cek("gambar permukaan terpasang di potongan skill", bergambar > 20, bergambar)
	cek("pemancar dipakai ulang dan mati setelah skill habis", pemancar > 5 and pemancar < 120 and menyala <= 12, `{pemancar} dibuat, {menyala} menyala`)

	local irama = Panggung.baru(AKAR).irama
	local t = 1000
	irama:kini(t)
	irama:jeda(0.08)
	local lalu, mundur, tertinggal = irama:kini(t), false, 0
	for _ = 1, 120 do
		t += 1 / 60
		local k = irama:kini(t)
		mundur = mundur or k < lalu - 1e-9
		tertinggal = math.max(tertinggal, t - k)
		lalu = k
	end
	cek("jeda hantaman berhenti sekejap, tidak mundur, lalu mengejar", not mundur and tertinggal > 0.06 and tertinggal < 0.12 and t - lalu < 0.002, `{tertinggal} {t - lalu}`)
end
print(`{lulus} tes lulus`)

--!nocheck
-- Tes pertandingan: lune run tests/skill-laga
-- Bagian pertama memakai aturan dan bot asli dengan badan buatan; bagian kedua menjalankan server dan HP yang asli di Roblox tiruan.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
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

-- pertandingan buatan; botA nil berarti A pemain diam
local function laga(arena, per, benih, diam)
	local p = Panggung.baru(AKAR, { latihan = false, arena = arena })
	local Laga = p.M.butuh(p.M.server.Laga)
	local sisi, mulai = { A = {}, B = {} }, {}
	for _, tim in { "A", "B" } do
		for i, cf in p.medan.mulai(tim, per) do
			local id = (if tim == "A" then 100 else -1000) + (if tim == "A" then i else -i)
			local x, z = cf.X - p.medan.asal.X, cf.Z - p.medan.asal.Z
			if diam and tim == "A" then
				p:tambahPemain(id, x, z, 0, tim)
			else
				p:tambahBot(id, x, z, 0, tim, benih * 10 + i + (if tim == "A" then 5 else 0))
			end
			table.insert(sisi[tim], id)
			mulai[id] = cf
		end
	end
	local L = Laga.baru(p.ruang, sisi, {}, function()
		for id, cf in mulai do
			p.pemain[id].cf, p.pemain[id].naik, p.pemain[id].terjang = cf, nil, nil
		end
	end, p.t)
	return p, L
end
local function jalan(p, detik, henti)
	for _ = 1, math.floor(detik * 30 + 0.5) do
		p:maju(1 / 30)
		if henti and henti() then
			return true
		end
	end
end

-- ---------- ronde dan skor ----------
do
	local p, L = laga("hutan", 1, 1, true)
	L.ruang.anggota[-1001].bot = nil
	p.pemain[-1001].bot = nil
	local tolak = p:tekan(101, "api", "serang", V(0, 0, 0))
	cek("selama hitung mundur skill ditolak", L.fase == "siap" and tolak and tolak.s == "belum mulai")
	jalan(p, 3.1)
	cek("setelah 3 detik ronde jalan", L.fase == "main" and L.ronde == 1 and p:tekan(101, "api", "serang", V(0, 0, 0)) == nil)
	local lawan = p.dunia:cari(-1001)
	p.dunia:kenakan(lawan, 500, {}, p.t)
	jalan(p, 0.1)
	cek("lawan tumbang: satu angka", L.fase == "jeda" and L.skor.A == 1 and L.skor.B == 0 and L.menang == "A")
	jalan(p, 3.1)
	cek("ronde berikutnya: berdiri, darah penuh, tanpa isi ulang", L.fase == "siap" and L.ronde == 2 and not lawan.jatuh and lawan.darah == 100 and next(p.ruang.anggota[101].cast.siap) == nil and #p.efek.urut == 0)
	jalan(p, 3)
	p.dunia:kenakan(p.dunia:cari(101), 30, {}, p.t)
	jalan(p, 90.2)
	cek("waktu habis: yang darahnya lebih banyak menang", L.fase == "jeda" and L.skor.B == 1, `{L.fase} {L.skor.B}`)
	jalan(p, 6.2)
	p.dunia:kenakan(lawan, 500, {}, p.t)
	p.dunia:kenakan(p.dunia:cari(101), 500, {}, p.t)
	jalan(p, 0.1)
	cek("tumbang bersamaan: seri, tanpa angka", L.menang == "seri" and L.skor.A == 1 and L.skor.B == 1)
	jalan(p, 6.2)
	p.dunia:kenakan(lawan, 500, {}, p.t)
	jalan(p, 3.3)
	cek("dua ronde duluan: pertandingan selesai", L.fase == "selesai" and L.menang == "A" and L.skor.A == 2)
	cek("setelah selesai skill ditolak", p:tekan(101, "es", "serang", V(0, 0, 0)).s == "belum mulai")
	L:ulang(p.t)
	cek("main lagi mulai dari nol", L.fase == "siap" and L.ronde == 1 and L.skor.A == 0 and L.skor.B == 0)
	L:keluar(101, p.t)
	cek("lawan keluar: langsung menang", L.fase == "selesai" and L.menang == "B")
	local q, M = laga("es", 1, 2, true)
	q.pemain[-1001].bot, M.ruang.anggota[-1001].bot = nil, nil
	jalan(q, 5 * 97, function()
		return M.fase == "selesai"
	end)
	cek("lima ronde seri tetap berakhir", M.fase == "selesai" and M.menang == "seri" and M.ronde == 5, `{M.fase} {M.ronde}`)
end

-- ---------- bot ----------
do
	for _, arena in { "hutan", "es", "gurun" } do
		local p, L = laga(arena, 1, 3, true)
		local pakai, jauh, luar = {}, 0, 0
		local awal = p.pemain[-1001].cf.Position
		jalan(p, 60, function()
			local q = p.pemain[-1001].cf.Position
			jauh = math.max(jauh, (q - awal).Magnitude)
			luar += if p.medan.didalam(q) then 0 else 1
			return L.fase == "jeda"
		end)
		for _, k in p.semua do
			if k[2].j == "lepas" and k[2].p == -1001 then
				pakai[k[2].k] = true
			end
		end
		local n = 0
		for _ in pakai do
			n += 1
		end
		cek(`bot bergerak, memakai beberapa jurus, dan mengalahkan yang diam di arena {arena}`, L.fase == "jeda" and L.menang == "B" and n >= 3 and jauh > 25 and luar == 0, `{L.fase} {L.menang} {n} {jauh} {luar}`)
	end
	-- lamanya ronde bot lawan bot dan combo yang keluar
	local lama, combo, menangA, ronde, total = {}, {}, 0, 0, 0
	for benih = 1, 4 do
		local p, L = laga(({ "hutan", "es", "gurun", "hutan" })[benih], if benih == 4 then 2 else 1, benih, false)
		local mulai
		jalan(p, 400, function()
			if L.fase == "main" and not mulai then
				mulai = p.t
			elseif L.fase == "jeda" and mulai then
				table.insert(lama, p.t - mulai)
				ronde += 1
				menangA += if L.menang == "A" then 1 else 0
				mulai = nil
			end
			return L.fase == "selesai"
		end)
		assert(L.fase == "selesai", "tidak selesai")
		for _, k in p.semua do
			if k[2].j == "lahir" then
				total += 1
				local h = p.Racik.dariKode(k[2].k)
				if #h.elemen > 1 then
					combo[h.nama] = (combo[h.nama] or 0) + 1
				end
			end
		end
	end
	table.sort(lama)
	local daftar = {}
	for nama, n in combo do
		table.insert(daftar, `{nama} {n}`)
	end
	print("lama ronde:", table.concat(lama, " "), "| combo:", table.concat(daftar, ", "), "| jurus", total)
	cek("bot lawan bot: rondenya tidak kilat dan tidak selalu habis waktu", lama[1] > 8 and lama[math.ceil(#lama / 2)] < 89, `{lama[1]} {lama[#lama]}`)
	cek("bot juga memakai combo", #daftar >= 2, #daftar)
end

-- ---------- game seutuhnya ----------
do
	local U = require("./skill-utuh")
	local T = U.T
	local a = U.pemain(101, "Satu", V(0, 3, 10), false)
	U.mulaiServer()
	U.mulaiHP(a)
	U.maju(1.5)
	T.galat = {}
	local gui = a.PlayerGui
	local L = gui.SkillLaga
	local akar = a.Character:FindFirstChild("HumanoidRootPart")
	local h = a.Character:FindFirstChildOfClass("Humanoid")
	local function tubuhBot()
		local w = U.server.ws:FindFirstChild("SkillBot")
		return w and w:GetChildren() or {}
	end
	local function ruangLaga()
		local n = 0
		for _, x in U.server.ws:GetChildren() do
			n += if string.match(x.Name, "^Ruang") then 1 else 0
		end
		return n
	end
	cek("di latihan tidak ada papan skor", L.Enabled == false and ruangLaga() == 1)
	U.tombolKecil(a, "Duel lawan bot")
	U.tombolKecil(a, "Duel lawan bot") -- ketukan kedua selagi disiapkan diabaikan
	U.maju(1.5)
	cek("duel: pindah ke ruang sendiri dengan satu bot", ruangLaga() == 2 and #tubuhBot() == 1 and akar.Position.X > 500 and L.Enabled, `{ruangLaga()} {#tubuhBot()} {akar.Position}`)
	local bot = tubuhBot()[1].HumanoidRootPart
	cek("berhadapan di dua sisi arena", (bot.Position - akar.Position).Magnitude > 100)
	cek("hitung mundur terlihat dan pemain belum bisa berjalan", L.Tengah.Visible and h.WalkSpeed == 0 and L.Skor.Visible)
	U.tombolKecil(a, "Mantra")
	U.sentuh(a, "api")
	U.maju(0.3)
	local pesan = false
	for _, x in gui.SkillTombol:GetDescendants() do
		pesan = pesan or x.ClassName == "TextLabel" and x.Visible and string.find(x.Text, "menunggu ronde mulai", 1, true) ~= nil
	end
	cek("menekan skill sebelum mulai: ada pesan", pesan and #T.galat == 0, T.galat[1])
	U.maju(3)
	cek("ronde jalan: bisa berjalan, hitung mundurnya hilang", h.WalkSpeed == 16 and not L.Tengah.Visible)
	local p0 = bot.Position
	U.maju(4)
	cek("bot berjalan di badan aslinya", (bot.Position - p0).Magnitude > 8, (bot.Position - p0).Magnitude)
	cek("animasi lari dan diam bot dimainkan", T.animasi["rbxassetid://507767714"] ~= nil and T.animasi["rbxassetid://507766388"] ~= nil)
	-- pemain diam saja sampai kalah
	for _ = 1, 300 do
		U.maju(1)
		if L.Hasil.Visible then
			break
		end
	end
	cek("kalah dua ronde: layar hasil dengan dua tombol", L.Hasil.Visible and #T.galat == 0, T.galat[1])
	local function tekan(nama)
		L.Hasil[nama].Activated:api()
	end
	tekan("Lagi")
	U.maju(0.3)
	cek("main lagi: hitung mundur dari ronde satu", not L.Hasil.Visible and L.Tengah.Visible and (akar.Position - V(600, 3, 3059)).Magnitude < 1, akar.Position)
	U.maju(4)
	U.tombolKecil(a, "Kembali latihan")
	U.maju(1)
	cek("kembali latihan di tengah duel: ruang dan botnya dibongkar", ruangLaga() == 1 and #tubuhBot() == 0 and not L.Enabled and akar.Position.X < 100 and h.WalkSpeed == 16, ruangLaga())
	U.tombolKecil(a, "2 lawan 2")
	U.maju(2.5)
	cek("2 lawan 2: tiga bot mengisi tempat kosong", #tubuhBot() == 3 and L.Enabled, #tubuhBot())
	U.maju(20)
	cek("2 lawan 2 berjalan tanpa galat", #T.galat == 0, T.galat[1])
	U.tombolKecil(a, "Kembali latihan")
	U.maju(1)
	U.gagalBot = 4
	U.tombolKecil(a, "Duel lawan bot")
	U.maju(9)
	cek("tokoh bot gagal dimuat: tetap di latihan dan ruangnya dibongkar", ruangLaga() == 1 and #tubuhBot() == 0 and akar.Position.X < 100 and not L.Enabled)
	U.gagalBot, T.galat = 0, {}
	U.maju(1)
	U.tombolKecil(a, "Duel lawan bot")
	U.maju(6)
	cek("duel berikutnya jalan lagi", L.Enabled and #tubuhBot() == 1 and #T.galat == 0, T.galat[1])
	for i, p in T.players do
		if p == a then
			table.remove(T.players, i)
		end
	end
	U.hp[a] = nil
	U.server.layanan.Players.PlayerRemoving:api(a)
	U.maju(1)
	cek("pemain keluar dari game: ruang duelnya dibongkar", ruangLaga() == 1 and #tubuhBot() == 0 and #T.galat == 0, T.galat[1])
end
print(`{lulus} tes lulus`)

--!nocheck
-- Tes skill di arena luas: lune run tests/skill-arena
-- Batas, jangkauan, danau licin, pasir, petarung, dan ganti arena. Kode server dan HP yang asli; fisika dan jaringannya tiruan.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Panggung = require("./skill-panggung")
local U = require("./skill-utuh")
local T = U.T
local V, V2, CF = roblox.Vector3.new, roblox.Vector2.new, roblox.CFrame
local AKAR = if fs.isFile("default.project.json") then "." else ".."
local lulus = 0
local function cek(nama, syarat, pesan)
	if not syarat then
		error(`GAGAL: {nama} ({tostring(pesan)})`, 2)
	end
	lulus += 1
	print("ok", nama)
end
local function jalan(p, detik)
	for _ = 1, math.floor(detik * 30 + 0.5) do
		p:maju(1 / 30)
	end
end
local function cari(p, j, saring)
	local h = {}
	for _, k in p.semua do
		if k[2].j == j and (not saring or saring(k[2])) then
			table.insert(h, k[2])
		end
	end
	return h
end
local function jauh(p, q)
	local d = q - p.medan.asal
	return math.sqrt(d.X * d.X + d.Z * d.Z)
end

-- ---------- bentuk lantai sama dengan yang dibangun server ----------
do
	local p = Panggung.baru(AKAR)
	local Arena = p.M.butuh(p.M.RS.Arena)
	for _, nama in p.Medan.DAFTAR do
		local m = p.Medan.baru(nama, V(0, 0, 0))
		local beda = {}
		for _, b in Arena.fisik(nama, CF.new()):GetChildren() do
			local jenis = string.match(b.Name, "^Padat_(%a+)")
			if jenis and jenis ~= "lindung" then
				-- titik tengah permukaan atas, juga untuk papan miring
				local atas = if b.Size.Y == 1 then (b.CFrame * CF.new(0, 0.5, 0)).Position elseif b.CFrame.RightVector.Y ~= 0 and math.abs(b.CFrame.RightVector.Y) > 0.9 then b.CFrame.Position + V(0, b.Size.X / 2, 0) else b.CFrame.Position + V(0, b.Size.Y / 2, 0)
				local y = m.tinggi(atas.X, atas.Z)
				-- panggung bertingkat: tengahnya tertutup tingkat di atasnya
				if math.abs(y - atas.Y) > 0.05 and not (y > atas.Y and jenis == "panggung") then
					table.insert(beda, `{nama} {b.Name} {y} {atas.Y}`)
				end
			end
		end
		assert(#beda == 0, beda[1])
		for _, q in m.mulai("A", 2) do
			assert(m.didalam(q.Position) and m.tinggi(q.X, q.Z) == 0)
		end
	end
	cek("tinggi panggung, landaian, dan undakan sama dengan lantai aslinya di tiga arena", true)
end

-- ---------- jurus berhenti di batas ----------
do
	for _, kasus in { { "api", "serang" }, { "es", "serang" }, { "angin", "serang" } } do
		local p = Panggung.baru(AKAR, { latihan = false })
		p:tambahPemain(101, 0, 70, 180) -- menghadap dinding di belakang tempat mulai
		p:tekan(101, kasus[1], kasus[2], p.medan.dunia(0, 200) + V(0, 3, 0))
		jalan(p, 4)
		local h = cari(p, "habis")
		assert(#h == 1 and jauh(p, h[1].a) <= p.medan.radius + 0.01 and jauh(p, h[1].a) > p.medan.radius - 4, `{kasus[1]} {#h} {h[1] and jauh(p, h[1].a)}`)
		assert(#p.efek.urut == 0, "gambarnya masih ada")
	end
	cek("bola, tombak, dan slash berakhir di batas", true)
	local p = Panggung.baru(AKAR, { latihan = false })
	p:tambahPemain(101, 0, 66, 180)
	p:tekan(101, "angin", "area", p.medan.dunia(0, 200))
	local maks = 0
	for _ = 1, 30 * 7 do
		p:maju(1 / 30)
		for _, e in p.dunia.urut do
			maks = math.max(maks, jauh(p, p.dunia:letak(e, p.t)))
		end
	end
	cek("tornado tertahan di dalam batas", maks > 60 and maks <= p.medan.radius, maks)
	for _, kasus in { { "api", "area" }, { "es", "area" }, { "api", "tahan" }, { "es", "tahan" } } do
		p = Panggung.baru(AKAR, { latihan = false })
		p:tambahPemain(101, 0, 66, 180)
		p:tekan(101, kasus[1], kasus[2], p.medan.dunia(0, 300))
		jalan(p, 1.5)
		local l = cari(p, "lahir")[1]
		assert(jauh(p, l.a) <= p.medan.radius, kasus[1])
	end
	cek("jurus yang dipasang di tanah selalu di dalam arena", true)
	-- panah boneka dan boneka yang tertarik tornado
	p = Panggung.baru(AKAR)
	for _, s in p.dunia.sasaran do
		s.x, s.z = p.medan.asal.X + 200, p.medan.asal.Z
	end
	jalan(p, 0.1)
	local luar = 0
	for _, s in p.dunia.sasaran do
		luar += if jauh(p, V(s.x, 0, s.z)) > p.medan.radius then 1 else 0
	end
	cek("boneka tidak bisa terdorong keluar", luar == 0, luar)
end

-- ---------- petarung ----------
do
	local function duel(jarak)
		local p = Panggung.baru(AKAR, { latihan = false })
		p:tambahPemain(101, 20, jarak / 2, 0, "A")
		p:tambahPemain(102, 20, -jarak / 2, 180, "B")
		return p
	end
	local function kena(p, id)
		return cari(p, "kena", function(k)
			return k.s == id and k.l > 0
		end)
	end
	for _, k in { { "api", "serang" }, { "es", "serang" }, { "angin", "serang", 92 }, { "api", "area", 78 }, { "es", "area", 78 } } do
		local p = duel(k[3] or 118)
		p:tekan(101, k[1], k[2], p.pemain[102].cf.Position)
		jalan(p, 5)
		assert(#kena(p, 102) > 0, `{k[1]} {k[2]} tidak sampai`)
		assert(#kena(p, 101) == 0, `{k[1]} {k[2]} melukai pemiliknya`)
	end
	cek("bola dan tombak sampai dari tempat mulai ke lawan, area dan slash sampai setengah arena", true)

	local p = Panggung.baru(AKAR, { latihan = false })
	p:tambahPemain(101, 20, 20, 0, "A")
	p:tambahPemain(103, 20, 10, 0, "A")
	p:tambahPemain(102, 20, -10, 0, "B")
	p:tekan(101, "angin", "serang", p.pemain[102].cf.Position)
	jalan(p, 3)
	cek("jurus melewati kawan dan mengenai lawan", #kena(p, 103) == 0 and #kena(p, 102) == 1)

	p = duel(40)
	p:tekan(101, "angin", "serang", p.pemain[102].cf.Position)
	for i = 1, 90 do
		p:maju(1 / 30)
		p.pemain[102].cf = CF.new(p.medan.dunia(20, -20) + V(0, 3 + 7, 0)) -- di udara, di atas tebasan
	end
	cek("melompat tinggi menghindari slash", #kena(p, 102) == 0)

	p = duel(40)
	local s = p.dunia:cari(102)
	s.status.Beku = { sampai = p.t + 1 }
	local _, alasan = nil, p:tekan(102, "api", "serang", p.pemain[101].cf.Position)
	cek("yang beku tidak bisa meracik", alasan and alasan.j == "tolak" and alasan.s == "tidak bisa")
	jalan(p, 1.2)
	p:tekan(102, "api", "tahan", p.pemain[101].cf.Position)
	jalan(p, 0.3)
	p.dunia:kenakan(s, 500, {}, p.t)
	jalan(p, 2)
	cek("tumbang memutus racikan dan tidak bangun sendiri di pertandingan", s.jatuh ~= nil and #cari(p, "lepas") == 0 and #cari(p, "batal") == 1 and #cari(p, "bangun") == 0)
	p.dunia:segar(s)
	p.dunia:bersihkan(p.t)
	jalan(p, 0.1)
	cek("ronde baru: darah penuh dan arena bersih", s.darah == 100 and not s.jatuh and #p.efek.urut == 0)

	-- latihan: panah boneka melukai pemain, lalu pulih
	p = Panggung.baru(AKAR)
	p:tambahPemain(101, 40, 30, 0)
	jalan(p, 8)
	local n = #kena(p, 101)
	s = p.dunia:cari(101)
	cek("panah boneka mengenai pemain", n > 0 and s.darah < 100, n)
	p.pemain[101].cf = CF.new(p.medan.dunia(0, 75) + V(0, 3, 0))
	jalan(p, 7)
	cek("di latihan darahnya pulih sendiri", s.darah == 100, s.darah)
	p.dunia:kenakan(s, 500, {}, p.t)
	jalan(p, 3.2)
	cek("di latihan pemain berdiri lagi sendiri", s.darah == 100 and not s.jatuh)
end

-- ---------- game seutuhnya ----------
local a = U.pemain(101, "Satu", V(0, 3, 10), false)
U.mulaiServer()
U.mulaiHP(a)
U.maju(1.5)
T.galat = {}
local akar = a.Character:FindFirstChild("HumanoidRootPart")
local h = a.Character:FindFirstChild("Humanoid")
local ws = U.hp[a].ws
local function arah(d)
	rawget(h, "__r").nilai.MoveDirection = d
end
local function letak(x, z, y, n)
	akar.CFrame = CF.new(V((n or 0) * 600 + x, y or 3, 3000 + z))
end
do
	for _, q in { { 0, 0, 95, 3 }, { "jatuh", 10, 20, -30 }, { "atap", 0, 0, 90 }, { "jauh", 5000, 5000, 3 } } do
		akar.CFrame = CF.new(V(q[2], q[4], 3000 + q[3]))
		U.maju(0.35)
		local p = akar.Position
		assert(math.sqrt(p.X ^ 2 + (p.Z - 3000) ^ 2) <= 70.1 and p.Y == 3, `{q[1]} {p}`)
	end
	cek("menembus dinding, jatuh ke bawah lantai, atau terlempar jauh: dikembalikan ke dalam", (T.jenis.kembali or 0) == 4, T.jenis.kembali)
	local n = T.dikembalikan
	letak(0, 76)
	U.maju(1)
	cek("di dalam batas tidak pernah dipindah", T.dikembalikan == n)
	-- seluncur ke arah dinding
	ws.CurrentCamera.CFrame = CF.lookAt(V(0, 10, 3040), V(0, 3, 3070))
	letak(0, 60)
	U.tombolKecil(a, "Mantra")
	U.sentuh(a, "es", U.geser("es", 4))
	U.maju(3)
	local z = akar.Position.Z - 3000
	cek("terjangan berhenti sebelum batas dan tidak perlu dikembalikan", z > 74 and z < 80 and T.dikembalikan == n, z)
end
do
	-- gambar arena: hutan belum diunggah, es sudah
	U.tombolKecil(a, "Arena")
	U.maju(4)
	cek("pindah ke arena es", akar.Position.X > 500 and ws:FindFirstChild("Arena_es") ~= nil and #T.galat == 0, T.galat[1] or ws:FindFirstChild("Arena_es"))
	local kilau = 0
	letak(0, 76, 3, 1)
	U.maju(0.2)
	for _, p in ws:FindFirstChild("Arena_es"):FindFirstChild("Kilau"):GetChildren() do
		kilau += if p.Transparency < 0.95 then 1 else 0
	end
	cek("batas berkilau di dekat pemain", kilau > 5 and kilau < 150, kilau)
end
do
	U.tombolKecil(a, "Arena: Es")
	U.maju(4)
	cek("arena lama dibuang waktu pindah", ws:FindFirstChild("Arena_es") == nil and akar.Position.X > 1100)
	T.galat = {} -- arena gurun di sini belum diunggah, jadi memberi peringatan
	U.tombolKecil(a, "Arena: Gurun")
	U.maju(2)
	U.tombolKecil(a, "Arena: Hutan")
	U.maju(4)
	cek("kembali ke arena es yang sama", ws:FindFirstChild("Arena_es") ~= nil and akar.Position.X > 500 and akar.Position.X < 700)
	-- danau licin: lari lalu lepas analog
	letak(-10, 0, 3, 1)
	arah(V(1, 0, 0))
	U.maju(0.4)
	local v = akar:FindFirstChildOfClass("LinearVelocity")
	local pelan = v.PlaneVelocity.X
	U.maju(1.2)
	local cepat = v.PlaneVelocity.X
	arah(V(0, 0, 0))
	local x0 = akar.Position.X
	U.maju(1)
	local luncur = akar.Position.X - x0
	cek("di danau es badan lambat menambah laju dan terus meluncur setelah dilepas", pelan > 3 and pelan < 11 and cepat > 12 and luncur > 6 and luncur < 16, `{pelan} {cepat} {luncur}`)
	letak(60, 0, 3, 1)
	U.maju(0.2)
	cek("di luar danau berjalan biasa lagi", v.Enabled == false and h.WalkSpeed == 16)
	U.tombolKecil(a, "Arena")
	U.maju(2)
	local m = U.RS.Arena
	local ada, biasa = nil, nil
	for r = 30, 76, 2 do
		for s = 0, 350, 10 do
			letak(r * math.sin(math.rad(s)), r * math.cos(math.rad(s)), 3, 2)
			U.maju(1 / 60)
			if h.WalkSpeed == 11 then
				ada = true
			elseif h.WalkSpeed == 16 then
				biasa = true
			end
		end
	end
	cek("pasir gurun memperlambat langkah, lantai lain tidak", ada and biasa and akar.Position.X > 1100)
end
do
	-- status dari lawan di badan sendiri
	U.maju(1)
	letak(0, 40, 3, 2)
	local kabar = U.RS.SkillSaluran.Kabar
	local function status(st, x)
		kabar:FireClient(a, { { j = "kena", s = 101, l = 1, h = 60, st = st, x = x or 0, z = 0 } })
		U.maju(0.1)
	end
	status({ "Lambat" })
	cek("lambat", math.abs(h.WalkSpeed - 9.6) < 0.01, h.WalkSpeed)
	status({ "Beku" })
	cek("beku tidak bisa berjalan", h.WalkSpeed == 0)
	U.maju(3)
	local x0 = akar.Position.X
	status({ "Terpental" }, 1)
	U.maju(0.6)
	cek("terpental menjauh dari pukulan", akar.Position.X - x0 > 8, akar.Position.X - x0)
	cek("darah sendiri tertulis di layar", a.PlayerGui.SkillPapan.DarahSendiri.Visible)
	kabar:FireClient(a, { { j = "jatuh", s = 101, x = 0, z = 1 } })
	U.maju(0.1)
	local rebah = h.PlatformStand
	kabar:FireClient(a, { { j = "bangun", s = 101, x = 0, z = 0 } })
	U.maju(0.1)
	cek("tumbang lalu berdiri", rebah and not h.PlatformStand and #T.galat == 0, T.galat[1])
end
do
	local Penanda = U.hp[a].butuh(U.klien.Penanda)
	local layar = V2(873, 335)
	local dalam = Penanda.hitung(V2(400, 100), 30, layar)
	local kanan, sudut = Penanda.hitung(V2(2000, 167), 30, layar)
	local belakang = Penanda.hitung(V2(500, 100), -20, layar)
	cek("penanda lawan: tidak ada kalau terlihat, di tepi kanan kalau di kanan, di bawah kalau di belakang", dalam == nil and kanan.X > 820 and kanan.X < 873 and math.abs(sudut) < 0.1 and belakang.Y > 280 and belakang.X < 437, `{kanan} {sudut} {belakang}`)
end
print(`{lulus} tes lulus`)

--!strict
-- Dunia skill di server: jurus yang sedang menyala, pertemuan antar jurus, sasaran (boneka dan petarung), luka, dan status.
-- Tidak menyentuh Instance apa pun, jadi bisa dites di luar Roblox. Hasilnya berupa daftar kabar untuk HP.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Sifat = require(script.Parent.Sifat) :: any
local Ilmu = require(script.Parent.Ilmu) :: any
local Bab3 = require(script.Parent.Bab3) :: any
local Bab4 = require(script.Parent.Bab4) :: any
local Bab5 = require(script.Parent.Bab5) :: any

local ATURAN = Data.ATURAN
local LANGKAH = 1.5 -- jarak geser paling jauh sebelum diperiksa lagi, supaya yang cepat tidak melompati sasaran
local BANGUN = 3 -- detik sampai boneka berdiri lagi
local PULANG = 2.5 -- detik tanpa kena sebelum boneka kembali ke tempatnya
local PANAH = { laju = 34, jeda = 3.2, jarak = 60, luka = 5, r = 1.6, rusak = 10 }
local KONTROL = { Beku = true }
local JEDA_GABUNG = 0.35 -- jurus gabungan berkumpul dulu sebelum melesat, supaya perubahannya kelihatan

local Dunia = {}
Dunia.__index = Dunia

export type Kabar = { [string]: any }

-- medan: arena tempat dunia ini berjalan, dari Medan.baru
function Dunia.baru(medan: any): any
	return setmetatable({
		medan = medan,
		tinggi = medan.tinggi,
		penghalang = medan.penghalang(),
		tim = {} :: { [number]: string }, -- tim tiap petarung; satu tim tidak saling melukai
		jurus = {} :: { [number]: any },
		urut = {} :: { any },
		sasaran = {} :: { any },
		panah = {} :: { any },
		pemain = {} :: { [number]: Vector3 },
		gema = {} :: { [number]: number }, -- tenaga tiap petarung dari combonya
		tuju = {} :: { [number]: Vector3 }, -- titik bidik terbaru tiap petarung, diisi Ruang
		gratis = {} :: { [number]: any }, -- skill yang boleh diulang tanpa isi ulang: { kunci, sampai }
		hirupan = {} :: { [number]: { any } }, -- peluru lawan yang sedang disimpan
		terakhir = {} :: { [number]: any }, -- jurus terakhir tiap petarung, untuk diulang Gema Kilat
		jejakBadan = {} :: { [number]: { any } }, -- letak badan tiga detik terakhir
		jejakLalu = -9,
		kejut = {} :: { [number]: boolean }, -- sudah membangunkan teman di ronde ini
		antre = {} :: { any }, -- kerja yang menunggu waktunya
		percepat = {} :: { any }, -- isi ulang yang dipercepat, diambil Ruang
		kini = 0,
		nomor = 0,
		kabar = {} :: { Kabar },
	}, Dunia)
end

function Dunia.kirim(self: any, k: Kabar)
	table.insert(self.kabar, k)
end

-- Skill dua babak: selama masih boleh, menekannya lagi tidak memakai isi ulang. kunci nil = sudah habis.
function Dunia.beriGratis(self: any, id: number, kunci: string?, sampai: number)
	self.gratis[id] = if kunci then { kunci = kunci, sampai = sampai } else nil
	self:kirim({ j = "gratis", s = id, k = kunci, u = sampai })
end

-- Gema: terisi tiap combo keluar, nanti dipakai membayar mantra Bintang dan racikan empat atau lima elemen
function Dunia.isiGema(self: any, id: number, tambah: number)
	if self.gema[id] then
		self.gema[id] = math.clamp(self.gema[id] + tambah, 0, ATURAN.GEMA.maks)
		self:kirim({ j = "gema", s = id, n = self.gema[id] })
	end
end

function Dunia.ambilKabar(self: any): { Kabar }
	local k = self.kabar
	self.kabar = {}
	return k
end

-- Dikerjakan nanti, di dunia ini juga. Hilang kalau dunianya dibersihkan.
function Dunia.nanti(self: any, kapan: number, kerja: (number) -> ())
	table.insert(self.antre, { kapan = kapan, kerja = kerja })
end

function Dunia.kawan(self: any, a: number, b: number): boolean
	return a == b or (self.tim[a] ~= nil and self.tim[a] == self.tim[b])
end

-- ---------- sasaran ----------
function Dunia.tambahSasaran(self: any, b: any)
	local s = {
		id = b.id, jenis = b.jenis, r = b.r, tinggi = b.tinggi,
		x = b.x, z = b.z, rx = b.x, rz = b.z, vx = 0, vz = 0,
		darah = b.darah, maks = b.darah, status = {}, kebal = 0, jatuh = nil, terakhir = -99,
		jalan = b.jalan, maju = 1, tembak = 1.5, bakar = 0, y = self.tinggi(b.x, b.z),
	}
	table.insert(self.sasaran, s)
	return s
end

-- Pemain atau bot. Letaknya diisi dari luar lewat self.pemain, bukan digeser di sini.
-- bangkit = berdiri lagi sendiri setelah tumbang (latihan); di pertandingan rondenya yang mengatur.
function Dunia.tambahPetarung(self: any, id: number, tim: string, bangkit: boolean): any
	local P = Data.PETARUNG
	local s = self:tambahSasaran({ id = id, jenis = "petarung", x = self.medan.asal.X, z = self.medan.asal.Z, r = P.R, tinggi = P.TINGGI, darah = P.DARAH })
	s.petarung, s.bangkit = true, bangkit
	self.tim[id] = tim
	self.gema[id] = 0
	return s
end

function Dunia.cari(self: any, id: number): any?
	for _, s in self.sasaran do
		if s.id == id then
			return s
		end
	end
	return nil
end

function Dunia.buangPetarung(self: any, id: number, kini: number)
	self:pemainPergi(id, kini)
	for i, s in self.sasaran do
		if s.id == id then
			table.remove(self.sasaran, i)
			break
		end
	end
	self.tim[id], self.gema[id] = nil, nil
end

-- Penuh lagi untuk ronde baru
function Dunia.segar(self: any, s: any)
	s.jatuh, s.darah, s.status, s.kebal, s.terakhir, s.sabit, s.perisai = nil, s.maks, {}, 0, -99, nil, nil
	s.ikat, s.putus, s.lolos, s.tanda, s.seretKe, s.ikatOleh = nil, nil, nil, nil, nil, nil
	self:kirim({ j = "bangun", s = s.id, x = s.x, z = s.z })
end

-- Semua jurus dan panah hilang, dipakai di antara ronde
function Dunia.bersihkan(self: any, kini: number)
	for _, e in table.clone(self.urut) do
		if not e.abadi then
			self:padam(e, kini, "selesai")
		end
	end
	for _, p in self.panah do
		self:kirim({ j = "panahHabis", id = p.id, s = "jauh", a = p.asal })
	end
	self.panah, self.garis, self.antre, self.percepat, self.gratis, self.hirupan = {}, nil, {}, {}, {}, {}
	self.terakhir, self.jejakBadan, self.kejut = {}, {}, {}
	for _, s in self.sasaran do
		s.tanda = nil
	end
end

-- Petarung yang beku atau tumbang tidak bisa meracik
function Dunia.bisaMeracik(self: any, id: number, kini: number): boolean
	local s = self:cari(id)
	return s == nil or not (s.jatuh or (s.status.Beku and s.status.Beku.sampai > kini) or (s.status.Diam and s.status.Diam.sampai > kini))
end

-- Boneka kena siapa saja; petarung hanya kena lawannya.
local function musuh(self: any, e: any, s: any): boolean
	if s.jatuh or (s.lolos and s.lolos > self.kini) then
		return false
	end
	if not s.petarung then
		return true
	end
	return s.id ~= e.pemilik and self.tim[s.id] ~= self.tim[e.pemilik]
end

Dunia.musuh = musuh

-- setinggi apa kaki sasaran dari titik p: 0 kalau badannya setinggi p. Boneka selalu di lantai.
local function bedaTinggi(s: any, p: Vector3): number
	if not s.petarung then
		return 0
	end
	return math.max(0, s.y - p.Y, p.Y - (s.y + s.tinggi))
end

local function aktif(s: any, nama: string, kini: number): boolean
	local x = s.status[nama]
	return x ~= nil and x.sampai > kini
end

function Dunia.beriStatus(self: any, s: any, daftar: { { any } }, kini: number): { string }
	local dapat = {}
	for _, st in daftar do
		local nama, lama, kuat = st[1], st[2], st[3] or 0
		if nama == "Terangkat" then
			-- tidak bisa dilempar terus-menerus
			if kini < (s.kebalAngkat or 0) then
				continue
			end
			s.kebalAngkat, s.lompat, s.lemparan = kini + 1.2, kuat, (s.lemparan or 0) + 1
		end
		if nama == "Tersetrum" then
			if kini < (s.kebalSetrum or 0) then
				continue
			end
			s.kebalSetrum, s.putus = kini + ATURAN.KEBAL_SETRUM, kini
		end
		if KONTROL[nama] then
			if kini < s.kebal then
				continue
			end
			lama = math.min(lama, ATURAN.MAKS_KONTROL)
			s.kebal = kini + lama + ATURAN.KEBAL_KONTROL
		end
		local x = s.status[nama]
		if x and x.sampai > kini then
			x.sampai = math.max(x.sampai, kini + lama)
			x.kuat = math.max(x.kuat, kuat)
		else
			s.status[nama] = { sampai = kini + lama, kuat = kuat }
			if nama == "Terbakar" then
				s.bakar = kini + 1
			end
		end
		table.insert(dapat, nama)
	end
	return dapat
end

function Dunia.kenakan(self: any, s: any, luka: number, status: { { any } }, kini: number, e: any?, dx: number?, dz: number?)
	if s.jatuh then
		return
	end
	local a = e and e.angka
	luka, status = Bab5.saring(self, s, luka, status, e, kini)
	if a and e.hasil then
		luka = Ilmu.kena(self, s, e, luka, kini)
	end
	if luka > 0 and e and e.hasil and aktif(s, "Basah", kini) and table.find(e.hasil.elemen, "petir") then
		luka *= ATURAN.BASAH
	end
	if luka > 0 and aktif(s, "Retak", kini) then
		luka *= ATURAN.RETAK
	end
	if a and a.kikis and s.perisai then
		s.perisai, s.status.Perisai = nil, nil
		self:kirim({ j = "perisai", s = s.id, n = 0 })
	end
	luka = Bab3.kena(self, s, if e and e.hasil then e else nil, luka, kini)
	local tembus = false
	local p1 = s.perisai
	if p1 and luka > 0 and kini < p1.sampai then
		local tahan = math.min(p1.sisa, luka)
		p1.sisa -= tahan
		luka -= tahan
		if p1.sisa <= 0 then
			tembus = true
			s.perisai, s.status.Perisai = nil, nil
			self:kirim({ j = "perisai", s = s.id, n = 0 })
		end
	end
	luka = math.floor(luka * 10 + 0.5) / 10
	if tembus then
		Bab3.tembus(self, s, kini)
	end
	local dapat = self:beriStatus(s, status, kini)
	if luka <= 0 and #dapat == 0 then
		return
	end
	s.darah = math.max(0, s.darah - luka)
	s.terakhir = kini
	local ax, az = dx or 0, dz or 0
	local p = math.sqrt(ax * ax + az * az)
	if p > 1e-3 then
		ax, az = ax / p, az / p
	end
	local dorong, naik, ikat = 0, nil, nil
	for _, nama in dapat do
		if nama == "Terpental" then
			dorong = 26
		elseif nama == "Terangkat" then
			naik = s.lompat
		elseif nama == "Terikat" then
			-- Paku Bumi mengikat ke pakunya, jaring mengikat di tempat
			local pusat = if a and a.ikat then e.asal else Vector3.new(s.x, 0, s.z)
			s.ikat = { pusat.X, pusat.Z, s.status.Terikat.kuat }
			ikat = s.ikat
		end
	end
	if a and a.cepat and luka > 0 then
		table.insert(self.percepat, { e.pemilik, a.cepat[1], a.cepat[2] })
	end
	if (dapat[1] or luka > 0) and a and (a.kait or a.ikatPemilik) and not e.terkait then
		e.terkait = true
		Ilmu.terkait(self, e, s, kini)
	end
	dorong *= a and a.dorongan or 1
	if dorong > 0 then
		s.vx, s.vz = ax * dorong, az * dorong
	end
	self:kirim({ j = "kena", s = s.id, l = luka, h = s.darah, st = dapat, e = e and e.id, x = ax, z = az, y = naik, i = ikat, g = a and a.dorongan, d = a and a.ikatPemilik and 3 })
	if e and e.hasil and luka > 0 then
		Bab4.kena(self, s, e, kini)
	end
	if s.darah <= 0 then
		s.jatuh = kini
		s.status = {}
		self:kirim({ j = "jatuh", s = s.id, x = ax, z = az })
	end
end

local function geserSasaran(self: any, dt: number, kini: number)
	local daftar = self.sasaran
	for _, s in daftar do
		local badan = if s.petarung then self.pemain[s.id] else nil
		if badan then
			s.x, s.y, s.z = badan.X, badan.Y - 3, badan.Z
			if aktif(s, "Menunggang", kini) then
				s.y = self.tinggi(s.x, s.z) -- raksasanya berdiri di tanah, jadi serangan darat tetap mengenainya
			end
		end
		if s.jatuh then
			if s.petarung then
				if s.bangkit and kini - s.jatuh >= BANGUN then
					self:segar(s)
				end
			elseif kini - s.jatuh >= BANGUN then
				s.jatuh, s.darah, s.x, s.z, s.vx, s.vz, s.kebal = nil, s.maks, s.rx, s.rz, 0, 0, 0
				self:kirim({ j = "bangun", s = s.id, x = s.x, z = s.z })
			end
			continue
		end
		local api = s.status.Terbakar
		if api and kini >= s.bakar and s.bakar <= api.sampai + 0.02 then
			s.bakar += 1
			local kuat = api.kuat
			if kuat > 0 then
				self:kenakan(s, kuat, {}, kini)
				if s.jatuh then
					continue
				end
			end
		end
		if s.petarung then
			-- di latihan darahnya pulih sendiri
			if s.bangkit and s.darah < s.maks and kini - s.terakhir > 6 then
				s.darah = s.maks
				self:kirim({ j = "pulih", s = s.id, h = s.darah })
			end
			s.tertarik = false
			continue
		end
		local beku = aktif(s, "Beku", kini)
		local pelan = if beku then 0 elseif aktif(s, "Tertahan", kini) then 0.1 elseif aktif(s, "Lambat", kini) then 0.45 elseif aktif(s, "Licin", kini) then 1.35 else 1
		-- dorongan: melambat sendiri, dan berhenti total saat beku
		local rem = math.exp(-dt * (if beku then 30 else 5))
		s.x += s.vx * dt
		s.z += s.vz * dt
		s.vx *= rem
		s.vz *= rem
		local bebas = not s.tertarik and s.vx * s.vx + s.vz * s.vz < 1
		if s.jalan and bebas then
			local j = s.jalan
			local tx, tz = if s.maju == 1 then j[3] else j[1], if s.maju == 1 then j[4] else j[2]
			local ax, az = tx - s.x, tz - s.z
			local p = math.sqrt(ax * ax + az * az)
			local langkah = 7 * pelan * dt
			if p <= langkah then
				s.maju = -s.maju
			elseif langkah > 0 then
				s.x += ax / p * langkah
				s.z += az / p * langkah
			end
		elseif bebas and kini - s.terakhir > PULANG then
			local ax, az = s.rx - s.x, s.rz - s.z
			local p = math.sqrt(ax * ax + az * az)
			local langkah = math.min(p, 6 * pelan * dt)
			if p > 1e-3 then
				s.x += ax / p * langkah
				s.z += az / p * langkah
			end
			if s.darah < s.maks and kini - s.terakhir > 6 then
				s.darah = s.maks
				self:kirim({ j = "pulih", s = s.id, h = s.darah })
			end
		end
		if s.ikat and aktif(s, "Terikat", kini) then
			local dx, dz = s.x - s.ikat[1], s.z - s.ikat[2]
			local d = math.sqrt(dx * dx + dz * dz)
			if d > s.ikat[3] then
				s.x, s.z = s.ikat[1] + dx / d * s.ikat[3], s.ikat[2] + dz / d * s.ikat[3]
			end
		end
		s.tertarik = false
	end
	-- boneka tidak boleh saling menembus atau masuk ke batu
	for i, s in daftar do
		if s.jatuh or s.petarung then
			continue
		end
		for k = i + 1, #daftar do
			local q = daftar[k]
			if q.jatuh or q.petarung then
				continue
			end
			local ax, az = q.x - s.x, q.z - s.z
			local p, perlu = math.sqrt(ax * ax + az * az), s.r + q.r + 0.2
			if p < perlu then
				if p < 1e-3 then
					ax, az, p = 1, 0, 1
				end
				local g = (perlu - p) / 2
				s.x -= ax / p * g
				s.z -= az / p * g
				q.x += ax / p * g
				q.z += az / p * g
			end
		end
		for _, h in self.penghalang do
			local ax, az = s.x - h[1], s.z - h[2]
			local p, perlu = math.sqrt(ax * ax + az * az), s.r + h[3] + 0.1
			if p < perlu and p > 1e-3 then
				s.x, s.z = h[1] + ax / p * perlu, h[2] + az / p * perlu
			end
		end
		local didalam = self.medan.batasi(Vector3.new(s.x, 0, s.z), s.r + 1)
		s.x, s.z = didalam.X, didalam.Z
	end
end

-- ---------- jurus ----------
function Dunia.letak(self: any, e: any, kini: number): (Vector3, boolean)
	if e.bentuk == "terjang" or e.bentuk == "badan" then
		return self.pemain[e.pemilik] or e.asal, false
	end
	return Lintas.letak(e.bentuk, e.angka, e.asal, e.arah, kini - e.mulai, self.medan)
end

local function kabarLahir(e: any): Kabar
	-- ke = titik tujuan, n = angka yang berbeda dari biasanya
	return { j = "lahir", id = e.id, k = e.hasil.kode, a = e.asal, d = e.arah, t = e.mulai, p = e.pemilik, dari = e.dari, q = e.kawan, ke = e.ke, n = e.khusus }
end

function Dunia.pasang(self: any, hasil: any, pemilik: number, asal: Vector3, arah: Vector3, kini: number, dari: { number }?, kawan: number?, opsi: any?): any
	self.nomor += 1
	local angka = hasil.angka
	opsi = Bab5.segel(self, hasil, pemilik, asal, opsi)
	if opsi and opsi.n then
		angka = table.clone(angka)
		for k, v in opsi.n do
			angka[k] = v
		end
	end
	local e = {
		id = self.nomor, hasil = hasil, bentuk = hasil.bentuk, angka = angka, pemilik = pemilik, kawan = kawan, ke = opsi and opsi.ke, khusus = opsi and opsi.n,
		asal = asal, arah = arah, mulai = kini, habis = kini + angka.lama, dari = dari,
		kena = {} :: { [number]: number }, detakKe = 0, tahan = angka.tahan, jejakTitik = asal,
	}
	if dari and (e.bentuk == "slash" or e.bentuk == "bola") then
		e.mulai += JEDA_GABUNG
		e.habis += JEDA_GABUNG
	end
	self.jurus[e.id] = e
	table.insert(self.urut, e)
	self:kirim(kabarLahir(e))
	-- terlalu banyak benda berdiri: yang paling lama milik pemain ini padam
	local punya = {}
	for _, x in self.urut do
		if x.pemilik == pemilik and not x.abadi and not x.angka.utuh and Data.TINGGAL[x.bentuk] and string.sub(x.hasil.kode, 1, 2) ~= "G." then
			table.insert(punya, x)
		end
	end
	if #punya > ATURAN.MAKS_BERDIRI then
		self:padam(punya[1], kini, "penuh")
	end
	return e
end

function Dunia.hapus(self: any, e: any)
	self.jurus[e.id] = nil
	local i = table.find(self.urut, e)
	if i then
		table.remove(self.urut, i)
	end
end

function Dunia.padam(self: any, e: any, kini: number, sebab: string, p: Vector3?)
	if not self.jurus[e.id] then
		return
	end
	self:hapus(e)
	self:kirim({ j = "habis", id = e.id, s = sebab, a = p or self:letak(e, kini) })
end

-- luka melingkar di sekitar satu titik, atau di sekitar garis tembok
function Dunia.ledakan(self: any, e: any, p: Vector3, luka: number, status: { { any } }, jari: number, kini: number)
	local ruas = if e.bentuk == "tembok" or e.angka.persegi then Lintas.ruas("tembok", e.angka, p, e.arah) else { p.X, p.Z, p.X, p.Z, 0 }
	for _, s in self.sasaran do
		if not musuh(self, e, s) then
			continue
		end
		local mendatar, naik = math.max(0, Lintas.titikRuas(s.x, s.z, ruas[1], ruas[2], ruas[3], ruas[4]) - s.r), bedaTinggi(s, p)
		if mendatar * mendatar + naik * naik <= jari * jari then
			self:kenakan(s, luka, status, kini, e, s.x - p.X, s.z - p.Z)
		end
	end
end

-- Status baik atau lemparan tanpa luka, untuk kawan juga
function Dunia.bantu(self: any, s: any, status: { any }, kini: number)
	local dapat = self:beriStatus(s, { status }, kini)
	if #dapat > 0 then
		self:kirim({ j = "kena", s = s.id, l = 0, h = s.darah, st = dapat, x = 0, z = 0, y = if status[1] == "Terangkat" then s.lompat else nil, d = status[2] })
	end
end

-- Pemain melepas jurus. asal = letak badannya di server, tuju = titik bidik yang sudah diperiksa.
function Dunia.lepas(self: any, hasil: any, pemilik: number, asal: Vector3, tuju: Vector3, hadap: Vector3, kini: number, susulan: boolean?, kali: number?): any
	local a, b = hasil.angka, hasil.bentuk
	tuju = Bab4.bidikan(self, hasil, pemilik, asal, Ilmu.bidikan(self, hasil, pemilik, tuju, kini))
	if a.salvo and not susulan then
		-- beberapa peluru beruntun, bidikannya tetap; yang berikutnya lebih cepat
		for i = 2, a.salvo[1] do
			self:nanti(kini + (i - 1) * a.salvo[2], function(t: number)
				local badan = self.pemain[pemilik]
				if badan then
					self:lepas(hasil, pemilik, badan, tuju, hadap, t, true)
				end
			end)
		end
	end
	local datar = Vector3.new(tuju.X - asal.X, 0, tuju.Z - asal.Z)
	local jauh = datar.Magnitude
	local arah = if jauh > 0.5 then datar / jauh else Vector3.new(hadap.X, 0, hadap.Z).Unit
	if arah ~= arah then
		arah = Vector3.new(0, 0, -1)
	end
	local opsi, batal = Bab5.awal(self, hasil, pemilik, asal, tuju, arah, kini)
	if not opsi and not batal then
		opsi, batal = Bab4.awal(self, hasil, pemilik, asal, tuju, arah, kini)
	end
	if not opsi and not batal then
		opsi, batal = Bab3.awal(self, hasil, pemilik, asal, tuju, arah, kini)
	end
	if not opsi and not batal then
		opsi, batal = Ilmu.awal(self, hasil, pemilik, asal, tuju, arah, kini)
	end
	if batal then
		return nil
	end
	opsi = Bab3.kuatkan(self, hasil, pemilik, opsi, kini, kali)
	local mulai: Vector3
	if b == "slash" then
		mulai = asal + arah * 2.5
	elseif b == "bola" then
		mulai = asal + arah * 2 + Vector3.new(0, 1, 0)
		local ke = tuju - mulai
		arah = if a.berat then Lintas.lempar(mulai, tuju - Vector3.new(0, 2, 0), a.laju, a.berat) elseif ke.Magnitude > 3 and ke:Dot(arah) > 0 then ke.Unit else arah
	elseif b == "rantai" then
		mulai = asal + arah * 1.6 + Vector3.new(0, 0.8, 0)
		local ke = tuju - mulai
		arah = if ke.Magnitude > 3 and ke:Dot(arah) > 0 then ke.Unit else arah
	elseif b == "terjang" or b == "badan" then
		mulai = asal
	elseif b == "jalur" or a.persegi then
		mulai = Vector3.new(asal.X, self.tinggi(asal.X, asal.Z), asal.Z)
	elseif b == "kipas" then
		mulai = asal + arah
	elseif b == "gelombang" then
		mulai = asal + arah * 3
	else
		local diam = b == "tornado" and a.laju == 0
		local dekat = if (b == "tornado" and not diam) or b == "awan" then 7 elseif b == "tembok" then math.min(6, a.jarak) else 0
		local d = if (b == "tornado" and not diam) or b == "awan" then dekat else math.clamp(jauh, dekat, a.jarak)
		local x, z = asal.X + arah.X * d, asal.Z + arah.Z * d
		-- daerahnya boleh menyentuh batas, pusatnya selalu di dalam arena
		local q = self.medan.batasi(Vector3.new(x, 0, z), if b == "tornado" then a.r * 0.5 else 3)
		mulai = Vector3.new(q.X, self.tinggi(q.X, q.Z), q.Z)
	end
	if b == "slash" or b == "gelombang" then
		mulai = Vector3.new(mulai.X, self.tinggi(mulai.X, mulai.Z), mulai.Z)
	end
	if opsi and opsi.ke then
		arah = Vector3.new(opsi.ke.X - asal.X, 0, opsi.ke.Z - asal.Z)
		arah = if arah.Magnitude > 0.1 then arah.Unit else hadap
	end
	if a.raksasa then
		mulai, opsi = Bab3.raksasa(self, mulai, arah, a)
	end
	local e = self:pasang(hasil, pemilik, mulai, arah, kini, nil, nil, opsi)
	local gema = ATURAN.GEMA.racik[#hasil.elemen]
	if gema and not susulan then
		self:isiGema(pemilik, gema)
	end
	local diri = self:cari(pemilik)
	if diri and a.perisai then
		diri.perisai = { sisa = a.perisai[1], sampai = kini + a.perisai[2] }
		diri.status.Perisai = { sampai = kini + a.perisai[2], kuat = 0 }
		self:kirim({ j = "perisai", s = pemilik, n = a.perisai[1], u = kini + a.perisai[2] })
	end
	if diri and a.gesit then
		self:bantu(diri, { "Gesit", a.gesit }, kini)
	end
	if diri and a.kebal then
		diri.lolos = kini + e.angka.lama
	end
	if a.dorongNaik then
		if diri then
			self:bantu(diri, { "Terangkat", 0.8, a.dorongNaik }, kini)
		end
	end
	if a.tinggal then
		Sifat.tinggalkan(self, e, a.tinggal, asal, kini)
	end
	Ilmu.lahir(self, e, diri, asal, tuju, kini)
	Bab3.lahir(self, e, diri, asal, tuju, kini)
	Bab4.lahir(self, e, diri, asal, tuju, kini)
	Bab5.lahir(self, e, diri, asal, tuju, kini)
	if hasil.kode == "api:gerak" then
		-- ledakannya di kaki, bukan di ujung
		self:ledakan(e, mulai, a.luka, a.status, a.ledak, kini)
	end
	return e
end

-- Api unggun dan benda dunia lain: selalu ada, ikut jadi bahan combo.
function Dunia.bendaDunia(self: any, elemen: string, x: number, z: number, r: number)
	self.nomor += 1
	local e = {
		id = self.nomor, abadi = true, bentuk = "lantai", pemilik = 0, asal = Vector3.new(x, self.tinggi(x, z), z), arah = Vector3.new(0, 0, -1), mulai = 0, habis = math.huge,
		hasil = { kode = elemen .. ":dunia", nama = "Benda dunia", bentuk = "lantai", elemen = { elemen }, angka = {} },
		angka = { laju = 0, r = r, luka = 0, status = {} }, kena = {}, detakKe = 0, dipakai = {} :: { [number]: boolean },
	}
	self.jurus[e.id] = e
	table.insert(self.urut, e)
	return e
end

local function temu(self: any, e: any, p: Vector3, kini: number): boolean
	-- e bisa bertemu jurus yang tinggal di dunia; yang sama-sama melesat tidak
	if e.selesai or e.bentuk == "badan" or e.bentuk == "awan" then
		return false
	end
	local ruas
	for _, q in self.urut do
		if q == e or q.selesai or (q.bentuk == "jatuh" and kini < q.mulai + q.angka.tunda) or not (Data.TINGGAL[q.bentuk] or Data.TINGGAL[e.bentuk]) or (q.dipakai and q.dipakai[e.id]) then
			continue
		end
		-- setiap pasangan cukup diperiksa dari satu sisi: dari yang lebih baru
		if not q.abadi and q.id > e.id then
			continue
		end
		-- benda lawan yang baru berdiri masih bersegel, jadi belum bisa dicuri
		if not q.abadi and q.pemilik ~= e.pemilik and self.tim[q.pemilik] ~= self.tim[e.pemilik] and (kini - q.mulai < ATURAN.SEGEL and Racik.berdiri(q.hasil) or kini - e.mulai < ATURAN.SEGEL and Racik.berdiri(e.hasil) and not Racik.berdiri(q.hasil)) then
			continue
		end
		-- peluru lawan yang masuk Ruang Hampa tertahan, bukan bergabung
		if (q.angka.hampa or e.angka.hampa) and not self:kawan(q.pemilik, e.pemilik) then
			continue
		end
		-- Kubah Angin memutar peluru lawan, jadi peluru itu tidak pernah menyentuh dindingnya
		if q.angka.lemparBalik and e.bentuk == "bola" and not self:kawan(q.pemilik, e.pemilik) then
			continue
		end
		-- kubah pelindung sendiri tidak terpakai oleh jurus yang dilepas dari dalamnya; dari luar tetap jadi combo
		if q.bentuk == "kubah" and q.angka.jarak == 0 and self:kawan(q.pemilik, e.pemilik) and (e.asal.X - q.asal.X) ^ 2 + (e.asal.Z - q.asal.Z) ^ 2 < q.angka.r ^ 2 then
			continue
		end
		-- jurus ke segala arah tidak ikut memungut api unggun arena yang kebetulan ada di kejauhan
		if e.angka.keliling and q.abadi then
			continue
		end
		-- racikan yang menembus tembok melewati tembok lawan begitu saja
		if e.angka.tembus and #e.hasil.elemen > 1 and e.bentuk == "bola" and q.bentuk == "tembok" and not self:kawan(q.pemilik, e.pemilik) then
			continue
		end
		-- tembakan sendiri dipantulkan cerminnya, bukan bergabung dengannya
		if q.angka.pantulan and e.bentuk == "bola" and self:kawan(q.pemilik, e.pemilik) then
			continue
		end
		local hasil, qBerdiri = Racik.temu(q.hasil, e.hasil)
		if not hasil then
			continue
		end
		if not ruas then
			ruas = Lintas.ruas(e.bentuk, e.angka, p, e.arah)
			if e.bentuk == "terjang" and e.lalu then
				ruas[3], ruas[4] = e.lalu.X, e.lalu.Z -- yang melesat cepat diperiksa sepanjang langkahnya
			end
		end
		local pq = self:letak(q, kini)
		local lain = Lintas.ruas(q.bentuk, q.angka, pq, q.arah)
		if q.titik then
			-- jalur yang ditinggalkan kaki: cukup menyentuh salah satu titiknya
			local kena = false
			for _, x in q.titik do
				if Lintas.titikRuas(x.p.X, x.p.Z, ruas[1], ruas[2], ruas[3], ruas[4]) < ruas[5] + q.angka.r then
					kena, pq = true, x.p
					break
				end
			end
			if not kena then
				continue
			end
		elseif Lintas.jarak(ruas, lain) > ruas[5] + lain[5] then
			continue
		end
		-- pemicunya memberi arah dan pemilik; letaknya di benda yang berdiri, kecuali yang tersapu dari titik temunya
		local berdiri, kena = if qBerdiri then q else e, if qBerdiri then e else q
		local pb, pk = if qBerdiri then pq else p, if qBerdiri then p else pq
		local tornado = if berdiri.bentuk == "tornado" then pb elseif kena.bentuk == "tornado" then pk else nil
		local tempat = if hasil.bentuk == "tornado" and tornado then tornado elseif hasil.bentuk == "lantai" then pb else pk
		local arah = Vector3.new(kena.arah.X, 0, kena.arah.Z)
		arah = if arah.Magnitude > 1e-3 then arah.Unit else Vector3.new(0, 0, -1)
		if hasil.bentuk == "kipas" or hasil.bentuk == "gelombang" then
			-- seluruh bendanya yang tersapu, jadi mulai dari tengahnya
			tempat = pb
		end
		if hasil.bentuk == "tornado" and berdiri.bentuk == "tornado" then
			arah = berdiri.arah
		end
		if hasil.bentuk == "terjang" then
			tempat = self.pemain[kena.pemilik] or tempat
		else
			tempat = Vector3.new(tempat.X, self.tinggi(tempat.X, tempat.Z), tempat.Z)
			if hasil.bentuk == "kipas" or hasil.bentuk == "rantai" then
				tempat += Vector3.new(0, 3, 0)
			elseif hasil.angka.berat then
				-- terlontar lagi dari tempat temunya, jatuh sedikit di depan
				tempat += Vector3.new(0, 4, 0)
				arah = Lintas.lempar(tempat, tempat + arah * 58 - Vector3.new(0, 3, 0), hasil.angka.laju, hasil.angka.berat)
			end
		end
		self:hapus(e)
		local gema = if #hasil.elemen == 2 then ATURAN.GEMA.arena else ATURAN.GEMA.racik[3]
		self:isiGema(kena.pemilik, gema)
		if q.abadi then
			-- api unggun tidak ikut habis, tapi satu jurus hanya sekali memakainya
			local baru = self:pasang(hasil, kena.pemilik, tempat, arah, kini, { q.id, e.id })
			q.dipakai[baru.id] = true
		else
			self:hapus(q)
			local lain = if berdiri.pemilik ~= kena.pemilik then berdiri.pemilik else nil
			if lain and self.tim[lain] == self.tim[kena.pemilik] then
				self:isiGema(lain, gema) -- combo berdua mengisi dua-duanya
			end
			self:pasang(hasil, kena.pemilik, tempat, arah, kini, { q.id, e.id }, lain)
		end
		return true
	end
	return false
end

local function kenaPenghalang(self: any, p: Vector3, r: number): boolean
	for _, h in self.penghalang do
		local x, z = p.X - h[1], p.Z - h[2]
		if p.Y < h[4] and x * x + z * z < (h[3] + r * 0.4) ^ 2 then
			return true
		end
	end
	return false
end

local function langkahBola(self: any, e: any, p: Vector3, kini: number, keluar: boolean): boolean
	local a = e.angka
	if a.seret then
		-- menggelinding membawa yang tersentuh sampai menabrak
		Sifat.seret(self, e, p, kini)
		if keluar or kenaPenghalang(self, p, 2) then
			self:ledakan(e, p, a.luka, a.status, a.ledak, kini)
			self:padam(e, kini, "pecah", p)
			return true
		end
		return false
	end
	if not e.dilewat and Sifat.telan(self, e, p, kini) or Bab5.kubah(self, e, p, kini) then
		return true
	end
	if a.mantul and Bab3.mantul(self, e, p, kini, keluar) then
		return false
	end
	local dinding = if a.tembus then nil else Sifat.penahan(self, e, p, e.asal)
	if dinding and dinding ~= e.remukan then
		if a.remuk then
			e.remukan = dinding
			self:padam(dinding, kini, "remuk", dinding.asal)
		else
			Sifat.kikis(self, dinding, a.luka * 2, p, kini)
			self:padam(e, kini, "pecah", p)
			return true
		end
	end
	if a.tembus then
		if a.remuk then
			Sifat.remuk(self, e, p, a.r, kini) -- Bor Gletser merobohkan yang dilewatinya
		end
		-- setipis jarum: menusuk semua yang dilewati
		for _, s in self.sasaran do
			if musuh(self, e, s) and not e.kena[s.id] and bedaTinggi(s, p) < 1.5 and (p.X - s.x) ^ 2 + (p.Z - s.z) ^ 2 <= (a.r + s.r) ^ 2 then
				e.kena[s.id] = kini
				self:kenakan(s, a.luka, a.status, kini, e, e.arah.X, e.arah.Z)
			end
		end
		if keluar or p.Y <= self.tinggi(p.X, p.Z) or (not a.remuk and not e.dilewat and kenaPenghalang(self, p, a.r)) then
			self:padam(e, kini, "pecah", p)
			return true
		end
		return false
	end
	if a.pantul and (e.pantulKe or 0) < a.pantul and not keluar and p.Y - a.r * 0.6 <= self.tinggi(p.X, p.Z) then
		local turun = a.berat * (kini - e.mulai) - e.arah.Y * a.laju
		if turun > 0 then
			e.pantulKe = (e.pantulKe or 0) + 1
			e.asal = Vector3.new(p.X, self.tinggi(p.X, p.Z) + a.r * 0.7, p.Z)
			e.arah = Vector3.new(e.arah.X * 0.72, math.max(12, turun * 0.55) / a.laju, e.arah.Z * 0.72)
			e.mulai = kini
			self:kirim({ j = "belok", id = e.id, a = e.asal, d = e.arah, t = kini, n = e.pantulKe })
			return false
		end
	end
	local pecah = keluar or p.Y >= self.medan.atap or (not a.guling and p.Y - math.min(0.5, a.r * 0.5) <= self.tinggi(p.X, p.Z)) or kenaPenghalang(self, p, a.r)
	if not pecah then
		for _, s in self.sasaran do
			local dasar = if s.petarung then s.y else self.tinggi(s.x, s.z)
			if musuh(self, e, s) and p.Y <= dasar + s.tinggi + a.r and (not s.petarung or p.Y >= dasar - a.r) and (p.X - s.x) ^ 2 + (p.Z - s.z) ^ 2 <= (a.r + s.r) ^ 2 then
				pecah = true
				break
			end
		end
	end
	if pecah then
		self:ledakan(e, p, a.luka, a.status, a.ledak, kini)
		self:padam(e, kini, "pecah", p)
		Sifat.tinggalkan(self, e, a.genang, p, kini)
	end
	return pecah
end

local function sapu(self: any, e: any, p: Vector3, kini: number, ulang: number?)
	local a = e.angka
	local ruas = Lintas.ruas(e.bentuk, a, p, e.arah)
	for _, s in self.sasaran do
		local dulu = e.kena[s.id]
		if not musuh(self, e, s) or (dulu and (not ulang or kini - dulu < ulang)) then
			continue
		end
		-- melompat atau terbang di atasnya berarti lolos
		if bedaTinggi(s, p) > (a.tinggi or 4) then
			continue
		end
		if Lintas.titikRuas(s.x, s.z, ruas[1], ruas[2], ruas[3], ruas[4]) <= (a.tebal or ruas[5]) + s.r then
			e.kena[s.id] = kini
			self:kenakan(s, a.luka, a.status, kini, e, e.arah.X, e.arah.Z)
		end
	end
end

-- Muka kipas yang maju dari satu titik: tiap sasaran di dalam sudutnya kena sekali, saat mukanya sampai
local function kipas(self: any, e: any, kini: number)
	local a = e.angka
	if a.remuk and not e.remukan then
		e.remukan = true
		Sifat.remuk(self, e, e.asal + Vector3.new(e.arah.X, 0, e.arah.Z).Unit * (a.jarak * 0.55), a.jarak * 0.45, kini)
	end
	local depan = math.min(a.jarak, a.laju * (kini - e.mulai))
	local arah = Vector3.new(e.arah.X, 0, e.arah.Z).Unit
	for _, s in self.sasaran do
		if e.kena[s.id] or not musuh(self, e, s) or bedaTinggi(s, e.asal) > a.tinggi then
			continue
		end
		local ke = Vector3.new(s.x - e.asal.X, 0, s.z - e.asal.Z)
		local d = ke.Magnitude
		if d - s.r > depan then
			continue
		end
		local miring = if d < 0.1 then 0 else math.deg(math.acos(math.clamp(ke:Dot(arah) / d, -1, 1)))
		if miring <= a.sudut + math.deg(math.asin(math.min(1, s.r / math.max(d, s.r)))) or d < s.r + 1.5 then
			e.kena[s.id] = kini
			local u = math.clamp(d / a.jarak, 0, 1)
			local luka = if a.ujung then a.luka * (if u > 0.55 then a.ujung else 1) elseif a.dekat then a.luka * (1 - (1 - a.dekat) * u) else a.luka
			local status = a.status
			if e.hasil.kode == "es:silang" then
				local n = Data.SABIT_BEKU
				s.sabit = if s.sabit and kini < s.sabit.sampai then { n = s.sabit.n + 1, sampai = kini + n[2] } else { n = 1, sampai = kini + n[2] }
				if s.sabit.n >= n[1] then
					s.sabit, status = nil, { { "Beku", 1.2 } }
				end
			end
			self:kenakan(s, luka, status, kini, e, if d > 0.1 then ke.X else arah.X, if d > 0.1 then ke.Z else arah.Z)
		end
	end
end

-- Tembok racikan yang mengubah jurus yang melewatinya
local function lewat(self: any, e: any, p: Vector3, kini: number)
	if e.dilewat or #e.hasil.elemen > 1 then
		return
	end
	for _, q in self.urut do
		local a = q.angka
		if (a.cermin or a.tirai or a.prisma) and Lintas.jarak(Lintas.ruas(e.bentuk, e.angka, p, e.arah), Lintas.ruas("tembok", a, q.asal, q.arah)) < 1.6 then
			local sekutu = q.pemilik == e.pemilik or self.tim[q.pemilik] == self.tim[e.pemilik]
			if a.cermin and sekutu then
				-- Cermin Suhu: peluru sendiri dan teman ikut membakar sekaligus melambatkan
				local b = table.clone(e.angka)
				b.status = table.clone(b.status)
				table.insert(b.status, { "Terbakar", 3, 1 })
				table.insert(b.status, { "Lambat", 1.5 })
				e.angka, e.dilewat = b, true
				self:kirim({ j = "cermin", id = e.id, a = p })
			elseif a.prisma and sekutu and e.bentuk == "bola" then
				-- Tembok Prisma: peluru sendiri dan teman pecah jadi tiga
				e.dilewat = true
				self:kirim({ j = "cermin", id = e.id, a = p, w = "prisma" })
				local b = table.clone(e.hasil)
				b.angka = table.clone(e.angka)
				b.angka.luka *= 0.5
				for _, q2 in { -0.24, 0.24 } do
					local c, s2 = math.cos(q2), math.sin(q2)
					self:pasang(b, e.pemilik, p, Vector3.new(e.arah.X * c - e.arah.Z * s2, e.arah.Y, e.arah.X * s2 + e.arah.Z * c), kini).dilewat = true
				end
			elseif a.tirai and not sekutu then
				-- Tirai Salju: peluru lawan melambat
				local b = table.clone(e.angka)
				b.laju *= 0.4
				local sisa = math.max(0, e.habis - kini)
				e.angka, e.dilewat, e.asal, e.mulai, e.habis = b, true, p, kini, kini + sisa / 0.4
				self:kirim({ j = "belok", id = e.id, a = p, d = e.arah, t = kini, l = b.laju })
			end
			return
		end
	end
end

-- Berbelok pelan ke lawan terdekat di depannya. HP diberi tahu beberapa kali per detik.
local function kejar(self: any, e: any, p: Vector3, dt: number, kini: number)
	local arah = Vector3.new(e.arah.X, 0, e.arah.Z).Unit
	local pilih, dekat, naik = nil, 70, 0
	for _, s in self.sasaran do
		if musuh(self, e, s) then
			local ke = Vector3.new(s.x - p.X, 0, s.z - p.Z)
			if ke.Magnitude < dekat and ke.Magnitude > 0.5 and ke.Unit:Dot(arah) > 0.4 then
				pilih, dekat, naik = ke.Unit, ke.Magnitude, s.y + s.tinggi * 0.55 - p.Y
			end
		end
	end
	if not pilih then
		return
	end
	local beda = math.atan2(arah.X * pilih.Z - arah.Z * pilih.X, arah:Dot(pilih))
	local putar = math.clamp(beda, -e.angka.kejar * dt, e.angka.kejar * dt)
	local c, s = math.cos(putar), math.sin(putar)
	-- peluru yang mengejar juga naik turun ke badannya; yang di tanah tetap mendatar
	local tegak = if e.bentuk == "bola" and not e.angka.guling then math.clamp(naik / math.max(4, dekat), -0.8, 0.8) else 0
	e.arah = Vector3.new(arah.X * c - arah.Z * s, tegak, arah.X * s + arah.Z * c)
	e.asal, e.mulai = p, kini
	e.belok = (e.belok or 0) + math.abs(putar) + math.abs(tegak - (e.tegak or tegak + 1)) * 0.3
	e.tegak = tegak
	if e.belok > 0.05 and kini - (e.lapor or 0) > 0.15 then
		e.belok, e.lapor = 0, kini
		self:kirim({ j = "belok", id = e.id, a = p, d = e.arah, t = kini })
	end
end

-- Yang masuk dilempar ke atas: lawan, kawan, dan pemiliknya sendiri
local function lempar(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka
	if kini - e.mulai < a.tunda then
		return
	end
	for _, s in self.sasaran do
		if not s.jatuh and (not e.kena[s.id] or kini - e.kena[s.id] > 1.3) and bedaTinggi(s, p) < 4 and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 <= a.r * a.r then
			e.kena[s.id] = kini
			self:bantu(s, { "Terangkat", 0.9, a.angkat }, kini)
		end
	end
end

local function sentuh(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka
	for _, s in self.sasaran do
		if musuh(self, e, s) and not e.kena[s.id] and bedaTinggi(s, p) < 6 and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 <= (a.r * 0.85 + s.r) ^ 2 then
			e.kena[s.id] = kini
			self:kenakan(s, a.luka, a.status, kini, e, s.x - p.X, s.z - p.Z)
		end
	end
end

local function detak(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka
	local d = a.detak
	local umur = kini - e.mulai - (a.tunda or 0)
	while d and e.detakKe < d[3] and umur >= (e.detakKe + 0.5) * d[1] do
		e.detakKe += 1
		local lihat = e.lihat or {}
		e.lihat = lihat
		for _, s in self.sasaran do
			local jauh = if a.tetes then Lintas.titikRuas(s.x, s.z, table.unpack(Lintas.ruas("tembok", a, p, e.arah), 1, 4)) else math.sqrt((s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2)
			if a.gerakan then
				-- hanya yang bergerak yang memicu
				local dulu = lihat[s.id]
				lihat[s.id] = Vector3.new(s.x, s.y, s.z)
				if not dulu or (dulu - lihat[s.id]).Magnitude < 1.2 then
					continue
				end
			end
			if musuh(self, e, s) and bedaTinggi(s, p) <= (a.tinggi or 9) and jauh <= (a.tetes or Lintas.jari(a, kini - e.mulai)) + s.r then
				if a.gerakan then
					self:kirim({ j = "bara", id = e.id, a = Vector3.new(s.x, p.Y, s.z) })
				end
				local status = a.status
				if a.musim then
					status = { if e.detakKe % 2 == 1 then { "Terbakar", 1, 1 } else { "Lambat", 1.2 } }
				end
				self:kenakan(s, d[2], status, kini, e, p.X - s.x, p.Z - s.z)
			end
		end
	end
end

local function tarik(self: any, e: any, p: Vector3, dt: number, kini: number)
	local r = e.angka.r
	for _, s in self.sasaran do
		local ax, az = p.X - s.x, p.Z - s.z
		local d = math.sqrt(ax * ax + az * az)
		-- petarung ditarik di HP-nya sendiri, dari status Tertarik
		if s.petarung or s.jatuh or d > r + s.r or d < 0.5 or aktif(s, "Beku", kini) then
			continue
		end
		-- ditarik ke dalam sambil ikut berputar, tapi tidak sampai menumpuk di pusat; yang besar lebih berat
		local berat = if s.r > 1.5 then 0.35 else 1
		local masuk = if d > r * 0.35 then 9 else 0
		s.x += (ax / d * masuk - az / d * 7) * berat * dt
		s.z += (az / d * masuk + ax / d * 7) * berat * dt
		s.tertarik = true
		s.terakhir = kini
	end
end

-- jurus rantai menandai dirinya selesai dulu, jadi tandanya dibuka sebentar saat mencari benda berdiri
local function temuSelesai(self: any, e: any, p: Vector3, kini: number): boolean
	e.selesai = nil
	local jadi = temu(self, e, p, kini)
	e.selesai = true
	return jadi
end

local function majuJurus(self: any, e: any, dt: number, kini: number)
	local a, b = e.angka, e.bentuk
	if e.abadi then
		return
	end
	if e.selesai then
		if kini >= e.habis then
			self:padam(e, kini, "selesai", e.asal)
		end
		return
	end
	if b == "rantai" then
		e.selesai = true
		e.selesai = not Sifat.rantai(self, e, kini, temuSelesai, kenaPenghalang)
		return
	end
	if a.jalur and not e.jalur then
		e.jalur = true
		Sifat.jalur(self, e, e.mulai)
	end
	Ilmu.langkah(self, e, kini)
	if not self.jurus[e.id] then
		return
	end
	if b == "slash" or b == "bola" or b == "gelombang" then
		if a.pulang and not e.balik and kini - e.mulai >= a.jarak / a.laju then
			e.balik, e.kena = true, {} -- tebasan pulangnya melukai lagi
		end
		local n = math.max(1, math.ceil(a.laju * dt / LANGKAH))
		for i = 1, n do
			local t = kini - dt * (1 - i / n)
			if t < e.mulai then
				continue
			end
			local p, keluar = self:letak(e, t)
			if temu(self, e, p, kini) then
				return
			end
			if b == "bola" then
				Bab3.cermin(self, e, p, t)
				a = e.angka
			end
			lewat(self, e, p, t)
			if not e.dilewat then
				Ilmu.hampa(self, e, p, t)
				a = e.angka
			end
			if b == "bola" then
				if langkahBola(self, e, p, kini, keluar) then
					return
				end
				if a.kejar then
					kejar(self, e, p, dt / n, t)
				end
			else
				sapu(self, e, p, kini)
				if a.bawa then
					Ilmu.bawa(self, e, p, kini)
				end
				if (keluar and not a.pulang) or (b == "gelombang" and kenaPenghalang(self, p + Vector3.new(0, 1, 0), 2)) then
					Ilmu.selesai(self, e, p, kini)
					self:padam(e, kini, "selesai", p)
					return
				end
			end
		end
	else
		local p = self:letak(e, kini)
		if not (b == "jatuh" and kini - e.mulai < a.tunda) and temu(self, e, p, kini) then
			return
		end
		e.lalu = p
		if a.sambar then
			Sifat.sambar(self, e, p, kini)
		end
		if a.rentet and not e.muncul then
			e.muncul = true
			Sifat.rentet(self, e, kini)
		elseif a.susul and not e.muncul then
			e.muncul = true
			Sifat.susul(self, e, kini)
		end
		if b == "penjaga" then
			-- digerakkan Ilmu.langkah
		elseif b == "jatuh" then
			if kini - e.mulai >= a.tunda then
				e.selesai = true
				if a.remuk then
					Sifat.remuk(self, e, p, a.r * 0.6, kini)
				end
				self:ledakan(e, p, a.luka, a.status, a.r, kini)
				self:kirim({ j = "mendarat", id = e.id, a = p })
				Sifat.tinggalkan(self, e, a.genang, p, kini)
				Sifat.menara(self, e, p, kini)
				Bab5.mendarat(self, e, p, kini)
			end
		elseif b == "jalur" or (b == "kipas" and (a.semprot or a.sinar)) then
			-- dikerjakan Ilmu.langkah
		elseif b == "badan" then
			if a.lontar then
				Sifat.lontar(self, e, p, kini)
			end
		elseif b == "awan" then
			kejar(self, e, p, dt, kini)
		elseif b == "kipas" then
			kipas(self, e, kini)
		elseif b == "terjang" then
			if e.hasil.kode ~= "api:gerak" and a.luka > 0 then
				sapu(self, e, p, kini)
			end
			local j = a.jatuhkan
			if j and kini - e.mulai >= (e.detakKe + 1) * j[1] then
				-- bara jatuh di bawah yang terbang
				e.detakKe += 1
				local q = Vector3.new(p.X, self.tinggi(p.X, p.Z), p.Z)
				self:ledakan(e, q, j[2], a.status, j[3], kini)
				self:kirim({ j = "bara", id = e.id, a = q })
			end
			if a.kabut and kini - (e.kabutLalu or 0) > 0.3 then
				-- pasir yang menutup jejak: yang mengejar di belakang jadi rabun
				e.kabutLalu = kini
				self:ledakan(e, p - e.arah * 6, 0, { a.kabut }, 9, kini)
			end
		elseif b == "tembok" then
			if a.detak then
				detak(self, e, p, kini)
			end
			if kini - e.mulai >= 0.25 then
				-- combo cukup sekali, tembok biasa melukai lagi kalau sasarannya masih di situ
				sapu(self, e, p, kini, if #e.hasil.elemen > 1 or a.sekali then nil else 1.5)
			end
			if a.kawan then
				local r = Lintas.ruas("tembok", a, p, e.arah)
				for _, s in self.sasaran do
					if s.petarung and not s.jatuh and not musuh(self, e, s) and kini - (e.kena[s.id] or -9) > 2 and Lintas.titikRuas(s.x, s.z, r[1], r[2], r[3], r[4]) < s.r + 1 then
						e.kena[s.id] = kini
						self:bantu(s, a.kawan, kini)
					end
				end
			end
		else
			if b == "tornado" or a.tarik then
				tarik(self, e, p, dt, kini)
			end
			if a.kurung and kini - e.mulai >= a.tunda then
				Sifat.kurung(self, e, kini)
			elseif a.angkat then
				if not (a.padat and kini - e.mulai > a.tunda + 0.3) then
					lempar(self, e, p, kini) -- panggung hanya melempar saat naik
				end
			elseif a.luka > 0 and not e.muncul and kini - e.mulai >= (a.tunda or 0) then
				e.muncul = true
				if a.loncat or a.sentuh then
					for _, s in self.sasaran do
						if musuh(self, e, s) and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 <= (a.r + s.r) ^ 2 then
							e.kena[s.id] = kini
						end
					end
				end
				self:ledakan(e, p, a.luka, a.status, a.r, kini)
				Sifat.loncat(self, e, p + Vector3.new(0, 3, 0), kini)
				Sifat.tinggalkan(self, e, a.genang, p, kini)
			elseif a.sentuh and e.muncul then
				-- masih tajam: yang masuk belakangan kena juga, sekali
				sentuh(self, e, p, kini)
			end
			detak(self, e, p, kini)
		end
	end
	if kini >= e.habis then
		local p = self:letak(e, kini)
		if a.akhir and a.akhir > 0 then
			self:ledakan(e, p, a.akhir, a.statusAkhir or a.status, a.ledak or a.r, kini)
		elseif b == "bola" then
			self:ledakan(e, p, a.luka, a.status, a.ledak, kini)
		end
		if b == "gelombang" then
			Ilmu.selesai(self, e, p, kini)
		elseif b == "terjang" then
			Sifat.tinggalkan(self, e, a.genang, p, kini)
		end
		self:padam(e, kini, if a.akhir or b == "bola" then "pecah" else "selesai", p)
	end
end

-- Garis api yang tertinggal di belakang Slash Api
local function majuJejak(self: any, kini: number)
	for _, e in self.urut do
		if e.angka.jejak then
			local p = self:letak(e, kini)
			self.garis = { a = e.asal, b = p, sampai = kini + 3, id = e.id, pemilik = e.pemilik }
		end
	end
	local g = self.garis
	if not g then
		return
	end
	if kini > g.sampai then
		self.garis = nil
		return
	end
	for _, s in self.sasaran do
		if musuh(self, g, s) and bedaTinggi(s, g.a) < 3 and not aktif(s, "Terbakar", kini) and Lintas.titikRuas(s.x, s.z, g.a.X, g.a.Z, g.b.X, g.b.Z) < s.r + 1 then
			self:kenakan(s, 0, { { "Terbakar", 1, 1 } }, kini)
		end
	end
end

-- ---------- boneka penembak ----------
local function kabarPanah(p: any): Kabar
	return { j = "panah", id = p.id, a = p.asal, d = p.arah, t = p.mulai, l = PANAH.laju, b = p.belok }
end

local function majuPanah(self: any, kini: number)
	for _, s in self.sasaran do
		if s.jenis ~= "penembak" or s.jatuh or kini < s.tembak or aktif(s, "Beku", kini) then
			continue
		end
		local dekat, jauh
		for id, p in self.pemain do
			local lawan = self:cari(id)
			if lawan and lawan.jatuh then
				continue
			end
			local d = math.sqrt((p.X - s.x) ^ 2 + (p.Z - s.z) ^ 2)
			if d < PANAH.jarak and d > 4 and (not jauh or d < jauh) then
				dekat, jauh = p, d
			end
		end
		if dekat then
			s.tembak = kini + PANAH.jeda * (if aktif(s, "Lambat", kini) then 1.6 else 1)
			local dasar = self.tinggi(s.x, s.z)
			local dari = Vector3.new(s.x, dasar + s.tinggi * 0.62, s.z)
			local arah = (dekat - dari).Unit
			self.nomor += 1
			local p = { id = self.nomor, asal = dari + arah * (s.r + 1), arah = arah, mulai = kini, habis = kini + PANAH.jarak / PANAH.laju }
			table.insert(self.panah, p)
			self:kirim({ j = "tembak", s = s.id })
			self:kirim(kabarPanah(p))
		end
	end
	for i = #self.panah, 1, -1 do
		local p = self.panah[i]
		local t = p.asal + p.arah * (PANAH.laju * (kini - p.mulai))
		local sebab: string? = if kini >= p.habis or t.Y < self.tinggi(t.X, t.Z) or kenaPenghalang(self, t, 0.5) or select(2, self.medan.batasi(t)) then "jauh" else nil
		if not sebab and not p.belok then
			for _, e in self.urut do
				local a = e.angka
				local ruas = Lintas.ruas(e.bentuk, a, self:letak(e, kini), e.arah)
				if e.abadi or e.bentuk == "terjang" or e.bentuk == "lantai" or Lintas.titikRuas(t.X, t.Z, ruas[1], ruas[2], ruas[3], ruas[4]) > ruas[5] + 0.6 then
					continue
				end
				if a.tembus and e.bentuk == "tembok" then
					continue
				end
				if a.belok then
					-- dibelokkan ke samping dan ke atas, tidak lagi berbahaya
					local k = Lintas.kanan(p.arah)
					local sisi = if (t - e.asal):Dot(k) >= 0 then 1 else -1
					p.asal, p.arah, p.mulai, p.belok, p.habis = t, (k * sisi + Vector3.new(0, 0.55, 0) - p.arah * 0.3).Unit, kini, true, kini + 1.2
					self:kirim(kabarPanah(p))
				elseif e.tahan then
					e.tahan -= PANAH.rusak
					sebab = "tembok"
					self:kirim({ j = "tahan", id = e.id, a = t })
					if e.tahan <= 0 then
						e.habis = kini
					end
				elseif e.bentuk == "tembok" or e.bentuk == "tornado" then
					sebab = "tembok"
				end
				break
			end
		end
		if not sebab and not p.belok then
			for id, letak in self.pemain do
				if (letak - t).Magnitude < PANAH.r then
					sebab = "pemain"
					local s = self:cari(id)
					if s then
						self:kenakan(s, PANAH.luka, {}, kini, nil, p.arah.X, p.arah.Z)
					end
					break
				end
			end
		end
		if sebab then
			table.remove(self.panah, i)
			self:kirim({ j = "panahHabis", id = p.id, s = sebab, a = t })
		end
	end
end

function Dunia.maju(self: any, dt: number, kini: number)
	self.kini = kini
	for i = #self.antre, 1, -1 do
		local q = self.antre[i]
		if kini >= q.kapan then
			table.remove(self.antre, i)
			q.kerja(kini)
		end
	end
	for _, e in table.clone(self.urut) do
		if self.jurus[e.id] then
			majuJurus(self, e, dt, kini)
		end
	end
	majuJejak(self, kini)
	Ilmu.badan(self, dt, kini)
	Bab3.badan(self, kini)
	geserSasaran(self, dt, kini)
	majuPanah(self, kini)
end

-- Jurus milik pemain yang keluar tetap menyala sampai habis; terjangnya padam.
function Dunia.pemainPergi(self: any, id: number, kini: number)
	for _, e in table.clone(self.urut) do
		if e.pemilik == id and e.bentuk == "terjang" then
			self:padam(e, kini, "selesai")
		end
	end
	self.pemain[id], self.jejakBadan[id], self.terakhir[id], self.gratis[id] = nil, nil, nil, nil
end

-- Keadaan sekarang untuk pemain yang baru masuk
function Dunia.potret(self: any): { Kabar }
	local k = {}
	for _, s in self.sasaran do
		table.insert(k, { j = if s.petarung then "petarung" else "boneka", s = s.id, x = s.x, z = s.z, h = s.darah, jatuh = s.jatuh ~= nil, tim = self.tim[s.id] })
	end
	for _, e in self.urut do
		if not e.abadi then
			local q = kabarLahir(e)
			q.dari = nil
			table.insert(k, q)
		end
	end
	for _, p in self.panah do
		table.insert(k, kabarPanah(p))
	end
	return k
end

return Dunia

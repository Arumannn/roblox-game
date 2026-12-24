--!strict
-- Dunia skill di server: jurus yang sedang menyala, pertemuan antar jurus, boneka, luka, dan status.
-- Tidak menyentuh Instance apa pun, jadi bisa dites di luar Roblox. Hasilnya berupa daftar kabar untuk HP.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any

local ATURAN = Data.ATURAN
local LANGKAH = 1.5 -- jarak geser paling jauh sebelum diperiksa lagi, supaya yang cepat tidak melompati sasaran
local BANGUN = 3 -- detik sampai boneka berdiri lagi
local PULANG = 2.5 -- detik tanpa kena sebelum boneka kembali ke tempatnya
local PANAH = { laju = 26, jeda = 3.2, jarak = 44, luka = 5, r = 1.6, rusak = 10 }
local KONTROL = { Beku = true }
local JEDA_GABUNG = 0.35 -- jurus gabungan berkumpul dulu sebelum melesat, supaya perubahannya kelihatan

local Dunia = {}
Dunia.__index = Dunia

export type Kabar = { [string]: any }

function Dunia.baru(tinggi: (number, number) -> number, penghalang: { { number } }?): any
	return setmetatable({
		tinggi = tinggi,
		penghalang = penghalang or {},
		jurus = {} :: { [number]: any },
		urut = {} :: { any },
		sasaran = {} :: { any },
		panah = {} :: { any },
		pemain = {} :: { [number]: Vector3 },
		nomor = 0,
		kabar = {} :: { Kabar },
	}, Dunia)
end

function Dunia.kirim(self: any, k: Kabar)
	table.insert(self.kabar, k)
end

function Dunia.ambilKabar(self: any): { Kabar }
	local k = self.kabar
	self.kabar = {}
	return k
end

-- ---------- sasaran ----------
function Dunia.tambahSasaran(self: any, b: any)
	local s = {
		id = b.id, jenis = b.jenis, r = b.r, tinggi = b.tinggi,
		x = b.x, z = b.z, rx = b.x, rz = b.z, vx = 0, vz = 0,
		darah = b.darah, maks = b.darah, status = {}, kebal = 0, jatuh = nil, terakhir = -99,
		jalan = b.jalan, maju = 1, tembak = 1.5, bakar = 0,
	}
	table.insert(self.sasaran, s)
	return s
end

local function aktif(s: any, nama: string, kini: number): boolean
	local x = s.status[nama]
	return x ~= nil and x.sampai > kini
end

function Dunia.beriStatus(self: any, s: any, daftar: { { any } }, kini: number): { string }
	local dapat = {}
	for _, st in daftar do
		local nama, lama, kuat = st[1], st[2], st[3] or 0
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
	if luka > 0 and aktif(s, "Retak", kini) then
		luka *= ATURAN.RETAK
	end
	luka = math.floor(luka * 10 + 0.5) / 10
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
	local dorong = 0
	for _, nama in dapat do
		if nama == "Terpental" then
			dorong = 26
		end
	end
	if dorong > 0 then
		s.vx, s.vz = ax * dorong, az * dorong
	end
	self:kirim({ j = "kena", s = s.id, l = luka, h = s.darah, st = dapat, e = e and e.id, x = ax, z = az })
	if s.darah <= 0 then
		s.jatuh = kini
		s.status = {}
		self:kirim({ j = "jatuh", s = s.id, x = ax, z = az })
	end
end

local function geserSasaran(self: any, dt: number, kini: number)
	local daftar = self.sasaran
	for _, s in daftar do
		if s.jatuh then
			if kini - s.jatuh >= BANGUN then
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
		local beku = aktif(s, "Beku", kini)
		local pelan = if beku then 0 elseif aktif(s, "Lambat", kini) then 0.45 elseif aktif(s, "Licin", kini) then 1.35 else 1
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
		s.tertarik = false
	end
	-- boneka tidak boleh saling menembus atau masuk ke batu
	for i, s in daftar do
		if s.jatuh then
			continue
		end
		for k = i + 1, #daftar do
			local q = daftar[k]
			if q.jatuh then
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
	end
end

-- ---------- jurus ----------
function Dunia.letak(self: any, e: any, kini: number): Vector3
	if e.bentuk == "terjang" then
		return self.pemain[e.pemilik] or e.asal
	end
	return Lintas.letak(e.bentuk, e.angka, e.asal, e.arah, kini - e.mulai, self.tinggi)
end

local function kabarLahir(e: any): Kabar
	return { j = "lahir", id = e.id, k = e.hasil.kode, a = e.asal, d = e.arah, t = e.mulai, p = e.pemilik, dari = e.dari, q = e.kawan }
end

function Dunia.pasang(self: any, hasil: any, pemilik: number, asal: Vector3, arah: Vector3, kini: number, dari: { number }?, kawan: number?): any
	self.nomor += 1
	local e = {
		id = self.nomor, hasil = hasil, bentuk = hasil.bentuk, angka = hasil.angka, pemilik = pemilik, kawan = kawan,
		asal = asal, arah = arah, mulai = kini, habis = kini + hasil.angka.lama, dari = dari,
		kena = {} :: { [number]: number }, detakKe = 0, tahan = hasil.angka.tahan, jejakTitik = asal,
	}
	if dari and (e.bentuk == "slash" or e.bentuk == "bola") then
		e.mulai += JEDA_GABUNG
		e.habis += JEDA_GABUNG
	end
	self.jurus[e.id] = e
	table.insert(self.urut, e)
	self:kirim(kabarLahir(e))
	-- terlalu banyak jurus: yang paling lama milik pemain ini padam
	local punya = {}
	for _, x in self.urut do
		if x.pemilik == pemilik and not x.abadi then
			table.insert(punya, x)
		end
	end
	if #punya > ATURAN.MAKS_AKTIF then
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
	local ruas = if e.bentuk == "tembok" then Lintas.ruas("tembok", e.angka, p, e.arah) else { p.X, p.Z, p.X, p.Z, 0 }
	for _, s in self.sasaran do
		if not s.jatuh and Lintas.titikRuas(s.x, s.z, ruas[1], ruas[2], ruas[3], ruas[4]) <= jari + s.r then
			self:kenakan(s, luka, status, kini, e, s.x - p.X, s.z - p.Z)
		end
	end
end

-- Pemain melepas jurus. asal = letak badannya di server, tuju = titik bidik yang sudah diperiksa.
function Dunia.lepas(self: any, hasil: any, pemilik: number, asal: Vector3, tuju: Vector3, hadap: Vector3, kini: number): any
	local a, b = hasil.angka, hasil.bentuk
	local datar = Vector3.new(tuju.X - asal.X, 0, tuju.Z - asal.Z)
	local jauh = datar.Magnitude
	local arah = if jauh > 0.5 then datar / jauh else Vector3.new(hadap.X, 0, hadap.Z).Unit
	if arah ~= arah then
		arah = Vector3.new(0, 0, -1)
	end
	local mulai: Vector3
	if b == "slash" then
		mulai = asal + arah * 2.5
	elseif b == "bola" then
		mulai = asal + arah * 2 + Vector3.new(0, 1, 0)
		local ke = tuju - mulai
		arah = if ke.Magnitude > 3 and ke:Dot(arah) > 0 then ke.Unit else arah
	elseif b == "terjang" then
		mulai = asal
	else
		local dekat = if b == "tornado" then 7 elseif b == "tembok" then math.min(6, a.jarak) else 0
		local d = if b == "tornado" then dekat else math.clamp(jauh, dekat, a.jarak)
		local x, z = asal.X + arah.X * d, asal.Z + arah.Z * d
		mulai = Vector3.new(x, self.tinggi(x, z), z)
	end
	if b == "slash" then
		mulai = Vector3.new(mulai.X, self.tinggi(mulai.X, mulai.Z), mulai.Z)
	end
	local e = self:pasang(hasil, pemilik, mulai, arah, kini)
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
	local ruas
	for _, q in self.urut do
		if q == e or not (Data.TINGGAL[q.bentuk] or Data.TINGGAL[e.bentuk]) or (q.dipakai and q.dipakai[e.id]) then
			continue
		end
		-- setiap pasangan cukup diperiksa dari satu sisi: dari yang lebih baru
		if not q.abadi and q.id > e.id then
			continue
		end
		local hasil = if q.abadi then Racik.temu(e.hasil, q.hasil) else Racik.temu(q.hasil, e.hasil)
		if not hasil then
			continue
		end
		ruas = ruas or Lintas.ruas(e.bentuk, e.angka, p, e.arah)
		local pq = self:letak(q, kini)
		local lain = Lintas.ruas(q.bentuk, q.angka, pq, q.arah)
		if Lintas.jarak(ruas, lain) > ruas[5] + lain[5] then
			continue
		end
		-- letak dan arah ikut jurus yang bentuknya dipakai; kalau bentuknya baru, ikut yang bergerak
		local induk = if e.bentuk == hasil.bentuk then e elseif q.bentuk == hasil.bentuk then q elseif Data.BERGERAK[e.bentuk] then e elseif Data.BERGERAK[q.bentuk] then q else e
		local tempat = if induk == e then p else pq
		local arah = induk.arah
		if hasil.bentuk ~= "bola" then
			arah = Vector3.new(arah.X, 0, arah.Z).Unit
			if hasil.bentuk ~= "terjang" then
				tempat = Vector3.new(tempat.X, self.tinggi(tempat.X, tempat.Z), tempat.Z)
			end
		end
		self:hapus(e)
		if q.abadi then
			-- api unggun tidak ikut habis, tapi satu jurus hanya sekali memakainya
			local baru = self:pasang(hasil, e.pemilik, tempat, arah, kini, { e.id, q.id })
			q.dipakai[baru.id] = true
		else
			self:hapus(q)
			self:pasang(hasil, e.pemilik, tempat, arah, kini, { q.id, e.id }, if q.pemilik ~= e.pemilik then q.pemilik else nil)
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

local function langkahBola(self: any, e: any, p: Vector3, kini: number): boolean
	local a = e.angka
	local pecah = p.Y - a.r * 0.5 <= self.tinggi(p.X, p.Z) or kenaPenghalang(self, p, a.r)
	if not pecah then
		for _, s in self.sasaran do
			local dasar = self.tinggi(s.x, s.z)
			if not s.jatuh and p.Y <= dasar + s.tinggi + a.r and (p.X - s.x) ^ 2 + (p.Z - s.z) ^ 2 <= (a.r + s.r) ^ 2 then
				pecah = true
				break
			end
		end
	end
	if pecah then
		self:ledakan(e, p, a.luka, a.status, a.ledak, kini)
		self:padam(e, kini, "pecah", p)
	end
	return pecah
end

local function sapu(self: any, e: any, p: Vector3, kini: number, ulang: number?)
	local a = e.angka
	local ruas = Lintas.ruas(e.bentuk, a, p, e.arah)
	for _, s in self.sasaran do
		local dulu = e.kena[s.id]
		if s.jatuh or (dulu and (not ulang or kini - dulu < ulang)) then
			continue
		end
		if Lintas.titikRuas(s.x, s.z, ruas[1], ruas[2], ruas[3], ruas[4]) <= ruas[5] + s.r then
			e.kena[s.id] = kini
			self:kenakan(s, a.luka, a.status, kini, e, e.arah.X, e.arah.Z)
		end
	end
end

local function detak(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka
	local d = a.detak
	local umur = kini - e.mulai - (a.tunda or 0)
	while d and e.detakKe < d[3] and umur >= (e.detakKe + 0.5) * d[1] do
		e.detakKe += 1
		for _, s in self.sasaran do
			if not s.jatuh and (s.x - p.X) ^ 2 + (s.z - p.Z) ^ 2 <= (a.r + s.r) ^ 2 then
				self:kenakan(s, d[2], a.status, kini, e, p.X - s.x, p.Z - s.z)
			end
		end
	end
end

local function tarik(self: any, e: any, p: Vector3, dt: number, kini: number)
	local r = e.angka.r
	for _, s in self.sasaran do
		local ax, az = p.X - s.x, p.Z - s.z
		local d = math.sqrt(ax * ax + az * az)
		if s.jatuh or d > r + s.r or d < 0.5 or aktif(s, "Beku", kini) then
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

local function majuJurus(self: any, e: any, dt: number, kini: number)
	local a, b = e.angka, e.bentuk
	if e.abadi then
		return
	end
	if b == "slash" or b == "bola" then
		local n = math.max(1, math.ceil(a.laju * dt / LANGKAH))
		for i = 1, n do
			local t = kini - dt * (1 - i / n)
			if t < e.mulai then
				continue
			end
			local p = self:letak(e, t)
			if temu(self, e, p, kini) then
				return
			end
			if b == "bola" then
				if langkahBola(self, e, p, kini) then
					return
				end
			else
				sapu(self, e, p, kini)
			end
		end
	else
		local p = self:letak(e, kini)
		if temu(self, e, p, kini) then
			return
		end
		if b == "terjang" then
			if e.hasil.kode ~= "api:gerak" and a.luka > 0 then
				sapu(self, e, p, kini)
			end
		elseif b == "tembok" then
			if kini - e.mulai >= 0.25 then
				-- combo cukup sekali, tembok biasa melukai lagi kalau sasarannya masih di situ
				sapu(self, e, p, kini, if #e.hasil.elemen > 1 then nil else 1.5)
			end
		else
			if b == "tornado" then
				tarik(self, e, p, dt, kini)
			elseif a.luka > 0 and not e.muncul and kini - e.mulai >= (a.tunda or 0) then
				e.muncul = true
				self:ledakan(e, p, a.luka, a.status, a.r, kini)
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
		self:padam(e, kini, if a.akhir or b == "bola" then "pecah" else "selesai", p)
	end
end

-- Garis api yang tertinggal di belakang Slash Api
local function majuJejak(self: any, kini: number)
	for _, e in self.urut do
		if e.angka.jejak then
			local p = self:letak(e, kini)
			self.garis = { a = e.asal, b = p, sampai = kini + 3, id = e.id }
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
		if not s.jatuh and not aktif(s, "Terbakar", kini) and Lintas.titikRuas(s.x, s.z, g.a.X, g.a.Z, g.b.X, g.b.Z) < s.r + 1 then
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
		for _, p in self.pemain do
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
		local sebab: string? = if kini >= p.habis or t.Y < self.tinggi(t.X, t.Z) or kenaPenghalang(self, t, 0.5) then "jauh" else nil
		if not sebab and not p.belok then
			for _, e in self.urut do
				local a = e.angka
				local ruas = Lintas.ruas(e.bentuk, a, self:letak(e, kini), e.arah)
				if e.abadi or e.bentuk == "terjang" or e.bentuk == "lantai" or Lintas.titikRuas(t.X, t.Z, ruas[1], ruas[2], ruas[3], ruas[4]) > ruas[5] + 0.6 then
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
					self:kirim({ j = "lukaPemain", p = id, l = PANAH.luka })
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
	for _, e in table.clone(self.urut) do
		if self.jurus[e.id] then
			majuJurus(self, e, dt, kini)
		end
	end
	majuJejak(self, kini)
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
	self.pemain[id] = nil
end

-- Keadaan sekarang untuk pemain yang baru masuk
function Dunia.potret(self: any): { Kabar }
	local k = {}
	for _, s in self.sasaran do
		table.insert(k, { j = "boneka", s = s.id, x = s.x, z = s.z, h = s.darah, jatuh = s.jatuh ~= nil })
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

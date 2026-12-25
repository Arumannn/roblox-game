--!strict
-- Sifat skill dari simbol bertumpuk: menandai, menarik, memasang jerat, menangkis, bersembunyi, dan seterusnya.
-- Sama seperti Sifat: tiap sifat dinyalakan satu angka di Kitab atau Racik. "self" selalu Dunia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Sifat = require(script.Parent.Sifat) :: any

local Ilmu = {}
local V = Vector3.new
local ATAS = V(0, 3, 0)

local function datar(v: Vector3): Vector3
	return V(v.X, 0, v.Z)
end
local function satuan(v: Vector3): Vector3
	local d = datar(v)
	return if d.Magnitude > 1e-3 then d.Unit else V(0, 0, -1)
end
local function letak(s: any): Vector3
	return V(s.x, s.y, s.z)
end
local function lantai(self: any, p: Vector3): Vector3
	return V(p.X, self.tinggi(p.X, p.Z), p.Z)
end

-- apakah titik q ada di dalam kipas dari asal ke arah
local function dalamKipas(asal: Vector3, arah: Vector3, jarak: number, sudut: number, q: Vector3, r: number): boolean
	local ke = datar(q - asal)
	local d = ke.Magnitude
	if d - r > jarak then
		return false
	elseif sudut >= 180 or d < r + 1.5 then
		return true
	end
	return math.deg(math.acos(math.clamp(ke.Unit:Dot(satuan(arah)), -1, 1))) <= sudut + math.deg(math.asin(math.min(1, r / d)))
end

Ilmu.datar, Ilmu.satuan, Ilmu.letakBadan, Ilmu.lantai, Ilmu.dalamKipas = datar, satuan, letak, lantai, dalamKipas

-- ---------- darah, seretan, dan status sendiri ----------
function Ilmu.pulihkan(self: any, s: any, n: number)
	if not s.jatuh and s.darah < s.maks then
		s.darah = math.min(s.maks, s.darah + n)
		self:kirim({ j = "pulih", s = s.id, h = s.darah, n = n })
	end
end

function Ilmu.kawan(self: any, id: number, kerja: (any) -> ())
	for _, s in self.sasaran do
		if s.petarung and not s.jatuh and self:kawan(s.id, id) then
			kerja(s)
		end
	end
end

-- Menyeret badan ke satu titik. Boneka digeser Dunia, petarung digerakkan HP-nya atau badan botnya.
function Ilmu.seret(self: any, s: any, ke: Vector3, laju: number, kini: number)
	local d = datar(ke - letak(s)).Magnitude
	if d < 0.5 or s.jatuh or (s.teguh and kini < s.teguh.sampai) then
		return
	end
	local q = self.medan.batasi(ke, 2)
	s.seretNomor = (s.seretNomor or 0) + 1
	s.seretKe = { x = q.X, z = q.Z, laju = laju, sampai = kini + d / laju, nomor = s.seretNomor }
	if s.petarung then
		self:kirim({ j = "seret", s = s.id, a = q, l = laju })
	end
end

-- ---------- tanda di badan lawan ----------
function Ilmu.tandai(self: any, e: any, s: any, kini: number)
	local t = e.angka.tanda
	s.tanda = s.tanda or {}
	s.tanda[t[1]] = { oleh = e.pemilik, sampai = kini + t[2], sisa = t[3] or 1 }
	self:kirim({ j = "tanda", s = s.id, n = t[1], u = kini + t[2], p = e.pemilik })
end
function Ilmu.tanda(s: any, jenis: string, kini: number): any?
	local t = s.tanda and s.tanda[jenis]
	return if t and kini < t.sampai and t.sisa > 0 then t else nil
end
function Ilmu.pakaiTanda(self: any, s: any, jenis: string)
	local t = s.tanda[jenis]
	t.sisa -= 1
	if t.sisa <= 0 then
		s.tanda[jenis] = nil
	end
	self:kirim({ j = "tanda", s = s.id, n = jenis, u = if t.sisa > 0 then t.sampai else 0, p = t.oleh })
end

-- Dipanggil sebelum luka dihitung. Mengembalikan luka yang baru.
function Ilmu.kena(self: any, s: any, e: any, luka: number, kini: number): number
	local a = e.angka
	if a.tanda then
		Ilmu.tandai(self, e, s, kini)
		return luka
	end
	if a.banting and s.petarung and s.y - self.tinggi(s.x, s.z) > 2.4 then
		-- yang sedang di udara dibanting
		luka *= a.banting
		self:beriStatus(s, { { "Berat", 1 } }, kini)
		self:kirim({ j = "kena", s = s.id, l = 0, h = s.darah, st = { "Berat" }, x = 0, z = 0, d = 1 })
	end
	local cap = luka > 0 and Ilmu.tanda(s, "cap", kini)
	if cap and cap.oleh == e.pemilik then
		Ilmu.pakaiTanda(self, s, "cap")
		self:nanti(kini + 0.1, function(t: number)
			self:pasang(Racik.anak("cap", { "api" }), cap.oleh, lantai(self, letak(s)), V(0, 0, -1), t)
		end)
	end
	return luka
end

-- ---------- melepas ----------
-- Titik bidik dan letak awal yang diubah sifatnya. Hasil: opsi untuk pasang, atau nil, "batal" kalau jurusnya sudah diganti.
function Ilmu.awal(self: any, hasil: any, id: number, asal: Vector3, tuju: Vector3, arah: Vector3, kini: number): (any?, string?)
	local a = hasil.angka
	if a.pulangKe then
		-- runenya masih menyala: gambar lagi berarti kembali ke sana
		for _, q in self.urut do
			if q.pemilik == id and q.hasil.kode == hasil.kode then
				local ke = q.asal + ATAS
				local d = (ke - asal).Magnitude
				self:padam(q, kini, "pulang", q.asal)
				self:pasang(Racik.anak(a.pulangKe, { "petir" }), id, asal, satuan(ke - asal), kini, nil, nil, { ke = ke, n = { lama = math.clamp(d / 260, 0.1, 0.4) } })
				self:beriGratis(id, nil, 0)
				return nil, "batal"
			end
		end
		self:beriGratis(id, hasil.kode, kini + a.lama)
	elseif a.gaya == "busur" then
		local pilih, dekat = nil, 16
		for _, s in self.sasaran do
			if self:musuh({ pemilik = id }, s) then
				local d = datar(letak(s) - tuju).Magnitude
				if d < dekat and datar(letak(s) - asal).Magnitude < a.jarak + 8 then
					pilih, dekat = s, d
				end
			end
		end
		local ke = if pilih then letak(pilih) + satuan(letak(pilih) - asal) * (pilih.r + 5) else asal + arah * 24
		ke = self.medan.batasi(ke, 3)
		return { ke = V(ke.X, self.tinggi(ke.X, ke.Z) + 3, ke.Z), n = { lama = math.clamp((ke - asal).Magnitude / a.laju, 0.3, 0.7) } }
	elseif a.tali then
		local pilih, dekat = nil, math.huge
		for _, q in self.urut do
			if q.pemilik == id and Racik.berdiri(q.hasil) and not q.abadi then
				local d = datar(self:letak(q, kini) - tuju).Magnitude
				if d < dekat and datar(q.asal - asal).Magnitude < a.jarak then
					pilih, dekat = q, d
				end
			end
		end
		local ke = if pilih then self:letak(pilih, kini) else asal + arah * 26
		if pilih then
			ke -= satuan(ke - asal) * math.min((pilih.angka.r or 2) + 2, datar(ke - asal).Magnitude * 0.5)
		end
		ke = self.medan.batasi(ke, 3)
		return { ke = V(ke.X, self.tinggi(ke.X, ke.Z) + 3, ke.Z), n = { lama = math.clamp((ke - asal).Magnitude / a.laju, 0.12, 0.6) } }
	end
	return nil
end

-- Petir yang dilepas saat ada lawan bertanda: bidikannya pindah ke lawan itu
function Ilmu.bidikan(self: any, hasil: any, id: number, tuju: Vector3, kini: number): Vector3
	if table.find(hasil.elemen, "petir") and not hasil.angka.tanda then
		for _, s in self.sasaran do
			local t = not s.jatuh and Ilmu.tanda(s, "petir", kini)
			if t and t.oleh == id then
				Ilmu.pakaiTanda(self, s, "petir")
				return Sifat.tengah(s)
			end
		end
	end
	return tuju
end

-- Sesudah jurusnya terpasang
function Ilmu.lahir(self: any, e: any, diri: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka
	if a.bagi then
		Ilmu.kawan(self, e.pemilik, function(s: any)
			Ilmu.pulihkan(self, s, a.bagi)
		end)
	end
	if diri and a.peti then
		diri.lolos = kini + a.peti
		self:bantu(diri, { "Diam", a.peti }, kini)
	end
	if diri and a.menghilang then
		self:kirim({ j = "hilang", s = e.pemilik, u = kini + a.menghilang })
	end
	if a.geser then
		for _, q in table.clone(self.urut) do
			if Racik.berdiri(q.hasil) and not q.abadi and q.bentuk ~= "jalur" and dalamKipas(asal, e.arah, a.jarak, a.sudut, q.asal, q.angka.r or 3) then
				local p = self.medan.batasi(self:letak(q, kini) + satuan(e.arah) * a.geser, 3)
				q.asal, q.mulaiGeser = lantai(self, p), kini
				if q.angka.laju > 0 then
					q.asal -= q.arah * (q.angka.laju * (kini - q.mulai))
				end
				self:kirim({ j = "geser", id = q.id, a = q.asal })
			end
		end
		-- peluru yang tadi dihirup keluar lagi
		local simpan = self.hirupan[e.pemilik]
		self.hirupan[e.pemilik] = nil
		for i, hasil in simpan or {} do
			local w = (i - (#simpan + 1) / 2) * 0.2
			local d = satuan(e.arah)
			local arah = V(d.X * math.cos(w) - d.Z * math.sin(w), 0, d.X * math.sin(w) + d.Z * math.cos(w))
			local dari = asal + arah * 3 + V(0, 1, 0)
			if hasil.angka.berat then
				arah = Lintas.lempar(dari, tuju, hasil.angka.laju, hasil.angka.berat)
			end
			self:pasang(hasil, e.pemilik, dari, arah, kini).dilewat = true
		end
	end
	if a.panggil then
		Ilmu.panggil(self, e, asal, tuju, kini)
	end
	if a.buru then
		for i = 1, a.buru[1] - 1 do
			self:nanti(kini + i * a.buru[2], function(t: number)
				local s = Sifat.terdekat(self, e, e.buruan or e.asal, 34)
				local p = if s then letak(s) else e.asal
				e.buruan = p
				self:pasang(Racik.anak(a.buru[3], e.hasil.elemen), e.pemilik, lantai(self, self.medan.batasi(p, 2)), e.arah, t)
			end)
		end
	end
	if a.pukul then
		for i, q in a.pukul do
			self:nanti(kini + q[1], function(t: number)
				if not self.jurus[e.id] then
					return
				end
				self:kirim({ j = "ketuk", id = e.id, n = i })
				for _, s in self.sasaran do
					if self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < q[2] + s.r and s.y - e.asal.Y < 5 then
						self:kenakan(s, q[3], if i == #a.pukul then a.status else { a.status[1] }, t, e, s.x - e.asal.X, s.z - e.asal.Z)
					end
				end
			end)
		end
	end
end

-- Semua batu milik sendiri melesat pulang. Tanpa batu, satu batu dipanggil dari belakang lawan.
function Ilmu.panggil(self: any, e: any, asal: Vector3, tuju: Vector3, kini: number)
	local bersamaKena = {}
	local function lepas(dari: Vector3, lebar: number)
		local ke = asal + V(0, 0.5, 0) - dari
		local anak = Racik.anak(e.angka.panggil, e.hasil.elemen)
		local b = self:pasang(anak, e.pemilik, dari, ke.Unit, kini, nil, nil, { n = { lama = ke.Magnitude / anak.angka.laju, r = lebar } })
		b.kena, b.dilewat = bersamaKena, true
	end
	local ada = false
	for _, q in table.clone(self.urut) do
		if q.pemilik == e.pemilik and Racik.berdiri(q.hasil) and q.hasil.elemen[1] == "tanah" and datar(q.asal - asal).Magnitude > 6 then
			ada = true
			self:padam(q, kini, "panggil", q.asal)
			lepas(q.asal + V(0, 3, 0), 3)
		end
	end
	if not ada then
		local p = self.medan.batasi(tuju + satuan(tuju - asal) * 16, 3)
		lepas(lantai(self, p) + V(0, 3, 0), 2.2)
	end
end

-- ---------- tiap langkah ----------
-- mengubah laju peluru di tengah jalan
local function lajukan(self: any, e: any, p: Vector3, laju: number, kini: number)
	local b = table.clone(e.angka)
	local k = b.laju / laju
	b.laju = laju
	e.habis = kini + math.max(0, e.habis - kini) * k
	e.angka, e.asal, e.mulai = b, p, kini
	self:kirim({ j = "belok", id = e.id, a = p, d = e.arah, t = kini, l = laju })
end

-- Ruang Hampa dan sejenisnya: peluru lawan nyaris berhenti selama di dalamnya
function Ilmu.hampa(self: any, e: any, p: Vector3, kini: number)
	local di = nil
	for _, q in self.urut do
		local a = q.angka
		if a.hampa and not self:kawan(q.pemilik, e.pemilik) and kini > q.mulai + a.tunda and datar(p - q.asal).Magnitude < a.r and p.Y - q.asal.Y < a.tinggi then
			di = q
			break
		end
	end
	if di and not e.lajuAsli then
		e.lajuAsli = e.angka.laju
		lajukan(self, e, p, e.angka.laju * di.angka.hampa, kini)
	elseif not di and e.lajuAsli then
		local laju = e.lajuAsli
		e.lajuAsli = nil
		lajukan(self, e, p, laju, kini)
	end
end

-- peluru lawan di sekitar satu titik
local function peluru(self: any, e: any, kini: number, kerja: (any, Vector3) -> ())
	for _, q in table.clone(self.urut) do
		if q.bentuk == "bola" and not self:kawan(q.pemilik, e.pemilik) and kini >= q.mulai then
			kerja(q, (self:letak(q, kini)))
		end
	end
end

local function semprot(self: any, e: any, kini: number)
	local a = e.angka
	e.asal = (self.pemain[e.pemilik] or e.asal)
	local d = a.detak
	while d and e.detakKe < d[3] and kini - e.mulai >= (e.detakKe + 0.6) * d[1] do
		e.detakKe += 1
		for _, s in self.sasaran do
			if self:musuh(e, s) and dalamKipas(e.asal, e.arah, a.jarak, a.sudut, letak(s), s.r) and math.abs(s.y + 3 - e.asal.Y) < a.tinggi then
				self:kenakan(s, d[2], a.status, kini, e, s.x - e.asal.X, s.z - e.asal.Z)
			end
		end
	end
	if a.hirup then
		peluru(self, e, kini, function(q: any, p: Vector3)
			local simpan = self.hirupan[e.pemilik] or {}
			if #simpan < a.hirup and dalamKipas(e.asal, e.arah, a.jarak, a.sudut, p, 2) then
				table.insert(simpan, q.hasil)
				self.hirupan[e.pemilik] = simpan
				self:padam(q, kini, "hirup", p)
				self:kirim({ j = "hirup", id = e.id, n = #simpan, a = p })
			end
		end)
		for _, s in self.sasaran do
			if self:musuh(e, s) and kini - (s.hirupLalu or -9) > 0.3 and dalamKipas(e.asal, e.arah, a.jarak, a.sudut, letak(s), s.r) then
				s.hirupLalu = kini
				local ke = datar(letak(s) - e.asal)
				if ke.Magnitude > 9 then
					Ilmu.seret(self, s, letak(s) - ke.Unit * 4, 14, kini)
				end
			end
		end
	end
end

-- Tepat waktu, peluru lawan berbalik ke pemiliknya
local function tangkis(self: any, e: any, kini: number)
	local badan = self.pemain[e.pemilik] or e.asal
	peluru(self, e, kini, function(q: any, p: Vector3)
		if (p - badan).Magnitude < e.angka.tangkis then
			self:padam(q, kini, "telan", p)
			local ke = (self.pemain[q.pemilik] or p - q.arah * 20) - p
			local arah = if q.angka.berat then Lintas.lempar(p, p + ke, q.angka.laju, q.angka.berat) else ke.Unit
			self:pasang(q.hasil, e.pemilik, p, arah, kini).dilewat = true
			self:kirim({ j = "cermin", id = e.id, a = p, w = "tangkis" })
		end
	end)
end

local function setapak(self: any, e: any, kini: number)
	local a = e.angka
	local j = a.setapak
	e.titik = e.titik or {}
	local p = self.pemain[e.pemilik]
	local akhir = e.titik[#e.titik]
	if p and kini - e.mulai < j.lari and (not akhir or datar(p - akhir.p).Magnitude > 1.8) then
		table.insert(e.titik, { p = lantai(self, p), t = kini })
		e.asal = lantai(self, p)
	end
	while e.titik[1] and kini - e.titik[1].t > j.umur do
		table.remove(e.titik, 1)
	end
	if kini - e.mulai >= (e.detakKe + 1) * a.detak[1] then
		e.detakKe += 1
		for _, s in self.sasaran do
			if self:musuh(e, s) and (s.setapak or 0) < 99 then
				for _, q in e.titik do
					if datar(letak(s) - q.p).Magnitude < a.r + s.r and s.y - q.p.Y < 3 then
						self:kenakan(s, a.detak[2], a.status, kini, e, 0, 0)
						break
					end
				end
			end
		end
	end
end

local function jerat(self: any, e: any, kini: number)
	local a = e.angka
	local j = a.jerat
	if kini - e.mulai < a.tunda + 0.15 then
		return
	end
	e.jerat = e.jerat or table.create(j.banyak, true)
	for i = 1, j.banyak do
		if not e.jerat[i] then
			continue
		end
		local p = lantai(self, e.asal + Lintas.jerat(j, i))
		for _, s in self.sasaran do
			if self:musuh(e, s) and datar(letak(s) - p).Magnitude < j.jari * 0.8 + s.r and s.y - p.Y < (if j.sebar > 0 then 4 else 9) then
				e.jerat[i] = false
				self:kirim({ j = "jerat", id = e.id, n = i, a = p })
				self:nanti(kini + j.tunda, function(t: number)
					for _, x in self.sasaran do
						if self:musuh(e, x) and datar(letak(x) - p).Magnitude < j.jari * 1.15 + x.r and x.y - p.Y < 9 then
							self:kenakan(x, j.luka, a.status, t, e, x.x - p.X, x.z - p.Z)
						end
					end
				end)
				break
			end
		end
	end
	if not table.find(e.jerat, true) then
		e.habis = math.min(e.habis, kini + j.tunda + 0.1)
	end
end

local function turet(self: any, e: any, kini: number)
	local t = e.angka.turet
	local n = e.turetKe or 0
	if n < t[4] and kini - e.mulai >= e.angka.tunda + 0.4 + n * t[1] then
		local dari = e.asal + V(0, e.angka.tinggi * 0.72, 0)
		local s = Sifat.terdekat(self, e, e.asal, t[2])
		if s then
			e.turetKe = n + 1
			local ke = Sifat.tengah(s) - dari
			self:pasang(Racik.anak(t[3], e.hasil.elemen), e.pemilik, dari + ke.Unit * 2, ke.Unit, kini)
			self:kirim({ j = "ketuk", id = e.id, n = n + 1 })
		end
	end
end

-- Balok Luncur: yang tersentuh terdorong di mukanya sampai menabrak sesuatu
local function bawa(self: any, e: any, p: Vector3, kini: number)
	e.bawa = e.bawa or {}
	for _, s in self.sasaran do
		if e.kena[s.id] and self:musuh(e, s) and (e.bawa[s.id] or datar(letak(s) - p).Magnitude < 9) then
			e.bawa[s.id] = true
			if s.petarung then
				if kini - (s.bawaLalu or -9) > 0.12 then
					s.bawaLalu = kini
					Ilmu.seret(self, s, p + satuan(e.arah) * 9, e.angka.laju + 8, kini)
				end
			else
				local d = satuan(e.arah) * (s.r + 2.6)
				s.x, s.z, s.tertarik, s.terakhir = p.X + d.X, p.Z + d.Z, true, kini
			end
		end
	end
end

local function tebas(self: any, e: any, kini: number)
	local a = e.angka
	local t = a.tebas
	local n = e.tebasKe or 0
	if n >= t[1] or kini - e.mulai < 0.12 + n * t[2] then
		return
	end
	n += 1
	e.tebasKe = n
	local p = self.pemain[e.pemilik] or e.asal
	local arah = satuan((self.tuju[e.pemilik] or p + e.arah * 9) - p)
	e.arah = arah
	self:kirim({ j = "ketuk", id = e.id, n = n, a = p, d = arah })
	local status = if a.gilir then a.gilir[n] else a.status
	e.kena = {}
	for _, s in self.sasaran do
		if self:musuh(e, s) and dalamKipas(p, arah, t[3], t[4], letak(s), s.r) and math.abs(s.y + 3 - p.Y) < (a.tinggi or 8) then
			e.kena[s.id] = kini
			self:kenakan(s, a.luka, status, kini, e, s.x - p.X, s.z - p.Z)
			if a.susulan and n == t[1] then
				self:nanti(kini + 0.32, function(k: number)
					self:kenakan(s, a.susulan, { { "Tersetrum", 0.5 } }, k, e, 0, 0)
					Sifat.kilat(self, e, { V(s.x, s.y + 40, s.z), Sifat.tengah(s) }, "langit")
				end)
			end
		end
	end
	if a.loncat and next(e.kena) then
		for _, s in self.sasaran do
			if e.kena[s.id] then
				Sifat.loncat(self, e, Sifat.tengah(s), kini)
				break
			end
		end
	end
	if a.lubang then
		self:pasang(Racik.anak(a.lubang, e.hasil.elemen), e.pemilik, lantai(self, self.medan.batasi(p + arah * (t[3] * 0.62), 2)), arah, kini)
	end
end

-- Dua tugu yang melempar lawan bolak-balik
local function kutub(self: any, e: any, kini: number)
	local k = e.angka.kutub
	local n = e.kutubKe or 0
	if n >= k[5] or kini - e.mulai < e.angka.tunda + 0.25 + n * k[3] then
		return
	end
	n += 1
	e.kutubKe = n
	local sisi = Lintas.kanan(e.arah) * (k[1] * (if n % 2 == 1 then 1 else -1))
	self:kirim({ j = "ketuk", id = e.id, n = n })
	for _, s in self.sasaran do
		if self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < k[2] + s.r then
			self:kenakan(s, k[4], e.angka.status, kini, e, sisi.X, sisi.Z)
			Ilmu.seret(self, s, e.asal + sisi * 0.82, 44, kini)
		end
	end
end

-- Badai Besi: peluru lawan di dekat badan terhisap jadi bilah tambahan
local function serap(self: any, e: any, kini: number)
	local badan = self.pemain[e.pemilik] or e.asal
	peluru(self, e, kini, function(q: any, p: Vector3)
		if (p - badan).Magnitude < e.angka.serap then
			self:padam(q, kini, "telan", p)
			if (e.serapan or 0) < 4 then
				e.serapan = (e.serapan or 0) + 1
				self:kirim({ j = "cermin", id = e.id, a = p, w = "serap" })
				self:nanti(kini + 0.5, function(t: number)
					local s = Sifat.terdekat(self, e, badan, 80)
					local dari = (self.pemain[e.pemilik] or badan) + V(0, 4, 0)
					if s then
						self:pasang(Racik.anak("bilah", e.hasil.elemen), e.pemilik, dari, (Sifat.tengah(s) - dari).Unit, t).dilewat = true
					end
				end)
			end
		end
	end)
end

local LANGKAH: { [string]: (any, any, number) -> () } = { semprot = semprot, tangkis = tangkis, setapak = setapak, jerat = jerat, turet = turet, tebas = tebas, kutub = kutub, serap = serap }
local URUT = { "semprot", "tangkis", "setapak", "jerat", "turet", "tebas", "kutub", "serap" }

-- bab berikutnya menambahkan sifatnya sendiri
function Ilmu.tambahLangkah(nama: string, kerja: (any, any, number) -> ())
	LANGKAH[nama] = kerja
	table.insert(URUT, nama)
end

function Ilmu.langkah(self: any, e: any, kini: number)
	for _, nama in URUT do
		if e.angka[nama] then
			LANGKAH[nama](self, e, kini)
			if not self.jurus[e.id] then
				return
			end
		end
	end
end
Ilmu.bawa = bawa

-- Peluru dan gelombang yang selesai di titik p
function Ilmu.selesai(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka
	if a.bawa then
		for _, s in self.sasaran do
			if e.bawa and e.bawa[s.id] and self:musuh(e, s) then
				self:kenakan(s, a.bawa, { { "Terpental", 0.3 } }, kini, e, e.arah.X, e.arah.Z)
			end
		end
	end
	Sifat.tinggalkan(self, e, a.tinggal2, p, kini)
end

-- Yang berlaku terus pada badan: seretan dan tali yang ikut pemiliknya
function Ilmu.badan(self: any, dt: number, kini: number)
	for _, s in self.sasaran do
		local t = s.seretKe
		if t and not s.petarung then
			local dx, dz = t.x - s.x, t.z - s.z
			local d = math.sqrt(dx * dx + dz * dz)
			local l = t.laju * dt
			if d <= l or kini > t.sampai + 0.1 or s.jatuh then
				s.seretKe = nil
			else
				s.x += dx / d * l
				s.z += dz / d * l
				s.tertarik, s.terakhir = true, kini
			end
		end
		local i = s.ikatOleh
		if i then
			local p = self.pemain[i.id]
			local st = s.status.Terikat
			if not p or not st or st.sampai <= kini or s.jatuh then
				s.ikatOleh = nil
			elseif kini - i.lalu > 0.2 then
				i.lalu = kini
				s.ikat = { p.X, p.Z, i.r }
				if s.petarung then
					self:kirim({ j = "ikat", s = s.id, i = s.ikat })
				end
			end
		end
	end
end

-- Kait dan rantai yang baru mengenai seseorang
function Ilmu.terkait(self: any, e: any, s: any, kini: number)
	local a = e.angka
	local badan = self.pemain[e.pemilik] or e.asal
	if a.kait then
		local dari = letak(s)
		local ke = badan + satuan(dari - badan) * a.kait.sisa
		-- lebih sakit kalau terseret lewat api milik sendiri
		for _, q in self.urut do
			if Racik.berdiri(q.hasil) and q.hasil.elemen[1] == "api" and (q.abadi or self:kawan(q.pemilik, e.pemilik)) then
				local r = Lintas.ruas(q.bentuk, q.angka, self:letak(q, kini), q.arah)
				if Lintas.jarak({ dari.X, dari.Z, ke.X, ke.Z, 1 }, r) < r[5] + s.r then
					self:nanti(kini + 0.25, function(t: number)
						self:kenakan(s, a.kait.api, { { "Terbakar", 4, 1 } }, t, e, 0, 0)
					end)
					break
				end
			end
		end
		Ilmu.seret(self, s, ke, a.kait.laju, kini)
	elseif a.ikatPemilik then
		s.ikatOleh = { id = e.pemilik, r = a.ikatPemilik, lalu = kini }
	end
end

return Ilmu

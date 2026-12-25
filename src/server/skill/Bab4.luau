--!strict
-- Sifat skill bab 4: memulihkan, melompat, menyambung, gelang berlapis, hantaman dari langit, dan penjaga yang bergerak sendiri.
-- Tiap sifat dinyalakan satu angka di Kitab. "self" selalu Dunia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Sifat = require(script.Parent.Sifat) :: any
local Ilmu = require(script.Parent.Ilmu) :: any
local Bab3 = require(script.Parent.Bab3) :: any

local Bab4 = {}
local V = Vector3.new
local datar, satuan, letak, lantai = Ilmu.datar, Ilmu.satuan, Ilmu.letakBadan, Ilmu.lantai
local menempel = Bab3.menempel
local PEREDA = { "Terbakar", "Lambat", "Basah", "Tersetrum", "Licin" }
local TEMBAKAN = { bola = true, slash = true, rantai = true, kipas = true, gelombang = true }

-- benda berdiri milik pemain ini yang punya sifat itu
local function milik(self: any, id: number, sifat: string): any?
	for _, q in self.urut do
		if q.pemilik == id and q.angka[sifat] and not q.selesai then
			return q
		end
	end
	return nil
end

-- Jurus yang berjalan sendiri berganti arah di titik p. HP menghitung lanjutannya dengan rumus yang sama.
local function arahkan(self: any, e: any, p: Vector3, arah: Vector3, kini: number)
	e.arah = arah
	e.asal = p - arah * (e.angka.laju * (kini - e.mulai))
	self:kirim({ j = "belok", id = e.id, a = p, d = arah, t = kini })
end

-- melempar badan sendiri ke atas, tanpa jeda yang melindungi dari lemparan lawan
local function loncat(self: any, s: any, laju: number)
	s.lompat, s.lemparan = laju, (s.lemparan or 0) + 1
	self:kirim({ j = "kena", s = s.id, l = 0, h = s.darah, st = {}, x = 0, z = 0, y = laju })
end

-- ---------- melepas ----------
-- Cincin Tembok memilih titik di antara pemiliknya dan satu lawan, supaya keduanya di dalam
function Bab4.bidikan(self: any, hasil: any, id: number, asal: Vector3, tuju: Vector3): Vector3
	local jauh = hasil.angka.berdua
	if jauh then
		local s = Sifat.terdekat(self, { pemilik = id }, tuju, 12)
		if s and datar(letak(s) - asal).Magnitude < jauh then
			return asal + (letak(s) - asal) / 2
		end
	end
	return tuju
end

function Bab4.awal(self: any, hasil: any, id: number, asal: Vector3, tuju: Vector3, arah: Vector3, kini: number): (any?, string?)
	local a = hasil.angka
	if a.gaya == "lontar" then
		local jauh = math.clamp(datar(tuju - asal).Magnitude, 12, a.jarak)
		local ke = self.medan.batasi(asal + arah * jauh, 3)
		return { ke = V(ke.X, self.tinggi(ke.X, ke.Z) + 3, ke.Z), n = { lama = math.clamp(datar(ke - asal).Magnitude / a.laju, 0.75, a.lama) } }
	elseif a.awan then
		local e = menempel(self, id, "awan")
		if e then
			-- satu awan dipakai: melompat lagi, juga di udara
			if kini - (e.pakaiLalu or e.mulai) > 0.2 then
				local s = self:cari(id)
				e.pakai, e.pakaiLalu = (e.pakai or 0) + 1, kini
				if s then
					loncat(self, s, a.awan[2])
				end
				self:kirim({ j = "ketuk", id = e.id, n = e.pakai, a = asal - V(0, 3, 0) })
				if e.pakai >= a.awan[1] then
					self:beriGratis(id, nil, 0)
					self:padam(e, kini, "lepas")
				end
			end
			return nil, "batal"
		end
		self:beriGratis(id, hasil.kode, kini + a.lama)
	elseif a.matahari then
		local e = milik(self, id, "matahari")
		if e then
			-- dijatuhkan sekarang: makin lama ditahan di langit makin sakit
			local umur = kini - e.mulai
			if umur > 0.3 and umur < e.angka.tunda - 0.25 then
				local u = umur / a.tunda
				e.angka = table.clone(e.angka)
				e.angka.luka = a.matahari + (a.luka - a.matahari) * u
				e.angka.tunda = umur + 0.25
				e.habis = kini + 1
				self:kirim({ j = "ketuk", id = e.id, n = 1, a = e.asal })
				self:beriGratis(id, nil, 0)
			end
			return nil, "batal"
		end
		self:beriGratis(id, hasil.kode, kini + a.tunda - 0.25)
	end
	return nil
end

-- teman satu tim yang paling dekat dengan titik ini; tumbang = cari yang sedang tumbang
local function temanDekat(self: any, id: number, p: Vector3, jari: number, tumbang: boolean): any?
	local pilih, dekat = nil, jari
	for _, s in self.sasaran do
		if s.petarung and s.id ~= id and self:kawan(s.id, id) and (s.jatuh ~= nil) == tumbang then
			local d = datar(letak(s) - p).Magnitude
			if d < dekat then
				pilih, dekat = s, d
			end
		end
	end
	return pilih
end

-- Api merambat di tanah ke benda sendiri yang paling dekat dengan bidikan, lalu meledakkannya
local function sumbu(self: any, e: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka.sumbu
	local pilih, dekat = nil, math.huge
	for _, q in self.urut do
		if q ~= e and q.pemilik == e.pemilik and Racik.berdiri(q.hasil) and not q.abadi and datar(self:letak(q, kini) - asal).Magnitude < e.angka.jarak then
			local d = datar(self:letak(q, kini) - tuju).Magnitude
			if d < dekat then
				pilih, dekat = q, d
			end
		end
	end
	local dari = lantai(self, asal)
	local ke = lantai(self, if pilih then self:letak(pilih, kini) else self.medan.batasi(asal + e.arah * a.tanpa, 3))
	local sampai = kini + math.max(0.25, datar(ke - dari).Magnitude / a.laju)
	e.habis = sampai + 0.05
	self:kirim({ j = "titik", id = e.id, h = { dari, ke }, t = sampai })
	self:nanti(sampai, function(t: number)
		local p = ke
		if pilih and self.jurus[pilih.id] then
			p = lantai(self, self:letak(pilih, t))
			self:padam(pilih, t, "sumbu", p)
		end
		self:pasang(Racik.anak(a.anak, e.hasil.elemen), e.pemilik, p, e.arah, t)
	end)
end

-- Menarik teman ke sisi sendiri, mengemudikan tornado sendiri, atau menyentak lawan mendekat
local function taliAngin(self: any, e: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka.taliAngin
	local depan = asal + satuan(e.arah) * a.sisa
	local teman = temanDekat(self, e.pemilik, tuju, 14, false)
	local putaran = nil
	for _, q in self.urut do
		if q.pemilik == e.pemilik and q.bentuk == "tornado" then
			putaran = q
		end
	end
	if not teman and not putaran then
		teman = temanDekat(self, e.pemilik, asal, e.angka.jarak, false)
	end
	if teman then
		Ilmu.seret(self, teman, depan, a.laju, kini)
		e.habis = kini + 0.9
		self:kirim({ j = "titik", id = e.id, h = {}, t = e.habis, s = teman.id })
	elseif putaran then
		e.kemudi, e.habis = putaran, math.min(e.habis, putaran.habis)
		self:kirim({ j = "titik", id = e.id, h = {}, t = e.habis, e = putaran.id })
	else
		local s = Sifat.terdekat(self, e, tuju, 12)
		e.habis = kini + 0.9
		if s and datar(letak(s) - asal).Magnitude < e.angka.jarak then
			self:kenakan(s, 0, e.angka.status, kini, e, 0, 0)
			local d = letak(s) - asal
			Ilmu.seret(self, s, asal + satuan(d) * math.max(a.sisa, datar(d).Magnitude - 18), a.laju, kini)
			self:kirim({ j = "titik", id = e.id, h = {}, t = e.habis, s = s.id })
		end
	end
end

function Bab4.lahir(self: any, e: any, diri: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka
	if a.melesat and diri then
		self:bantu(diri, { "Melesat", a.melesat }, kini)
	end
	if a.segarkan then
		Ilmu.kawan(self, e.pemilik, function(s: any)
			if datar(letak(s) - asal).Magnitude < a.segarkan.jari then
				Bab3.bersihkan(self, s, PEREDA)
				Ilmu.pulihkan(self, s, a.segarkan.n)
			end
		end)
	end
	if a.kejut and diri then
		local s = if self.kejut[e.pemilik] then nil else temanDekat(self, e.pemilik, asal, a.kejut.jari, true)
		if s then
			self.kejut[e.pemilik] = true
			self:kirim({ j = "titik", id = e.id, h = {}, t = kini + 0.35, s = s.id })
			self:nanti(kini + 0.35, function(t: number)
				if s.jatuh then
					self:segar(s)
					s.darah = a.kejut.darah
					self:kirim({ j = "pulih", s = s.id, h = s.darah, n = s.darah })
				end
			end)
		else
			Ilmu.pulihkan(self, diri, a.kejut.diri)
			self:bantu(diri, { "Gesit", 2 }, kini)
		end
	end
	if a.sumbu then
		sumbu(self, e, asal, tuju, kini)
	end
	if a.taliAngin then
		taliAngin(self, e, asal, tuju, kini)
	end
	-- Penjaga Es meniru tembakan pemiliknya
	if TEMBAKAN[e.bentuk] and #e.hasil.elemen == 1 then
		local q = milik(self, e.pemilik, "tiru")
		if q and kini - q.mulai > q.angka.tunda and (q.pakai or 0) < q.angka.tiru[1] then
			q.pakai = (q.pakai or 0) + 1
			local n = q.pakai
			self:kirim({ j = "ketuk", id = q.id, n = n, a = tuju })
			self:nanti(kini + 0.4, function(t: number)
				if not self.jurus[q.id] then
					return
				end
				local h = e.hasil
				local dari = q.asal + V(0, if h.bentuk == "slash" or h.bentuk == "gelombang" then 0 else 4.5, 0)
				local ke = tuju - dari
				local arah = if h.angka.berat then Lintas.lempar(dari, tuju - V(0, 2, 0), h.angka.laju, h.angka.berat) elseif h.bentuk == "bola" or h.bentuk == "rantai" then ke.Unit else satuan(ke)
				local b = self:pasang(h, e.pemilik, dari + satuan(ke) * 2.5, arah, t, nil, nil, { n = { luka = h.angka.luka * q.angka.tiru[2] } })
				q.dipakai = q.dipakai or {}
				q.dipakai[b.id] = true -- keluar dari patungnya, bukan bergabung dengannya
			end)
		end
	end
end

-- ---------- luka yang baru saja masuk ----------
-- Elang Angin menukik ke lawan yang baru dikenai pemiliknya
function Bab4.kena(self: any, s: any, e: any, kini: number)
	local q = menempel(self, e.pemilik, "elang")
	if not q or q == e or s.jatuh or (q.pakai or 0) >= q.angka.elang[1] or kini - (q.pakaiLalu or -9) < 0.9 then
		return
	end
	local a = q.angka.elang
	q.pakai, q.pakaiLalu = (q.pakai or 0) + 1, kini
	self:kirim({ j = "ketuk", id = q.id, n = q.pakai, a = Sifat.tengah(s) })
	self:nanti(kini + a[3], function(t: number)
		if self:musuh(q, s) then
			self:kenakan(s, a[2], q.angka.status, t, q, q.arah.X, q.arah.Z)
		end
		if q.pakai >= a[1] then
			q.habis = math.min(q.habis, t + 0.5)
		end
	end)
end

-- ---------- tiap langkah ----------
local function hangat(self: any, e: any, kini: number)
	local a = e.angka.hangat
	if kini - e.mulai < e.angka.tunda + (e.detakKe + 1) * a.tiap then
		return
	end
	e.detakKe += 1
	Ilmu.kawan(self, e.pemilik, function(s: any)
		if datar(letak(s) - e.asal).Magnitude < a.jari and math.abs(s.y - e.asal.Y) < 9 then
			Ilmu.pulihkan(self, s, a.n)
		end
	end)
end

-- Tiga butir embun: siapa pun yang menyentuhnya pulih, lawan juga
local function embun(self: any, e: any, kini: number)
	local a = e.angka.embun
	if kini - e.mulai < e.angka.tunda + 0.2 then
		return
	end
	e.butir = e.butir or table.create(a.banyak, true)
	for i = 1, a.banyak do
		local p = lantai(self, e.asal + Lintas.jerat(a, i))
		for _, s in if e.butir[i] then self.sasaran else {} do
			if s.petarung and not s.jatuh and datar(letak(s) - p).Magnitude < a.jari + s.r and math.abs(s.y - p.Y) < 5 then
				e.butir[i] = false
				Ilmu.pulihkan(self, s, a.n)
				self:kirim({ j = "jerat", id = e.id, n = i, a = p })
				break
			end
		end
	end
	if not table.find(e.butir, true) then
		e.habis = math.min(e.habis, kini + 0.3)
	end
end

-- Jembatan Es: lawan terpeleset, yang punya dan timnya melaju
local function jalurEs(self: any, e: any, kini: number)
	if kini - e.mulai < 0.25 or kini - (e.jalurLalu or -9) < e.angka.jalurEs then
		return
	end
	e.jalurLalu = kini
	local r = Lintas.ruas(e.bentuk, e.angka, e.asal, e.arah)
	for _, s in self.sasaran do
		if not s.jatuh and Lintas.titikRuas(s.x, s.z, r[1], r[2], r[3], r[4]) < r[5] + s.r * 0.5 and s.y - e.asal.Y < 5 then
			if self:musuh(e, s) then
				local jatuh = kini - (e.kena[s.id] or -9) > 1.8
				if jatuh then
					e.kena[s.id] = kini
				end
				self:kenakan(s, 0, if jatuh then { { "Licin", 1.2 }, { "Terpental", 0.3 } } else { { "Licin", 1.2 } }, kini, e, e.arah.X, e.arah.Z)
			elseif s.petarung then
				self:bantu(s, { "Gesit", 0.8 }, kini)
			end
		end
	end
end

local function gelang(self: any, e: any, kini: number)
	e.gelangKena = e.gelangKena or {}
	for i, g in e.angka.gelang do
		local r = Lintas.gelang(g, kini - e.mulai)
		if r then
			local sudah = e.gelangKena[i] or {}
			e.gelangKena[i] = sudah
			for _, s in self.sasaran do
				if self:musuh(e, s) and s.y - e.asal.Y < e.angka.tinggi and math.abs(datar(letak(s) - e.asal).Magnitude - r) < g[6] + s.r * 0.6 and (not sudah[s.id] or (g[7] and kini - sudah[s.id] > g[7])) then
					sudah[s.id] = kini
					self:kenakan(s, g[5], e.angka.status, kini, e, s.x - e.asal.X, s.z - e.asal.Z)
				end
			end
		end
	end
end

-- Angin Silang: cincin luar dan dalam mendorong ke arah yang berlawanan
local function oleng(self: any, e: any, kini: number)
	if kini - e.mulai < e.angka.tunda or kini - (e.olengLalu or -9) < e.angka.oleng then
		return
	end
	e.olengLalu = kini
	for _, s in self.sasaran do
		local ke = datar(letak(s) - e.asal)
		if self:musuh(e, s) and ke.Magnitude < e.angka.r and ke.Magnitude > 1 and s.y - e.asal.Y < 5 then
			local putar = if ke.Magnitude > e.angka.r * 0.55 then 1 else -1
			local u = ke.Unit
			Ilmu.seret(self, s, letak(s) + V(-u.Z, 0, u.X) * (4.5 * putar), 17, kini)
		end
	end
end

-- Boneka tidak punya badan fisik, jadi di latihan cincinnya ditahan di sini
local function berdua(self: any, e: any, kini: number)
	if kini - e.mulai < e.angka.tunda then
		return
	end
	for _, s in self.sasaran do
		if not s.petarung and not s.jatuh then
			local ke = datar(letak(s) - e.asal)
			local d, r = ke.Magnitude, e.angka.r - 1.5 - s.r
			if d < e.angka.r and d > r then
				local p = e.asal + ke.Unit * r
				s.x, s.z = p.X, p.Z
			end
		end
	end
end

-- Serigala Bara: mengejar satu lawan, menggigit, lalu meledak bersamanya
local function buruan(self: any, e: any, kini: number)
	local a = e.angka.buruan
	local p = self:letak(e, kini)
	if e.gigit then
		if kini - e.gigit > 0.7 then
			self:ledakan(e, p, a.luka, { e.angka.status[1], { "Terpental", 0.3 } }, a.ledak, kini)
			self:padam(e, kini, "pecah", p)
		end
		return
	end
	local s = e.incar
	if not s or not self:musuh(e, s) then
		s = Sifat.terdekat(self, e, self.tuju[e.pemilik] or p, a.jari)
		e.incar = s
	end
	if kini >= e.habis - 0.05 then
		self:ledakan(e, p, a.luka, e.angka.status, a.ledak, kini)
		self:padam(e, kini, "pecah", p)
		return
	end
	if not s then
		return
	end
	local ke = datar(letak(s) - p)
	if ke.Magnitude < s.r + 2.6 and s.y - p.Y < 5 then
		e.gigit = kini
		self:kenakan(s, a.gigit, e.angka.status, kini, e, ke.X, ke.Z)
		self:kirim({ j = "ketuk", id = e.id, n = 1, a = p })
		e.angka = table.clone(e.angka)
		e.asal, e.angka.laju = p, 0
		self:kirim({ j = "belok", id = e.id, a = p, d = satuan(ke), t = kini, l = 0.01 })
	elseif kini - (e.arahLalu or -9) > 0.15 then
		e.arahLalu = kini
		arahkan(self, e, p, satuan(ke), kini)
	end
end

-- Golem: berjalan pelan ke lawan, menghentak kalau sudah dekat
local function golem(self: any, e: any, kini: number)
	local a = e.angka.golem
	local p = self:letak(e, kini)
	if kini - (e.arahLalu or -9) < 0.25 then
		return
	end
	e.arahLalu = kini
	local bangun = kini - e.mulai > e.angka.tunda + 0.4
	local s = if bangun then Sifat.terdekat(self, e, p, a.jari) else nil
	if not s then
		arahkan(self, e, p, e.arah * 0.001, kini)
		return
	end
	local ke = datar(letak(s) - p)
	local dekat = ke.Magnitude < a.dekat + s.r
	arahkan(self, e, p, satuan(ke) * (if dekat or kini - (e.pukulLalu or -9) < 0.9 then 0.001 else 1), kini)
	if dekat and kini - (e.pukulLalu or -9) > a.jeda then
		e.pukulLalu = kini
		e.pukulKe = (e.pukulKe or 0) + 1
		self:kirim({ j = "ketuk", id = e.id, n = e.pukulKe, a = p + satuan(ke) * 4, d = satuan(ke) })
		self:nanti(kini + 0.45, function(t: number)
			if self.jurus[e.id] then
				self:ledakan(e, p + satuan(ke) * 4, a.luka, e.angka.status, a.r, t)
			end
		end)
	end
end

local function sengat(self: any, e: any, kini: number)
	local a = e.angka.sengat
	local badan = self.pemain[e.pemilik]
	if not badan or (e.pakai or 0) >= a.kali or kini - (e.pakaiLalu or e.mulai) < a.jeda then
		return
	end
	local s = Sifat.terdekat(self, e, badan, a.jari)
	if s and math.abs(s.y + 3 - badan.Y) < 12 then
		e.pakai, e.pakaiLalu = (e.pakai or 0) + 1, kini
		self:kirim({ j = "ketuk", id = e.id, n = e.pakai, a = Sifat.tengah(s) })
		self:kenakan(s, a.luka, e.angka.status, kini, e, 0, 0)
		if e.pakai >= a.kali then
			e.habis = math.min(e.habis, kini + 0.4)
		end
	end
end

-- tornado mengikuti bidikan pemiliknya selama talinya tegang
local function tali(self: any, e: any, kini: number)
	local q = e.kemudi
	if not q then
		return
	elseif not self.jurus[q.id] then
		self:padam(e, kini, "lepas")
	elseif kini - (e.arahLalu or -9) > 0.2 then
		e.arahLalu = kini
		local p = self:letak(q, kini)
		local ke = datar((self.tuju[e.pemilik] or p) - p)
		arahkan(self, q, p, satuan(ke) * (if ke.Magnitude > 2.5 then 1 else 0.001), kini)
	end
end

for nama, kerja in { hangat = hangat, embun = embun, jalurEs = jalurEs, gelang = gelang, oleng = oleng, berdua = berdua, buruan = buruan, golem = golem, sengat = sengat, taliAngin = tali } do
	Ilmu.tambahLangkah(nama, kerja)
end

return Bab4

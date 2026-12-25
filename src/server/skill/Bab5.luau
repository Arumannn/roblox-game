--!strict
-- Sifat skill bab 5 dan racikan empat dan lima elemen: segel, kubah tim, pusaran kecil, cincin, sinar ke segala arah, dan jurus sebesar arena.
-- Tiap sifat dinyalakan satu angka di Kitab atau Racik. "self" selalu Dunia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Sifat = require(script.Parent.Sifat) :: any
local Ilmu = require(script.Parent.Ilmu) :: any
local Bab3 = require(script.Parent.Bab3) :: any

local Bab5 = {}
local V = Vector3.new
local datar, satuan, letak, lantai = Ilmu.datar, Ilmu.satuan, Ilmu.letakBadan, Ilmu.lantai
local menempel = Bab3.menempel

local function putar(d: Vector3, w: number): Vector3
	local c, s = math.cos(w), math.sin(w)
	return V(d.X * c - d.Z * s, 0, d.X * s + d.Z * c)
end

-- Jurus yang berjalan sendiri berganti arah di titik p; HP menghitung lanjutannya dengan rumus yang sama
local function arahkan(self: any, e: any, p: Vector3, arah: Vector3, kini: number)
	e.arah = arah
	e.asal = p - arah * (e.angka.laju * (kini - e.mulai))
	self:kirim({ j = "belok", id = e.id, a = p, d = arah, t = kini })
end

-- semua lawan di dalam lingkaran
local function sekitar(self: any, e: any, p: Vector3, r: number, tinggi: number, kerja: (any) -> ())
	for _, s in self.sasaran do
		if self:musuh(e, s) and datar(letak(s) - p).Magnitude < r + s.r and s.y - p.Y < tinggi then
			kerja(s)
		end
	end
end

-- lawan yang boleh dilukai lagi oleh jurus ini: paling banyak "kali", dengan jeda
local function giliran(e: any, s: any, kali: number, jeda: number, kini: number): boolean
	e.hitung = e.hitung or {}
	local h = e.hitung[s.id]
	if h and (h.n >= kali or kini - h.lalu < jeda) then
		return false
	end
	e.hitung[s.id] = { n = (if h then h.n else 0) + 1, lalu = kini }
	return true
end

-- ---------- sebelum dan sesudah lahir ----------
local function lepasKristal(self: any, e: any, kini: number)
	local k = e.angka.kristal
	local badan = self.pemain[e.pemilik] or e.asal
	local tuju = self.tuju[e.pemilik] or badan + e.arah * 30
	local dasar = tuju - badan
	dasar = if dasar.Magnitude > 3 then dasar.Unit else satuan(e.arah)
	self:beriGratis(e.pemilik, nil, 0)
	self:kirim({ j = "ketuk", id = e.id, n = 1, a = badan, d = dasar })
	for i = 1, k[1] do
		local d = putar(dasar, (i - (k[1] + 1) / 2) * k[3])
		local arah = V(d.X, dasar.Y, d.Z)
		self:pasang(Racik.anak(k[2], e.hasil.elemen), e.pemilik, badan + d * 3 + V(0, 0.8, 0), arah.Unit, kini)
	end
	self:padam(e, kini, "lepas")
end

function Bab5.awal(self: any, hasil: any, id: number, asal: Vector3, tuju: Vector3, arah: Vector3, kini: number): (any?, string?)
	local a = hasil.angka
	if a.kristal then
		local e = menempel(self, id, "kristal")
		if e then
			if kini - e.mulai > 0.3 then
				e.arah = arah
				self.tuju[id] = tuju
				lepasKristal(self, e, kini)
			end
			return nil, "batal"
		end
		self:beriGratis(id, hasil.kode, kini + a.lama - 0.15)
	end
	return nil
end

-- Segel Pembakar: api sendiri yang diletakkan di atasnya menyala dua kali lebih lama. Mengembalikan angka tambahan untuk pasang.
function Bab5.segel(self: any, hasil: any, id: number, p: Vector3, opsi: any?): any?
	local a = hasil.angka
	if hasil.elemen[1] ~= "api" or not Racik.berdiri(hasil) or a.segelApi or a.utuh then
		return opsi
	end
	for _, q in self.urut do
		if q.angka.segelApi and self:kawan(q.pemilik, id) and datar(q.asal - p).Magnitude < q.angka.r + 2 then
			opsi = if opsi then table.clone(opsi) else {}
			local n = if opsi.n then table.clone(opsi.n) else {}
			n.lama = (n.lama or a.lama) * q.angka.segelApi
			if a.detak then
				n.detak = { a.detak[1], a.detak[2], a.detak[3] * q.angka.segelApi }
			end
			opsi.n = n
			self:kirim({ j = "ketuk", id = q.id, n = 1, a = p })
			return opsi
		end
	end
	return opsi
end

local JAUH_LURUS = { bola = true, slash = true, gelombang = true }

function Bab5.lahir(self: any, e: any, diri: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka
	if a.lindung then
		Ilmu.kawan(self, e.pemilik, function(s: any)
			s.perisai = { sisa = a.lindung[1], sampai = kini + a.lindung[2] }
			s.status.Perisai = { sampai = kini + a.lindung[2], kuat = 0 }
			self:kirim({ j = "perisai", s = s.id, n = a.lindung[1], u = kini + a.lindung[2] })
		end)
	end
	if a.tunggang and diri then
		self:bantu(diri, { "Menunggang", a.lama }, kini)
	end
	-- menembak dari dalam Kubah Bara: pelurunya ikut membakar
	if (JAUH_LURUS[e.bentuk] or e.bentuk == "rantai") and #e.hasil.elemen == 1 and e.hasil.elemen[1] ~= "api" then
		for _, q in self.urut do
			local n = q.angka.kubahBara
			if n and self:kawan(q.pemilik, e.pemilik) and datar(q.asal - asal).Magnitude < q.angka.r then
				local b = table.clone(a)
				b.status = table.clone(b.status)
				table.insert(b.status, { "Terbakar", 3, 1 })
				b.luka += if b.luka > 0 then n else 0
				e.angka = b
				self:kirim({ j = "cermin", id = e.id, a = asal + satuan(e.arah) * 3, w = "bara" })
				break
			end
		end
	end
end

-- ---------- luka, dorongan, dan status ----------
local function teguh(self: any, s: any, kini: number): number?
	return if s.teguh and kini < s.teguh.sampai then s.teguh.n else nil
end
Bab5.teguh = teguh

local DORONGAN = { Terpental = true, Terangkat = true, Tertarik = true }
-- yang berdiri di Segel Bumi tidak bergeser; penunggang raksasa juga tidak
function Bab5.saring(self: any, s: any, luka: number, status: { any }, e: any?, kini: number): (number, { any })
	local n = teguh(self, s, kini)
	local naik = s.status.Menunggang and s.status.Menunggang.sampai > kini
	if n or naik then
		local sisa = {}
		for _, x in status do
			if not DORONGAN[x[1]] then
				table.insert(sisa, x)
			end
		end
		status = sisa
		luka *= n or 1
	end
	local putus = s.kebalPutus and kini < s.kebalPutus
	if putus then
		local sisa = {}
		for _, x in status do
			if x[1] ~= "Tersetrum" then
				table.insert(sisa, x)
			end
		end
		status = sisa
	end
	-- api di atas Segel Pembakar menyala dua kali lebih lama, juga yang sedang membakar badan
	if e and e.hasil and table.find(e.hasil.elemen, "api") then
		for _, q in self.urut do
			if q.angka.segelApi and self:kawan(q.pemilik, e.pemilik) and datar(q.asal - letak(s)).Magnitude < q.angka.r then
				local baru = {}
				for i, x in status do
					baru[i] = if x[1] == "Terbakar" and q ~= e then { x[1], x[2] * q.angka.segelApi, x[3] } else x
				end
				return luka, baru
			end
		end
	end
	return luka, status
end

-- Dipanggil Ruang saat petarung ini menekan mantra: Segel Petir lawan di dekatnya menyambar
function Bab5.menggambar(self: any, id: number, kini: number)
	local s = self:cari(id)
	for _, q in if s then self.urut else {} do
		local a = q.angka.segelPetir
		if a and self:musuh(q, s) and kini - q.mulai > q.angka.tunda and datar(letak(s) - q.asal).Magnitude < a.jari and giliran(q, s, a.kali, a.jeda, kini) then
			self:kirim({ j = "ketuk", id = q.id, n = 1, a = Sifat.tengah(s) })
			self:nanti(kini + 0.25, function(t: number)
				self:kenakan(s, a.luka, q.angka.status, t, q, 0, 0)
			end)
		end
	end
end

-- Peluru di titik p bertemu kubah: true kalau pelurunya sudah tidak ada
function Bab5.kubah(self: any, e: any, p: Vector3, kini: number): boolean
	for _, q in self.urut do
		local a = q.angka
		if not (a.lemparBalik or a.rapat) or kini < q.mulai + a.tunda or p.Y - q.asal.Y > a.tinggi then
			continue
		end
		local d, dari = datar(p - q.asal).Magnitude, datar(e.asal - q.asal).Magnitude
		if a.rapat and self:kawan(q.pemilik, e.pemilik) and dari < a.r and d > a.r - 1.2 then
			self:padam(e, kini, "pecah", p) -- tertutup rapat: dari dalam juga tidak bisa menembak keluar
			return true
		elseif a.lemparBalik and d < a.r and dari > a.r and not e.dilewat and not self:kawan(q.pemilik, e.pemilik) then
			-- ikut berputar di pita anginnya, lalu terlempar keluar dari sisi lain
			self:padam(e, kini, "telan", p)
			self:kirim({ j = "ketuk", id = q.id, n = 1, a = p })
			self:nanti(kini + a.lemparBalik, function(t: number)
				local keluar = putar(satuan(p - q.asal), 2.4)
				local mulai = q.asal + keluar * (a.r + 1) + V(0, math.max(3, p.Y - q.asal.Y), 0)
				local arah = if e.angka.berat then Lintas.lempar(mulai, mulai + keluar * 40 - V(0, 2, 0), e.angka.laju, e.angka.berat) else keluar
				self:pasang(e.hasil, q.pemilik, mulai, arah, t).dilewat = true
			end)
			return true
		end
	end
	return false
end

-- ---------- tiap langkah: segel ----------
local function sunyi(self: any, e: any, kini: number)
	if kini - e.mulai < e.angka.tunda or kini - (e.sunyiLalu or -9) < e.angka.sunyi then
		return
	end
	e.sunyiLalu = kini
	sekitar(self, e, e.asal, e.angka.r, e.angka.tinggi, function(s: any)
		self:kenakan(s, 0, { { "Sunyi", 0.6 } }, kini, e, 0, 0)
	end)
end

-- boneka tidak menggambar, jadi di latihan cukup berdiri di atasnya
local function segelPetir(self: any, e: any, kini: number)
	local a = e.angka.segelPetir
	if kini - e.mulai < e.angka.tunda + 0.8 then
		return
	end
	sekitar(self, e, e.asal, e.angka.r, e.angka.tinggi, function(s: any)
		if not s.petarung and giliran(e, s, a.kali, a.jeda, kini) then
			self:kirim({ j = "ketuk", id = e.id, n = 1, a = Sifat.tengah(s) })
			self:kenakan(s, a.luka, e.angka.status, kini, e, 0, 0)
		end
	end)
end

local function segelBumi(self: any, e: any, kini: number)
	if kini - e.mulai < e.angka.tunda then
		return
	end
	Ilmu.kawan(self, e.pemilik, function(s: any)
		if datar(letak(s) - e.asal).Magnitude < e.angka.r and s.y - e.asal.Y < e.angka.tinggi then
			s.teguh = { n = e.angka.teguh, sampai = kini + 0.25 }
			if kini - (s.teguhLalu or -9) > 0.6 then
				s.teguhLalu = kini
				self:bantu(s, { "Teguh", 0.8 }, kini)
			end
		end
	end)
end

-- ---------- kubah ----------
-- Melewati dinding kubah api atau petir melukai lawan
local function pagar(self: any, e: any, kini: number)
	local a = e.angka.pagar
	if kini - e.mulai < e.angka.tunda then
		return
	end
	for _, s in self.sasaran do
		local ke = datar(letak(s) - e.asal)
		if self:musuh(e, s) and math.abs(ke.Magnitude - e.angka.r) < 1.2 + s.r * 0.6 and s.y - e.asal.Y < e.angka.tinggi and giliran(e, s, 99, a.jeda, kini) then
			self:kenakan(s, a.luka, e.angka.status, kini, e, ke.X, ke.Z)
			self:kirim({ j = "ketuk", id = e.id, n = 1, a = Sifat.tengah(s) })
		end
	end
end

local function kebalPutus(self: any, e: any, kini: number)
	Ilmu.kawan(self, e.pemilik, function(s: any)
		if kini - e.mulai > e.angka.tunda and datar(letak(s) - e.asal).Magnitude < e.angka.r then
			s.kebalPutus = kini + 0.2
		end
	end)
end

-- ---------- tiga pusaran kecil ----------
function Bab5.letakPusar(e: any, i: number, kini: number): Vector3
	local q = e.angka.pusar
	return if e.pusarDi then e.pusarDi[i] else e.asal + Lintas.pusar(q, kini - e.mulai, i)
end

local function pusar(self: any, e: any, kini: number)
	local q = e.angka.pusar
	if kini - e.mulai < e.angka.tunda then
		return
	end
	if q.gaya == "buru" then
		-- tiap pusaran mencari lawannya sendiri selama masih ada yang belum diburu
		if not e.pusarDi then
			e.pusarDi, e.pusarLalu, e.pusarKabar = {}, kini, -9
			for i = 1, q.banyak do
				e.pusarDi[i] = e.asal + Lintas.pusar(q, 0, i)
			end
		end
		local dt, sudah = kini - e.pusarLalu, {}
		e.pusarLalu = kini
		for i = 1, q.banyak do
			local p = e.pusarDi[i]
			local s = Sifat.terdekat(self, e, p, 40, sudah) or Sifat.terdekat(self, e, p, 40)
			local ke = if s then datar(letak(s) - p) else putar(satuan(p - e.asal), 1.6) * 5
			if s then
				sudah[s.id] = true
			end
			if ke.Magnitude > 1.5 then
				p = self.medan.batasi(p + satuan(ke) * (q.laju * dt), 3)
				e.pusarDi[i] = lantai(self, p)
			end
		end
		if kini - e.pusarKabar > 0.18 then
			e.pusarKabar = kini
			self:kirim({ j = "titik", id = e.id, h = table.clone(e.pusarDi), t = kini })
		end
	end
	if q.seret and kini - (e.seretLalu or -9) > 0.3 then
		e.seretLalu = kini
		for _, s in self.sasaran do
			if self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < e.angka.r + s.r then
				local dekat, jauh = nil, math.huge
				for i = 1, q.banyak do
					local d = datar(Bab5.letakPusar(e, i, kini) - letak(s))
					if d.Magnitude < jauh then
						dekat, jauh = d, d.Magnitude
					end
				end
				if dekat and jauh > 2 then
					Ilmu.seret(self, s, letak(s) + dekat.Unit * math.min(jauh, q.seret * 0.35), q.seret, kini)
				end
			end
		end
	end
	local n = e.detakKe
	if n >= q.kali or kini - e.mulai < e.angka.tunda + (n + 0.6) * q.tiap then
		return
	end
	e.detakKe = n + 1
	local di = {}
	for i = 1, q.banyak do
		di[i] = Bab5.letakPusar(e, i, kini)
	end
	for _, s in self.sasaran do
		if not self:musuh(e, s) or s.y - e.asal.Y > e.angka.tinggi then
			continue
		end
		for i, p in di do
			local b = di[i % q.banyak + 1]
			-- plasma: busur di antara dua bolanya juga menyetrum
			if datar(letak(s) - p).Magnitude < q.r + s.r or (q.busur and Lintas.titikRuas(s.x, s.z, p.X, p.Z, b.X, b.Z) < q.busur + s.r) then
				self:kenakan(s, q.luka, e.angka.status, kini, e, p.X - s.x, p.Z - s.z)
				break
			end
		end
	end
end

-- ---------- delapan benda yang mengitari badan ----------
local function cincin(self: any, e: any, kini: number)
	local a = e.angka.cincin
	local badan = self.pemain[e.pemilik]
	e.sisaCincin = e.sisaCincin or a.isi
	if not badan or e.sisaCincin <= 0 then
		return
	end
	local function habiskan(p: Vector3)
		e.sisaCincin -= 1
		self:kirim({ j = "sisa", id = e.id, n = e.sisaCincin, a = p })
		if a.balas then
			-- bulunya terbang membalas
			local s = Sifat.terdekat(self, e, badan, 80)
			if s then
				local dari = badan + satuan(p - badan) * 3 + V(0, 1, 0)
				self:pasang(Racik.anak(a.balas, e.hasil.elemen), e.pemilik, dari, (Sifat.tengah(s) - dari).Unit, kini).dilewat = true
			end
		end
		if e.sisaCincin <= 0 and not e.angka.gilas and not e.angka.sengat then
			e.habis = math.min(e.habis, kini + 0.4)
		end
	end
	for _, q in table.clone(self.urut) do
		if q.bentuk == "bola" and e.sisaCincin > 0 and not self:kawan(q.pemilik, e.pemilik) and kini >= q.mulai then
			local p = self:letak(q, kini)
			if (p - badan).Magnitude < a.jaga then
				self:padam(q, kini, "telan", p)
				habiskan(p)
			end
		end
	end
	for _, p in self.panah do
		local t = p.asal + p.arah * (34 * (kini - p.mulai))
		if e.sisaCincin > 0 and not p.belok and kini < p.habis and (t - badan).Magnitude < a.jaga then
			p.habis = kini
			habiskan(t)
		end
	end
end

-- Sabuk Batu memukul yang terlalu dekat
local function gilas(self: any, e: any, kini: number)
	local a = e.angka.gilas
	local badan = self.pemain[e.pemilik]
	for _, s in if badan then self.sasaran else {} do
		if self:musuh(e, s) and datar(letak(s) - badan).Magnitude < a.jari + s.r and math.abs(s.y + 3 - badan.Y) < 6 and giliran(e, s, a.kali, a.jeda, kini) then
			self:kenakan(s, a.luka, e.angka.status, kini, e, s.x - badan.X, s.z - badan.Z)
			self:kirim({ j = "ketuk", id = e.id, n = 1, a = Sifat.tengah(s) })
		end
	end
end

local function kristal(self: any, e: any, kini: number)
	if kini >= e.habis - 0.12 then
		lepasKristal(self, e, kini) -- tidak pernah diketuk: ditembakkan sendiri di akhir
	end
end

-- ---------- sinar ke segala arah ----------
local function sinar(self: any, e: any, kini: number)
	local a = e.angka
	local q = a.sinar
	local umur = kini - e.mulai - (a.tunda or 0)
	if umur < 0 then
		return
	end
	local panjang = if e.bentuk == "tugu" then a.r else a.jarak
	local depan = math.min(panjang, q.dari + a.laju * umur)
	local dasar = satuan(e.arah)
	for _, s in self.sasaran do
		if e.kena[s.id] or not self:musuh(e, s) or s.y - e.asal.Y > a.tinggi then
			continue
		end
		local ke = datar(letak(s) - e.asal)
		if ke.Magnitude - s.r > depan or umur > panjang / a.laju + 0.3 then
			continue
		end
		for i = 0, q.banyak - 1 do
			local d = putar(dasar, i * 6.2832 / q.banyak)
			local maju = ke:Dot(d)
			if maju > -s.r and (ke - d * maju).Magnitude < q.lebar + s.r then
				e.kena[s.id] = kini
				self:kenakan(s, q.luka, a.status, kini, e, ke.X, ke.Z)
				break
			end
		end
	end
end

-- ---------- jurus sebesar arena ----------
-- mengikuti bidikan pemiliknya. kemudi = radian per detik; 0 = langsung menuju titiknya
local function kemudi(self: any, e: any, kini: number)
	local a = e.angka
	if kini - e.mulai < (a.tunda or 0) then
		if not e.diam then
			e.diam = true -- berdiri di tempat sampai waktunya
			arahkan(self, e, e.asal, e.arah * 0.001, kini)
		end
		return
	end
	local dt = kini - (e.arahLalu or -9)
	if dt < 0.12 then
		return
	end
	e.arahLalu = kini
	local p = self:letak(e, kini)
	local ke = datar((self.tuju[e.pemilik] or p + e.arah * 9) - p)
	if a.kemudi == 0 then
		arahkan(self, e, p, satuan(ke) * (if ke.Magnitude > 2 then 1 else 0.001), kini)
		return
	end
	local dulu = satuan(e.arah)
	local mau = satuan(ke)
	local beda = math.atan2(dulu.X * mau.Z - dulu.Z * mau.X, dulu:Dot(mau))
	arahkan(self, e, p, putar(dulu, math.clamp(beda, -a.kemudi * dt, a.kemudi * dt)), kini)
end

local function naga(self: any, e: any, kini: number)
	local a = e.angka.naga
	local p = self:letak(e, kini)
	e.jejakNaga = e.jejakNaga or {}
	table.insert(e.jejakNaga, { p = p, t = kini })
	while kini - e.jejakNaga[1].t > 0.7 do
		table.remove(e.jejakNaga, 1) -- badannya yang mengikuti kepala juga masih panas
	end
	local ekor = e.jejakNaga[1].p
	for _, s in self.sasaran do
		if self:musuh(e, s) and Lintas.titikRuas(s.x, s.z, p.X, p.Z, ekor.X, ekor.Z) < a.tebal + s.r and s.y - p.Y < e.angka.tinggi and giliran(e, s, a.kali, a.jeda, kini) then
			local d = datar(letak(s) - p)
			self:kenakan(s, a.luka, e.angka.status, kini, e, d.X + e.arah.X * 3, d.Z + e.arah.Z * 3)
		end
	end
end

-- Zaman Es: lantai yang sudah membeku membuat lawan terpeleset
local function zaman(self: any, e: any, kini: number)
	local a = e.angka.zaman
	if kini - (e.zamanLalu or -9) < a.tiap then
		return
	end
	e.zamanLalu = kini
	local r = a.laju * (kini - e.mulai - 0.3)
	for _, s in self.sasaran do
		if self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < r and s.y - self.tinggi(s.x, s.z) < 2 then
			self:kenakan(s, 0, { { "Licin", 0.8 } }, kini, e, 0, 0)
		end
	end
end

-- Gempa: tembok batu muncul acak di sepanjang belahannya, menghadap ke mana saja
local function gempa(self: any, e: any, kini: number)
	local a = e.angka.gempa
	local n = e.gempaKe or 0
	if n >= a.banyak or kini - e.mulai < a.mulai + n * a.jeda then
		return
	end
	n += 1
	e.gempaKe = n
	local s = if n % 2 == 1 then Sifat.terdekat(self, e, self.tuju[e.pemilik] or e.asal, 60, e.gempaKena) else nil
	local w = e.id * 1.9 + n * 2.4
	local sisi = V(-e.arah.Z, 0, e.arah.X)
	local p = if s then letak(s) else e.asal + satuan(e.arah) * (14 + n * 15) + sisi * (math.sin(w) * 20)
	e.gempaKena = e.gempaKena or {}
	if s then
		e.gempaKena[s.id] = true
	end
	p = lantai(self, self.medan.batasi(p, 6))
	self:kirim({ j = "ketuk", id = e.id, n = n, a = p })
	self:nanti(kini + 0.55, function(t: number)
		self:pasang(Racik.anak(a.anak, e.hasil.elemen), e.pemilik, p, V(math.cos(w), 0, math.sin(w)), t)
		sekitar(self, e, p, a.r, 6, function(x: any)
			if giliran(e, x, 1, 0, t) then
				self:kenakan(x, a.luka, e.angka.status, t, e, x.x - p.X, x.z - p.Z)
			end
		end)
	end)
end

-- Yang berjatuhan dari langit satu per satu. Titiknya ditandai dulu, jadi yang bergerak bisa lolos.
local function hujan(self: any, e: any, kini: number)
	local a = e.angka.hujan
	local n = e.hujanKe or 0
	if n >= a.banyak or kini - e.mulai < a.mulai + n * a.jeda then
		return
	end
	n += 1
	e.hujanKe = n
	local tuju = self.tuju[e.pemilik] or e.asal
	local p: Vector3
	local besar = a.puncak ~= nil and n == a.banyak
	if a.pola == "tuju" then
		p = tuju + (if n % 3 == 1 then Vector3.zero else Lintas.sebar(e.id, n % 7 + 1, a.sebar))
	else
		-- bergantian mengincar lawan dan jatuh di tempat acak
		local s = if n % 2 == 1 or besar then Sifat.terdekat(self, e, tuju, 200, if besar then nil else e.incaran) else nil
		if s then
			e.incaran = e.incaran or {}
			e.incaran[s.id] = true
			p = letak(s)
		else
			e.incaran = nil
			p = (if a.pola == "arena" then self.medan.asal else tuju) + Lintas.sebar(e.id + n, n % 7 + 1, a.sebar)
		end
	end
	p = lantai(self, self.medan.batasi(p, 4))
	self:kirim({ j = "ketuk", id = e.id, n = n, a = p })
	self:nanti(kini + a.tunda, function(t: number)
		local q = if besar then a.puncak else a
		sekitar(self, e, p, q.r, 10, function(s: any)
			if besar or giliran(e, s, a.maks, 0, t) then
				self:kenakan(s, q.luka, if n % 3 == 0 and #e.hasil.elemen == 5 then { { "Beku", 0.8 } } else e.angka.status, t, e, s.x - p.X, s.z - p.Z)
			end
		end)
	end)
end

local function pedang(self: any, e: any, kini: number)
	local a = e.angka.pedang
	local n = e.pedangKe or 0
	if n >= a.gelombang or kini - e.mulai < a.mulai + n * a.jeda then
		return
	end
	n += 1
	e.pedangKe = n
	self:kirim({ j = "ketuk", id = e.id, n = n, a = e.asal })
	local kena = {}
	for i = 1, a.isi do
		local p = e.asal + Lintas.pedang(a, n, i)
		sekitar(self, e, p, a.r, 10, function(s: any)
			if not kena[s.id] then
				kena[s.id] = true
				self:kenakan(s, a.luka, e.angka.status, kini, e, s.x - p.X, s.z - p.Z)
			end
		end)
	end
end

local function tiang(self: any, e: any, kini: number)
	local a = e.angka.tiang
	if kini - e.mulai < e.angka.tunda or kini - (e.tiangLalu or -9) < 0.1 then
		return
	end
	e.tiangLalu = kini
	sekitar(self, e, (self:letak(e, kini)), e.angka.r, 60, function(s: any)
		if giliran(e, s, a.kali, a.tiap, kini) then
			self:kenakan(s, a.luka, e.angka.status, kini, e, 0, 0)
		end
	end)
end

-- Bulan Pecah: sesudah mendarat, dua belahannya terguling ke samping lalu meledak, satu membakar dan satu membekukan
function Bab5.mendarat(self: any, e: any, p: Vector3, kini: number)
	local a = e.angka.belah
	if not a then
		return
	end
	self:nanti(kini + a.jeda, function(t: number)
		self:kirim({ j = "ketuk", id = e.id, n = 1, a = p })
		local sisi = Lintas.kanan(e.arah)
		for _, k in { -1, 1 } do
			local q = p + sisi * (a.geser * k)
			sekitar(self, e, q, a.r, 12, function(s: any)
				if giliran(e, s, 1, 0, t) then
					self:kenakan(s, a.luka, if k < 0 then { { "Terbakar", 3, 0 }, { "Terpental", 0.3 } } else { { "Beku", 1.2 } }, t, e, s.x - q.X, s.z - q.Z)
				end
			end)
		end
	end)
end

-- Raksasa Penjaga: tiap beberapa saat tinjunya turun di depan penunggangnya
local function tunggang(self: any, e: any, kini: number)
	local a = e.angka.tunggang
	local badan = self.pemain[e.pemilik]
	local n = e.tinjuKe or 0
	if not badan or n >= a.kali or kini - e.mulai < a.mulai + n * a.tiap then
		return
	end
	n += 1
	e.tinjuKe = n
	local dari = lantai(self, badan)
	local ke = datar((self.tuju[e.pemilik] or dari + e.arah * 9) - dari)
	local arah = satuan(if ke.Magnitude > 1 then ke else e.arah)
	local p = lantai(self, self.medan.batasi(dari + arah * math.clamp(ke.Magnitude, 5, a.jauh), 2))
	self:kirim({ j = "ketuk", id = e.id, n = n, a = p, d = arah })
	self:nanti(kini + 0.5, function(t: number)
		sekitar(self, e, p, a.r, 12, function(s: any)
			self:kenakan(s, a.luka, e.angka.status, t, e, s.x - dari.X, s.z - dari.Z)
		end)
		Sifat.remuk(self, e, p, a.r * 0.6, t)
	end)
end

for nama, kerja in { sunyi = sunyi, segelPetir = segelPetir, teguh = segelBumi, pagar = pagar, kebalPutus = kebalPutus, pusar = pusar, cincin = cincin, gilas = gilas, kristal = kristal, sinar = sinar, kemudi = kemudi, naga = naga, zaman = zaman, gempa = gempa, hujan = hujan, pedang = pedang, tiang = tiang, tunggang = tunggang } do
	Ilmu.tambahLangkah(nama, kerja)
end

return Bab5

--!strict
-- Sifat skill bab 3: zirah di badan, penguat, pusaran, tiga serentak, benteng berlapis, dan waktu.
-- Tiap sifat dinyalakan satu angka di Kitab. "self" selalu Dunia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Data = require(bersama:WaitForChild("Data")) :: any
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Sifat = require(script.Parent.Sifat) :: any
local Ilmu = require(script.Parent.Ilmu) :: any

local Bab3 = {}
local V = Vector3.new
local BURUK = { "Terbakar", "Lambat", "Beku", "Licin", "Retak", "Kabur", "Basah", "Tersetrum", "Terikat", "Berat", "Tertahan", "Tertarik" }
local JEJAK = 0.15 -- detik antar catatan letak badan

local datar, satuan, letak, lantai, dalamKipas = Ilmu.datar, Ilmu.satuan, Ilmu.letakBadan, Ilmu.lantai, Ilmu.dalamKipas

-- jurus yang sedang menempel di badan pemain ini dan punya sifat itu
local function menempel(self: any, id: number, sifat: string): any?
	for _, e in self.urut do
		if e.pemilik == id and e.bentuk == "badan" and e.angka[sifat] then
			return e
		end
	end
	return nil
end
Bab3.menempel = menempel

-- ---------- luka yang datang ----------
-- Dipanggil sebelum perisai menahan. Mengembalikan luka yang baru.
function Bab3.kena(self: any, s: any, e: any?, luka: number, kini: number): number
	local b = e and e.angka and e.angka.bom
	if e and b and not e.tertempel then
		e.tertempel = true
		Bab3.tempelBom(self, s, { oleh = e.pemilik, sampai = kini + b.detik, anak = b.anak, elemen = e.hasil.elemen, boleh = kini + 0.8 })
	end
	if luka <= 0 or not s.petarung then
		return luka
	end
	local batu = menempel(self, s.id, "keras")
	if batu then
		luka *= batu.angka.keras
		self:kirim({ j = "ketuk", id = batu.id, n = 1 })
	end
	local statis = menempel(self, s.id, "statis")
	if statis then
		local a = statis.angka.statis
		statis.simpan = math.min(a.maks, (statis.simpan or 0) + luka * a.bagian)
		self:kirim({ j = "ketuk", id = statis.id, n = math.ceil(statis.simpan / a.maks * 4) })
	end
	local jubah = menempel(self, s.id, "jubah")
	if jubah and e and e.pemilik then
		local a = jubah.angka.jubah
		local x = self:cari(e.pemilik)
		if x and self:musuh(jubah, x) and datar(letak(x) - letak(s)).Magnitude < a.jari and kini - (jubah.kena[x.id] or -9) > a.jeda then
			jubah.kena[x.id] = kini
			self:nanti(kini + 0.05, function(t: number)
				self:kirim({ j = "ketuk", id = jubah.id, n = 1, a = letak(x) })
				self:kenakan(x, a.luka, jubah.angka.status, t, jubah, x.x - s.x, x.z - s.z)
			end)
		end
	end
	return luka
end

-- perisainya tertembus: Zirah Es meledak jadi serpihan
function Bab3.tembus(self: any, s: any, kini: number)
	local e = menempel(self, s.id, "pecahan")
	if e then
		self:ledakan(e, letak(s), 0, e.angka.status, e.angka.pecahan, kini)
		self:padam(e, kini, "pecah", letak(s) + V(0, 3, 0))
	end
end

-- ---------- melepas ----------
-- angka khusus supaya jurus ini lebih sakit dan lebih besar
local function perkuat(hasil: any, opsi: any?, kali: number, tambah: number, besar: number): any
	local o = opsi or {}
	local n = o.n and table.clone(o.n) or {}
	local a = hasil.angka
	local pukulan = if a.tebas then a.tebas[1] else 1
	if a.luka > 0 then
		n.luka = a.luka * kali + tambah / pukulan
	elseif a.detak and a.detak[2] > 0 then
		n.detak = { a.detak[1], a.detak[2] * kali + tambah / a.detak[3], a.detak[3] }
	end
	if a.akhir and a.akhir > 0 then
		n.akhir = a.akhir * kali
	end
	if besar ~= 1 then
		for _, nama in { "r", "ledak", "lebar", "sudut" } do
			if a[nama] and hasil.bentuk ~= "terjang" then
				n[nama] = a[nama] * besar
			end
		end
	end
	o.n = n
	return o
end

local function menyakitkan(a: any): boolean
	return a.luka > 0 or (a.detak ~= nil and a.detak[2] > 0)
end

-- Sebelum jurusnya dipasang: tambahan dari Tongkat Membara, Perisai Statis, dan Gema Kilat
function Bab3.kuatkan(self: any, hasil: any, id: number, opsi: any?, kini: number, kali: number?): any?
	if not menyakitkan(hasil.angka) then
		return opsi
	end
	if kali then
		return perkuat(hasil, opsi, kali, 0, 1)
	end
	local tambah, k, besar = 0, 1, 1
	local statis = menempel(self, id, "statis")
	if statis and (statis.simpan or 0) > 0 then
		tambah = statis.simpan
		self:padam(statis, kini, "lepas")
	end
	local bara = menempel(self, id, "bara")
	if bara then
		local b = bara.angka.bara
		bara.pakai = (bara.pakai or 0) + 1
		k, besar = b[2], b[3]
		self:kirim({ j = "ketuk", id = bara.id, n = bara.pakai })
		if bara.pakai >= b[1] then
			self:padam(bara, kini, "lepas")
		end
	end
	return if tambah > 0 or k ~= 1 then perkuat(hasil, opsi, k, tambah, besar) else opsi
end

-- Tembok Raksasa selebar yang muat di arena, dari dinding ke dinding
function Bab3.raksasa(self: any, tengah: Vector3, arah: Vector3, a: any): (Vector3, any)
	local sisi = Lintas.kanan(arah)
	local function sampai(tanda: number): number
		local jauh = 0
		while jauh < a.raksasa and not select(2, self.medan.batasi(tengah + sisi * (tanda * (jauh + 1)), 1.5)) do
			jauh += 1
		end
		return jauh
	end
	local kiri, kanan = sampai(-1), sampai(1)
	local lebar = kiri + kanan
	local p = tengah + sisi * ((kanan - kiri) / 2)
	local q = a.padat[1]
	return lantai(self, p), { n = { lebar = lebar, padat = { { lebar, q[2], q[3], q[4] } } } }
end

-- Sebelum Ilmu.awal: babak kedua skill yang digambar lagi, dan titik waktu yang lalu
function Bab3.awal(self: any, hasil: any, id: number, asal: Vector3, tuju: Vector3, arah: Vector3, kini: number): (any?, string?)
	local a = hasil.angka
	if a.kumpar then
		local e = menempel(self, id, "kumpar")
		if e then
			Bab3.lepasKumparan(self, e, kini)
			return nil, "batal"
		end
		self:beriGratis(id, hasil.kode, kini + a.lama)
	elseif a.tendang then
		for _, q in self.urut do
			if q.pemilik == id and q.hasil.kode == hasil.kode then
				Bab3.tendang(self, q, asal, tuju, kini)
				return nil, "batal"
			end
		end
		self:beriGratis(id, hasil.kode, kini + a.lama)
	elseif a.mundurWaktu then
		local ke = asal
		for _, q in self.jejakBadan[id] or {} do
			ke = q.p
			if q.t >= kini - a.mundurWaktu then
				break
			end
		end
		return { ke = ke, n = { lama = math.clamp((ke - asal).Magnitude / a.laju, 0.3, 0.6) } }
	end
	return nil
end

-- menghapus status dari badan
function Bab3.bersihkan(self: any, s: any, daftar: { string })
	for _, nama in daftar do
		s.status[nama] = nil
	end
	self:kirim({ j = "bersih", s = s.id, d = daftar })
end

function Bab3.lepasKumparan(self: any, e: any, kini: number)
	local badan = self.pemain[e.pemilik]
	self:beriGratis(e.pemilik, nil, 0)
	self:padam(e, kini, "lepas")
	if not badan then
		return
	end
	local u = math.clamp((kini - e.mulai) / e.angka.kumpar.penuh, 0, 1)
	local hasil = Racik.anak(e.angka.kumpar.anak, e.hasil.elemen)
	local a = hasil.angka
	local dari = badan + V(0, 1, 0)
	local ke = (self.tuju[e.pemilik] or badan + e.arah * 20) - dari
	ke = if ke.Magnitude > 2 then ke.Unit else e.arah
	self:pasang(hasil, e.pemilik, dari + ke * 3, ke, kini, nil, nil, { n = { luka = a.luka * (0.35 + 0.65 * u), r = a.r * (0.4 + 0.6 * u), ledak = a.ledak * (0.45 + 0.55 * u) } })
end

-- Batu yang paling dekat dengan pemiliknya ditendang ke bidikan
function Bab3.tendang(self: any, q: any, asal: Vector3, tuju: Vector3, kini: number)
	if kini - (q.tendangLalu or -9) < 0.25 or kini - q.mulai < 0.5 then
		return
	end
	local isi = q.angka.padat
	q.batu = q.batu or table.create(#isi, true)
	local pilih, dekat, dari = nil, math.huge, nil
	local cf = CFrame.lookAt(q.asal, q.asal + satuan(q.arah))
	for i, b in isi do
		if q.batu[i] then
			local p = (cf * CFrame.new(b[5], b[7] + b[2] / 2, b[4])).Position
			local d = (p - asal).Magnitude
			if d < dekat then
				pilih, dekat, dari = i, d, p
			end
		end
	end
	if not pilih or not dari then
		return
	end
	q.batu[pilih], q.tendangLalu = false, kini
	self:kirim({ j = "ketuk", id = q.id, n = pilih, a = dari })
	local ke = tuju - dari
	self:pasang(Racik.anak(q.angka.tendang, q.hasil.elemen), q.pemilik, dari + ke.Unit * 2.4, ke.Unit, kini).dilewat = true
	if not table.find(q.batu, true) then
		self:beriGratis(q.pemilik, nil, 0)
		self:padam(q, kini, "habis", q.asal)
	end
end

-- Sesudah jurusnya terpasang
function Bab3.lahir(self: any, e: any, diri: any, asal: Vector3, tuju: Vector3, kini: number)
	local a = e.angka
	if e.bentuk == "badan" and #e.hasil.elemen == 1 then
		-- zirah yang sama tidak bertumpuk
		for _, q in table.clone(self.urut) do
			if q ~= e and q.pemilik == e.pemilik and q.hasil.kode == e.hasil.kode then
				self:padam(q, kini, "ganti")
			end
		end
	end
	if a.keras and diri then
		self:bantu(diri, { "Kukuh", a.lama }, kini)
	end
	if a.gesitKawan then
		Ilmu.kawan(self, e.pemilik, function(s: any)
			self:bantu(s, { "Gesit", a.gesitKawan }, kini)
		end)
	end
	if a.bersih and diri then
		Bab3.bersihkan(self, diri, BURUK)
		diri.ikat, diri.ikatOleh, diri.kebal = nil, nil, kini + a.bersih
		for jenis, t in diri.tanda or {} do
			if jenis ~= "bom" then
				self:kirim({ j = "tanda", s = diri.id, n = jenis, u = 0, p = t.oleh })
				diri.tanda[jenis] = nil
			end
		end
	end
	if a.sedotApi then
		local p, titik = a.sedotApi, {}
		for _, s in self.sasaran do
			local api = s.status.Terbakar
			if api and api.sampai > kini and self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < p.jari then
				s.status.Terbakar = nil
				table.insert(titik, Sifat.tengah(s))
				self:kirim({ j = "bersih", s = s.id, d = { "Terbakar" } })
			end
		end
		if #titik > 0 then
			e.angka = table.clone(a)
			e.angka.luka = math.min(p.maks, a.luka + p.tambah * #titik)
			self:kirim({ j = "titik", id = e.id, h = titik, t = kini + a.tunda })
		end
	end
	if a.sebarkan and not e.sebaran then
		for i = 1, a.sebarkan[1] do
			local w = math.rad((i - (a.sebarkan[1] + 1) / 2) * a.sebarkan[2])
			if math.abs(w) > 1e-3 then
				local c, s = math.cos(w), math.sin(w)
				self:pasang(e.hasil, e.pemilik, e.asal, V(e.arah.X * c - e.arah.Z * s, e.arah.Y, e.arah.X * s + e.arah.Z * c), kini)
			end
		end
	end
	if a.depan then
		local d = satuan(e.arah)
		self:pasang(Racik.anak(a.depan, e.hasil.elemen), e.pemilik, lantai(self, self.medan.batasi(e.asal + d * 4, 2)), d, kini)
	end
	if a.gemaUlang then
		e.ulang = self.terakhir[e.pemilik]
		if e.ulang then
			self:kirim({ j = "titik", id = e.id, h = {}, t = kini + a.gemaUlang[1], k = e.ulang.kode })
		end
	end
	if a.panjangkan then
		for _, q in self.urut do
			if q ~= e and q.pemilik == e.pemilik and Racik.berdiri(q.hasil) and not q.abadi and kini < q.habis then
				local sisa = q.habis - kini
				local tambah = math.min(a.panjangkan.maks, sisa * (a.panjangkan.kali - 1))
				local b = table.clone(q.angka)
				q.habis += tambah
				b.lama = q.habis - q.mulai
				if b.detak then
					b.detak = { b.detak[1], b.detak[2], b.detak[3] + math.floor(tambah / b.detak[1]) }
				end
				if b.turet then
					b.turet = table.clone(b.turet)
					b.turet[4] += math.floor(tambah / b.turet[1])
				end
				q.angka = b
				self:kirim({ j = "lama", id = q.id, l = b.lama, t = kini })
			end
		end
	end
	-- satu bilah lepas tiap mantra keluar
	local bilah = menempel(self, e.pemilik, "bilah")
	if bilah and bilah ~= e then
		local b = bilah.angka.bilah
		bilah.pakai = (bilah.pakai or 0) + 1
		local n = bilah.pakai
		self:kirim({ j = "ketuk", id = bilah.id, n = n })
		self:nanti(kini + 0.12, function(t: number)
			local badan = self.pemain[e.pemilik]
			if badan then
				local w = (n - 2) * 1.2
				local dari = badan + V(math.cos(w) * 2.4, 2.4, math.sin(w) * 2.4)
				local s = Sifat.terdekat(self, bilah, badan, 95)
				local ke = (if s then Sifat.tengah(s) else tuju) - dari
				self:pasang(Racik.anak(b[2], bilah.hasil.elemen), e.pemilik, dari, ke.Unit, t).dilewat = true
			end
		end)
		if n >= b[1] then
			self:padam(bilah, kini, "lepas")
		end
	end
	-- diingat untuk Gema Kilat
	if e.bentuk ~= "badan" and e.bentuk ~= "terjang" then
		self.terakhir[e.pemilik] = e.hasil
	end
end

-- ---------- peluru yang memantul ----------
-- Percik Pantul: memantul dari dinding, batu, lantai, dan batas arena. Hasil: true kalau baru saja memantul.
function Bab3.mantul(self: any, e: any, p: Vector3, kini: number, keluar: boolean): boolean
	if (e.pantulKe or 0) >= e.angka.mantul then
		return false
	end
	local n: Vector3? = nil
	local tanah = self.tinggi(p.X, p.Z)
	if keluar then
		n = satuan(self.medan.asal - p)
	elseif p.Y >= self.medan.atap then
		n = V(0, -1, 0)
	elseif p.Y - e.angka.r * 0.7 <= tanah then
		-- turun ke lantai, atau menabrak muka panggung
		n = if e.arah.Y < -0.06 then V(0, 1, 0) else -satuan(e.arah)
	else
		for _, h in self.penghalang do
			local x, z = p.X - h[1], p.Z - h[2]
			if p.Y < h[4] and x * x + z * z < (h[3] + e.angka.r) ^ 2 then
				n = satuan(V(x, 0, z))
				break
			end
		end
		if not n then
			local q = Sifat.penahan(self, e, p, e.asal)
			if q then
				local d = satuan(q.arah)
				n = if d:Dot(e.arah) > 0 then -d else d
			end
		end
	end
	if not n or e.arah:Dot(n) >= 0 then
		return false
	end
	e.pantulKe = (e.pantulKe or 0) + 1
	e.arah = (e.arah - n * (2 * e.arah:Dot(n))).Unit
	-- pantulannya condong ke lawan yang dekat, supaya terasa menguntungkan
	local s = Sifat.terdekat(self, e, p, 34)
	if s then
		local ke = (Sifat.tengah(s) - p).Unit
		if ke:Dot(n) > 0.1 then
			e.arah = (e.arah + ke * 0.9).Unit
		end
	end
	e.asal, e.mulai = p + n * 0.9, kini
	self:kirim({ j = "belok", id = e.id, a = e.asal, d = e.arah, t = kini, n = e.pantulKe })
	return true
end

-- Tiga Cermin: tembakan sendiri dan teman dibelokkan ke lawan terdekat, sedikit lebih sakit
function Bab3.cermin(self: any, e: any, p: Vector3, kini: number)
	if e.dicermin then
		return
	end
	for _, q in self.urut do
		local c = q.angka.pantulan
		if c and self:kawan(q.pemilik, e.pemilik) and kini > q.mulai + q.angka.tunda and p.Y - q.asal.Y < q.angka.tinggi + 2 and datar(p - q.asal).Magnitude < c.sebar + 1.5 then
			local s = Sifat.terdekat(self, e, p, 90)
			if not s then
				return
			end
			local pilih, dekat, dari = 1, math.huge, p
			for i = 1, c.banyak do
				local m = q.asal + Lintas.jerat(c, i) + V(0, 4, 0)
				local d = (m - p).Magnitude
				if d < dekat then
					pilih, dekat, dari = i, d, m
				end
			end
			e.dicermin = true
			local ke = Sifat.tengah(s) - dari
			local a = table.clone(e.angka)
			a.luka *= c.kali
			e.angka, e.asal, e.mulai = a, dari + ke.Unit * 1.5, kini
			e.arah = if a.berat then Lintas.lempar(e.asal, Sifat.tengah(s) - V(0, 2, 0), a.laju, a.berat) else ke.Unit
			e.habis = kini + a.jarak / a.laju
			self:kirim({ j = "belok", id = e.id, a = e.asal, d = e.arah, t = kini })
			self:kirim({ j = "ketuk", id = q.id, n = pilih, a = dari })
			return
		end
	end
end

-- ---------- tiap langkah ----------
-- Kulit Angin: peluru yang hampir kena dihindari sendiri, sekali
local function elak(self: any, e: any, kini: number)
	local badan, diri = self.pemain[e.pemilik], self:cari(e.pemilik)
	if not badan or not diri or (e.pakai or 0) >= e.angka.elak then
		return
	end
	for _, q in self.urut do
		if (q.bentuk == "bola" or q.bentuk == "slash" or q.bentuk == "gelombang") and kini >= q.mulai and not self:kawan(q.pemilik, e.pemilik) then
			local ke = badan - self:letak(q, kini)
			local d = satuan(q.arah)
			local maju = datar(ke):Dot(d)
			local samping = datar(ke) - d * maju
			local lebar = if q.angka.lebar then q.angka.lebar / 2 else math.max(q.angka.r or 1, q.angka.ledak or 0)
			if maju > -1 and maju < math.max(9, q.angka.laju * 0.12) and samping.Magnitude < lebar + 1.6 and math.abs(ke.Y) < 9 then
				e.pakai = (e.pakai or 0) + 1
				diri.lolos = kini + 0.5
				local arah = if samping.Magnitude > 0.2 then samping.Unit else V(-d.Z, 0, d.X)
				Ilmu.seret(self, diri, badan + arah * (if q.bentuk == "bola" then 7 else 4), 46, kini)
				self:kirim({ j = "ketuk", id = e.id, n = e.pakai, a = badan, d = arah })
				e.habis = math.min(e.habis, kini + 0.5)
				return
			end
		end
	end
end

local function arus(self: any, e: any, kini: number)
	local a = e.angka.arus
	if kini - e.mulai >= (e.detakKe + 1) * a[1] then
		e.detakKe += 1
		for _, elemen in Data.ELEMEN do
			table.insert(self.percepat, { e.pemilik, elemen, a[2] })
		end
	end
end

local function tenaga(self: any, e: any, kini: number)
	local a = e.angka.tenaga
	local p, diri = self.pemain[e.pemilik], self:cari(e.pemilik)
	if e.sudah or not p or not diri then
		return
	end
	if datar(p - e.asal).Magnitude > a.geser or diri.jatuh then
		self:padam(e, kini, "batal")
	elseif kini - e.mulai >= a.diam then
		e.sudah = true
		Ilmu.pulihkan(self, diri, a.pulih)
		self:kirim({ j = "ketuk", id = e.id, n = 1 })
	end
end

local function napas(self: any, e: any, kini: number)
	local a, p = e.angka.napas, self.pemain[e.pemilik]
	if not p or kini - e.mulai < (e.detakKe + 1) * a.tiap then
		return
	end
	e.detakKe += 1
	e.lapis = e.lapis or {}
	for _, s in self.sasaran do
		if self:musuh(e, s) and datar(letak(s) - p).Magnitude < e.angka.r + s.r and math.abs(s.y + 3 - p.Y) < 8 then
			local n = (e.lapis[s.id] or 0) + 1
			e.lapis[s.id] = if n >= a.beku then -99 else n
			self:kenakan(s, a.luka, if n == a.beku then { { "Beku", 1.2 } } else e.angka.status, kini, e, 0, 0)
		elseif (e.lapis[s.id] or 0) > 0 then
			e.lapis[s.id] -= 1
		end
	end
end

local function kumpar(self: any, e: any, kini: number)
	if kini >= e.habis - 0.04 then
		Bab3.lepasKumparan(self, e, kini)
	end
end

-- makin lama di dalam makin tenggelam: lambat, lalu tidak bisa lompat, lalu terbenam di tempat
local function hisap(self: any, e: any, kini: number)
	local a = e.angka.hisap
	if e.detakKe >= a.kali and kini < e.habis - a.tiap then
		e.detakKe = a.kali - 1 -- waktunya dipanjangkan Pasir Waktu
	end
	if e.detakKe >= a.kali or kini - e.mulai < e.angka.tunda + (e.detakKeSemua or 0) * a.tiap + 0.3 then
		return
	end
	e.detakKe += 1
	e.detakKeSemua = (e.detakKeSemua or 0) + 1
	e.lapis = e.lapis or {}
	for _, s in self.sasaran do
		if self:musuh(e, s) and datar(letak(s) - e.asal).Magnitude < e.angka.r and s.y - e.asal.Y < 3 then
			local n = (e.lapis[s.id] or 0) + 1
			local status: { any } = { { "Lambat", 1.2 } }
			if n >= 2 then
				table.insert(status, { "Berat", 1.2 })
			end
			if n == 3 then
				table.insert(status, { "Terikat", 1.5, 1.5 })
				n = 0
			end
			e.lapis[s.id] = n
			self:kenakan(s, a.luka, status, kini, e, 0, 0)
		else
			e.lapis[s.id] = nil
		end
	end
end

-- Dinding Badai: yang tersentuh terdorong di mukanya
local function sapuDorong(self: any, e: any, kini: number)
	if kini - (e.dorongLalu or -9) < 0.12 or kini - e.mulai < 0.25 then
		return
	end
	e.dorongLalu = kini
	local p, d = self:letak(e, kini), satuan(e.arah)
	local sisi = Lintas.kanan(e.arah)
	for _, s in self.sasaran do
		if self:musuh(e, s) and s.y - p.Y < e.angka.tinggi then
			local ke = datar(letak(s) - p)
			local depan, samping = ke:Dot(d), ke:Dot(sisi)
			if depan > -2.5 and depan < e.angka.sapuDorong and math.abs(samping) < e.angka.lebar / 2 + 1 then
				Ilmu.seret(self, s, p + sisi * samping + d * (e.angka.sapuDorong + 2.5), e.angka.laju + 14, kini)
			end
		end
	end
end

-- Tembok Gletser: tiap lapis yang pecah menembakkan serpihan ke depan
local function lapis(self: any, e: any, kini: number)
	local a = e.angka.lapis
	local tiap = e.angka.tahan / a.banyak
	local utuh = math.max(0, math.ceil(e.tahan / tiap - 1e-6))
	while a.banyak - (e.runtuh or 0) > utuh do
		e.runtuh = (e.runtuh or 0) + 1
		self:kirim({ j = "ketuk", id = e.id, n = e.runtuh })
		for _, s in self.sasaran do
			if self:musuh(e, s) and dalamKipas(e.asal, e.arah, a.jarak, a.sudut, letak(s), s.r) and s.y - e.asal.Y < 10 then
				self:kenakan(s, a.luka, e.angka.status, kini, e, s.x - e.asal.X, s.z - e.asal.Z)
			end
		end
	end
end

local function gemaUlang(self: any, e: any, kini: number)
	local a = e.angka.gemaUlang
	if e.sudah or kini - e.mulai < a[1] then
		return
	end
	e.sudah = true
	local badan = self.pemain[e.pemilik]
	if e.ulang and badan and self:bisaMeracik(e.pemilik, kini) then
		self:kirim({ j = "ketuk", id = e.id, n = 1 })
		self:lepas(e.ulang, e.pemilik, badan, self.tuju[e.pemilik] or badan + e.arah * 30, e.arah, kini, true, a[2])
	end
end

for nama, kerja in { elak = elak, arus = arus, tenaga = tenaga, napas = napas, kumpar = kumpar, hisap = hisap, sapuDorong = sapuDorong, lapis = lapis, gemaUlang = gemaUlang } do
	Ilmu.tambahLangkah(nama, kerja)
end

-- ---------- bom yang menempel ----------
function Bab3.tempelBom(self: any, s: any, b: any)
	s.tanda = s.tanda or {}
	s.tanda.bom = { oleh = b.oleh, sampai = b.sampai, sisa = 1, b = b }
	self:kirim({ j = "tanda", s = s.id, n = "bom", u = b.sampai, p = b.oleh })
end

local function majuBom(self: any, s: any, kini: number)
	local t = s.tanda and s.tanda.bom
	if not t then
		return
	end
	local b = t.b
	if kini >= t.sampai or s.jatuh then
		s.tanda.bom = nil
		self:kirim({ j = "tanda", s = s.id, n = "bom", u = 0, p = b.oleh })
		self:pasang(Racik.anak(b.anak, b.elemen), b.oleh, lantai(self, letak(s)), V(0, 0, -1), kini)
		return
	end
	if kini < b.boleh then
		return
	end
	for _, x in self.sasaran do
		if x ~= s and not x.jatuh and not (x.petarung and self:kawan(x.id, b.oleh)) and datar(letak(x) - letak(s)).Magnitude < x.r + s.r + 1.4 and math.abs(x.y - s.y) < 5 then
			s.tanda.bom = nil
			self:kirim({ j = "tanda", s = s.id, n = "bom", u = 0, p = b.oleh })
			b.boleh = kini + 0.8
			Bab3.tempelBom(self, x, b)
			return
		end
	end
end

-- Yang berlaku terus pada badan: bom, dan jejak letak untuk Angin Kemarin
function Bab3.badan(self: any, kini: number)
	for _, s in self.sasaran do
		majuBom(self, s, kini)
	end
	if kini - self.jejakLalu < JEJAK then
		return
	end
	self.jejakLalu = kini
	for id, p in self.pemain do
		local j = self.jejakBadan[id]
		if not j then
			j = {}
			self.jejakBadan[id] = j
		end
		table.insert(j, { t = kini, p = p })
		while kini - j[1].t > 3.2 do
			table.remove(j, 1)
		end
	end
end

return Bab3

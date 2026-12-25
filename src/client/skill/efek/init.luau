--!strict
-- Mengurus semua jurus yang sedang tampak: lahir, berubah saat bergabung, dan pecah.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Bentuk = require(script.Bentuk) :: any
local Hiasan = require(script.Hiasan) :: any
local Sisa = require(script.Sisa) :: any
local Khas = require(script.Khas) :: any

local SEGEL = (require(bersama:WaitForChild("Data")) :: any).ATURAN.SEGEL
local TINGGAL = (require(bersama:WaitForChild("Data")) :: any).TINGGAL
local UBAH = 0.4 -- detik hiasan berpindah dari susunan lama ke yang baru
local V = Vector3.new

local Jurus = {}
Jurus.__index = Jurus

-- benar sekali tiap selang waktu
function Jurus.tiap(self: any, nama: string, kini: number, selang: number): boolean
	local lalu = self.catat[nama]
	if lalu and kini - lalu < selang and kini >= lalu then
		return false
	end
	self.catat[nama] = kini
	return true
end
function Jurus.sekali(self: any, nama: string): boolean
	if self.catat[nama] then
		return false
	end
	self.catat[nama] = 0
	return true
end

local Efek = {}
Efek.__index = Efek

-- letakPemain(id) -> CFrame badan pemain itu, untuk jurus yang menempel di pemain
function Efek.baru(kit: any, letakPemain: (number) -> CFrame?): any
	return setmetatable({ kit = kit, letakPemain = letakPemain, jurus = {} :: { [number]: any }, lalu = {} :: { [number]: string }, urut = {} :: { any }, sisa = Sisa.baru(), seteru = nil :: any, letakSasaran = nil :: any }, Efek)
end

function Efek.letak(self: any, e: any, kini: number): Vector3
	if e.bentuk == "terjang" or e.bentuk == "badan" then
		local cf = self.letakPemain(e.pemilik)
		return if cf then cf.Position else e.letak
	end
	return (Lintas.letak(e.bentuk, e.angka, e.asal, e.arah, kini - e.mulai, self.kit.medan))
end

function Efek.lahir(self: any, k: any, kini: number): any?
	local hasil = Racik.dariKode(k.k)
	-- jurus yang sudah dikenal bisa datang lagi bersama potret ruang
	if not hasil or self.jurus[k.id] then
		return nil
	end
	local e = setmetatable({
		id = k.id, hasil = hasil, bentuk = hasil.bentuk, angka = hasil.angka, elemen = hasil.elemen, pemilik = k.p,
		asal = k.a, arah = k.d, mulai = k.t, tampil = kini, letak = k.a, catat = {}, sisa = self.sisa, ubah = nil :: any,
		badanKini = function(): CFrame?
			return self.letakPemain(k.p)
		end,
		lawan = self.seteru ~= nil and self.seteru(k.p) == true, -- benda jebakan lawan digambar samar
		ke = k.ke, badan = self.letakPemain(k.p), ketukan = {} :: { any },
	}, Jurus) :: any
	if k.n then
		-- ukuran khusus untuk jurus yang ini saja, misalnya lama terbangnya
		e.angka = table.clone(hasil.angka)
		for nama, v in k.n do
			e.angka[nama] = v
		end
	end
	if k.dari then
		-- simpan keadaan terakhir dua jurus yang bergabung, supaya hiasannya bisa pindah tempat
		local lama = {}
		for _, id in k.dari do
			local q = self.jurus[id]
			if q then
				q.letak = self:letak(q, kini)
				table.insert(lama, { e = q, umur = kini - q.mulai })
				self:buang(q)
			end
		end
		if #lama > 0 then
			e.ubah = lama
		end
		local p = self:letak(e, kini) + V(0, 2.5, 0)
		local rupa = {}
		for _, el in e.elemen do
			table.insert(rupa, Hiasan.CORAK[el].lingkar)
		end
		self.sisa:tambah("kumpul", kini, { p = V(p.X, self.kit.tinggi(p.X, p.Z), p.Z), r = 9, rupa = rupa })
		self.kit:partikel("kilat", p, 1, V(0, 1, 0), 1.3)
		self.kit:partikel("kerlip", p, 14, V(0, 1, 0), 1.3)
		self.kit:bunyi("gabung", p, 1)
		self.kit:getar(0.35, p)
		self.kit:jeda(0.06, p)
	elseif e.bentuk == "slash" or e.bentuk == "bola" or e.bentuk == "kipas" then
		-- lepas dari tangan: kilat kecil dan cincin yang terdorong
		local c = Hiasan.CORAK[e.elemen[1]]
		self.kit:partikel(c.kilat, k.a + e.arah * 1.5 + V(0, 1, 0), 1, V(0, 1, 0), 0.55)
		self.kit:partikel(c.kecil, k.a + e.arah * 1.5 + V(0, 1, 0), 6, e.arah, 1)
	end
	local c = Hiasan.CORAK[e.elemen[#e.elemen]]
	self.kit:bunyi(c.bunyi, k.a, if k.dari then 0.5 else 0.8)
	if e.hasil.kode == "api:gerak" then
		self.sisa:pecah(self.kit, kini, k.a - V(0, 1.5, 0), { "api" }, e.angka.ledak)
	end
	self.jurus[k.id] = e
	table.insert(self.urut, e)
	return e
end

-- Apakah pemain ini sedang mengemudikan sesuatu, jadi bidikannya harus terus dikirim
function Efek.dikemudikan(self: any, saya: number): boolean
	for _, e in self.urut do
		local a = e.angka
		if e.pemilik == saya and not e.tutup and (a.kemudi or a.hujan or a.tunggang or a.taliAngin or a.gempa) then
			return true
		end
	end
	return false
end

-- Tarikan tornado lawan pada badan di titik p
function Efek.tarikan(self: any, p: Vector3, saya: number, kini: number): Vector3?
	for _, e in self.urut do
		if e.bentuk == "tornado" and e.pemilik ~= saya then
			local tarik = Lintas.tarik(self:letak(e, kini), e.angka.r, p)
			if tarik then
				return tarik
			end
		end
	end
	return nil
end

-- Semua gambar jurus dibuang, dipakai saat pindah ruang
function Efek.kosong(self: any)
	for _, e in table.clone(self.urut) do
		self:buang(e)
	end
	self.jurus, self.lalu, self.urut, self.sisa = {}, {}, {}, Sisa.baru()
end

function Efek.buang(self: any, e: any)
	self.jurus[e.id] = nil
	self.lalu[e.id] = e.elemen[#e.elemen] -- kabar kena bisa datang sesudah jurusnya habis
	self.lalu[e.id - 40] = nil
	local i = table.find(self.urut, e)
	if i then
		table.remove(self.urut, i)
	end
	if e.bentuk == "tornado" then
		self.kit:dengung(e.id, nil)
	end
end

function Efek.habis(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if not e then
		return
	end
	self:buang(e)
	local a, p = e.angka, k.a
	local kit = self.kit
	if Khas.sudahHabis(kit, e, p, kini, k.s) then
		return
	end
	if e.angka.jejak then
		-- sudah digambar sebagai garis yang tertinggal
		self.sisa:tambah("garis", kini, { p = e.asal, b = p })
	end
	if k.s == "pecah" then
		local r = a.ledak or a.r or 4
		local tinggi = if e.bentuk == "tornado" then a.tinggi * 0.25 elseif e.bentuk == "bola" then 0 else 1.5
		local pusat = p + V(0, tinggi, 0)
		if e.bentuk == "tembok" then
			-- pecah di sepanjang tembok
			local kanan = Lintas.kanan(e.arah)
			for i = -1, 1 do
				local el = e.elemen[(i + 1) % #e.elemen + 1]
				local c = Hiasan.CORAK[el]
				local q = p + kanan * (i * a.lebar / 3)
				q = V(q.X, kit.tinggi(q.X, q.Z) + a.tinggi * 0.4, q.Z)
				self.sisa:tambah(el, kini, { p = q, r = r * 1.2 })
				kit:partikel(c.percik, q, 9, V(0, 1, 0), 1)
				kit:partikel(c.awan, q, 3, V(0, 1, 0), 0.9)
				kit:partikel(c.kecil, q, 7, V(0, 1, 0), 1.1)
			end
			local c = Hiasan.CORAK[e.elemen[#e.elemen]]
			kit:partikel(c.kilat, pusat + V(0, 2, 0), 1, V(0, 1, 0), 1.2)
			kit:partikel(c.gelombang, V(p.X, kit.tinggi(p.X, p.Z) + 0.5, p.Z), 1, V(0, 1, 0), a.lebar / 18)
			kit:cahaya(pusat, c.cahaya, 3, a.lebar * 1.6, 0.25)
			kit:bunyi(c.pecah, pusat, 0.8)
			kit:getar(0.35, pusat)
			kit:jeda(0.04, pusat)
		else
			self.sisa:pecah(kit, kini, pusat, e.elemen, r)
		end
	elseif e.bentuk == "slash" then
		kit:partikel(Hiasan.CORAK[e.elemen[1]].percik, p + V(0, 2.5, 0), 8, e.arah, 0.9)
		kit:partikel(Hiasan.CORAK[e.elemen[1]].awan, p + V(0, 2, 0), 3, e.arah, 0.7)
	elseif e.bentuk ~= "terjang" then
		for i, el in e.elemen do
			kit:partikel(Hiasan.CORAK[el].awan, p + V(0, 2 * i, 0), 4, V(0, 1, 0), 0.9)
			kit:partikel(Hiasan.CORAK[el].kecil, p + V(0, 2 * i, 0), 8, V(0, 1, 0), 1)
		end
		if e.bentuk == "lantai" or e.bentuk == "tornado" then
			-- bekasnya tertinggal di tanah; duri es pecah berkeping
			for _, el in e.elemen do
				local c = Hiasan.CORAK[el]
				if c.bekas then
					self.sisa:tambah("bekas", kini, { p = V(p.X, kit.tinggi(p.X, p.Z), p.Z), r = a.r, rupa = c.bekas, umur = 2.2, lanjut = true, benih = e.id + 1 })
				end
				if el == "es" then
					self.sisa:tambah("es", kini, { p = p + V(0, 1.5, 0), r = a.r * 0.75 })
					kit:partikel("percik_es", p + V(0, 2, 0), 12, V(0, 1, 0), 1)
					kit:bunyi("pecah", p, 0.6)
				end
			end
		end
		-- menyusut sebentar, bukan hilang mendadak
		e.tutup = kini
		e.letak = p
		table.insert(self.urut, e)
	end
end

local TUTUP = 0.35

local function hadapDatar(p: Vector3, ke: Vector3): CFrame
	local d = V(ke.X, 0, ke.Z)
	return if d.Magnitude > 0.1 then CFrame.lookAt(p, p + d) else CFrame.new(p)
end

-- Server membelokkan atau melambatkan jurus di tengah jalan
function Efek.belok(self: any, k: any)
	local e = self.jurus[k.id]
	if not e then
		return
	end
	e.asal, e.arah = k.a, k.d
	e.lama = (e.lama or e.angka.lama) - (k.t - e.mulai)
	e.lahirnya, e.mulai = e.lahirnya or e.mulai, k.t
	if k.l then
		e.lama *= e.angka.laju / k.l
		e.angka = table.clone(e.angka)
		e.angka.laju = k.l
		self.kit:partikel("kabut", k.a, 5, V(0, 1, 0), 0.9)
	end
end

-- Bara yang dijatuhkan Sayap Bara, dan kilau peluru yang melewati Cermin Suhu
function Efek.bara(self: any, k: any, kini: number)
	local p = k.a + V(0, 0.8, 0)
	local e = self.jurus[k.id]
	if e and e.hasil.angka.gerakan then
		-- meledak atau retak di bawah kaki yang bergerak
		local es = table.find(e.elemen, "es") ~= nil
		self.kit:partikel("kilat_petir", p, 1, V(0, 1, 0), 0.7)
		self.kit:partikel("percik_petir", p, 10, V(0, 1, 0), 0.9)
		self.kit:partikel(if es then "keping" else "ledakan", p, if es then 8 else 1, V(0, 1, 0), if es then 1 else 0.6)
		self.kit:partikel(if es then "gelombang_es" else "gelombang_petir", k.a + V(0, 0.4, 0), 1, V(0, 1, 0), 0.4)
		self.sisa:tambah("petir", kini, { p = p, r = 3.5 })
		self.kit:bunyi(if es then "pecah" else "petir", p, 0.4)
		return
	end
	self.kit:partikel("ledakan", p, 1, V(0, 1, 0), 0.9)
	self.kit:partikel("percik", p, 7, V(0, 1, 0), 0.9)
	self.kit:partikel("gelombang", k.a + V(0, 0.4, 0), 1, V(0, 1, 0), 0.5)
	self.sisa:tambah("api", kini, { p = p, r = 4.5 })
	self.sisa:tambah("bekas", kini, { p = k.a, r = 4, rupa = "gosong", umur = 2 })
	self.kit:bunyi("kena", p, 0.5)
end
function Efek.cermin(self: any, k: any, kini: number)
	if k.w == "tangkis" then
		self.kit:partikel("kilat_petir", k.a, 1, V(0, 1, 0), 1.5)
		self.kit:partikel("percik_petir", k.a, 18, V(0, 1, 0), 1.2)
		self.kit:partikel("sengat", k.a, 8, V(0, 1, 0), 1.3)
		self.sisa:tambah("cincin", kini, { p = k.a, r = 9, arah = V(0, 0, 1), rupa = "petir_pusar" })
		self.kit:bunyi("petir", k.a, 1)
		self.kit:getar(0.4, k.a)
		self.kit:jeda(0.09, k.a)
		return
	elseif k.w == "bara" then
		-- keluar dari Kubah Bara: pelurunya dijilat api
		self.kit:partikel("kilat", k.a, 1, V(0, 1, 0), 1)
		self.kit:partikel("bara", k.a, 14, V(0, 1, 0), 1.1)
		self.sisa:tambah("cincin", kini, { p = k.a, r = 4.5, arah = V(0, 0, 1), rupa = "api_pusar" })
		self.kit:bunyi("api", k.a, 0.6)
		return
	elseif k.w == "serap" then
		self.kit:partikel("kilat_petir", k.a, 1, V(0, 1, 0), 0.8)
		self.kit:partikel("kerikil", k.a, 8, V(0, 1, 0), 0.8)
		self.kit:bunyi("tanah", k.a, 0.6)
		return
	end
	self.kit:partikel("kerlip", k.a, 10, V(0, 1, 0), 1)
	self.sisa:tambah("cincin", kini, { p = k.a, r = 5, arah = V(0, 0, 1), rupa = "es_pusar" })
	if k.w == "prisma" then
		self.kit:partikel("percik_es", k.a, 14, V(0, 1, 0), 1.1)
		self.kit:partikel("kilat_petir", k.a, 1, V(0, 1, 0), 1)
	end
end

-- Kilat yang meloncat dari titik ke titik: Tombak Petir, menara, awan, prisma
function Efek.sambar(self: any, k: any, kini: number)
	local h = k.h
	local tebal = if k.w == "menara" then 0.7 elseif k.w == "awan" then 0.8 else 1.5
	self.sisa:tambah("kilat", kini, { h = h, tebal = tebal, umur = if k.w then 0.3 else 0.5 })
	local a, b = h[1], h[#h]
	self.kit:partikel("kilat_petir", a, 1, V(0, 1, 0), 0.5)
	self.kit:partikel("kilat_petir", b, 1, V(0, 1, 0), 0.95 * tebal)
	self.kit:partikel("percik_petir", b, 12, a - b, 0.9)
	self.kit:partikel("sengat", b, 4, V(0, 1, 0), 1.1)
	self.kit:cahaya(b, Hiasan.CORAK.petir.cahaya, 4, 34, 0.14)
	self.kit:bunyi("petir", b, if k.w then 0.45 else 0.9)
	self.kit:getar(if k.w then 0.08 else 0.22, b)
end

-- Hembusan menggeser benda berdiri: gambarnya menyusul dalam sekejap
function Efek.geser(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		e.geserDari, e.geserMulai, e.asal = e.letak, kini, k.a
		self.kit:partikel("debu", k.a + V(0, 0.6, 0), 6, V(0, 1, 0), 0.9)
	end
end
-- Peluru yang tersedot ke telapak
function Efek.hirup(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		e.isi = k.n
	end
	self.kit:partikel("kilat_es", k.a, 1, V(0, 1, 0), 0.7)
	self.kit:partikel("gores", k.a, 10, V(0, 1, 0), 1)
	self.kit:bunyi("angin", k.a, 0.8)
end
-- Satu jerat terinjak. n = jerat yang mana
function Efek.jerat(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		e.terinjak = e.terinjak or {}
		e.terinjak[k.n] = { p = k.a, t = kini }
	end
end
-- Satu pukulan, tembakan, atau hentakan dari jurus yang berulang
function Efek.ketuk(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		table.insert(e.ketukan, { n = k.n, t = kini, a = k.a or e.letak, d = k.d or e.arah })
		e.arah = k.d or e.arah
	end
end

-- Titik yang akan meletus di bawah kaki lawan. k.t = kapan
function Efek.titik(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		e.titik, e.saat = k.h, k.t
		if k.s or k.e then
			-- ujung satunya menempel di badan orang lain atau di jurus lain
			e.ujung = function(): Vector3?
				local q = k.e and self.jurus[k.e]
				return if q then q.letak elseif k.s and self.letakSasaran then self.letakSasaran(k.s) else nil
			end
		end
		if k.k then
			-- mantra yang akan diulang Gema Kilat
			local h = Racik.dariKode(k.k)
			e.kodeUlang, e.elemenUlang = k.k, if h then h.elemen else { "petir" }
		end
	end
end

-- Pasir Waktu: benda ini berdiri lebih lama. Yang sedang membalik jamnya menggambar aliran pasirnya.
function Efek.lama(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if not e then
		return
	end
	e.angka = table.clone(e.angka)
	e.angka.lama = k.l + (e.mulai - (e.lahirnya or e.mulai))
	e.lama = nil
	for _, q in self.urut do
		if q.angka.panjangkan and q.pemilik == e.pemilik then
			q.tujuan = q.tujuan or {}
			table.insert(q.tujuan, { p = e.letak })
		end
	end
	self.sisa:tambah("cincin", kini, { p = e.letak + V(0, 2, 0), r = 6, arah = V(0, 1, 0), rupa = "tanah_pusar" })
	self.kit:partikel("kerlip", e.letak + V(0, 3, 0), 14, V(0, 1, 0), 1.1)
end

-- Kilat menyambar jalur sabit yang baru lewat
function Efek.jalur(self: any, k: any, kini: number)
	local ke = k.b - k.a
	local n = math.clamp(math.floor(ke.Magnitude / 15), 2, 6)
	for i = 1, n do
		local p = k.a + ke * ((i - 0.5) / n)
		p = V(p.X, self.kit.tinggi(p.X, p.Z), p.Z)
		self.sisa:tambah("kilat", kini + 0.03 * i, { h = { p + V(5, 38, -3), p }, tebal = 1.1, umur = 0.32 })
		self.sisa:tambah("bekas", kini + 0.03 * i, { p = p, r = 6.5, rupa = "sambar", umur = 1.6 })
		self.kit:partikel("percik_petir", p + V(0, 1, 0), 9, V(0, 1, 0), 1)
		self.kit:partikel("kilat_petir", p + V(0, 2, 0), 1, V(0, 1, 0), 0.9)
	end
	local t = k.a + ke / 2
	self.kit:cahaya(t + V(0, 6, 0), Hiasan.CORAK.petir.cahaya, 6, 70, 0.2)
	self.kit:bunyi("petir", t, 1)
	self.kit:getar(0.5, t)
	self.kit:jeda(0.05, t)
end

-- Jurus yang jatuh dari langit baru saja mendarat
function Efek.mendarat(self: any, k: any, kini: number)
	local e = self.jurus[k.id]
	if e then
		e.darat = kini
	end
end

-- Benda berdiri terkikis peluru
function Efek.tahan(self: any, k: any)
	local e = self.jurus[k.id]
	local c = Hiasan.CORAK[if e then e.elemen[1] else "es"]
	self.kit:partikel(c.percik, k.a, 8, V(0, 1, 0), 0.8)
	self.kit:partikel(c.awan, k.a, 2, V(0, 1, 0), 0.5)
	if e then
		e.goyah = self.kit.kini
	end
end

-- Batu Melayang tinggal n
function Efek.tinggal(self: any, k: any)
	local e = self.jurus[k.id]
	if e then
		e.isi = k.n
		e.sisaDi = if k.a then { a = k.a, t = self.kit.kini, n = k.n } else nil -- tempat benda yang baru terpakai
	end
end

-- Mantra yang sedang disusun putus
function Efek.putus(self: any, p: Vector3, kini: number)
	self.sisa:tambah("cincin", kini, { p = p + V(0, 1.5, 0), r = 4, arah = V(0, 0, 1), rupa = "petir_pusar" })
	self.kit:partikel("sengat", p + V(0, 1.5, 0), 6, V(0, 1, 0), 1)
	self.kit:partikel("percik_petir", p + V(0, 1.5, 0), 10, V(0, 1, 0), 0.8)
	self.kit:bunyi("petir", p, 0.5)
end

-- Kilat dan percikan di badan yang terkena. elemen = isi jurusnya, s = siapa yang kena
function Efek.kena(self: any, id: number?, p: Vector3, luka: number, s: number?)
	local e = id and self.jurus[id]
	if e and not e.kenai then
		-- kait dan rantai menempel ke yang pertama kena
		e.kenai = { s = s, p = p, t = self.kit.kini }
		e.sasaranKini = function(): Vector3?
			return if self.letakSasaran and s then self.letakSasaran(s) else nil
		end
	end
	local el = if e then e.elemen[#e.elemen] else (id and self.lalu[id]) or "api"
	local c = Hiasan.CORAK[el]
	local s = math.clamp(0.35 + luka / 22, 0.35, 1.1)
	self.kit:partikel(c.kilat, p, 1, V(0, 1, 0), s)
	self.kit:partikel(c.percik, p, 3 + math.min(9, math.floor(luka / 1.6)), V(0, 1, 0), 0.6 + s * 0.4)
	self.kit:bunyi("kena", p, 0.4 + 0.4 * s)
	if luka >= 7 then
		self.kit:getar(0.12 + luka / 80, p)
		self.kit:jeda(0.03, p)
	end
end

local function gambarHiasan(self: any, e: any, kini: number, m: number, umur: number, kecil: number)
	local kit = self.kit
	for urutan, el in e.elemen do
		if not Bentuk.perluHiasan(e, el, m) then
			continue
		end
		local n = Bentuk.JUMLAH[e.bentuk]
		if #e.elemen > 1 then
			n = math.ceil(n * 0.72)
		end
		-- asal hiasan: jurus lama yang memuat elemen ini
		local dulu
		for _, q in e.ubah or {} do
			if table.find(q.e.elemen, el) then
				dulu = q
				break
			end
		end
		for i = 1, n do
			local nomor = i + (urutan - 1) * 0.5
			local cf, s, layang = Bentuk.Susun[e.bentuk](kit, e, nomor, n + (urutan - 1) * 0.5, umur)
			s *= kecil
			if dulu and m < 1 then
				local cf0, s0, layang0 = Bentuk.Susun[dulu.e.bentuk](kit, dulu.e, i, n, dulu.umur)
				-- berangkat satu per satu dan melengkung ke atas di tengah jalan
				local u = Hiasan.lunak(math.clamp(m * 1.5 - 0.5 * (i - 1) / n, 0, 1))
				cf = cf0:Lerp(cf, u) + V(0, 3.2 * math.sin(u * math.pi), 0)
				s = s0 + (s - s0) * u
				layang = if u < 0.5 then layang0 else layang
			end
			if s > 0.08 then
				(if layang then Hiasan.layang[el] else Hiasan[el])(kit, cf, s, kini, i + urutan * 20)
			end
		end
	end
end

function Efek.gambar(self: any, kini: number)
	local kit = self.kit
	kit.kini = kini
	for i = #self.urut, 1, -1 do
		local e = self.urut[i]
		local kecil = 1
		if e.tutup then
			kecil = 1 - (kini - e.tutup) / TUTUP
			if kecil <= 0 then
				table.remove(self.urut, i)
				continue
			end
		else
			e.letak = self:letak(e, kini)
			e.badan = self.letakPemain(e.pemilik) or e.badan
			if e.geserDari then
				local u = (kini - e.geserMulai) / 0.3
				if u < 1 then
					e.letak = e.geserDari:Lerp(e.letak, Hiasan.lunak(u))
				else
					e.geserDari = nil
				end
			end
			if e.kenai and self.letakSasaran and e.kenai.s then
				e.kenai.p = self.letakSasaran(e.kenai.s) or e.kenai.p
			end
			if e.bentuk == "terjang" then
				local cf = self.letakPemain(e.pemilik)
				if cf and not e.ke then
					local d = cf.LookVector
					e.arah = V(d.X, 0, d.Z)
				end
			end
			-- kabar habisnya hilang di jalan: jangan menyala selamanya
			if kini > e.mulai + (e.lama or e.angka.lama) + 2 then
				self:buang(e)
				continue
			end
		end
		local umur = kini - (e.lahirnya or e.mulai)
		if TINGGAL[e.bentuk] and umur < SEGEL and self.seteru and self.seteru(e.pemilik) then
			-- masih bersegel: belum bisa dipakai combo oleh kita. Cincinnya menutup lalu pecah saat segelnya lepas
			local u = umur / SEGEL
			local r = (e.angka.r or e.angka.lebar / 2) * (1.7 - 0.6 * u)
			Hiasan.alas(kit, "lingkar_putih", e.letak, r, -kini * 4, 1, 0.5)
			Hiasan.alas(kit, "lingkar_putih", e.letak, r * 0.86, kini * 5, 0.7, 0.55)
		end
		local khas = Khas.cari(e.hasil)
		if khas then
			if not e.tutup then
				khas(kit, e, umur, if e.ubah then math.clamp((kini - e.tampil) / UBAH, 0, 1) else 1, kini)
				kit:cahaya(e.letak + V(0, 4, 0), Hiasan.CORAK[e.elemen[1]].cahaya, 2.4, 34)
			end
			continue
		end
		local asliAngka = e.angka
		if asliAngka.tumbuh or asliAngka.musim then
			-- area yang melebar, dan lantai yang berganti musim tiap detik
			e.angka = table.clone(asliAngka)
			e.angka.r = Khas.jari(asliAngka, umur)
			if asliAngka.musim then
				local d = asliAngka.detak
				local ke = math.max(0, math.floor((umur - asliAngka.tunda) / d[1]))
				e.semua = e.semua or e.elemen
				e.elemen = { if ke % 2 == 0 then "api" else "es" }
				if ke ~= e.musimLalu then
					e.musimLalu = ke
					e.catat.tumbuh = nil
					self.sisa:tambah("cincin", kini, { p = e.letak + V(0, 0.8, 0), r = asliAngka.r, arah = V(0, 1, 0), rupa = Hiasan.CORAK[e.elemen[1]].pusar })
				end
			end
		end
		local m = if e.ubah then math.clamp((kini - e.tampil) / UBAH, 0, 1) else 1
		if e.tutup then
			if e.bentuk == "tornado" then
				local a = table.clone(e.angka)
				a.r, a.tinggi = a.r * kecil, a.tinggi * kecil
				local asli = e.angka
				e.angka = a
				Bentuk.Badan.tornado(kit, e, umur, m, kini)
				gambarHiasan(self, e, kini, m, umur, kecil)
				e.angka = asli
			else
				gambarHiasan(self, e, kini, 1, umur, kecil)
			end
		else
			Bentuk.Badan[e.bentuk](kit, e, umur, m, kini)
			gambarHiasan(self, e, kini, m, umur, 1)
			if e.angka.jejak and umur > 0.03 then
				-- garis api tumbuh di belakang tebasannya
				local ke = e.letak - e.asal
				for k = 1, math.min(8, math.floor(ke.Magnitude / 9)) do
					Hiasan.alas(kit, "gosong", e.asal + ke.Unit * (k * 9 - 4.5), 4.6, k * 2, 1)
				end
				local tengah = e.asal + ke / 2
				kit:sembur(e.id .. "garis", "kobar", hadapDatar(V(tengah.X, kit.tinggi(tengah.X, tengah.Z) + 2.4, tengah.Z), ke), V(1.2, 0.4, ke.Magnitude), ke.Magnitude * 0.55, 0.8)
			end
			if e.bentuk == "tornado" and #e.elemen == 2 and table.find(e.elemen, "api") then
				Khas.intiTornado(kit, e, umur, m, kini)
			end
			if e.bentuk == "tornado" then
				kit:dengung(e.id, e.letak + V(0, 5, 0))
			end
			for k, el in e.elemen do
				if k <= 2 then
					kit:cahaya(e.letak + V(0, 3, 0), Hiasan.CORAK[el].cahaya, (if el == "api" then 2.6 + 0.5 * math.sin(kini * 17) + 0.3 * math.sin(kini * 29) else 1.6), 30)
				end
			end
		end
		e.angka = asliAngka
		if e.semua then
			e.elemen = e.semua
		end
	end
	self.sisa:gambar(kit, kini)
end

return Efek

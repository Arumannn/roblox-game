--!strict
-- Mengurus semua jurus yang sedang tampak: lahir, berubah saat bergabung, dan pecah.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Racik = require(bersama:WaitForChild("Racik")) :: any
local Lintas = require(bersama:WaitForChild("Lintas")) :: any
local Bentuk = require(script.Bentuk) :: any
local Hiasan = require(script.Hiasan) :: any
local Sisa = require(script.Sisa) :: any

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
	return setmetatable({ kit = kit, letakPemain = letakPemain, jurus = {} :: { [number]: any }, lalu = {} :: { [number]: string }, urut = {} :: { any }, sisa = Sisa.baru() }, Efek)
end

function Efek.letak(self: any, e: any, kini: number): Vector3
	if e.bentuk == "terjang" then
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
	}, Jurus) :: any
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
	elseif e.bentuk == "slash" or e.bentuk == "bola" then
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

-- Tarikan tornado lawan terdekat pada badan di titik p: ke dalam sambil ikut berputar, sama dengan tarikan boneka di server
function Efek.tarikan(self: any, p: Vector3, saya: number, kini: number): Vector3?
	for _, e in self.urut do
		if e.bentuk == "tornado" and e.pemilik ~= saya then
			local q = self:letak(e, kini)
			local ke = V(q.X - p.X, 0, q.Z - p.Z)
			local d = ke.Magnitude
			if d > 0.5 and d < e.angka.r + 2 then
				local u = ke / d
				return u * (if d > e.angka.r * 0.35 then 11 else 0) + V(-u.Z, 0, u.X) * 8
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

-- Kilat dan percikan di badan yang terkena. elemen = isi jurusnya
function Efek.kena(self: any, id: number?, p: Vector3, luka: number)
	local e = id and self.jurus[id]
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
			if e.bentuk == "terjang" then
				local cf = self.letakPemain(e.pemilik)
				if cf then
					local d = cf.LookVector
					e.arah = V(d.X, 0, d.Z)
				end
			end
			-- kabar habisnya hilang di jalan: jangan menyala selamanya
			if kini > e.mulai + e.angka.lama + 2 then
				self:buang(e)
				continue
			end
		end
		local umur = kini - e.mulai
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
			if e.bentuk == "tornado" then
				kit:dengung(e.id, e.letak + V(0, 5, 0))
			end
			for k, el in e.elemen do
				if k <= 2 then
					kit:cahaya(e.letak + V(0, 3, 0), Hiasan.CORAK[el].cahaya, (if el == "api" then 2.6 + 0.5 * math.sin(kini * 17) + 0.3 * math.sin(kini * 29) else 1.6), 30)
				end
			end
		end
	end
	self.sisa:gambar(kit, kini)
end

return Efek

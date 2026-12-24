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
	return setmetatable({ kit = kit, letakPemain = letakPemain, jurus = {} :: { [number]: any }, urut = {} :: { any }, sisa = Sisa.baru() }, Efek)
end

function Efek.letak(self: any, e: any, kini: number): Vector3
	if e.bentuk == "terjang" then
		local cf = self.letakPemain(e.pemilik)
		return if cf then cf.Position else e.letak
	end
	return Lintas.letak(e.bentuk, e.angka, e.asal, e.arah, kini - e.mulai, self.kit.tinggi)
end

function Efek.lahir(self: any, k: any, kini: number): any?
	local hasil = Racik.dariKode(k.k)
	if not hasil then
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
		self.sisa:tambah("cincin", kini, { p = V(p.X, self.kit.tinggi(p.X, p.Z), p.Z), r = 9, rupa = "putih" })
		self.kit:partikel("kerlip", p, 12, V(0, 1, 0))
		self.kit:bunyi("gabung", p, 1)
		self.kit:getar(0.35, p)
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

function Efek.buang(self: any, e: any)
	self.jurus[e.id] = nil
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
				local q = p + kanan * (i * a.lebar / 3)
				self.sisa:tambah(e.elemen[(i + 1) % #e.elemen + 1], kini, { p = V(q.X, kit.tinggi(q.X, q.Z) + a.tinggi * 0.4, q.Z), r = r })
			end
			kit:partikel(Hiasan.CORAK[e.elemen[1]].partikel, pusat, 10, V(0, 1, 0))
			kit:bunyi(Hiasan.CORAK[e.elemen[#e.elemen]].pecah, pusat, 0.8)
			kit:getar(0.3, pusat)
		else
			self.sisa:pecah(kit, kini, pusat, e.elemen, r)
			if #e.elemen > 1 then
				self.sisa:tambah("bekas", kini, { p = V(p.X, kit.tinggi(p.X, p.Z), p.Z), r = r * 0.9, rupa = if table.find(e.elemen, "es") then "putih" else "api_tua" })
			end
			if #e.elemen >= 3 then
				self.sisa:tambah("putih", kini, { p = pusat, dasar = V(p.X, kit.tinggi(p.X, p.Z) + 0.3, p.Z), r = r })
			end
		end
	elseif e.bentuk == "slash" then
		kit:partikel(Hiasan.CORAK[e.elemen[1]].halus, p + V(0, 2.5, 0), 6, e.arah)
	elseif e.bentuk ~= "terjang" then
		for i, el in e.elemen do
			kit:partikel(Hiasan.CORAK[el].halus, p + V(0, 2 * i, 0), 6, V(0, 1, 0))
		end
		-- menyusut sebentar, bukan hilang mendadak
		e.tutup = kini
		e.letak = p
		table.insert(self.urut, e)
	end
end

local TUTUP = 0.35

local function gambarHiasan(self: any, e: any, kini: number, m: number, umur: number, kecil: number)
	local kit = self.kit
	for urutan, el in e.elemen do
		if not Bentuk.perluHiasan(e, el) then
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
				-- garis api tumbuh di belakang sabit
				local ke = e.letak - e.asal
				local n = math.min(14, math.floor(ke.Magnitude / 4))
				for k = 1, n do
					local q = e.asal + ke * ((k - 0.5) / math.max(n, 1))
					Hiasan.api(kit, CFrame.new(q.X, kit.tinggi(q.X, q.Z) - 0.1, q.Z), 1.9, kini, k)
				end
			end
			if e.bentuk == "tornado" then
				kit:dengung(e.id, e.letak + V(0, 5, 0))
			end
			for k, el in e.elemen do
				if k <= 2 then
					kit:cahaya(e.letak + V(0, 3, 0), Hiasan.CORAK[el].cahaya, if el == "api" then 2.4 else 1.4, 26)
				end
			end
		end
	end
	self.sisa:gambar(kit, kini)
end

return Efek

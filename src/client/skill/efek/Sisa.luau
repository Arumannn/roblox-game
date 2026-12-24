--!strict
-- Yang tertinggal sebentar: ledakan, serpihan terlempar, bekas di tanah, jejak. Tiap sisa punya umur dan hilang sendiri.
local Hiasan = require(script.Parent.Hiasan) :: any
local acak, lunak, alas = Hiasan.acak, Hiasan.lunak, Hiasan.alas

local Sisa = {}
local sin, cos = math.sin, math.cos
local V = Vector3.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, s: any, u: number, t: number) -> () } = {}
local UMUR = { api = 0.42, angin = 0.55, es = 0.95, tiang = 0.5, garis = 3, pijak = 3, bekas = 2.8, kumpul = 0.35 }

-- lidah api memancar ke segala arah lalu menyusut, di bawah gumpalan ledakannya
function Gambar.api(kit, s, u, t)
	local besar = lunak(u * 6) * (1 - lunak((u - 0.3) / 0.7))
	local n = 9
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local arah = V(cos(a), 0.05 + 1.1 * acak(i * 3 + s.benih * 7), sin(a)).Unit
		local p = s.p + arah * s.r * (0.05 + 0.55 * lunak(u * 2))
		local h = s.r * 0.30 * besar * (0.8 + 0.5 * acak(i + 20))
		kit:utuh("lidah", "api", CFrame.lookAt(p, p + arah) * PUTAR(-1.5708, 0, 0) * PUTAR(0, t * 7 + i, 0), V(h * 1.15, h, h * 1.15))
	end
end

function Gambar.angin(kit, s, u, t)
	local buka = 1 - (1 - u) ^ 3
	for i = 1, 3 do
		local r = s.r * (0.3 + 0.95 * buka) * (0.62 + 0.2 * i)
		kit:utuh("rok", if i == 2 then "angin_dua" else "angin_pusar", CFrame.new(s.p + V(0, i * 0.7 - 2, 0)) * PUTAR(0.08 * i, t * (8 + i) + i * 1.6, 0), V(r, s.r * (0.5 + 0.3 * i) * (1 - 0.5 * buka), r), 1 - lunak(u * 1.2 - 0.2))
	end
end

function Gambar.es(kit, s, u, t)
	local n = s.n or 14
	local umur = u * UMUR.es
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local laju = s.r * (1.3 + 1.7 * acak(i + 5))
		local arah = V(cos(a) * laju, s.r * (1.0 + 1.5 * acak(i + 11)), sin(a) * laju)
		local p = s.p + arah * umur * (1 - 0.35 * umur) + V(0, -30 * umur * umur, 0)
		if p.Y > s.p.Y - 7 then
			local b = (0.5 + 0.8 * acak(i + 2)) * (1 - lunak((u - 0.55) / 0.45)) * math.clamp(s.r / 6, 0.6, 1.9)
			kit:utuh("serpih", if i % 3 == 0 then "es_terang" else "es", CFrame.new(p) * PUTAR(umur * 11 + i, i, umur * 8), V(b, b * 1.7, b))
		end
	end
end

-- tiang tenaga untuk jurus gabungan: cincin tinggi yang melesat ke atas dan memudar
function Gambar.tiang(kit, s, u, t)
	local buka = 1 - (1 - u) ^ 2.5
	for k, rupa in s.rupa do
		local r = s.r * (0.35 + 0.75 * buka) * (1 - 0.22 * (k - 1))
		kit:utuh("rok", rupa, CFrame.new(s.p) * PUTAR(0, t * (9 + 3 * k), 0), V(r, s.r * (1.4 + 2.0 * buka) * (0.8 + 0.3 * k), r), 1 - lunak((u - 0.25) / 0.75))
	end
end

-- garis api bekas Slash Api
function Gambar.garis(kit, s, u, t)
	local ke = s.b - s.p
	local n = math.clamp(math.floor(ke.Magnitude / 9), 1, 8)
	local besar = 1 - lunak((u - 0.7) / 0.3)
	for i = 1, n do
		local q = s.p + ke * ((i - 0.5) / n)
		alas(kit, "gosong", q, 4.6, i * 2 + s.benih, besar)
	end
	local tengah = s.p + ke / 2
	tengah = V(tengah.X, kit.tinggi(tengah.X, tengah.Z) + 2.4, tengah.Z)
	local cf = CFrame.lookAt(tengah, V(s.b.X, tengah.Y, s.b.Z))
	kit:sembur("garis" .. s.nomor, "kobar", cf, V(1.2, 0.4, ke.Magnitude), 4.6 * n * besar, 0.8)
	kit:sembur("garisbara" .. s.nomor, "bara", cf, V(1.4, 0.4, ke.Magnitude), 2.4 * n * besar, 1)
end

function Gambar.pijak(kit, s, u, t)
	alas(kit, "beku", s.p, s.r * Hiasan.kenyal(u * 14), s.putar, 1 - lunak((u - 0.6) / 0.4), 0.18)
end

-- bekas di tanah: gosong atau beku, dengan garis retak menyala untuk jurus gabungan
function Gambar.bekas(kit, s, u, t)
	local pudar = 1 - lunak((u - 0.45) / 0.55)
	alas(kit, s.rupa, s.p, s.r * (if s.lanjut then 1.02 else lunak(u * 16)), s.benih, pudar)
	if s.retak then
		local r = s.r * 0.95 * lunak(u * 14)
		kit:utuh("retak", s.retak, Hiasan.datar(kit, s.p, r, 0.2) * PUTAR(0, s.benih, 0), V(r, 2.4 * pudar + 0.05, r), 1 - lunak(u * 1.8 - 0.4))
	end
end

-- dua jurus tersedot ke satu titik tepat sebelum bentuk barunya mekar
function Gambar.kumpul(kit, s, u, t)
	for k, rupa in s.rupa do
		local r = s.r * (1.15 - 0.85 * lunak(u)) * (1 - 0.2 * (k - 1))
		alas(kit, rupa, s.p, r, t * (if k % 2 == 0 then -7 else 7), 1 - lunak((u - 0.7) / 0.3), 0.3 + 0.12 * k)
	end
	kit:sembur("kumpul" .. s.nomor, "serap", CFrame.new(s.p + V(0, 3, 0)), V(9, 9, 9), 90, 1.5)
end

function Sisa.baru(): any
	return setmetatable({ isi = {} :: { any }, nomor = 0 }, { __index = Sisa })
end

function Sisa.tambah(self: any, jenis: string, kini: number, s: any)
	self.nomor += 1
	s.jenis, s.mulai, s.benih, s.nomor = jenis, kini, s.benih or acak(kini * 3.7 + self.nomor) * 6.28, self.nomor
	-- batas keras supaya layar HP tidak penuh
	if #self.isi >= 36 then
		table.remove(self.isi, 1)
	end
	table.insert(self.isi, s)
	return s
end

function Sisa.gambar(self: any, kit: any, kini: number)
	for i = #self.isi, 1, -1 do
		local s = self.isi[i]
		local u = (kini - s.mulai) / (s.umur or UMUR[s.jenis])
		if u >= 1 then
			table.remove(self.isi, i)
		elseif u >= 0 then
			Gambar[s.jenis](kit, s, u, kini)
		end
	end
end

-- Hantaman: kilat, gelombang, isi elemennya, lalu bekas. Jurus gabungan lebih besar dan punya tiang tenaga.
function Sisa.pecah(self: any, kit: any, kini: number, p: Vector3, elemen: { string }, r: number)
	local dasar = V(p.X, kit.tinggi(p.X, p.Z), p.Z)
	local combo = #elemen > 1
	local s = math.clamp(r / 7, 0.55, 2.4)
	local tanah = p.Y - dasar.Y < r * 1.2
	local c1 = Hiasan.CORAK[elemen[1]]
	kit:partikel(c1.kilat, p, 1, ATAS, s * (if combo then 1.5 else 1.05))
	if tanah then
		for k, e in elemen do
			kit:partikel(Hiasan.CORAK[e].gelombang, dasar + V(0, 0.4 + 0.3 * k, 0), 1, ATAS, r / 9 * (1.25 - 0.25 * k))
		end
	end
	for k, e in elemen do
		local c = Hiasan.CORAK[e]
		self:tambah(e, kini, { p = p, r = r })
		kit:partikel(c.percik, p, if combo then 20 else 12, ATAS, s)
		kit:partikel(c.kecil, p, if combo then 16 else 10, ATAS, 1.2)
		kit:partikel(c.awan, p, if e == "angin" then 7 else 5, ATAS, s)
		if e == "api" then
			kit:partikel("ledakan", p, 1, ATAS, s * 1.15)
			for i = 1, if combo then 5 else 3 do
				local a = i * 2.1 + kini
				kit:partikel("ledakan", p + V(cos(a), 0.3 * sin(i * 3), sin(a)) * r * 0.42, 1, ATAS, s * 0.72)
			end
		end
		if tanah and c.bekas then
			self:tambah("bekas", kini, { p = dasar, r = r * (if combo then 1.05 else 0.9), rupa = c.bekas, retak = if combo and k == 1 then c.retak else nil })
		end
		kit:bunyi(c.pecah, p, if combo then 0.9 else 0.7)
		kit:cahaya(p, c.cahaya, if combo then 5 else 3, r * 3.5, 0.28)
	end
	if combo then
		local rupa = {}
		for _, e in elemen do
			table.insert(rupa, Hiasan.CORAK[e].pusar)
		end
		self:tambah("tiang", kini, { p = dasar, r = r * 0.8, rupa = rupa })
	end
	kit:getar(math.clamp(r / (if combo then 11 else 16), 0.12, 1), p)
	kit:jeda(if #elemen > 2 then 0.11 elseif combo then 0.075 elseif r >= 5 then 0.04 else 0, p)
end

return Sisa

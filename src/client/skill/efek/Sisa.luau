--!strict
-- Yang tertinggal sebentar: ledakan, serpihan terlempar, garis api, jejak es. Tiap sisa punya umur dan hilang sendiri.
local Hiasan = require(script.Parent.Hiasan) :: any
local acak, lunak = Hiasan.acak, Hiasan.lunak

local Sisa = {}
local sin, cos = math.sin, math.cos
local V = Vector3.new
local PUTAR = CFrame.Angles

local Gambar: { [string]: (kit: any, s: any, u: number, t: number) -> () } = {}
local UMUR = { api = 0.55, angin = 0.6, es = 0.8, putih = 0.7, garis = 3, pijak = 3, cincin = 0.45, bekas = 2.2, kobar = 0.4 }

-- lidah api memancar ke segala arah lalu menyusut
function Gambar.api(kit, s, u, t)
	local r = s.r
	local besar = lunak(u * 5) * (1 - lunak((u - 0.35) / 0.65))
	kit:utuh("bola", "api_inti", CFrame.new(s.p) * PUTAR(0, t * 5, 0), V(1, 1, 1) * r * 0.36 * besar)
	local n = 14
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local naik = -0.15 + 1.5 * acak(i * 3 + s.benih * 7)
		local arah = V(cos(a), naik, sin(a)).Unit
		local p = s.p + arah * r * (0.08 + 0.45 * lunak(u * 2.2))
		local h = r * 0.62 * besar * (0.8 + 0.5 * acak(i + 20))
		-- +Y lidah searah lemparannya
		local cf = CFrame.lookAt(p, p + arah) * PUTAR(-1.5708, 0, 0)
		kit:utuh("lidah", if i % 3 == 0 then "api_inti" elseif i % 3 == 1 then "api" else "api_tua", cf, V(1, 1, 1) * h / 2.35 * 1.5)
	end
end

function Gambar.angin(kit, s, u, t)
	local buka = lunak(u * 1.6)
	local tipis = 1 - lunak((u - 0.4) / 0.6)
	for i = 1, 4 do
		local r = s.r * (0.35 + 0.65 * buka) * (0.7 + 0.12 * i)
		kit:utuh("pita", if i % 2 == 0 then "angin_dua" else "angin", CFrame.new(s.p + V(0, i * 0.55 - 1, 0)) * PUTAR(0.12 * i, t * (6 + i) + i * 1.6, 0), V(r, s.r * 0.75 * tipis, r))
	end
end

function Gambar.es(kit, s, u, t)
	local n = s.n or 12
	local umur = u * UMUR.es
	for i = 1, n do
		local a = i / n * 6.283 + s.benih
		local laju = s.r * (1.2 + 1.3 * acak(i + 5))
		local arah = V(cos(a) * laju, s.r * (0.9 + 1.2 * acak(i + 11)), sin(a) * laju)
		local p = s.p + arah * umur + V(0, -26 * umur * umur, 0)
		if p.Y > s.p.Y - 6 then
			local b = (0.45 + 0.6 * acak(i + 2)) * (1 - lunak((u - 0.5) / 0.5)) * math.clamp(s.r / 6, 0.6, 1.7)
			kit:utuh("serpih", if i % 3 == 0 then "es_inti" else "es", CFrame.new(p) * PUTAR(umur * 9 + i, i, umur * 7), V(b, b * 1.5, b))
		end
	end
end

function Gambar.putih(kit, s, u, t)
	local b = s.r * lunak(u * 3) * (1 - lunak((u - 0.3) / 0.7))
	kit:utuh("bola", "putih", CFrame.new(s.p), V(b, b * 1.25, b) * 0.6)
	local c = s.r * (0.4 + 1.1 * lunak(u * 1.4))
	kit:utuh("cincin", "putih", CFrame.new(s.dasar or s.p), V(c, 14 * (1 - u), c))
end

function Gambar.cincin(kit, s, u, t)
	local r = s.r * (0.3 + 0.8 * lunak(u * 1.3))
	kit:utuh("cincin", s.rupa, Hiasan.datar(kit, s.p, r, 0.3), V(r, 16 * (1 - u), r))
end

-- garis api: lidah kecil sepanjang bekas Slash Api
function Gambar.garis(kit, s, u, t)
	local ke = s.b - s.p
	local n = math.clamp(math.floor(ke.Magnitude / 4), 1, 16)
	local besar = 1 - lunak((u - 0.7) / 0.3)
	for i = 1, n do
		local q = s.p + ke * ((i - 0.5) / n)
		local h = (1.5 + 0.9 * acak(i)) * besar
		Hiasan.api(kit, CFrame.new(q.X + (acak(i + 40) - 0.5) * 1.4, kit.tinggi(q.X, q.Z) - 0.1, q.Z), h, t, i)
	end
end

function Gambar.pijak(kit, s, u, t)
	local b = s.r * Hiasan.kenyal(u * 12) * (1 - lunak((u - 0.82) / 0.18))
	kit:utuh("lempeng", "es", s.cf, V(b, 1.6, b))
end

-- retakan yang tertinggal di tanah
function Gambar.bekas(kit, s, u, t)
	local r = s.r * lunak(u * 14)
	kit:utuh("retak", s.rupa, Hiasan.datar(kit, s.p, r, 0.15) * PUTAR(0, s.benih, 0), V(r, 2.4 * (1 - lunak((u - 0.6) / 0.4)) + 0.05, r))
end

function Gambar.kobar(kit, s, u, t)
	Hiasan.api(kit, CFrame.new(s.p), s.r * (1 - lunak(u)), t, s.i)
end

function Sisa.baru(): any
	return setmetatable({ isi = {} :: { any } }, { __index = Sisa })
end

function Sisa.tambah(self: any, jenis: string, kini: number, s: any)
	s.jenis, s.mulai, s.benih = jenis, kini, s.benih or acak(kini * 3.7 + #self.isi) * 6.28
	-- batas keras supaya layar HP tidak penuh
	if #self.isi >= 40 then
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

-- Pecahnya satu jurus menurut elemen isinya
function Sisa.pecah(self: any, kit: any, kini: number, p: Vector3, elemen: { string }, r: number)
	local dasar = V(p.X, kit.tinggi(p.X, p.Z), p.Z)
	for _, e in elemen do
		self:tambah(e, kini, { p = p, r = r })
		local c = Hiasan.CORAK[e]
		kit:partikel(c.partikel, p, 8, V(0, 1, 0))
		kit:partikel(c.halus, p, 5, V(0, 1, 0))
		kit:bunyi(c.pecah, p, 0.8)
		if e == "api" then
			kit:partikel("asap", p, 5, V(0, 1, 0))
		end
		kit:cahaya(p, c.cahaya, 3, r * 3.5, 0.25)
	end
	self:tambah("cincin", kini, { p = dasar, r = r, rupa = Hiasan.CORAK[elemen[#elemen]].tanda })
	kit:getar(math.clamp(r / 14, 0.15, 1), p)
end

return Sisa

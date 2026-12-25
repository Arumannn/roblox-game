--!strict
-- Gambar skill bab 5 bagian kedua: delapan benda yang mengitari badan (cincin segitiga) dan sinar ke segala arah (sinar delapan).
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam

local sin, cos, pi = math.sin, math.cos, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function tubuh(kit, e): (CFrame, Vector3)
	local b = if e.badan then e.badan else hadap(e.letak, e.arah)
	return hadap(b.Position, b.LookVector), pijak(kit, b.Position)
end
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end
local function tegakKe(kit, mesh: string, rupa: string, p: Vector3, arah: Vector3, s: Vector3, putar: number?, pudar: number?)
	local d = arah.Unit
	local cf = if d.Y > 0.999 then CF(p) else CFrame.lookAt(p, p + d) * PUTAR(-pi / 2, 0, 0)
	kit:utuh(mesh, rupa, cf * PUTAR(0, putar or 0, 0), s, pudar)
end
local function ketukanBaru(e): any?
	local n = e.ketukSudah or 0
	if #e.ketukan > n then
		e.ketukSudah = n + 1
		return e.ketukan[n + 1]
	end
	return nil
end
-- benda yang masih tersisa, dan sekali saja saat satu di antaranya baru terpakai
local function tersisa(e, isi: number): (number, any?)
	local n = e.isi or isi
	local d = e.sisaDi
	if d and d ~= e.sisaLalu then
		e.sisaLalu = d
		return n, d
	end
	return n, nil
end
local function putarY(d: Vector3, w: number): Vector3
	return V(d.X * cos(w) - d.Z * sin(w), 0, d.X * sin(w) + d.Z * cos(w))
end

-- ================== Cincin segitiga: delapan benda di sekeliling badan ==================
-- ---------- Mahkota Bara: delapan lilin api di mahkota emas di atas kepala ----------
Gambar["api:cincin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.35) * sisa(umur, a.lama, 0.35)
	local n = e.isi or a.lontar[1]
	local g = CF(f.Position + V(0, 3.9 + 0.15 * sin(t * 2.6), 0)) * PUTAR(0.06 * sin(t * 1.4), t * 1.1, 0.06 * cos(t * 1.7))
	kit:utuh("gelang", "emas", g, V(1.75, 1.5, 1.75) * buka)
	kit:utuh("gelang", "tembaga", g * CF(0, -0.3, 0), V(1.85, 0.9, 1.85) * buka)
	for i = 1, 8 do
		local w = i * pi / 4
		local d = V(cos(w), 0, sin(w))
		-- ujung mahkota: kelopak emas, dan satu bara yang menunggu giliran terbang
		kit:utuh("permata", "emas", g * CF(d * 1.75 + V(0, 0.35, 0)) * PUTAR(0, -w, -0.25), V(0.5, if i % 2 == 0 then 1.25 else 0.9, 0.3) * buka)
		if i <= n then
			local q = (g * CF(d * (2.05 + 0.1 * sin(t * 4 + i)) + V(0, 1.45 + 0.22 * sin(t * 5 + i), 0))).Position
			kit:utuh("bola", "api_bola", CF(q) * PUTAR(t * 4 + i, t * 3, 0), V(0.42, 0.42, 0.42) * buka)
			lidahKe(kit, q - V(0, 0.2, 0), V(0.15 * sin(t * 6 + i), 1, 0.15 * cos(t * 5 + i)), 2.3 * buka, t, i, if i % 2 == 0 then "api_inti" else nil)
		end
	end
	kit:utuh("rok", "api_pusar", CF(f.Position + V(0, 3.9, 0)) * PUTAR(0, t * 5, 0), V(2.9, 2.2, 2.9) * buka, 0.8)
	kit:sembur(e.id .. "bara", "bara", g * CF(0, 1, 0), V(3.4, 0.6, 3.4), (8 + 3 * n) * buka, 0.9)
	alas(kit, "lingkar_api", kaki, 3.4 * buka, t * 1.4, 1, 0.3)
	alas(kit, "cahaya_api", kaki, 5 * buka, 0, 0.7, 0.2)
	if n ~= (e.lilin or n) then
		kit:partikel("kilat", g.Position + V(0, 1.4, 0), 1, ATAS, 0.7)
		kit:partikel("percik", g.Position + V(0, 1.4, 0), 8, ATAS, 0.8)
		kit:bunyi("api", g.Position, 0.5)
	end
	e.lilin = n
end
Habis["api:cincin"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	kit:partikel("bara", f.Position + V(0, 4, 0), 14, ATAS, 1)
	return true
end

-- ---------- Sayap Bilah: delapan bulu angin tajam yang berputar menyilang ----------
local function bulu(kit, g: CFrame, s: number, pudar: number?)
	-- bilah berbentuk bulu: tulang padat dan dua sirip angin
	kit:utuh("sabit", "rusuk_angin", g * PUTAR(0, 0, pi / 2) * PUTAR(0, 0.45, 0), V(0.85, 1.6, 1.0) * s, pudar)
	kit:utuh("tebas", "angin_tebas", g * PUTAR(0, 0, pi / 2) * CF(0, 0, 0.35 * s) * PUTAR(0, 0.45, 0), V(1.15, 7, 1.5) * s, pudar)
	kit:utuh("serpih", "putih", g * CF(0, 0, -0.75 * s) * PUTAR(-pi / 2, 0, 0), V(0.34, 0.75, 0.22) * s, pudar)
end
Gambar["angin:cincin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.35) * sisa(umur, a.lama, 0.35)
	local n, lepas = tersisa(e, a.cincin.isi)
	for i = 1, 8 do
		if i <= n then
			-- dua orbit miring yang bersilangan, empat bulu di masing-masing
			local balik = if i % 2 == 0 then -1 else 1
			local o = CF(f.Position + V(0, 0.3, 0)) * PUTAR(0, 0, 0.42 * balik) * PUTAR(0, balik * t * 3.1 + i * pi / 4, 0)
			bulu(kit, o * CF(3.5 * buka, 0, 0) * PUTAR(0, if balik > 0 then pi else 0, 0), 1.25 * buka)
		end
	end
	for i = -1, 1, 2 do
		kit:utuh("rok", if i < 0 then "angin_dua" else "angin_pusar", CF(f.Position + V(0, 0.1, 0)) * PUTAR(0, 0, 0.42 * i) * PUTAR(0, i * t * 5, 0), V(3.6, 2.2, 3.6) * buka, 0.7)
	end
	alas(kit, "lingkar_angin", kaki, 4 * buka, -t * 2, 1, 0.3)
	kit:sembur(e.id .. "gores", "gores", CF(f.Position), V(6, 3, 6), 18 * buka, 0.8)
	kit:sembur(e.id .. "daun", "daun", CF(f.Position), V(5, 3, 5), 5 * buka, 0.8)
	if lepas then
		kit:partikel("kilat_es", lepas.a, 1, ATAS, 0.9)
		kit:partikel("gores", lepas.a, 14, lepas.a - f.Position, 1.3)
		e.sisa:tambah("cincin", kit.kini, { p = lepas.a, r = 4.5, arah = lepas.a - f.Position, rupa = "angin_pusar" })
		kit:bunyi("angin", lepas.a, 0.9)
	end
end
Habis["angin:cincin"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	kit:partikel("daun", f.Position, 10, ATAS, 1)
	e.sisa:tambah("cincin", kini, { p = f.Position, r = 6, arah = ATAS, rupa = "angin_pusar" })
	return true
end
Gambar["G.bulu"] = function(kit, e, umur, m, t)
	local g = CFrame.lookAt(e.letak, e.letak + e.arah)
	bulu(kit, g * PUTAR(0, 0, t * 14), 1.4)
	kit:utuh("heliks", "angin_tebas", g * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(0.75, 0.85, 0.75), 0.8)
	kit:sembur(e.id .. "gores", "gores", CFrame.lookAt(e.letak, e.letak - e.arah) * PUTAR(-pi / 2, 0, 0), V(0.6, 0.3, 0.6), 30, 0.9)
end
Habis["G.bulu"] = function(kit, e, p, kini, sebab)
	if sebab == "pecah" then
		hantam(kit, e, p, "angin", 2.4, 0.6)
		e.sisa:tambah("cincin", kini, { p = p, r = 4, arah = e.arah, rupa = "angin_pusar" })
	else
		kit:partikel("daun", p, 4, ATAS, 0.8)
	end
	return true
end

-- ---------- Kristal Mengitar: delapan lembing kristal berdiri melingkar, menoleh bersama sebelum terbang ----------
Gambar["es:cincin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.35)
	local pergi = #e.ketukan > 0
	local siap = lunak((umur - a.lama + 0.7) / 0.5) -- menjelang habis ujungnya merunduk ke depan
	if not pergi then
		for i = 1, 8 do
			local w = i * pi / 4 + t * 1.9
			local d = V(cos(w), 0, sin(w))
			local u = kenyal((umur - 0.035 * i) / 0.3)
			local q = f.Position + d * 3.1 * buka + V(0, -0.4 + 0.45 * sin(t * 2.4 + i * 1.57), 0)
			if u > 0.03 then
				local ujung = V(0, 1, 0):Lerp(f.LookVector, siap) + d * 0.12
				tegakKe(kit, "kristal", if i % 2 == 0 then "es" else "es_terang", q - ujung * 1.3, ujung, V(0.95, 1.05, 0.95) * u, i)
				tegakKe(kit, "kristal", "es_terang", q - ujung * 0.9 + d * 0.3, ujung + d * 0.55, V(0.5, 0.5, 0.5) * u, i)
				kit:utuh("rok", "es_pusar", CF(q - V(0, 1.2, 0)) * PUTAR(0, t * 6, 0), V(0.75, 1.5, 0.75) * u, 0.8)
			end
		end
		kit:utuh("rok", "es_pusar_tua", CF(f.Position - V(0, 1.6, 0)) * PUTAR(0, t * 3, 0), V(3.5, 3, 3.5) * buka, 0.7)
	end
	alas(kit, "lingkar_es", kaki, 3.9 * buka, t * 1.9, 1, 0.35)
	alas(kit, "cahaya_es", kaki, 5 * buka, 0, 0.8, 0.2)
	alas(kit, "beku", kaki, 3.6 * buka, t * 0.5, 0.7, 0.15)
	kit:sembur(e.id .. "keping", "keping", CF(f.Position), V(6, 3, 6), 13, 0.8)
end
Habis["es:cincin"] = function(kit, e, p, kini, sebab)
	local f = tubuh(kit, e)
	if sebab == "lepas" then
		local d = if e.ketukan[1] then e.ketukan[1].d else f.LookVector
		kit:partikel("kilat_es", f.Position + d * 3, 1, ATAS, 1.3)
		kit:partikel("percik_es", f.Position + d * 3, 20, d, 1.3)
		kit:partikel("kabut", f.Position + d * 2, 5, d, 1)
		e.sisa:tambah("cincin", kini, { p = f.Position + d * 2, r = 7, arah = d, rupa = "es_pusar" })
		kit:bunyi("es", f.Position, 1)
		kit:getar(0.3, f.Position)
		kit:jeda(0.05, f.Position)
	else
		kit:partikel("keping", f.Position, 14, ATAS, 1)
	end
	return true
end
Gambar["G.kristalputar"] = function(kit, e, umur, m, t)
	local g = CFrame.lookAt(e.letak, e.letak + e.arah)
	local s = kenyal(umur / 0.1)
	kit:utuh("kristal", "es_terang", g * CF(0, 0, 1.5) * PUTAR(-pi / 2, t * 16, 0), V(1.15, 1.2, 1.15) * s)
	kit:utuh("rok", "es_pusar", g * CF(0, 0, 1.1) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 20, 0), V(0.85, 2.4, 0.85) * s, 0.8)
	kit:sembur(e.id .. "keping", "keping", CF(e.letak), V(0.7, 0.7, 0.7), 24, 0.7)
	kit:sembur(e.id .. "kabut", "kabut", CF(e.letak), V(0.6, 0.6, 0.6), 7, 0.4)
end
Habis["G.kristalputar"] = function(kit, e, p, kini, sebab)
	kit:partikel("percik_es", p, 7, -e.arah, 0.9)
	kit:partikel("keping", p, 7, ATAS, 0.9)
	if sebab == "pecah" then
		kit:partikel("kilat_es", p, 1, ATAS, 0.6)
		e.sisa:tambah("es", kini, { p = p, r = 2.6, n = 6 })
	end
	return true
end

-- ---------- Cincin Guntur: delapan genderang dewa petir di belakang punggung ----------
Gambar["petir:cincin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.4) * sisa(umur, a.lama, 0.35)
	local n, lepas = tersisa(e, a.cincin.isi)
	-- lingkaran tegak di punggung, menghadap ke belakang supaya terbaca dari kamera pemain
	local g = f * CF(0, 1.5, 1.7) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 0.5, 0)
	kit:utuh("gelang", "besi_hitam", g, V(3.0, 1.0, 3.0) * buka)
	kit:utuh("gelang", "tembaga", g, V(2.55, 0.7, 2.55) * buka)
	local ketuk = math.floor(t * 5) % 8 + 1 -- pukulan berkeliling dari genderang ke genderang
	local lalu: Vector3? = nil
	for i = 1, 8 do
		local w = i * pi / 4
		local h = g * CF(cos(w) * 3.0 * buka, 0, sin(w) * 3.0 * buka)
		local hidup = i <= n
		local s = 0.95 * buka * (if hidup and i == ketuk then 1.18 else 1)
		-- genderang: tabung gelap berbibir tembaga, kulitnya menyala kalau masih berisi
		kit:utuh("bola", "besi_hitam", h, V(0.96, 0.5, 0.96) * s)
		kit:utuh("gelang", "tembaga", h * CF(0, 0.32 * s, 0), V(0.86, 0.6, 0.86) * s)
		if hidup then
			kit:utuh("bola", if i == ketuk then "putih" else "emas", h * CF(0, 0.36 * s, 0), V(0.8, 0.2, 0.8) * s)
			kit:utuh("retak", "retak_petir", h * CF(0, 0.6 * s, 0) * PUTAR(0, i, 0), V(0.72, 1, 0.72) * s)
			if lalu and (i + math.floor(t * 9)) % 3 == 0 then
				sambung(kit, lalu, h.Position, 0.35, t, i, buka)
			end
		end
		lalu = h.Position
	end
	kit:utuh("rok", "petir_pusar", g * PUTAR(0, t * 3, 0), V(3.9, 1.3, 3.9) * buka, 0.75)
	alas(kit, "lingkar_petir", kaki, a.sengat.jari * buka, t * 1.2, 0.7, 0.35)
	alas(kit, "cahaya_petir", kaki, 5 * buka, 0, 0.8, 0.2)
	kit:sembur(e.id .. "sengat", "sengat", g, V(6, 0.6, 6), 12 * buka, 0.7)
	if e:tiap("dung", kit.kini, 0.9) then
		e.sisa:tambah("cincin", kit.kini, { p = kaki + V(0, 0.8, 0), r = a.sengat.jari * 1.1, arah = ATAS, rupa = "petir_pusar" })
		kit:partikel("percik_petir", g.Position, 7, ATAS, 0.8)
		kit:bunyi("petir", g.Position, 0.35)
	end
	if lepas then
		sambung(kit, g.Position, lepas.a, 1.3, t, 1)
		e.sisa:tambah("kilat", kit.kini, { h = { g.Position, lepas.a }, tebal = 1.2, umur = 0.35 })
		kit:partikel("kilat_petir", lepas.a, 1, ATAS, 1)
		kit:partikel("percik_petir", lepas.a, 14, ATAS, 1)
		kit:bunyi("petir", lepas.a, 0.8)
	end
end
Habis["petir:cincin"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	e.sisa:tambah("petir", kini, { p = f.Position + V(0, 1.5, 0), r = 5 })
	kit:partikel("percik_petir", f.Position + V(0, 1.5, 0), 14, ATAS, 1)
	return true
end

-- ---------- Sabuk Batu: delapan bongkah berat yang mengorbit di pinggang ----------
Gambar["tanah:cincin"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.35)
	local n, lepas = tersisa(e, a.cincin.isi)
	local pusat = f.Position + V(0, -0.3, 0)
	for i = 1, 8 do
		if i <= n then
			local u = kenyal((umur - 0.04 * i) / 0.35) * tutup
			local w = i * pi / 4 + t * 2.3
			local r = if i % 2 == 0 then 4.5 else 3.8
			local q = pusat + V(cos(w) * r * u, (if i % 2 == 0 then 0.1 else -1.2) + 0.25 * sin(t * 3 + i) - 2.4 * (1 - u), sin(w) * r * u)
			if u > 0.03 then
				local b = (0.62 + 0.2 * acak(i)) * u
				kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", CF(q) * PUTAR(t * 1.4 + i, i * 2, t * 1.1), V(b, b * 0.9, b * 1.1))
				kit:utuh("gelang", "emas", CF(q) * PUTAR(t * 1.4 + i, i * 2, t * 1.1), V(b * 0.9, b * 0.5, b * 1.0))
			end
		end
	end
	-- jalur debu yang menunjukkan putarannya
	kit:utuh("rok", "tanah_pusar", CF(pusat + V(0, -0.8, 0)) * PUTAR(0, t * 4, 0), V(4.6, 3.6, 4.6) * tutup, 0.8)
	kit:utuh("rok", "tanah_pusar2", CF(pusat + V(0, -1.3, 0)) * PUTAR(0, t * 5.2, 0), V(3.9, 2.4, 3.9) * tutup, 0.8)
	for i = 1, 6 do
		local w = i * 1.047 + t * 3.4
		kit:utuh("batu", "batu_tua", CF(pusat + V(cos(w) * 5, -1.4 + 0.5 * sin(t * 2 + i), sin(w) * 5)) * PUTAR(t * 3, i, 0), V(0.24, 0.22, 0.26) * tutup)
	end
	alas(kit, "lingkar_tanah", kaki, 5.4 * tutup, t * 1.4, 0.9, 0.3)
	kit:sembur(e.id .. "debu", "debu_tanah", CF(kaki + V(0, 0.6, 0)), V(9, 0.3, 9), 8 * tutup, 0.6)
	if lepas then
		e.sisa:tambah("tanah", kit.kini, { p = lepas.a, r = 3.4, n = 7 })
		kit:partikel("debu_tanah", lepas.a, 3, ATAS, 0.8)
		kit:partikel("kerikil", lepas.a, 10, ATAS, 1)
		kit:bunyi("tanah", lepas.a, 0.7)
	end
	local k = ketukanBaru(e)
	if k then
		hantam(kit, e, k.a, "tanah", 3.4, 0.9)
		e.sisa:tambah("tanah", kit.kini, { p = k.a, r = 3.6, n = 8 })
	end
end
Habis["tanah:cincin"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	e.sisa:tambah("tanah", kini, { p = f.Position, r = 5, n = 9 })
	kit:partikel("debu_tanah", f.Position, 6, ATAS, 1)
	kit:bunyi("tanah", f.Position, 0.5)
	return true
end

Gambar["G.mahkota"] = function(kit, e, umur, m, t)
	local g = CFrame.lookAt(e.letak, e.letak + e.arah)
	kit:utuh("bola", "api_bola", g * PUTAR(t * 9, t * 7, 0), V(0.72, 0.72, 0.72))
	for i = 1, 4 do
		local w = i * pi / 2 + t * 6
		lidahKe(kit, (g * CF(cos(w) * 0.35, sin(w) * 0.35, 0.2)).Position, -e.arah * 1.4 + (g * CF(cos(w), sin(w), 0)).Position - e.letak, 2.6, t, i, if i % 2 == 0 then "api_inti" else nil)
	end
	kit:utuh("gelang", "emas", g * CF(0, 0, 0.15) * PUTAR(pi / 2, 0, 0), V(0.78, 0.8, 0.78))
	kit:sembur(e.id .. "bara", "bara", CF(e.letak), V(0.6, 0.6, 0.6), 34, 0.9)
end
Habis["G.mahkota"] = function(kit, e, p, kini, sebab)
	kit:partikel("ledakan", p, 1, ATAS, 0.55)
	kit:partikel("percik", p, 8, -e.arah, 0.8)
	kit:partikel("bara", p, 6, ATAS, 0.9)
	if sebab == "pecah" then
		e.sisa:tambah("api", kini, { p = p, r = 2.8 })
		kit:bunyi("kena", p, 0.4)
	end
	return true
end

-- ================== Sinar delapan: ke segala arah ==================
-- ---------- Ledakan Fajar: matahari terbit dari badan, delapan berkas menyapu rebah ----------
Gambar["api:sinar8"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local depan = math.min(a.jarak, a.laju * umur)
	local u = depan / a.jarak
	local redup = 1 - lunak((umur - 0.32) / 0.36)
	local q = p + V(0, 2.6, 0)
	if e:sekali("terbit") then
		kit:partikel("kilat", q, 1, ATAS, 2.6)
		kit:partikel("gelombang", p + V(0, 0.6, 0), 1, ATAS, 2.2)
		kit:cahaya(q, Color3.fromRGB(255, 220, 130), 9, 80, 0.35)
		kit:bunyi("ledak", q, 1)
		kit:getar(0.7, q)
		kit:jeda(0.07, q)
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.jarak * 0.6, rupa = "gosong", retak = "retak_api" })
	end
	-- bola matahari yang mengembang lalu pudar
	local s = 1.6 + 4.2 * rampas(umur / 0.3)
	kit:utuh("bola", "fajar", CF(q) * PUTAR(0, t * 2, 0), V(s, s, s) * 0.7, redup)
	kit:utuh("bola", "api_bola", CF(q) * PUTAR(t, t * 3, 0), V(s, s, s), redup * 0.55)
	for i = 0, 7 do
		local d = putarY(V(e.arah.X, 0, e.arah.Z).Unit, i * pi / 4)
		-- berkas: baji cahaya panjang yang pangkalnya di badan
		local panjang = depan * (if i % 2 == 0 then 1 else 0.82)
		tegakKe(kit, "lidah", "fajar", p + V(0, 1.6, 0) + d * 1.5, d + V(0, 0.05, 0), V(3.4 * redup, panjang / 2.4, 1.5 * redup), 0, redup)
		tegakKe(kit, "lidah", "fajar_tepi", p + V(0, 1.5, 0) + d * 1.2, d + V(0, 0.05, 0), V(5.4 * redup, panjang / 2.4 * 0.9, 2.2 * redup), 0, redup * 0.75)
		-- lidah api di ujung gelombangnya
		local ujung = p + d * depan
		for k = -1, 1 do
			local d2 = putarY(d, k * 0.26)
			lidahKe(kit, p + d2 * depan * 0.96 + V(0, 0.4, 0), d2 + V(0, 0.75, 0), 5.4 * redup, t, i * 3 + k, if k == 0 then "api_inti" else nil)
		end
		kit:sembur(e.id .. "b" .. i % 4, "bara", CF(ujung + V(0, 1.5, 0)), V(4, 2, 4), 16 * redup, 1.2)
	end
	kit:utuh("rok", "api_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 5, 0), V(depan, 8 * redup + 0.1, depan), redup)
	kit:utuh("rok", "api_pusar_inti", CF(p + V(0, 0.2, 0)) * PUTAR(0, -t * 7, 0), V(depan * 0.9, 5 * redup + 0.1, depan * 0.9), redup)
	alas(kit, "cahaya_api", p, a.jarak * 1.1 * u, 0, redup, 0.25)
end
Habis["api:sinar8"] = function(kit, e, p, kini)
	kit:partikel("asap", pijak(kit, e.asal) + V(0, 1.5, 0), 6, ATAS, 1.4)
	return true
end

-- ---------- Letupan Angin: gelembung angin yang mengembang, delapan sabit terpental keluar ----------
Gambar["angin:sinar8"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local depan = math.min(a.jarak, a.laju * umur)
	local redup = 1 - lunak((umur - 0.24) / 0.34)
	if e:sekali("letup") then
		hantam(kit, e, p + V(0, 2.4, 0), "angin", a.jarak * 0.7, 1.4)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = a.jarak * 1.15, arah = ATAS, rupa = "angin_pusar" })
		e.sisa:tambah("cincin", kit.kini + 0.06, { p = p + V(0, 3, 0), r = a.jarak, arah = ATAS, rupa = "angin_dua" })
		kit:partikel("daun", p + V(0, 2, 0), 24, ATAS, 1.6)
		kit:partikel("debu", p + V(0, 1, 0), 10, ATAS, 1.6)
	end
	kit:utuh("kubah", "angin_dua", CF(p) * PUTAR(0, t * 4, 0), V(depan, depan * 0.52, depan) * 0.96, 0.7 * redup)
	kit:utuh("kubah", "angin_pusar", CF(p) * PUTAR(0, -t * 6, 0), V(depan, depan * 0.45, depan) * 0.8, 0.8 * redup)
	for i = 0, 7 do
		local d = putarY(V(e.arah.X, 0, e.arah.Z).Unit, i * pi / 4)
		local q = p + d * depan + V(0, 1.6 + 1.3 * (i % 2), 0)
		-- sabit di depan arah letupannya, dengan tulang tegas supaya terbaca siang hari
		local g = CFrame.lookAt(q, q + d) * PUTAR(0.12, 0, if i % 2 == 0 then 0.22 else -0.22)
		kit:utuh("tebas", "angin_tebas", g * CF(0, 0, 1.6), V(depan * 0.40, 17, 4.6) * V(1, redup, 1), redup)
		kit:partikel("gores", q, if umur < 0.25 then 2 else 0, d, 1.6)
	end
	kit:utuh("rok", "angin_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 9, 0), V(depan * 1.02, 7 * redup + 0.1, depan * 1.02), redup)
	alas(kit, "lingkar_angin", p, depan * 1.05, t * 3, redup, 0.4)
	alas(kit, "cahaya_angin", p, depan, 0, redup, 0.2)
end
Habis["angin:sinar8"] = function(kit, e, p, kini)
	kit:partikel("daun", pijak(kit, e.asal) + V(0, 2, 0), 8, ATAS, 1.4)
	return true
end

-- ---------- Bunga Es: delapan kelopak kristal yang merambat jauh, dengan putik di tengah ----------
Gambar["es:sinar8"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local tutup = 1 - lunak((umur - a.lama + 0.35) / 0.35)
	local depan = math.min(a.jarak, a.sinar.dari + a.laju * umur)
	if e:sekali("mekar") then
		hantam(kit, e, p + V(0, 2, 0), "es", 11, 1.4)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 1, 0), r = 18, arah = ATAS, rupa = "es_pusar" })
	end
	for i = 0, 7 do
		local d = putarY(V(e.arah.X, 0, e.arah.Z).Unit, i * pi / 4)
		local lebar = V(-d.Z, 0, d.X)
		-- barisan duri yang makin tinggi lalu mengecil di ujung, membentuk kelopak panjang
		for j = 1, 7 do
			local x = j / 7 * a.jarak
			local v = (depan - x) / a.laju
			if v > 0 or depan >= a.jarak then
				local u = kenyal((umur - (x - a.sinar.dari) / a.laju) / 0.2) * tutup
				local besar = 1.7 * sin(pi * (0.16 + 0.72 * j / 7.6)) + 0.25
				if u > 0.03 then
					local q = p + d * x - V(0, 0.4, 0)
					tegakKe(kit, "taring", if (i + j) % 2 == 0 then "es" else "es_terang", pijak(kit, q) - V(0, 0.4, 0), d * 0.62 + V(0, 1, 0) + lebar * (0.16 * (if j % 2 == 0 then 1 else -1)), V(besar * 1.1, besar * 1.15, besar) * u, i + j)
					if j == 3 or j == 5 then
						for sisi = -1, 1, 2 do
							tegakKe(kit, "kristal", "es_terang", pijak(kit, q) + lebar * sisi * 1.2, d * 0.5 + lebar * sisi * 1.0 + V(0, 0.55, 0), V(0.7, 0.95, 0.7) * u)
						end
					end
				end
			end
			if depan >= x and e:sekali("d" .. i .. "|" .. j) and j % 2 == 1 then
				kit:partikel("percik_es", p + d * x + V(0, 1, 0), 3, ATAS, 0.9)
				kit:partikel("keping", p + d * x + V(0, 1, 0), 3, ATAS, 1)
			end
		end
	end
	-- putik: kelopak dalam yang membuka di sekeliling badan
	local buka = lunak(umur / 0.4)
	for i = 0, 7 do
		local w = i * pi / 4 + 0.39
		tegakKe(kit, "gugus", if i % 2 == 0 then "es_terang" else "es", p + V(cos(w) * 3.6, -0.2, sin(w) * 3.6), V(cos(w) * (0.2 + 0.7 * buka), 1, sin(w) * (0.2 + 0.7 * buka)), V(0.95, 1.05, 0.95) * kenyal(umur / 0.3) * math.max(0.02, tutup), i)
	end
	kit:utuh("kompas", "retak_es", CF(p + V(0, 0.4, 0)) * PUTAR(0, t * 0.4, 0), V(8, 2, 8) * buka * math.max(0.02, tutup))
	alas(kit, "beku", p, math.min(17, depan * 0.8), 0.3, tutup, 0.15)
	alas(kit, "cahaya_es", p, depan * 0.9, 0, 0.6 * tutup, 0.2)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.8, 0)), V(depan * 1.4, 0.3, depan * 1.4), 18 * tutup, 1.2)
end
Habis["es:sinar8"] = function(kit, e, p, kini)
	local q = pijak(kit, e.asal)
	for i = 0, 7 do
		local d = putarY(V(e.arah.X, 0, e.arah.Z).Unit, i * pi / 4)
		kit:partikel("keping", q + d * 14 + V(0, 1.5, 0), 5, ATAS, 1.2)
		kit:partikel("kabut", q + d * 24 + V(0, 1, 0), 1, ATAS, 1.2)
	end
	e.sisa:tambah("es", kini, { p = q + V(0, 2, 0), r = 9, n = 16 })
	kit:bunyi("pecah", q, 1)
	return true
end

-- ---------- Bintang Listrik: bintang bersudut delapan menyala di tanah, sudut-sudutnya menembak ----------
Gambar["petir:sinar8"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local redup = 1 - lunak((umur - 0.38) / 0.32)
	local depan = a.jarak * math.min(1, umur / 0.07)
	local dasar = V(e.arah.X, 0, e.arah.Z).Unit
	if e:sekali("nyala") then
		hantam(kit, e, p + V(0, 3, 0), "petir", 9, 1.6)
		kit:cahaya(p + V(0, 5, 0), Hiasan.CORAK.petir.cahaya, 8, 90, 0.22)
		for i = 0, 7 do
			local d = putarY(dasar, i * pi / 4 + pi / 8)
			e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, p + d * a.jarak * 0.5), r = 4.5, rupa = "sambar", umur = 1.6 })
		end
	end
	local sudut = {}
	for i = 0, 7 do
		local d = putarY(dasar, i * pi / 4 + pi / 8)
		sudut[i] = p + d * 9 + V(0, 0.8, 0)
		-- kilat utama: tebal, berlapis ungu, dengan bola di ujung sudutnya
		local ujung = p + d * depan + V(0, 2.2, 0)
		sambung(kit, sudut[i], ujung, 1.6 * (0.4 + 0.6 * redup), t, i, redup)
		if i % 2 == 0 then
			sambung(kit, sudut[i], ujung, 1.0, t + 2, i + 30, redup * 0.8, "kilat_ungu")
		end
		kit:utuh("bola", "arus", CF(sudut[i] + V(0, 1.4, 0)) * PUTAR(t * 5, i, 0), V(0.95, 0.95, 0.95) * redup)
		if umur < 0.4 then
			kit:partikel("percik_petir", ujung, 1, d, 1)
		end
	end
	-- garis bintangnya: tiap sudut disambung ke sudut ketiga sesudahnya
	for i = 0, 7 do
		local b, c = sudut[i], sudut[(i + 3) % 8]
		local g = CFrame.lookAt((b + c) / 2, c)
		kit:utuh("pedang", "retak_petir", CFrame.lookAt(b, c) , V(5.5 * redup, 3, (c - b).Magnitude))
		kit:utuh("pedang", "bayang_ungu", g * CF(0, -0.2, (c - b).Magnitude / 2) , V(11 * redup, 2, (c - b).Magnitude))
	end
	kit:utuh("kompas", "retak_petir", CF(p + V(0, 0.6, 0)) * PUTAR(0, t * 3, 0), V(5, 2, 5) * math.max(0.02, redup))
	kit:utuh("tiang", "arus", CF(p) * PUTAR(0, t * 9, 0), V(2.2, 2.2, 2.2) * math.max(0.02, redup), 0.9)
	alas(kit, "cahaya_petir", p, 16, 0, redup, 0.25)
	alas(kit, "lingkar_petir", p, 10, t * 2, redup, 0.45)
end
Habis["petir:sinar8"] = function(kit, e, p, kini)
	kit:partikel("sengat", pijak(kit, e.asal) + V(0, 2, 0), 9, ATAS, 1.4)
	return true
end

-- ---------- Duri Bumi: delapan punggung gunung kecil menyeruak dari kaki ----------
Gambar["tanah:sinar8"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.asal)
	local tutup = 1 - lunak((umur - a.lama + 0.4) / 0.4)
	local dasar = V(e.arah.X, 0, e.arah.Z).Unit
	local jalan = a.sinar.dari + a.laju * (umur - a.tunda)
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) else 0
	for i = 0, 7 do
		local d = putarY(dasar, i * pi / 4)
		local lebar = V(-d.Z, 0, d.X)
		for j = 1, 5 do
			local x = 4.4 + 2.5 * (j - 1)
			local u = kenyal((jalan - x) / a.laju / 0.16) * tutup
			if jalan > x and u > 0.03 then
				local besar = (1.25 + 0.28 * j) * (0.92 + 0.16 * acak(i * 5 + j))
				local q = pijak(kit, p + d * x + lebar * (0.35 * (if j % 2 == 0 then 1 else -1))) - V(0, 0.5 + 1.5 * (1 - tutup), 0)
				q += V(goyah * 0.2 * sin(t * 60 + j), 0, 0)
				tegakKe(kit, "taring", if (i + j) % 3 == 0 then "batu_tua" else "batu", q, d * (0.28 + 0.06 * j) + V(0, 1, 0) + lebar * (0.10 * (if j % 2 == 0 then 1 else -1)), V(besar * 1.15, besar * 1.02, besar * 1.15) * u, i * 2 + j)
				if e:sekali("s" .. i .. "|" .. j) then
					kit:partikel("kerikil", q + V(0, 1, 0), 3, ATAS, 1)
					if j % 2 == 1 then
						kit:partikel("debu_tanah", q + V(0, 0.6, 0), 1, ATAS, 0.9)
					end
				end
			end
		end
		-- celah menyala di antara punggungnya
		if jalan > 8 then
			local c = putarY(dasar, i * pi / 4 + pi / 8)
			kit:utuh("permata", "emas", CF(p + c * 6.4 + V(0, 0.5, 0)) * PUTAR(0, i, 0), V(0.65, 0.8, 0.65) * tutup * (0.8 + 0.2 * sin(t * 4 + i)))
		end
	end
	if e:sekali("retak") then
		hantam(kit, e, p + V(0, 1.5, 0), "tanah", a.r * 0.8, 1.6)
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r, rupa = "rengkah", umur = a.lama, retak = "retak_tanah" })
		kit:getar(0.6, p)
	end
	alas(kit, "rengkah", p, a.r * 1.15 * math.min(1, math.max(0, jalan) / a.r), 0.3, tutup, 0.15)
	alas(kit, "lingkar_tanah", p, 4.6 * tutup, t * 0.8, 1, 0.4)
end
Habis["tanah:sinar8"] = function(kit, e, p, kini)
	local q = pijak(kit, e.asal)
	for i = 0, 3 do
		local d = putarY(V(e.arah.X, 0, e.arah.Z).Unit, i * pi / 2 + 0.4)
		e.sisa:tambah("tanah", kini, { p = q + d * 9 + V(0, 2, 0), r = 5, n = 8 })
		kit:partikel("debu_tanah", q + d * 9 + V(0, 1, 0), 4, ATAS, 1.2)
	end
	kit:bunyi("tanah", q, 0.8)
	kit:getar(0.3, q)
	return true
end

return { Gambar = Gambar, Habis = Habis }

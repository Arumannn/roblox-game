--!strict
-- Gambar skill bab 3 bagian pertama: zirah di badan (perisai), penguat (panah), dan pusaran (spiral).
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam
local isyarat = Alat.isyarat

local sin, cos, pi = math.sin, math.cos, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function ya(): boolean
	return true
end
-- badan pemiliknya, tegak; dan titik di antara kakinya
local function tubuh(kit, e): (CFrame, Vector3)
	local b = if e.badan then e.badan else hadap(e.letak, e.arah)
	return hadap(b.Position, b.LookVector), pijak(kit, b.Position)
end
-- ketukan terakhir dari server dan umurnya
local function ketuk(kit, e): (any, number)
	local k = e.ketukan[#e.ketukan]
	return k, if k then kit.kini - k.t else 99
end
-- sekali tiap ketukan baru
local function baru(e, k): boolean
	if k and k ~= e.ketukLalu then
		e.ketukLalu = k
		return true
	end
	return false
end
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end

-- ================== Perisai: zirah di badan ==================
-- ---------- Jubah Api: jubah lidah api di punggung dan rok api yang berputar ----------
Gambar["api:segilima"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.35) * sisa(umur, e.angka.lama, 0.4)
	local k, v = ketuk(kit, e)
	local kobar = 1 + 0.9 * math.max(0, 1 - v / 0.45)
	-- jubahnya: dua lapis lidah menjuntai dari bahu, ujungnya terangkat ke belakang
	for lapis = 0, 1 do
		local n = 6 - lapis
		for i = 1, n do
			local w = (i - (n + 1) / 2) / n * 2.5
			local d = (f * PUTAR(0, pi - w, 0)).LookVector
			local ayun = 0.16 * sin(t * 5 + i * 1.3 + lapis)
			local p = f.Position + V(0, 1.15 - 1.5 * lapis, 0) + d * (0.75 + 0.4 * lapis)
			local s = (3.9 + 0.7 * lapis) * buka
			lidahKe(kit, p, V(d.X * (0.65 + ayun), -1, d.Z * (0.65 + ayun)), s, t, i + lapis * 7, if lapis == 0 and i % 3 == 0 then "api_inti" else nil)
		end
	end
	-- kerah menyala dan dua sabuk yang berlawanan arah
	kit:utuh("rok", "api_pusar_inti", f * CF(0, 0.75, 0) * PUTAR(0, t * 5, 0), V(1.25, 2.4, 1.25) * buka, 0.95)
	kit:utuh("rok", "api_pusar", f * CF(0, -0.9, 0) * PUTAR(pi, -t * 7, 0), V(1.9 * kobar, 4.5, 1.9 * kobar) * buka, 0.85)
	kit:utuh("rok", "api_pusar", f * CF(0, -2.4, 0) * PUTAR(pi, t * 6, 0), V(3.1 * kobar, 2.6, 3.1 * kobar) * buka, 0.75)
	kit:sembur(e.id .. "bara", "bara", f, V(3, 4, 3), 26 * buka, 1)
	kit:sembur(e.id .. "kobar", "kobar", f * CF(0, -0.6, 1.4), V(1.6, 1.4, 0.8), 9 * buka, 0.42)
	alas(kit, "cahaya_api", kaki, 6.5 * buka * kobar, 0, 0.8, 0.25)
	alas(kit, "lingkar_api", kaki, 3.6 * buka * kobar, t * 2.4, 0.9, 0.3)
	if baru(e, k) then
		-- jubahnya menyambar balik ke yang memukul
		local ke = k.a + V(0, 2.6, 0)
		for i = 1, 4 do
			lidahKe(kit, f.Position:Lerp(ke, i / 4.6), ke - f.Position, 5, t, i)
		end
		hantam(kit, e, ke, "api", 3.4, 0.8)
		e.sisa:tambah("cincin", kit.kini, { p = f.Position, r = 7, arah = ATAS, rupa = "api_pusar" })
		e.sisa:tambah("api", kit.kini, { p = f.Position:Lerp(ke, 0.5), r = 4 })
	end
end
Habis["api:segilima"] = function(kit, e, p, kini)
	local f = tubuh(kit, e)
	kit:partikel("bara", f.Position, 16, ATAS, 1)
	kit:partikel("asap", f.Position, 4, ATAS, 0.7)
	return true
end

-- ---------- Kulit Angin: tiga pita yang melilit, menepis satu peluru ----------
Gambar["angin:segilima"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.3) * sisa(umur, e.angka.lama, 0.35)
	local k, v = ketuk(kit, e)
	local lepas = if k then lunak(v / 0.45) else 0
	-- tiga cincin pita miring yang porosnya sendiri ikut bergoyang
	for i = 1, 3 do
		local r = (1.75 + 0.35 * i + 3 * lepas) * buka
		local g = f * CF(0, 0.9 - 0.95 * (i - 1), 0) * PUTAR(0.5 * sin(t * 1.7 + i * 2), t * (3.4 + i) * (i % 2 * 2 - 1), 0.5 * cos(t * 1.3 + i * 2))
		kit:utuh("rok", if i == 2 then "angin_dua" else "angin_pusar", g, V(r, 2.8, r), 1 - lepas)
		for sisi = 0, 1 do
			kit:utuh("tebas", "angin_tebas", g * PUTAR(0, sisi * pi, 0) * CF(0, 0.2, 0), V(r * 1.05, 9, r * 1.5), 1 - lepas)
		end
	end
	kit:utuh("heliks", "angin_tebas", CF(f.Position - V(0, 2.8, 0)) * PUTAR(0, -t * 5, 0), V(1.5, 0.98, 1.5) * buka, 1 - lepas)
	kit:sembur(e.id .. "daun", "daun", f, V(3, 4, 3), 6 * buka, 0.8)
	kit:sembur(e.id .. "gores", "gores", CF(kaki + V(0, 0.6, 0)), V(3, 0.4, 3), 16 * buka, 0.8)
	alas(kit, "lingkar_angin", kaki, 3 * buka, -t * 2, 0.9, 0.3)
	if baru(e, k) then
		-- bayangan angin tertinggal di tempat tadi, pelurunya lewat di situ
		e.bayang = { p = k.a, d = k.d, t = kit.kini }
		kit:partikel("kilat_es", k.a, 1, ATAS, 0.8)
		kit:partikel("gores", k.a, 18, k.d, 1.6)
		kit:partikel("daun", k.a, 10, k.d, 1.1)
		kit:bunyi("angin", k.a, 1)
		e.sisa:tambah("angin", kit.kini, { p = k.a, r = 4 })
		e.sisa:tambah("cincin", kit.kini, { p = k.a, r = 6, arah = k.d, rupa = "angin_pusar" })
	end
	local b = e.bayang
	if b then
		local u = (kit.kini - b.t) / 0.5
		if u < 1 then
			kit:utuh("patung", "hampa_isi", hadap(b.p - V(0, 3, 0), e.arah), V(0.85, 0.85, 0.85) * (1 + 0.2 * u), 1 - u)
			kit:utuh("heliks", "angin_pusar", CFrame.lookAt(b.p, b.p + b.d) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 20, 0), V(1.6, 1.3, 1.6), 1 - u)
		end
	end
end
Habis["angin:segilima"] = function(kit, e, p, kini)
	kit:partikel("daun", tubuh(kit, e).Position, 9, ATAS, 1)
	return true
end

-- ---------- Zirah Es: pelat kristal terpasang satu per satu ----------
-- { x, y, z, condong x, putar y, condong z, besar, jenis }
local PELAT = {
	{ 1.35, 1.05, 0, 0, 0, -0.55, 1.1, "gugus" }, { -1.35, 1.05, 0, 0, 0, 0.55, 1.1, "gugus" },
	{ 0, 0.35, -0.85, 0.08, 0, 0, 1, "dada" }, { 0, 0.3, 0.9, -0.08, 0, 0, 0.95, "dada" },
	{ 0.85, -0.7, -0.1, 0, 0.3, -0.25, 0.7, "pelat" }, { -0.85, -0.7, -0.1, 0, -0.3, 0.25, 0.7, "pelat" },
	{ 0, 1.9, 0.35, 0.5, 0, 0, 0.75, "jambul" }, { 1.75, -0.1, 0, 0, 0, -0.1, 0.62, "pelat" }, { -1.75, -0.1, 0, 0, 0, 0.1, 0.62, "pelat" },
}
Gambar["es:segilima"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, e.angka.lama, 0.35)
	for i, q in PELAT do
		local v = (umur - 0.05 * (i - 1)) / 0.26
		if v > 0 then
			-- melayang masuk dari luar lalu mengunci di tempatnya
			local u = rampas(v)
			local jauh = 1 + 3.2 * (1 - u)
			local g = f * CF(q[1] * jauh, q[2] + 1.2 * (1 - u), q[3] * jauh) * PUTAR(q[4] + 2 * (1 - u), q[5] + 3 * (1 - u), q[6])
			local s = q[7] * kenyal(v) * tutup
			if q[8] == "gugus" then
				kit:utuh("gugus", "es_terang", g * CF(0, -0.35, 0), V(0.95, 0.75, 0.95) * s)
				kit:utuh("kristal", "es", g * CF(0, -0.2, 0), V(1.15, 0.62, 1.15) * s)
				kit:utuh("gelang", "es_terang", g * CF(0, -0.35, 0), V(0.62, 1.2, 0.62) * s)
			elseif q[8] == "dada" then
				kit:utuh("bongkah", "es", g, V(1.05, 1.05, 0.28) * s)
				kit:utuh("permata", "es_terang", g * CF(0, 0.15, -0.26), V(0.8, 0.85, 0.5) * s)
				kit:utuh("taring", "es_terang", g * CF(0, -0.75, -0.1) * PUTAR(pi, 0, 0), V(0.62, 0.3, 0.35) * s)
			elseif q[8] == "jambul" then
				for j = -1, 1 do
					kit:utuh("kristal", if j == 0 then "es_terang" else "es", g * PUTAR(0, 0, j * 0.45), V(0.75, 0.5 - 0.1 * math.abs(j), 0.75) * s)
				end
			else
				kit:utuh("bongkah", "es", g, V(0.62, 0.95, 0.62) * s)
				kit:utuh("kristal", "es_terang", g * CF(0, 0.4, 0) * PUTAR(0, i, -q[1] * 0.25), V(0.6, 0.35, 0.6) * s)
			end
			if v > 0.9 and e:sekali("kunci" .. i) then
				kit:partikel("percik_es", g.Position, 4, ATAS, 0.6)
				if i % 3 == 1 then
					kit:bunyi("es", g.Position, 0.4)
				end
			end
		end
	end
	alas(kit, "lingkar_es", kaki, 3.1 * tutup * kenyal(umur / 0.3), t * 1.2, 0.9, 0.3)
	alas(kit, "beku", kaki, 2.6 * tutup, e.id, 0.8)
	kit:sembur(e.id .. "kabut", "kabut", CF(kaki + V(0, 0.4, 0)), V(3.4, 0.3, 3.4), 7 * tutup, 0.4)
	kit:sembur(e.id .. "keping", "keping", f, V(3.2, 4, 3.2), 5 * tutup, 0.5)
end
Habis["es:segilima"] = function(kit, e, p, kini, sebab)
	local q = tubuh(kit, e).Position
	if sebab == "pecah" then
		-- semua pelatnya terlempar ke luar
		hantam(kit, e, q, "es", e.angka.pecahan, 1.2)
		e.sisa:tambah("es", kini, { p = q, r = 10, n = 22 })
		e.sisa:tambah("mahkota", kini, { p = pijak(kit, q), r = 6, elemen = { "es" }, n = 9 })
		e.sisa:tambah("cincin", kini, { p = q, r = e.angka.pecahan * 1.3, arah = ATAS, rupa = "es_pusar" })
	else
		e.sisa:tambah("es", kini, { p = q, r = 4, n = 10 })
		kit:partikel("keping", q, 10, ATAS, 0.9)
	end
	return true
end

-- ---------- Perisai Statis: empat kumparan melayang yang terisi tiap kena luka ----------
Gambar["petir:segilima"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.3) * sisa(umur, e.angka.lama, 0.3)
	local k, v = ketuk(kit, e)
	local isi = if k then k.n else 0 -- 0 sampai 4
	local r = 2.5
	local simpul = {}
	for i = 1, 4 do
		local w = t * (1.6 + 0.5 * isi) + i * 1.571
		local q = f.Position + V(cos(w) * r, 0.5 + 0.25 * sin(t * 3 + i), sin(w) * r) * buka
		simpul[i] = q
		local g = CFrame.lookAt(q, f.Position)
		local nyala = i <= isi
		-- baterai bola: satu gelang tembaga melingkar, tutup kecil di atas dan bawah
		kit:utuh("gelang", "tembaga", g * PUTAR(0.35 * sin(t * 2 + i), t * 2, 0.35), V(0.86, 0.3, 0.86) * buka)
		for sisi = -1, 1, 2 do
			kit:utuh("permata", "tembaga", g * CF(0, 0.72 * sisi * buka, 0), V(0.26, 0.2, 0.26) * buka)
		end
		local b = (if nyala then 0.72 + 0.08 * sin(t * 23 + i) else 0.52) * buka
		kit:utuh("bola", "arus", g * PUTAR(t * 4, t * 6, 0), V(b, b, b))
		if nyala then
			local s = V(q.X, kit.tinggi(q.X, q.Z) + 0.2, q.Z)
			sambung(kit, q, s, 0.32, t, i)
		end
	end
	for i = 1, 4 do
		-- makin banyak yang terisi makin rapat percikannya
		if i <= isi or acak(math.floor(t * 12) + i * 3) > 0.55 then
			sambung(kit, simpul[i], simpul[i % 4 + 1], if i <= isi then 0.5 else 0.22, t, i + 9, buka, if isi >= 4 then "kilat_ungu" else nil)
		end
	end
	alas(kit, "lingkar_petir", kaki, (2.8 + 0.35 * isi) * buka, t * 1.4, 0.9, 0.3)
	kit:sembur(e.id .. "sengat", "sengat", f, V(4, 4, 4), (6 + 9 * isi) * buka, 0.6)
	if v < 0.25 then
		kit:utuh("kubah", "petir_pusar", CF(kaki) * PUTAR(0, t * 9, 0), V(3.6, 6, 3.6) * (1 + v), 1 - v / 0.25)
	end
	if baru(e, k) then
		kit:partikel("kilat_petir", f.Position, 1, ATAS, 0.8)
		kit:partikel("percik_petir", f.Position, 12, ATAS, 0.9)
		kit:bunyi("petir", f.Position, 0.5)
	end
end
Habis["petir:segilima"] = function(kit, e, p, kini, sebab)
	local q = tubuh(kit, e).Position
	kit:partikel("percik_petir", q, 14, e.arah, 1)
	if sebab == "lepas" then
		-- semua simpanan mengalir ke tembakan
		kit:partikel("kilat_petir", q + e.arah * 2, 1, ATAS, 1.2)
		e.sisa:tambah("petir", kini, { p = q, r = 5 })
		e.sisa:tambah("cincin", kini, { p = q + e.arah * 2, r = 6, arah = e.arah, rupa = "petir_pusar" })
		kit:bunyi("petir", q, 0.8)
	end
	return true
end

-- ---------- Kulit Batu: lempeng tanah terbang naik dan menempel ----------
local LEMPENG = {
	{ 1.35, 0.95, 0, 0, 0, -0.3, 0.7, 0.4 }, { -1.35, 0.95, 0, 0, 0, 0.3, 0.7, 0.4 }, { 0, 0.3, -0.72, 0.05, 0, 0, 0.98, 0.72 }, { 0, 0.3, 0.72, -0.05, 0, 0, 0.98, 0.72 },
	{ 1.45, -0.2, 0, 0, 1.571, 0.05, 0.5, 0.42 }, { -1.45, -0.2, 0, 0, 1.571, -0.05, 0.5, 0.42 }, { 0.5, -1.6, -0.42, 0.1, 0.1, 0, 0.46, 0.55 }, { -0.5, -1.6, -0.42, 0.1, -0.1, 0, 0.46, 0.55 },
	{ 0.5, -1.6, 0.42, -0.1, 0, 0, 0.46, 0.55 }, { -0.5, -1.6, 0.42, -0.1, 0, 0, 0.46, 0.55 },
}
Gambar["tanah:segilima"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local k, v0 = ketuk(kit, e)
	local getar = math.max(0, 1 - v0 / 0.2) * 0.1
	for i, q in LEMPENG do
		local v = (umur - 0.035 * i) / 0.22
		if v > 0 then
			local u = rampas(v)
			local tempat = f * CF(q[1], q[2], q[3])
			local w = i * 0.628
			local dari = pijak(kit, kaki + V(cos(w) * 4, 0, sin(w) * 4))
			local p = dari:Lerp(tempat.Position, u) + V(0, 2.4 * sin(pi * u), 0)
			local g = CF(p + V(getar * sin(t * 90 + i), 0, 0)) * f.Rotation * PUTAR(q[4] + 3 * (1 - u), q[5] + 4 * (1 - u), q[6])
			kit:utuh("lempeng", if i % 2 == 0 then "batu" else "batu_tua", g, V(q[7], q[8], q[7] * 0.75))
			if v >= 1 and e:sekali("pasang" .. i) then
				kit:partikel("kerikil", p, 3, ATAS, 0.6)
				if i % 3 == 0 then
					kit:bunyi("tanah", p, 0.45)
				end
			end
		end
	end
	-- urat menyala di dada dan batu kecil di bahu
	local nyala = lunak((umur - 0.4) / 0.3)
	kit:utuh("retak", "retak_tanah", f * CF(0, 0.35, -1.36) * PUTAR(pi / 2, 0, 0.4), V(0.62, 1.4, 0.75) * nyala, 0.7 + 0.3 * sin(t * 4))
	for sisi = -1, 1, 2 do
		kit:utuh("batu", "batu_tua", f * CF(sisi * 1.45, 1.4, 0) * PUTAR(sisi, 1, 0.3), V(0.5, 0.36, 0.5) * nyala)
	end
	alas(kit, "rengkah", kaki, 3.6 * rampas(umur / 0.3), e.id, 1)
	alas(kit, "lingkar_tanah", kaki, 3.3, t * 0.7, 0.9 * nyala, 0.3)
	kit:sembur(e.id .. "debu", "debu_tanah", CF(kaki + V(0, 0.4, 0)), V(3, 0.3, 3), if umur < 0.6 then 26 else 4, 0.6)
	if baru(e, k) then
		kit:partikel("kerikil", f.Position + e.arah, 9, ATAS, 0.9)
		kit:partikel("debu_tanah", f.Position, 2, ATAS, 0.7)
		kit:bunyi("tanah", f.Position, 0.6)
	end
end
Habis["tanah:segilima"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position
	e.sisa:tambah("tanah", kini, { p = q, r = 4, n = 12 })
	kit:partikel("debu_tanah", q, 5, ATAS, 1)
	kit:bunyi("tanah", q, 0.6)
	return true
end

-- ================== Panah: menguatkan ==================
-- ---------- Tongkat Membara: obor besar di tangan, tiga bara tersisa mengitarinya ----------
Gambar["api:matahari"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.3) * sisa(umur, e.angka.lama, 0.35)
	local k, v = ketuk(kit, e)
	local pakai = if k then k.n else 0
	local letup = math.max(0, 1 - v / 0.3)
	-- gagang terpegang di sisi kanan, ujungnya sedikit condong ke depan
	local g = f * CF(1.75, 0.2, -0.75) * PUTAR(-0.22 - 0.5 * letup, 0, -0.10)
	kit:utuh("pilar", "panah", g * CF(0, -2.6, 0), V(0.2, 1.18 * buka, 0.2))
	kit:utuh("pilar", "tembaga", g * CF(0, -0.2, 0), V(0.24, 0.35 * buka, 0.24))
	for i = 1, 4 do
		-- cakar logam yang memegang baranya
		kit:utuh("taring", "besi_hitam", g * PUTAR(0, i * pi / 2, 0) * CF(0, 1.85 * buka, -0.42) * PUTAR(0.35, 0, 0), V(0.32, 0.42, 0.42) * buka)
	end
	local ujung = g * CF(0, 3 * buka, 0)
	local s = buka * (1 + 0.8 * letup)
	kit:utuh("bola", "api_bola", ujung * PUTAR(t * 2, t * 3, 0), V(0.72, 0.72, 0.72) * s)
	for i = 1, 3 do
		Hiasan.api(kit, CF(ujung.Position + V(cos(i * 2.1) * 0.25, -0.1, sin(i * 2.1) * 0.25)), (3.3 + 0.5 * i) * s, t, i)
	end
	kit:utuh("lidah", "api_inti", CF(ujung.Position) * PUTAR(0, t * 7, 0), V(0.8, 1.0, 0.8) * s)
	for i = pakai + 1, 3 do
		local w = t * 4 + i * 2.094
		local q = ujung.Position + V(cos(w) * 1.7, 0.5 + 0.35 * sin(w * 1.5), sin(w) * 1.7)
		kit:utuh("bola", "api_bola", CF(q), V(0.36, 0.36, 0.36) * buka)
		lidahKe(kit, q, V(sin(w), 0.35, -cos(w)), 1.7 * buka, t, i)
	end
	kit:utuh("rok", "api_pusar_inti", CF(ujung.Position + V(0, 0.3, 0)) * PUTAR(0.2, t * 6, 0), V(1.7, 1.2, 1.7) * buka, 0.8)
	kit:sembur(e.id .. "bara", "bara", ujung, V(1, 1, 1), 24 * buka, 1)
	kit:sembur(e.id .. "kobar", "kobar", ujung * CF(0, 0.6, 0), V(0.6, 0.5, 0.6), 13 * buka, 0.36 * s)
	kit:cahaya(ujung.Position, Hiasan.CORAK.api.cahaya, 3.5, 30)
	alas(kit, "cahaya_api", kaki, 5.5 * buka, 0, 0.75, 0.25)
	alas(kit, "lingkar_api", kaki, 2.9 * buka, t * 2, 0.85, 0.3)
	if e:sekali("nyala") then
		kit:partikel("ledakan", ujung.Position, 1, ATAS, 0.6)
		kit:partikel("percik", ujung.Position, 12, ATAS, 0.9)
	end
	if baru(e, k) then
		kit:partikel("percik", ujung.Position, 14, e.arah, 1.1)
		kit:partikel("kilat", ujung.Position, 1, ATAS, 0.9)
		e.sisa:tambah("cincin", kit.kini, { p = ujung.Position, r = 4.5, arah = e.arah, rupa = "api_pusar" })
	end
end
Habis["api:matahari"] = function(kit, e, p, kini)
	local q = tubuh(kit, e) * CF(1.75, 3.2, -1.2)
	kit:partikel("bara", q.Position, 14, ATAS, 1)
	kit:partikel("asap", q.Position, 3, ATAS, 0.6)
	return true
end

-- ---------- Angin Punggung: panah-panah angin mendorong dari belakang ----------
Gambar["angin:matahari"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local buka = kenyal(umur / 0.25) * sisa(umur, e.angka.lama, 0.4)
	-- mata panah lebar yang lewat dari punggung ke depan, setinggi pinggang
	for i = 0, 3 do
		local u = (t * 1.5 + i / 4) % 1
		local z = 5.5 - 10 * u
		local pudar = sin(pi * u) * buka
		for sisi = -1, 1, 2 do
			kit:utuh("tebas", "angin_tebas", f * CF(sisi * 1.9, -1.7 + 0.5 * i % 2, z) * PUTAR(0, sisi * 0.72, sisi * 0.5), V(2.1, 9, 3.4) * (0.7 + 0.4 * u), pudar)
		end
	end
	-- sepasang layar angin tipis di punggung, terisi lalu melepas
	for sisi = -1, 1, 2 do
		for j = 0, 2 do
			local g = f * CF(sisi * (0.7 + 0.35 * j), 0.9 - 0.75 * j, 0.95) * PUTAR(0.2, sisi * (0.55 + 0.12 * sin(t * 3 + j)), sisi * (0.5 + 0.42 * j))
			-- tiap layar: sabit lebar yang condong ke belakang, berkepak pelan
			kit:utuh("tebas", if j == 1 then "angin_dua" else "angin_tebas", g * CF(sisi * (1.5 + 0.2 * j), 0.3, 0.2) * PUTAR(pi / 2, 0, sisi * -0.6), V(2.5 - 0.4 * j, 12, 2.8 - 0.4 * j) * buka)
			kit:utuh("tebas", "angin_tebas", g * CF(sisi * (1.9 + 0.2 * j), 0.5, 0.35) * PUTAR(pi / 2, 0, sisi * -0.6), V(1.9 - 0.3 * j, 8, 1.7) * buka, 0.8)
		end
	end
	kit:utuh("rok", "angin_pusar", CF(kaki + V(0, 0.2, 0)) * PUTAR(0, t * 9, 0), V(2.1, 2.2, 2.1) * buka, 0.8)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, -0.6, 4) * PUTAR(-pi / 2, 0, 0), V(5, 0.4, 4), 46 * buka, 1.3)
	kit:sembur(e.id .. "daun", "daun", f * CF(0, -1.4, 3) * PUTAR(-pi / 2, 0, 0), V(4, 0.4, 3), 10 * buka, 0.9)
	alas(kit, "lingkar_angin", kaki, 3.4 * buka, -t * 4, 0.9, 0.3)
	if e:sekali("dorong") then
		e.sisa:tambah("cincin", kit.kini, { p = f.Position + f.LookVector * 1, r = 8, arah = f.LookVector, rupa = "angin_pusar" })
		e.sisa:tambah("cincin", kit.kini, { p = kaki + V(0, 1, 0), r = 12, arah = ATAS, rupa = "angin_pusar" })
		kit:partikel("gelombang_angin", kaki + V(0, 0.4, 0), 1, ATAS, 1.2)
		kit:partikel("daun", f.Position, 16, ATAS, 1.2)
		kit:bunyi("angin", f.Position, 1)
	end
end
Habis["angin:matahari"] = ya

-- ---------- Kepala Dingin: mahkota embun berputar, napas berembun ----------
Gambar["es:matahari"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, e.angka.lama, 0.35)
	-- tirai dingin yang turun dari kepala ke kaki, membawa semua yang buruk pergi
	local u = umur / 0.75
	if u < 1 then
		local y = 3.4 - 6.4 * rampas(u)
		for i = 0, 2 do
			kit:utuh("rok", if i == 1 then "es_pusar_tua" else "es_pusar", CF(f.Position + V(0, y + 0.7 * i, 0)) * PUTAR(pi, t * (8 - 3 * i), 0), V(2.1 + 0.4 * i, 3.2, 2.1 + 0.4 * i), 1 - lunak((u - 0.6) / 0.4))
		end
		kit:sembur(e.id .. "turun", "percik_es", CF(f.Position + V(0, y + 1, 0)) * PUTAR(pi, 0, 0), V(3, 0.5, 3), 60, 0.8)
		if u > 0.7 and e:sekali("lepas") then
			-- noda gelapnya terhempas di tanah
			for i = 1, 8 do
				local w = i * 0.785
				kit:partikel("asap", kaki + V(cos(w) * 2, 0.4, sin(w) * 2), 1, V(cos(w), 0.2, sin(w)), 0.6)
			end
			kit:partikel("gelombang_es", kaki + V(0, 0.4, 0), 1, ATAS, 0.9)
			e.sisa:tambah("bekas", kit.kini, { p = kaki, r = 4.6, rupa = "beku", umur = 2.2 })
			kit:bunyi("es", f.Position, 0.8)
		end
	end
	local buka = kenyal((umur - 0.1) / 0.35) * tutup
	local kepala = f * CF(0, 2.75 + 0.12 * sin(t * 2), 0) * PUTAR(0.12, t * 0.9, 0)
	for i = 1, 8 do
		local w = i * pi / 4
		local s = if i % 2 == 0 then 0.3 else 0.44
		kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", kepala * CF(cos(w) * 1.05 * buka, 0, sin(w) * 1.05 * buka) * PUTAR(sin(w) * 0.35, w, -cos(w) * 0.35), V(0.62, s, 0.62) * buka)
	end
	kit:utuh("gelang", "es_terang", kepala, V(0.95, 0.7, 0.95) * buka)
	kit:utuh("permata", "es_terang", f * CF(0, 4.3 + 0.2 * sin(t * 2.4), 0) * PUTAR(0, t * 1.6, 0), V(0.55, 0.62, 0.55) * buka)
	-- embun keluar dari mulutnya berkala
	if e:tiap("napas", kit.kini, 0.8) then
		kit:partikel("kabut", (f * CF(0, 1.7, -1.2)).Position, 3, f.LookVector, 0.42)
	end
	kit:sembur(e.id .. "embun", "keping", kepala, V(3, 2.5, 3), 9 * tutup, 0.55)
	alas(kit, "lingkar_es", kaki, 3 * buka, t, 0.9, 0.3)
	alas(kit, "cahaya_es", kaki, 4.6 * buka, 0, 0.7, 0.2)
end
Habis["es:matahari"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position + V(0, 2.8, 0)
	e.sisa:tambah("es", kini, { p = q, r = 3, n = 8 })
	kit:partikel("keping", q, 8, ATAS, 0.8)
	return true
end

-- ---------- Arus Cepat: lima batu elemen dikebut arus, urat cahaya ke kedua tangan ----------
local BATU_ELEMEN = { "api_bola", "angin_piring", "es_terang", "arus", "batu" }
Gambar["petir:matahari"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local buka = kenyal(umur / 0.3) * sisa(umur, a.lama, 0.35)
	local detak = (umur / a.arus[1]) % 1
	local pusat = f * CF(0, 3.9, 0) * PUTAR(0.18 * sin(t), 0, 0.18 * cos(t))
	kit:utuh("gelang", "tembaga", pusat * PUTAR(0, t * 3, 0), V(1.75, 0.4, 1.75) * buka)
	kit:utuh("alas", "lingkar_petir", pusat * PUTAR(0, -t * 8, 0), V(2.3, 3, 2.3) * buka)
	for i, rupa in BATU_ELEMEN do
		local w = -t * 7 + i * 1.257
		local q = pusat * CF(cos(w) * 2.05 * buka, 0, sin(w) * 2.05 * buka)
		local s = (0.42 + 0.16 * (1 - detak)) * buka
		kit:utuh(if rupa == "batu" then "batu" elseif rupa == "es_terang" then "permata" else "bola", rupa, q * PUTAR(t * 3, i, 0), V(s, s, s) * (if rupa == "es_terang" then 1.5 else 1))
		if i % 2 == math.floor(t * 10) % 2 then
			sambung(kit, pusat.Position, q.Position, 0.2, t, i)
		end
	end
	-- urat cahaya mengalir turun ke lengan, dadanya berdenyut
	for sisi = -1, 1, 2 do
		local tangan = (f * CF(sisi * 1.7, -0.9, -0.5)).Position
		sambung(kit, (f * CF(sisi * 0.9, 2.6, 0)).Position + V(0, 1.1, 0), (f * CF(sisi * 1.5, 1, 0)).Position, 0.3, t, sisi + 3)
		sambung(kit, (f * CF(sisi * 1.5, 1, 0)).Position, tangan, 0.36, t, sisi + 6)
		kit:utuh("bola", "arus", CF(tangan) * PUTAR(t * 5, t * 3, 0), V(0.42, 0.42, 0.42) * buka)
	end
	-- jarum jam yang berputar kencang di tanah
	alas(kit, "lingkar_petir", kaki, 3.7 * buka, t * 2, 0.95, 0.3)
	alas(kit, "lingkar_petir", kaki, (1 + 3.4 * detak) * buka, -t * 3, 1 - detak, 0.36)
	for i = 0, 1 do
		local w = t * (9 - 6 * i)
		local d = V(cos(w), 0, sin(w))
		local L = (3.1 - 1.1 * i) * buka
		kit:utuh("bola", "retak_petir", CFrame.lookAt(kaki + d * L / 2 + V(0, 0.5, 0), kaki + d * L + V(0, 0.5, 0)), V(0.10, 0.06, L / 2))
	end
	kit:sembur(e.id .. "sengat", "sengat", f, V(3, 5, 3), 12 * buka, 0.55)
	if e:tiap("detak", kit.kini, a.arus[1]) then
		kit:partikel("percik_petir", pusat.Position, 6, ATAS, 0.7)
	end
end
Habis["petir:matahari"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position + V(0, 3.9, 0)
	kit:partikel("kilat_petir", q, 1, ATAS, 0.9)
	kit:partikel("percik_petir", q, 14, ATAS, 1)
	return true
end

-- ---------- Tenaga Bumi: garis emas naik dari tanah, lingkarnya terisi empat detik ----------
Gambar["tanah:matahari"] = function(kit, e, umur, m, t)
	local a = e.angka.tenaga
	local kaki = pijak(kit, e.asal)
	local u = math.clamp(umur / a.diam, 0, 1)
	local tutup = sisa(umur, e.angka.lama, 0.4)
	alas(kit, "rengkah", kaki, 6.2 * rampas(umur / 0.4), e.id, tutup)
	alas(kit, "cahaya_tanah", kaki, 7 * (0.5 + 0.5 * u), 0, tutup, 0.22)
	alas(kit, "lingkar_tanah", kaki, 5.4 * kenyal(umur / 0.3), t * 0.5, 0.95 * tutup, 0.3)
	alas(kit, "lingkar_tanah", kaki, 5.4 * u + 0.4, -t * 1.2, 0.95 * tutup, 0.36)
	-- dua belas batu penanda bangun satu per satu seiring waktunya
	for i = 1, 12 do
		local w = i * pi / 6
		local v = (u * 12 - i + 1)
		if v > 0 then
			local s = kenyal(v / 0.5) * tutup
			local q = pijak(kit, kaki + V(cos(w) * 5.4, 0, sin(w) * 5.4))
			kit:utuh("pilar", if i % 3 == 0 then "batu" else "batu_tua", CF(q - V(0, 0.2, 0)) * PUTAR(sin(w) * 0.12, w, -cos(w) * 0.12), V(0.36, (0.34 + 0.12 * (i % 3)) * s, 0.36))
			kit:utuh("bola", "retak_tanah", CF(q + V(0, 1.75 + 0.45 * (i % 3) + 0.2 * sin(t * 3 + i), 0)), V(0.17, 0.17, 0.17) * s)
		end
	end
	-- urat emas: naik dari retakan, melengkung ke dadanya
	local dada = tubuh(kit, e).Position
	for i = 1, 7 do
		local v = (t * 0.55 + i / 7) % 1
		local w = i * 0.898 + 0.8 * v
		local r = 4.6 * (1 - v) ^ 1.4 + 0.5
		local q = kaki + V(cos(w) * r, 0.3 + (dada.Y - kaki.Y) * v ^ 1.5, sin(w) * r)
		local lanjut = kaki + V(cos(w + 0.12) * r * 0.86, 0.6 + (dada.Y - kaki.Y) * math.min(1, v + 0.1) ^ 1.5, sin(w + 0.12) * r * 0.86)
		kit:utuh("bola", "retak_tanah", CFrame.lookAt(q, lanjut), V(0.17, 0.17, 1.1) * (0.6 + u) * sin(pi * v) * tutup)
	end
	kit:utuh("rok", "tanah_pusar", CF(kaki) * PUTAR(0, t * 1.6, 0), V(2.2, 3 + 6 * u, 2.2), 0.5 * tutup)
	kit:sembur(e.id .. "naik", "pasir", CF(kaki + V(0, 0.4, 0)), V(9, 0.3, 9), 22 * tutup, 0.8)
	local k = e.ketukan[1]
	if baru(e, k) then
		-- pulih: tunas batu mekar dan semburan emas
		kit:partikel("gelombang_tanah", kaki + V(0, 0.4, 0), 1, ATAS, 1.1)
		kit:partikel("kilat", dada, 1, ATAS, 1.3)
		kit:partikel("kerlip", dada, 22, ATAS, 1.3)
		kit:partikel("daun", kaki + V(0, 1, 0), 14, ATAS, 1.1)
		e.sisa:tambah("cincin", kit.kini, { p = dada, r = 7, arah = ATAS, rupa = "tanah_pusar" })
		kit:bunyi("tanah", dada, 0.8)
	end
end
Habis["tanah:matahari"] = function(kit, e, p, kini, sebab)
	local q = pijak(kit, e.asal)
	if sebab == "batal" then
		-- lingkarannya retak dan runtuh
		e.sisa:tambah("tanah", kini, { p = q + V(0, 1, 0), r = 5, n = 10 })
		kit:partikel("debu_tanah", q + V(0, 1, 0), 6, ATAS, 1)
		kit:bunyi("tanah", q, 0.5)
	end
	return true
end

-- ================== Spiral: menyedot ==================
-- tiga lengan pusaran di tanah; s = jari-jari, gerak = berputar ke dalam
local function lengan(kit, p: Vector3, s: number, n: number, t: number, laju: number, kerja: (Vector3, Vector3, number, number) -> ())
	for i = 1, n do
		for j = 1, 5 do
			local u = (j / 5 - t * laju) % 1
			local w = i / n * 6.283 + 2.6 * (1 - u) + t * laju * 2
			local r = s * u
			local q = p + V(cos(w) * r, 0, sin(w) * r)
			kerja(q, V(-sin(w), 0, cos(w)), u, i * 5 + j)
		end
	end
end
-- ---------- Pusar Bara: api di badan lawan mengalir ke bola yang mengempis lalu meledak ----------
Gambar["api:spiral"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	local inti = p + V(0, 3.4, 0)
	if u < 1 then
		local mekar = rampas(u / 0.3)
		alas(kit, "cahaya_api", p, a.r * 1.3 * mekar, 0, 1, 0.2)
		alas(kit, "lingkar_api", p, a.r * (1.05 - 0.55 * u * u), -t * 6, 1, 0.3)
		alas(kit, "gosong", p, a.r * 0.9 * mekar, -t * 3, 0.9)
		-- lidah api di lengan spiral, rebah mengikuti arus dan makin cepat ke tengah
		lengan(kit, p, a.r * mekar, 3, t, 1.1 + 0.8 * u, function(q, arah, v, i)
			local masuk = (p - q)
			masuk = if masuk.Magnitude > 0.1 then masuk.Unit else ATAS
			lidahKe(kit, pijak(kit, q) + V(0, 0.5 + 1.8 * (1 - v), 0), arah + masuk * 0.7 + V(0, 0.55, 0), (2.4 + 2.6 * v) * sin(pi * (0.15 + 0.85 * v)), t, i)
		end)
		for i = 1, 3 do
			local r = a.r * (0.28 + 0.24 * i) * mekar * (1 - 0.35 * u)
			kit:utuh("rok", if i == 1 then "api_pusar_inti" else "api_pusar", CF(p + V(0, 2.2 - 0.6 * i, 0)) * PUTAR(pi, -t * (13 - 2 * i), 0), V(r, 5 - i, r), 0.85)
		end
		-- api yang tercabut dari badan lawan
		for i, dari in e.titik or {} do
			local ke = inti - dari
			for j = 1, 4 do
				local v = (t * 1.7 + j / 4) % 1
				local q = dari + ke * v + V(0, 3.5 * sin(pi * v), 0)
				lidahKe(kit, q, ke + V(0, 9 * cos(pi * v), 0), 3.6 * (1 - 0.4 * v), t, i * 4 + j, if j == 1 then "api_inti" else nil)
			end
			kit:sembur(e.id .. "cabut" .. i, "bara", CF(dari), V(2, 3, 2), 34, 1)
		end
		-- bolanya membesar, lalu mengempis tepat sebelum meledak
		local b = if u < 0.8 then 0.8 + 1.6 * rampas(u / 0.8) else 2.4 * (1 - 0.8 * (u - 0.8) / 0.2)
		kit:utuh("bola", "api_bola", CF(inti) * PUTAR(t * 7, t * 9, 0), V(b, b, b))
		kit:utuh("rok", "api_pusar_inti", CF(inti) * PUTAR(0.4, -t * 15, 0), V(b * 1.7, 1.6, b * 1.7))
		kit:sembur(e.id .. "serap", "serap", CF(inti), V(a.r, 5, a.r), 60, 1.6)
		kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.6, 0)), V(a.r * 1.5, 0.4, a.r * 1.5), 44, 1)
		kit:cahaya(inti, Hiasan.CORAK.api.cahaya, 3 + 4 * u, 44)
		return
	end
	if e:sekali("ledak") then
		hantam(kit, e, p + V(0, 2, 0), "api", a.r * 1.15, 1.9)
		e.sisa:pecah(kit, kit.kini, p + V(0, 3, 0), { "api" }, a.r)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = a.r * 0.7, elemen = { "api" }, n = 11 })
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 2, 0), r = a.r * 1.5, arah = ATAS, rupa = "api_pusar" })
	end
	-- bekas spiralnya menyala di tanah
	local v = 1 - (umur - a.tunda) / (a.lama - a.tunda)
	lengan(kit, p, a.r, 3, 0.2, 1, function(q, arah, w, i)
		Hiasan.api(kit, CF(pijak(kit, q)), 3.2 * v * (1.1 - 0.4 * w), t, i)
	end)
	alas(kit, "cahaya_api", p, a.r * 1.4, 0, v, 0.25)
end
Habis["api:spiral"] = ya

-- ---------- Mata Topan: badai rata yang lebar dengan mata tenang di tengah ----------
Gambar["angin:spiral"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local akhir = lunak((umur - a.lama + 0.35) / 0.35)
	local buka = rampas(umur / 0.45)
	local R = a.r * buka * (1 + 0.25 * akhir)
	local pudar = 1 - 0.6 * akhir
	-- empat lengan awan melingkar: potongan sabit yang mengecil ke mata
	for lapis = 0, 1 do
		for i = 1, 4 do
			for j = 1, 4 do
				local u = 0.32 + 0.2 * (j - 1)
				local w = i * 1.571 + 1.9 * (1 - u) + t * (3.4 - lapis) + lapis * 0.7
				local r = R * u
				-- rendah di tepi, menanjak ke dinding matanya
				local q = p + V(cos(w) * r, 0.7 + 1.9 * lapis + 5.5 * (1 - u) ^ 1.6, sin(w) * r)
				kit:utuh("tebas", if (i + lapis) % 2 == 0 then "angin_tebas" else "angin_dua", CFrame.lookAt(q, q + V(cos(w), -0.35, sin(w))) * PUTAR(0, 0.5, 0), V(R * (0.2 + 0.2 * u), 16, R * 0.36), pudar)
			end
		end
	end
	-- dinding mata: corong tinggi yang ujungnya mekar jadi payung awan berputar di atas arena
	local tinggi = 13 * buka
	kit:utuh("corong", "angin_dua", CF(p) * PUTAR(0.04 * sin(t * 2), t * 4, 0), V(R * 0.95, tinggi / 3, R * 0.95), pudar)
	kit:utuh("corong", "angin_dua", CF(p) * PUTAR(0, t * 7, 0.04 * sin(t * 2.3)), V(R * 0.6, tinggi / 2.9, R * 0.6), pudar)
	kit:utuh("tiang", "angin_dua", CF(p) * PUTAR(0, t * 9, 0), V(R * 0.2, tinggi / 6.55, R * 0.2), pudar)
	for i = 1, 6 do
		local w = i * 1.047 + t * 2.2
		local r = R * 0.72
		local q = p + V(cos(w) * r, tinggi + 0.5 * sin(t * 3 + i), sin(w) * r)
		kit:utuh("tebas", if i % 2 == 0 then "angin_tebas" else "angin_dua", CFrame.lookAt(q, q + V(cos(w), 0.22, sin(w))) * PUTAR(0, 0.5, 0), V(R * 0.42, 14, R * 0.5), pudar)
	end
	kit:utuh("rok", "angin_dua", CF(p + V(0, tinggi + 0.6, 0)) * PUTAR(0, t * 3, 0), V(R * 0.95, 2.4, R * 0.95), 0.9 * pudar)
	kit:sembur(e.id .. "awan", "debu", CF(p + V(0, tinggi, 0)), V(R * 1.5, 0.6, R * 1.5), 16, 1.6)
	-- dinding matanya dan bibir luarnya
	for i = 1, 3 do
		kit:utuh("rok", if i == 2 then "angin_dua" else "angin_pusar", CF(p + V(0, 0.3 + 2.3 * (i - 1), 0)) * PUTAR(0, t * (12 - 2 * i), 0), V(R * (0.24 + 0.06 * i), 7, R * (0.24 + 0.06 * i)), pudar)
	end
	kit:utuh("rok", "angin_pusar", CF(p + V(0, 0.4, 0)) * PUTAR(pi, t * 4, 0) * CF(0, -2, 0), V(R * 1.02, 4.5, R * 1.02), 0.8 * pudar)
	kit:utuh("piring", "angin_piring", CF(p + V(0, 5.4, 0)) * PUTAR(0, t * 3, 0), V(R * 0.7, 5, R * 0.7), 0.3 * pudar)
	-- mata yang tenang: cahaya bening turun lurus
	alas(kit, "cahaya_angin", p, R * 0.42, 0, 1, 0.35)
	alas(kit, "lingkar_angin", p, R * 0.32, -t, 0.9, 0.4)
	alas(kit, "lingkar_angin", p, R * 1.05, t * 2.4, 0.45, 0.3)
	for i = 1, 7 do
		local w = t * (4 + acak(i)) + i * 0.9
		local r = R * (0.45 + 0.5 * acak(i + 3))
		Hiasan.layang.angin(kit, CF(p + V(cos(w) * r, 2 + 4 * acak(i + 7), sin(w) * r)), 1.5, t, i)
	end
	kit:sembur(e.id .. "debu", "debu", CF(p + V(0, 0.6, 0)), V(R * 1.7, 0.4, R * 1.7), 34, 1)
	kit:sembur(e.id .. "daun", "daun", CF(p + V(0, 2, 0)), V(R * 1.5, 3, R * 1.5), 18, 1.1)
	kit:dengung(e.id, p + V(0, 3, 0))
end
Habis["angin:spiral"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	-- terlempar keluar: cincin beruntun dan semburan ke segala arah
	hantam(kit, e, q + V(0, 1.5, 0), "angin", e.angka.ledak, 1.5)
	for i = 0, 1 do
		e.sisa:tambah("cincin", kini + 0.07 * i, { p = q + V(0, 1 + 2 * i, 0), r = e.angka.ledak * (1.4 - 0.3 * i), arah = ATAS, rupa = "angin_pusar" })
	end
	for i = 1, 10 do
		local w = i * 0.628
		kit:partikel("gores", q + V(cos(w) * 5, 1.5, sin(w) * 5), 4, V(cos(w), 0.15, sin(w)), 1.9)
		kit:partikel("debu", q + V(cos(w) * 6, 0.4, sin(w) * 6), 1, V(cos(w), 0.1, sin(w)), 1.2)
	end
	kit:partikel("daun", q + V(0, 2, 0), 18, ATAS, 1.4)
	return true
end

-- ---------- Napas Beku: hawa dingin yang ikut badan, bernapas melebar ----------
Gambar["es:spiral"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, a.lama, 0.45)
	local buka = rampas(umur / 0.7) * tutup
	local R = a.r * buka
	alas(kit, "beku", kaki, R * 0.96, e.id * 0.3, 0.85)
	alas(kit, "cahaya_es", kaki, R * 0.7, 0, 0.45, 0.2)
	alas(kit, "lingkar_es", kaki, R, t * 0.6, 0.5, 0.3)
	-- dinding kabut yang berputar pelan di tepinya, dan pusaran salju di pinggang
	kit:utuh("rok", "tirai_salju", CF(kaki) * PUTAR(0, t * 0.9, 0), V(R * 0.94, 8, R * 0.94) * V(1, tutup, 1), 0.9)
	kit:utuh("rok", "tirai_salju", CF(kaki) * PUTAR(0, -t * 0.6 + 2, 0), V(R * 0.7, 5.5, R * 0.7) * V(1, tutup, 1), 0.8)
	kit:utuh("rok", "es_pusar", CF(kaki + V(0, 1.4, 0)) * PUTAR(0.06, t * 2.4, 0), V(R * 0.42, 3, R * 0.42), 0.7)
	-- embusan yang melebar dari badan tiap setengah detik
	for i = 0, 1 do
		local v = (umur / (a.napas.tiap * 2) + i / 2) % 1
		kit:utuh("rok", "es_pusar", CF(kaki + V(0, 0.3, 0)) * PUTAR(0, t * 1.5 + i, 0), V(1 + R * v, 4 * (1 - v) + 0.6, 1 + R * v), (1 - v) * tutup)
		alas(kit, "lingkar_es", kaki, 1 + (R - 1) * v, -t, 0.6 * (1 - v) * tutup, 0.36)
	end
	-- salju melayang dalam dua orbit spiral, dan semak kristal di tepinya
	for i = 1, 14 do
		local v = (i / 14 + t * 0.13) % 1
		local w = v * 9 + t * 0.9
		local r = 1.8 + (R - 1.5) * v
		kit:utuh("serpih", if i % 2 == 0 then "es_terang" else "es", CF(kaki + V(cos(w) * r, 0.9 + 3.6 * sin(pi * v) + 0.4 * sin(t * 2 + i), sin(w) * r)) * PUTAR(t * 2 + i, i, t), V(0.45, 0.75, 0.45) * tutup)
	end
	for i = 1, 9 do
		local w = i * 0.698 + e.id
		local q = pijak(kit, kaki + V(cos(w) * R * 0.93, 0, sin(w) * R * 0.93))
		local s = (0.75 + 0.5 * acak(i)) * kenyal((umur - 0.25 - 0.04 * i) / 0.4) * tutup
		kit:utuh("gugus", if i % 2 == 0 then "es" else "es_terang", CF(q - V(0, 0.2, 0)) * PUTAR(sin(w) * 0.4, w, -cos(w) * 0.4), V(s, s * (0.8 + 0.25 * sin(t * 2 + i)), s))
	end
	-- kabut tebal di tanah, mata berembun
	kit:sembur(e.id .. "kabut", "kabut", CF(kaki + V(0, 0.8, 0)), V(R * 1.6, 0.5, R * 1.6), 26 * tutup, 1)
	kit:sembur(e.id .. "keping", "keping", CF(kaki + V(0, 2.5, 0)), V(R * 1.4, 3, R * 1.4), 24 * tutup, 0.8)
	if e:tiap("napas", kit.kini, a.napas.tiap * 2) then
		kit:bunyi("es", f.Position, 0.45)
		kit:partikel("kabut", (f * CF(0, 1.6, -1.3)).Position, 4, f.LookVector, 0.6)
	end
end
Habis["es:spiral"] = function(kit, e, p, kini)
	local q = select(2, tubuh(kit, e))
	kit:partikel("kabut", q + V(0, 1, 0), 9, ATAS, 1.2)
	e.sisa:tambah("bekas", kini, { p = q, r = e.angka.r * 0.9, rupa = "beku", umur = 2, lanjut = true })
	return true
end

-- ---------- Kumparan: bola listrik yang digulung di antara dua kumparan ----------
-- s = besar bolanya
local function bolaKumparan(kit, g: CFrame, s: number, t: number, u: number)
	kit:utuh("bola", "arus", g * PUTAR(t * 5, t * 7, t * 3), V(s, s, s) * (1 + 0.05 * sin(t * 31)))
	kit:utuh("bola", "petir_pusar2", g * PUTAR(t * 3, -t * 6, 0), V(s, s, s) * 1.16, 0.45)
	for i = 1, 3 do
		kit:utuh("rok", if i == 2 then "petir_pusar2" else "petir_pusar", g * PUTAR(i * 1.05 + t * 1.3, t * 13, i * 0.8) * CF(0, -0.3 * s, 0), V(s * 1.38, s * 1.5, s * 1.38), 0.9)
	end
	for i = 1, 3 + math.floor(3 * u) do
		local w1, w2 = acak(math.floor(t * 15) + i * 3) * 6.28, acak(math.floor(t * 15) + i * 5 + 1) * 3 - 1.5
		local d = V(cos(w1) * cos(w2), sin(w2), sin(w1) * cos(w2))
		sambung(kit, g.Position + d * s * 0.9, g.Position + d * s * (1.7 + 0.5 * u), 0.3 + 0.2 * u, t, i)
	end
end
Gambar["petir:spiral"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local u = math.clamp(umur / e.angka.kumpar.penuh, 0, 1)
	-- ditahan di samping bahu kanan, supaya pandangan ke depan tetap lega
	local s = 0.45 + 1.35 * rampas(u)
	local g = f * CF(2.5 + 0.55 * s, 1.1 + 0.5 * s, -1.2)
	bolaKumparan(kit, g, s, t, u)
	for sisi = -1, 1, 2 do
		-- dua kumparan tembaga yang menggulungnya
		local c = g * PUTAR(0, 0, 0.5) * CF(0, sisi * (s * 1.45 + 0.35), 0)
		for j = 0, 3 do
			local b = (0.7 + 0.35 * s) * (1 - 0.16 * j)
			kit:utuh("gelang", if j == 0 then "retak_petir" else "tembaga", c * CF(0, sisi * 0.2 * j, 0) * PUTAR(0, t * 4 * sisi, 0), V(0.62 * b, 0.4, 0.62 * b))
		end
		kit:utuh("bola", "tembaga", c * CF(0, sisi * 0.78, 0), V(0.2, 0.2, 0.2))
		sambung(kit, c.Position, g.Position, 0.45, t, sisi + 5)
	end
	-- arusnya ditarik dari tanah, makin banyak menjelang penuh
	for i = 1, 2 + math.floor(3 * u) do
		local w = i * 1.257 + math.floor(t * 9) * 0.8
		local q = pijak(kit, kaki + V(cos(w), 0, sin(w)) * (4.5 + 2 * acak(i)))
		sambung(kit, q + V(0, 0.2, 0), g.Position, 0.34, t, i + 20)
	end
	alas(kit, "lingkar_petir", kaki, 3.6 + 1.8 * u, t * (2 + 4 * u), 1, 0.3)
	alas(kit, "cahaya_petir", kaki, 4 + 2 * u, 0, 0.35, 0.2)
	kit:sembur(e.id .. "serap", "serap", g, V(6, 6, 6), 30 + 40 * u, 1.2)
	kit:sembur(e.id .. "sengat", "sengat", g, V(s * 2, s * 2, s * 2), 14 + 20 * u, 0.8)
	kit:cahaya(g.Position, Hiasan.CORAK.petir.cahaya, 1 + 1.4 * u, 30)
	if u >= 1 and e:sekali("penuh") then
		kit:partikel("kilat_petir", g.Position, 1, ATAS, 1.3)
		e.sisa:tambah("cincin", kit.kini, { p = g.Position, r = 7, arah = ATAS, rupa = "petir_pusar" })
		kit:bunyi("petir", g.Position, 0.8)
	end
end
Habis["petir:spiral"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position
	kit:partikel("kilat_petir", q + e.arah * 2, 1, ATAS, 1.2)
	e.sisa:tambah("cincin", kini, { p = q + e.arah * 2.5, r = 8, arah = e.arah, rupa = "petir_pusar" })
	kit:bunyi("petir", q, 0.9)
	kit:getar(0.3, q)
	return true
end
Gambar["G.kumparan"] = function(kit, e, umur, m, t)
	local p, r = e.letak, e.angka.r
	local f = CFrame.lookAt(p, p + e.arah)
	bolaKumparan(kit, f, r * 0.92, t, 1)
	-- ekornya: gulungan yang tertinggal di belakang
	kit:utuh("heliks", "petir_pusar", f * CF(0, 0, r * 0.4) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(r * 0.8, r * 0.85, r * 0.8), 0.9)
	for i = 1, 3 do
		kit:utuh("rok", "petir_pusar", f * CF(0, 0, r * 1.1 * i) * PUTAR(pi / 2, 0, 0) * PUTAR(0, -t * 14, 0), V(r * (1.2 - 0.26 * i), 2, r * (1.2 - 0.26 * i)), 1 - 0.24 * i)
	end
	local bawah = pijak(kit, p)
	if p.Y - bawah.Y < 9 then
		for i = 1, 2 do
			local w = acak(math.floor(t * 14) + i) * 6.28
			sambung(kit, p, pijak(kit, p + V(cos(w) * r * 1.6, 0, sin(w) * r * 1.6)), 0.5, t, i + 30)
		end
		if e:tiap("hangus", kit.kini, 0.09) then
			e.sisa:tambah("bekas", kit.kini, { p = bawah, r = r * 1.1, rupa = "sambar", umur = 1.3 })
		end
	end
	kit:sembur(e.id .. "percik", "percik_petir", f * PUTAR(pi / 2, 0, 0), V(r, 0.4, r), 50, 1)
	kit:cahaya(p, Hiasan.CORAK.petir.cahaya, 6, 50)
end
Habis["G.kumparan"] = function(kit, e, p, kini)
	local r = e.angka.ledak
	hantam(kit, e, p, "petir", r, 1.1 + r / 12)
	e.sisa:tambah("petir", kini, { p = p, r = r * 1.1 })
	e.sisa:tambah("cincin", kini, { p = p, r = r * 1.4, arah = ATAS, rupa = "petir_pusar" })
	e.sisa:tambah("cincin", kini, { p = p, r = r * 1.2, arah = e.arah, rupa = "petir_pusar2" })
	return true
end

-- ---------- Pasir Hisap: corong pasir yang berputar ke lubang di tengahnya ----------
Gambar["tanah:spiral"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = rampas(umur / 0.5) * sisa(umur, a.lama, 0.5)
	local R = a.r * buka
	alas(kit, "rengkah", p, R * 1.12, e.id, 1)
	-- lapisan pasir: makin ke tengah makin cepat dan makin gelap
	alas(kit, "pasir_putar", p, R, -t * 1.0, 1, 0.16)
	alas(kit, "pasir_putar", p, R * 0.68, -t * 1.9 + 1, 1, 0.28)
	alas(kit, "pasir_gelap", p, R * 0.42, -t * 3.2 + 2, 1, 0.40)
	alas(kit, "pasir_gelap", p, R * 0.2, -t * 6, 1, 0.52)
	-- pematang di tepinya, bergelombang masuk
	for i = 1, 11 do
		local w = i * 0.571 - t * 0.35
		local s = (1.1 + 0.5 * acak(i)) * buka
		kit:utuh("batu", "pasir_gumpal", CF(pijak(kit, p + V(cos(w) * R, 0, sin(w) * R)) - V(0, 0.45, 0)) * PUTAR(0, -w, 0), V(s * 0.95, s * (0.36 + 0.08 * sin(t * 2 + i)), s * 2.5))
	end
	alas(kit, "lingkar_tanah", p, R * 0.98, -t * 0.8, 0.7, 0.55)
	-- tiga gelombang pasir melengkung yang digulung ke tengah
	lengan(kit, p, R, 3, t, 0.35, function(q, arah, v, i)
		kit:utuh("tebas", "tanah_tebas", CFrame.lookAt(pijak(kit, q) + V(0, 0.5, 0), q + arah + V(0, 0.5, 0)) * PUTAR(0, 0, 0.5), V(1.8 + 2 * v, 9, 2.8 + 2 * v) * sin(pi * (0.12 + 0.76 * v)))
	end)
	-- batu dan tulang pohon yang terseret spiral lalu tenggelam
	for i = 1, 8 do
		local v = (i / 8 + t * 0.16) % 1
		local w = i * 2.4 - 5 * v
		local r = R * (0.94 - 0.84 * v)
		local b = (0.55 + 0.35 * acak(i)) * sin(pi * math.min(1, (1 - v) * 1.4 + 0.1)) * buka
		kit:utuh(if i % 3 == 0 then "lempeng" else "batu", "batu_tua", CF(pijak(kit, p + V(cos(w) * r, 0, sin(w) * r)) + V(0, 0.35 - 0.7 * v, 0)) * PUTAR(v * 7 + i, i, v * 4), V(b, b * 0.8, b))
	end
	kit:utuh("rok", "tanah_pusar", CF(p) * PUTAR(pi, -t * 5, 0) * CF(0, -1, 0), V(R * 0.62, 2.3, R * 0.62), 0.6)
	kit:utuh("rok", "tanah_pusar2", CF(p) * PUTAR(pi, -t * 8, 0) * CF(0, -1.3, 0), V(R * 0.34, 3, R * 0.34), 0.6)
	kit:sembur(e.id .. "pasir", "pasir", CF(p + V(0, 0.6, 0)), V(R * 1.6, 0.3, R * 1.6), 40 * buka, 1)
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.5, 0)), V(R, 0.3, R), 9 * buka, 0.8)
	if e:sekali("longsor") then
		kit:bunyi("tanah", p, 0.9)
		kit:getar(0.25, p)
	end
end
Habis["tanah:spiral"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("bekas", kini, { p = q, r = e.angka.r, rupa = "rengkah", umur = 2, lanjut = true })
	kit:partikel("debu_tanah", q + V(0, 0.5, 0), 6, ATAS, 1)
	return true
end

return { Gambar = Gambar, Habis = Habis }

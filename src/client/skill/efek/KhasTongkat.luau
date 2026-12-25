--!strict
-- Gambar sepuluh campuran tongkat (tiga pukulan dari dekat) dan delapan jurus tiga elemen.
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam

local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function ya(): boolean
	return true
end

-- ================== Tongkat ==================
local AYUN = 0.17 -- detik satu ayunan
-- Letak badan dan putaran senjata: berayun kanan ke kiri, lalu balik. Hasil: badan, sudut ayun, pukulan terakhir, umurnya.
local function ayunan(kit, e): (CFrame, number, any, number)
	local badan = if e.badan then e.badan.Position else e.letak
	local k = e.ketukan[#e.ketukan]
	local f = hadap(badan, if k then k.d else e.arah)
	if not k then
		return f, rad(-105), nil, 0
	end
	local v = kit.kini - k.t
	local sisi = if k.n % 2 == 1 then 1 else -1
	return f, rad(sisi * (-105 + 210 * rampas(v / AYUN))), k, v
end
-- Senjata yang dipegang: gagang di tangan, ujungnya menghadap keluar
local function genggam(f: CFrame, w: number, tegak: number): CFrame
	return f * PUTAR(0, -w, 0) * CF(0.2, 0.35, -1.5) * PUTAR(tegak, 0, 0)
end
local function tongkat(kit, g: CFrame, panjang: number, rupa: string, s: number)
	kit:utuh("pilar", rupa, g * PUTAR(-pi / 2, 0, 0) * CF(0, -1, 0), V(0.17, panjang / 4.1, 0.17) * s)
	kit:utuh("gelang", rupa, g * CF(0, 0, -panjang + 1.2) * PUTAR(pi / 2, 0, 0), V(0.34, 1, 0.34) * s)
end
-- busur tebasan yang mekar lalu memudar
local function busur(kit, k, v: number, jauh: number, rupa: string, naik: number, miring: number, t: number, lebar: number?)
	local u = v / 0.42
	if u < 0 or u > 1 then
		return
	end
	local sisi = if k.n % 2 == 1 then 1 else -1
	local r = jauh * (0.55 + 0.45 * rampas(u * 1.6))
	local f = hadap(k.a + V(0, naik, 0), k.d) * PUTAR(0, 0, sisi * miring) * CF(0, 0, 0.1 * jauh)
	kit:utuh("tebas", rupa, f, V(r * (lebar or 1), 7, r), 1 - lunak((u - 0.35) / 0.65))
	kit:utuh("tebas", rupa, f * CF(0, 0.15, 0.09 * jauh), V(r * (lebar or 1) * 0.86, 5, r * 0.88), (1 - lunak((u - 0.2) / 0.7)) * 0.8)
end
-- arah dari badan ke sudut w (radian) di dalam kipas pukulan
local function jari(k, w: number): Vector3
	return (hadap(Vector3.zero, k.d) * PUTAR(0, w, 0)).LookVector
end
local function tiapPukul(kit, e, kerja: (any, number) -> ())
	for _, k in e.ketukan do
		local v = kit.kini - k.t
		if v < 0.7 then
			kerja(k, v)
		end
	end
end

-- ---------- Kipas Api: kibasan yang menyembur ----------
Gambar["R.bantu|angin+api"] = function(kit, e, umur, m, t)
	local f, w = ayunan(kit, e)
	local g = genggam(f, w, 0.1)
	local pudar = sisa(umur, e.angka.lama, 0.2)
	-- kipas lipat dari lidah api
	for i = -3, 3 do
		kit:utuh("lidah", if i % 2 == 0 then "api" else "api_inti", g * PUTAR(0, i * 0.24, 0) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, i, 0), V(1.0, 1.75 + 0.1 * sin(t * 15 + i), 0.55) * pudar)
	end
	local jauh, sudut = e.angka.tebas[3], rad(e.angka.tebas[4])
	tiapPukul(kit, e, function(k, v)
		busur(kit, k, v, 11, "api_tebas", 0.2, 0.22, t)
		if e:sekali("k" .. k.n) then
			kit:bunyi("api", k.a, 0.9)
			kit:getar(0.2, k.a)
			for i = -2, 2 do
				kit:partikel("semburan", k.a + jari(k, i * sudut * 0.42) * 4, 5, jari(k, i * sudut * 0.42), 1)
			end
			kit:partikel("gores", k.a + k.d * 4, 12, k.d, 1.6)
		end
		-- barisan lidah api yang tersapu keluar di sepanjang kipasnya
		local u = v / 0.5
		if u < 1 then
			for i = 1, 9 do
				local a = ((i - 0.5) / 9 * 2 - 1) * sudut
				local d = jari(k, a)
				local q = pijak(kit, k.a + d * jauh * (0.25 + 0.72 * rampas(u)))
				kit:utuh("lidah", "api", CFrame.lookAt(q, q + d) * PUTAR(-0.85, 0, 0) * PUTAR(0, t * 9 + i, 0), V(2.2, 2.4 + 0.8 * acak(i), 2.2) * (1 - lunak((u - 0.45) / 0.55)))
			end
			alas(kit, "cahaya_api", k.a + k.d * jauh * 0.6, jauh * 0.6, 0, 1 - u, 0.3)
		end
	end)
	kit:cahaya(f.Position + f.LookVector * 5, Hiasan.CORAK.api.cahaya, 3, 30)
end

-- ---------- Tongkat Dua Suhu: merah, biru, lalu silang ----------
Gambar["R.bantu|api+es"] = function(kit, e, umur, m, t)
	local f, w = ayunan(kit, e)
	local g = genggam(f, w, 0)
	tongkat(kit, g, 6, "panah", 1.2)
	local pudar = sisa(umur, e.angka.lama, 0.2)
	Hiasan.api(kit, g * CF(0, 0, -5.2) * PUTAR(-pi / 2, 0, 0), 3.2 * pudar, t, 1)
	kit:utuh("gugus", "es_terang", g * CF(0, 0, 1.3) * PUTAR(pi / 2, 0, 0), V(0.65, 0.7, 0.65) * pudar)
	tiapPukul(kit, e, function(k, v)
		local panas = k.n ~= 2
		if panas then
			busur(kit, k, v, 12, "api_tebas", 0.2, if k.n == 3 then 0.7 else 0.15, t)
		end
		if k.n >= 2 then
			busur(kit, { a = k.a, d = k.d, n = k.n + 1 }, v - 0.03, 12, "es_tebas", 0, if k.n == 3 then 0.7 else 0.15, t)
		end
		if e:sekali("k" .. k.n) then
			local p = k.a + k.d * 6
			if panas then
				kit:partikel("percik", p, 12, k.d, 1)
				kit:partikel("bara", p, 10, k.d, 1)
			end
			if k.n >= 2 then
				kit:partikel("percik_es", p, 12, k.d, 1)
				kit:partikel("keping", p, 10, k.d, 1)
			end
			kit:bunyi(if panas then "api" else "es", k.a, 0.8)
			if k.n == 3 then
				-- panas bertemu dingin: udara retak dan mengepul
				kit:partikel("uap", p, 6, ATAS, 0.7)
				e.sisa:tambah("tiang", kit.kini, { p = pijak(kit, p), r = 6, rupa = {}, uap = true })
				e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, p), r = 7, rupa = "beku", retak = "retak_api" })
				kit:getar(0.45, p)
				kit:jeda(0.06, p)
				kit:bunyi("pecah", p, 0.8)
			end
		end
	end)
end

-- ---------- Tinju Surya: kepalan bercahaya, tiap pukulan sebuah matahari ----------
Gambar["R.bantu|api+petir"] = function(kit, e, umur, m, t)
	local f, _, k0, v0 = ayunan(kit, e)
	for sisi = -1, 1, 2 do
		-- kepalan yang sedang memukul melesat ke depan, yang lain siap di pinggang
		local pukul = k0 and (k0.n % 2 == 1) == (sisi == 1)
		local maju = if pukul then 1.2 + 7.5 * rampas(v0 / 0.10) * (1 - lunak((v0 - 0.14) / 0.2)) else 1.0
		local g = f * CF(sisi * 1.35, 0.35, -maju)
		kit:utuh("kepalan", "api_bola", g, V(0.72, 0.72, 0.72) * (if pukul then 1.25 else 1) * kenyal(umur / 0.15))
		kit:utuh("rok", "petir_pusar", g * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 14, 0), V(1.15, 3.6, 1.15))
		for i = 1, 2 do
			local a = acak(math.floor(t * 15) + i * 3 + sisi) * 6.28
			sambung(kit, g.Position, (g * CF(cos(a) * 1.6, sin(a) * 1.6, 0.4)).Position, 0.25, t, i)
		end
	end
	tiapPukul(kit, e, function(k, v)
		local p = k.a + k.d * 8 + V(0, 0.6, 0)
		local u = v / 0.4
		if u < 1 then
			local h = CFrame.lookAt(p, p + k.d) * PUTAR(pi / 2, 0, 0)
			local r = (3 + k.n) * (0.4 + 0.8 * rampas(u))
			-- piringan matahari dan sinar-sinarnya
			kit:utuh("alas", "lingkar_api", h * PUTAR(0, t * 5, 0), V(r, 4, r), 1 - u)
			kit:utuh("bola", "fajar", CF(p), V(1, 1, 1) * r * 0.42 * (1 - lunak(u)))
			for i = 1, 8 do
				local a = i * 0.785 + k.n
				local d = (h * PUTAR(0, a, 0)).LookVector
				kit:utuh("lidah", if i % 2 == 0 then "fajar_tepi" else "fajar", CFrame.lookAt(p + d * r * 0.55, p + d * 20) * PUTAR(-pi / 2, 0, 0), V(0.75, r * 0.40, 0.75) * (1 - u))
			end
		end
		if e:sekali("k" .. k.n) then
			kit:partikel("kilat", p, 1, ATAS, 1 + 0.35 * k.n)
			kit:partikel("percik_petir", p, 14, k.d, 1)
			kit:partikel("percik", p, 10, k.d, 1)
			e.sisa:tambah("cincin", kit.kini, { p = p, r = 5 + 2 * k.n, arah = k.d, rupa = "api_pusar_inti" })
			kit:cahaya(p, Color3.fromRGB(255, 235, 170), 6, 60, 0.18)
			kit:bunyi(if k.n == 3 then "ledak" else "petir", p, 0.8)
			kit:getar(0.2 + 0.12 * k.n, p)
			kit:jeda(0.03 * k.n, p)
		end
	end)
end

-- ---------- Sarung Magma: kepalan lava yang menghantam tanah ----------
Gambar["R.bantu|api+tanah"] = function(kit, e, umur, m, t)
	local f, _, k0, v0 = ayunan(kit, e)
	for sisi = -1, 1, 2 do
		local pukul = k0 and (k0.n % 2 == 1) == (sisi == 1)
		-- diangkat ke atas bahu lalu jatuh ke tanah di depan
		local u = if pukul then rampas(v0 / 0.13) * (1 - lunak((v0 - 0.2) / 0.2)) else 0
		local g = f * CF(sisi * (1.6 - 0.9 * u), 0.8 + 2.8 * sin(u * pi) - 2.2 * u, -1.2 - 5.6 * u) * PUTAR(-1.0 * u, 0, 0)
		local s = (if pukul then 1.35 else 0.95) * kenyal(umur / 0.18)
		kit:utuh("kepalan", "lava", g, V(s, s, s))
		kit:utuh("batu", "lava_batu", g * CF(0, 0, 1.9 * s) * PUTAR(0, 0, sisi), V(0.95, 0.9, 1.0) * s)
		kit:sembur(e.id .. "tetes" .. sisi, "percik", g * PUTAR(pi, 0, 0), V(1.4, 0.4, 1.4), 12, 0.6)
	end
	tiapPukul(kit, e, function(k, v)
		local p = pijak(kit, k.a + k.d * 7.4)
		if v > 0.09 and e:sekali("k" .. k.n) then
			hantam(kit, e, p + V(0, 0.8, 0), "tanah", 5.5, 0.9)
			hantam(kit, e, p + V(0, 0.8, 0), "api", 4.5, 0.6)
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.8, 0), r = 5, rupa = "lava", n = 8 })
		end
		local u = (v - 0.09) / 0.45
		if u > 0 and u < 1 then
			for i = 1, 6 do
				local a = i * 1.047 + k.n
				local q = p + V(cos(a), 0, sin(a)) * (1.2 + 3 * rampas(u))
				kit:utuh("lidah", "lava", CFrame.lookAt(q, q + V(cos(a), 0, sin(a))) * PUTAR(-0.6, 0, 0), V(1.5, 1.9 * sin(u * pi), 1.5))
			end
		end
	end)
end

-- ---------- Napas Salju: tiga hembusan makin jauh ----------
Gambar["R.bantu|angin+es"] = function(kit, e, umur, m, t)
	local f = ayunan(kit, e)
	local mulut = f * CF(0, 1.4, -1)
	kit:utuh("rok", "es_pusar", mulut * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(1, 2.4, 1) * (1 + 0.2 * sin(t * 9)))
	tiapPukul(kit, e, function(k, v)
		local L = e.angka.tebas[3] * (0.7 + 0.15 * k.n)
		local u = v / 0.55
		if u < 1 then
			local h = CFrame.lookAt(k.a + V(0, 1, 0), k.a + V(0, 0.4, 0) + k.d * 12)
			local buka = rampas(u * 1.5)
			local pudar = 1 - lunak((u - 0.45) / 0.55)
			kit:utuh("corong", "tirai_salju", h * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8, 0), V(L * 0.44, L / 3, L * 0.32) * buka, pudar)
			kit:utuh("corong", "es_pusar", h * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 11, 0), V(L * 0.34, L / 3.1, L * 0.24) * buka, pudar * 0.9)
			for i = 1, 7 do
				local a = i * 2.4 + t * 5
				local z = ((i / 7) + u * 0.8) % 1
				Hiasan.layang.es(kit, h * CF(cos(a) * z * L * 0.3, sin(a) * z * L * 0.2, -z * L * buka), 0.75 * pudar, t, i)
			end
		end
		if e:sekali("k" .. k.n) then
			for i = -1, 1 do
				kit:partikel("kabut", k.a + jari(k, i * 0.4) * L * 0.5, 4, jari(k, i * 0.4), 1)
				kit:partikel("keping", k.a + jari(k, i * 0.4) * L * 0.4, 7, jari(k, i * 0.4), 1.2)
				e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, k.a + jari(k, i * 0.5) * L * 0.65), r = 3 + k.n, rupa = "beku" })
			end
			kit:partikel("gores", k.a + k.d * 3, 14, k.d, 1.8)
			kit:bunyi("angin", k.a, 0.8)
			if k.n == 3 then
				e.sisa:tambah("taring", kit.kini, { p = k.a, arah = k.d, jauh = L * 0.9, laju = 60, sudah = 0 })
				kit:bunyi("es", k.a, 1)
			end
		end
	end)
end

-- ---------- Tongkat Kristal: ujungnya prisma, kilat meloncat ----------
Gambar["R.bantu|es+petir"] = function(kit, e, umur, m, t)
	local f, w, k0, v0 = ayunan(kit, e)
	local g = genggam(f, w, 0)
	tongkat(kit, g, 5.4, "es", 1.15)
	local ujung = g * CF(0, 0, -5.4)
	kit:utuh("permata", "es_terang", ujung * PUTAR(pi / 2, 0, t * 3), V(1.15, 1.5, 1.15))
	kit:utuh("gugus", "es", ujung * CF(0, 0, 0.6) * PUTAR(-pi / 2, 0, 0), V(0.5, 0.5, 0.5))
	for i = 1, 3 do
		local a = i * 2.09 + t * 9
		sambung(kit, ujung.Position, (ujung * CF(cos(a) * 1.9, sin(a) * 1.9, 0.4)).Position, 0.3, t, i)
	end
	tiapPukul(kit, e, function(k, v)
		busur(kit, k, v, 11.5, "es_tebas", 0.2, 0.28, t)
		busur(kit, k, v - 0.04, 9.5, "petir_tebas", 0.35, 0.28, t)
		if e:sekali("k" .. k.n) then
			local p = k.a + k.d * 7 + V(0, 0.5, 0)
			kit:partikel("percik_es", p, 12, k.d, 1)
			kit:partikel("percik_petir", p, 12, k.d, 1)
			kit:partikel("sengat", p, 5, ATAS, 1)
			e.sisa:tambah("petir", kit.kini, { p = p, r = 5 })
			e.sisa:tambah("es", kit.kini, { p = p, r = 5, n = 8 })
			kit:bunyi("pecah", p, 0.5)
			kit:bunyi("petir", p, 0.6)
			kit:getar(0.2, p)
		end
	end)
end

-- ---------- palu besar: dipakai Palu Beku, Palu Guntur, dan Palu Tempa ----------
-- u = 0 terangkat di atas kepala, 1 menancap di tanah
local function paluJatuh(f: CFrame, u: number, s: number, jauh: number): CFrame
	return f * CF(0, 0.4 - 2.2 * u, -0.9 - (jauh - 5.2 * s) * u) * PUTAR(rad(38) - rad(122) * u, 0, 0) * CF(0, 0, 0)
end
local function jatuhnya(v: number, jeda: number): number
	-- turun sangat cepat, menancap sebentar, lalu terangkat lagi
	return rampas(v / 0.1) * (1 - lunak((v - 0.2) / math.max(0.12, jeda - 0.28)))
end

Gambar["R.bantu|es+tanah"] = function(kit, e, umur, m, t)
	local f, _, k0, v0 = ayunan(kit, e)
	local s = 1.5 * kenyal(umur / 0.18)
	local g = paluJatuh(f, if k0 then jatuhnya(v0, e.angka.tebas[2]) else 0, s, 9.5)
	kit:utuh("palu", "batu_es", g, V(s, s, s))
	for i = 1, 4 do
		local x = if i % 2 == 0 then 0.8 else -0.8
		kit:utuh("gugus", "es_terang", g * CF(x * s, 4.1 * s, (if i < 3 then 1.4 else -1.4) * s) * PUTAR(if i < 3 then pi / 2 else -pi / 2, 0, i), V(0.7, 0.6, 0.7) * s)
	end
	kit:sembur(e.id .. "kabut", "kabut", g * CF(0, 4 * s, 0), V(3, 2, 3), 14, 0.6)
	tiapPukul(kit, e, function(k, v)
		local p = pijak(kit, k.a + k.d * 8)
		if v > 0.07 and e:sekali("k" .. k.n) then
			hantam(kit, e, p + V(0, 1, 0), "es", 7 + k.n, 0.7 + 0.25 * k.n)
			hantam(kit, e, p + V(0, 1, 0), "tanah", 6, 0.6)
			e.sisa:tambah("mahkota", kit.kini, { p = p, r = 4.5 + 1.6 * k.n, elemen = { "es" }, n = 7 + k.n })
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = 6, rupa = "batu_es", n = 8 })
		end
	end)
end

Gambar["R.bantu|petir+tanah"] = function(kit, e, umur, m, t)
	local f, _, k0, v0 = ayunan(kit, e)
	local s = 1.5 * kenyal(umur / 0.18)
	local g = paluJatuh(f, if k0 then jatuhnya(v0, e.angka.tebas[2]) else 0, s, 6.5)
	kit:utuh("palu", "besi_hitam", g, V(s, s, s))
	local kepala = (g * CF(0, 4.1 * s, 0)).Position
	for _, z in { -0.72, 0.72 } do
		kit:utuh("gelang", "retak_petir", g * CF(0, 4.1 * s, z * s) * PUTAR(pi / 2, 0, 0), V(0.98, 0.45, 0.90) * s)
	end
	for i = 1, 3 do
		local a = acak(math.floor(t * 14) + i * 5) * 6.28
		sambung(kit, kepala, kepala + V(cos(a), 0.8 * sin(a * 3), sin(a)) * 3.2, 0.4, t, i)
	end
	tiapPukul(kit, e, function(k, v)
		local p = pijak(kit, k.a + k.d * 4)
		local R = e.angka.tebas[3]
		if v > 0.07 and e:sekali("k" .. k.n) then
			hantam(kit, e, p + V(0, 1, 0), "petir", R * 1.1, 0.8 + 0.25 * k.n)
			hantam(kit, e, p + V(0, 1, 0), "tanah", R * 0.8, 0.7)
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = 7, n = 8 })
			Alat.petirLangit(kit, e, p, 50, 1 + 0.3 * k.n)
		end
		-- arus merambat keluar lewat tanah ke segala arah
		local u = (v - 0.07) / 0.4
		if u > 0 and u < 1 then
			for i = 1, 7 do
				local a = i * 0.898 + k.n
				local d = V(cos(a), 0, sin(a))
				local q1, q2 = pijak(kit, p + d * R * math.max(0, rampas(u) - 0.45)), pijak(kit, p + d * R * rampas(u))
				sambung(kit, q1 + V(0, 0.4, 0), q2 + V(0, 0.4, 0), 0.6, t, i, 1 - u)
			end
			alas(kit, "sambar", p, R * rampas(u), k.n, 1 - u, 0.3)
		end
	end)
end

-- ---------- Tongkat Guntur: dua sabetan naik, lalu langit menjawab ----------
Gambar["R.bantu|angin+petir"] = function(kit, e, umur, m, t)
	local f, w, k0 = ayunan(kit, e)
	local g = genggam(f, w, if k0 and k0.n == 3 then 1.1 else 0.25)
	tongkat(kit, g, 6.2, "besi_hitam", 1.1)
	for _, z in { 1, -5.2 } do
		local q = g * CF(0, 0, z)
		kit:utuh("bola", "arus", q * PUTAR(t * 4, t * 6, 0), V(0.62, 0.62, 0.62))
		kit:utuh("rok", "angin_pusar", q * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 15, 0), V(1.3, 3, 1.3))
	end
	sambung(kit, (g * CF(0, 0, 1)).Position, (g * CF(0, 0, -5.2)).Position, 0.35, t, 3)
	tiapPukul(kit, e, function(k, v)
		busur(kit, k, v, 11.5, "petir_tebas", 0.4, 0.55, t)
		busur(kit, k, v - 0.03, 13, "angin_tebas", 0.2, 0.55, t)
		if e:sekali("k" .. k.n) then
			local p = k.a + k.d * 6
			kit:partikel("gores", p, 14, V(k.d.X, 0.8, k.d.Z), 0.9)
			kit:partikel("percik_petir", p, 12, V(k.d.X, 0.8, k.d.Z), 1)
			kit:bunyi("angin", p, 0.7)
			kit:bunyi("petir", p, 0.4)
			if k.n == 3 then
				-- pusaran pendek yang melempar ke atas
				e.sisa:tambah("tiang", kit.kini, { p = pijak(kit, p), r = 6, rupa = { "angin_pusar", "petir_pusar" } })
				kit:partikel("awan_badai", p + V(0, 26, 0), 9, ATAS, 1.5)
				kit:getar(0.4, p)
			end
		end
	end)
end

-- ---------- Sarung Kerikil: tinju yang menyemburkan batu ----------
Gambar["R.bantu|angin+tanah"] = function(kit, e, umur, m, t)
	local f, _, k0, v0 = ayunan(kit, e)
	for sisi = -1, 1, 2 do
		local pukul = k0 and (k0.n % 2 == 1) == (sisi == 1)
		local maju = if pukul then 1.2 + 3.4 * rampas(v0 / 0.09) * (1 - lunak((v0 - 0.12) / 0.18)) else 1.0
		local g = f * CF(sisi * 1.35, 0.4, -maju)
		kit:utuh("kepalan", "batu", g, V(0.75, 0.75, 0.75) * (if pukul then 1.2 else 1) * kenyal(umur / 0.15))
		for i = 1, 5 do
			local a = i * 1.257 + t * 11 * sisi
			local b = 0.2 + 0.1 * acak(i)
			kit:utuh("batu", "batu_tua", g * CF(cos(a) * 1.35, sin(a) * 1.35, 0.6) * PUTAR(a, i, 0), V(b, b, b))
		end
		kit:utuh("rok", "tanah_pusar", g * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 13, 0), V(1.25, 4, 1.25), 0.8)
	end
	tiapPukul(kit, e, function(k, v)
		local L, sudut = e.angka.tebas[3], rad(e.angka.tebas[4])
		if e:sekali("k" .. k.n) then
			for i = -1, 1 do
				kit:partikel("pasir", k.a + jari(k, i * sudut * 0.5) * 3, 12, jari(k, i * sudut * 0.5), 1.8)
				kit:partikel("debu_tanah", k.a + jari(k, i * sudut * 0.6) * 7, 3, jari(k, i * sudut * 0.6), 0.9)
			end
			e.sisa:tambah("cincin", kit.kini, { p = k.a + k.d * 4, r = 6, arah = k.d, rupa = "tanah_pusar" })
			kit:bunyi("tanah", k.a, 0.8)
			kit:getar(0.25, k.a)
		end
		-- berondongan kerikil menyebar mengikuti kipasnya
		local u = v / 0.34
		if u < 1 then
			for i = 1, 16 do
				local d = jari(k, (acak(i + k.n * 20) * 2 - 1) * sudut)
				local z = L * (0.15 + rampas(u) * (0.55 + 0.4 * acak(i + 5)))
				local b = (0.26 + 0.32 * acak(i + 2)) * (1 - lunak((u - 0.7) / 0.3))
				kit:utuh("batu", if i % 3 == 0 then "batu_tua" else "batu", CF(k.a + d * z + V(0, 0.6 + 2 * (acak(i + 9) - 0.5) * u, 0)) * PUTAR(t * 11 + i, i, t * 8), V(b, b, b * 1.4))
			end
		end
	end)
end
for _, k in { "angin+api", "api+es", "api+petir", "api+tanah", "angin+es", "es+petir", "es+tanah", "petir+tanah", "angin+petir", "angin+tanah" } do
	Habis["R.bantu|" .. k] = ya
end

-- ================== Tiga elemen ==================
-- ---------- Pedang Fajar ----------
Gambar["TIGA|angin+api+petir"] = function(kit, e, umur, m, t)
	local f, w, k0, v0 = ayunan(kit, e)
	local L = e.angka.tebas[3]
	local panjang = L * rampas((umur - 0.02) / 0.25) * sisa(umur, e.angka.lama, 0.3)
	-- bilah cahaya sepanjang pohon: inti putih, tepi emas, pita kilat dan angin melilitnya
	local miring = if k0 then (if k0.n % 2 == 1 then 0.10 else -0.06) else 0.25
	local g = f * PUTAR(0, -w, 0) * CF(0.2, 0.6, -1.4) * PUTAR(miring, 0, 0)
	kit:utuh("pedang", "fajar", g, V(L * 0.55, L * 0.9, panjang))
	kit:utuh("pedang", "fajar_tepi", g * CF(0, 0, 0.3), V(L * 0.95, L * 0.6, panjang * 1.05), 0.75)
	kit:utuh("heliks", "petir_pusar", g * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 9, 0), V(1.7, panjang / 5.4, 1.7))
	kit:utuh("heliks", "angin_pusar", g * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 7, 0), V(2.5, panjang / 5.6, 2.5), 0.7)
	kit:utuh("gelang", "fajar_tepi", g * CF(0, 0, -0.4) * PUTAR(pi / 2, 0, 0), V(0.9, 1.4, 0.5))
	for i = 1, 4 do
		Hiasan.api(kit, g * CF(0, 0.4, -panjang * i / 5) * PUTAR(-0.5, 0, 0), 3.4, t, i)
	end
	sambung(kit, g.Position, (g * CF(0, 0, -panjang)).Position, 0.6, t, 9)
	kit:sembur(e.id .. "bara", "bara", g * CF(0, 0, -panjang / 2), V(2, 2, panjang), 46, 1.3)
	kit:cahaya((g * CF(0, 1, -panjang * 0.6)).Position, Color3.fromRGB(255, 214, 130), 5, 60)
	alas(kit, "cahaya_petir", f.Position + f.LookVector * L * 0.4, L * 0.7, 0, 0.7, 0.3)
	tiapPukul(kit, e, function(k, v)
		busur(kit, k, v, L, "api_tebas", 0.6, 0.10, t, 1.25)
		busur(kit, k, v - 0.02, L * 0.86, "petir_tebas", 0.9, 0.10, t, 1.25)
		busur(kit, k, v - 0.04, L * 1.05, "angin_tebas", 0.2, 0.10, t, 1.25)
		if e:sekali("k" .. k.n) then
			for i = -2, 2 do
				local d = jari(k, i * 0.42)
				kit:partikel("percik", k.a + d * L * 0.7, 5, d, 1.2)
				kit:partikel("percik_petir", k.a + d * L * 0.6, 5, d, 1.1)
				if i % 2 == 0 then
					e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, k.a + d * L * 0.7), r = 6, rupa = "gosong", umur = 1.4 })
				end
			end
			kit:bunyi("api", k.a, 0.8)
			kit:bunyi("petir", k.a, 0.5)
			kit:getar(0.4, k.a)
			kit:jeda(0.03, k.a)
		end
	end)
end
Habis["TIGA|angin+api+petir"] = function(kit, e, p, kini)
	kit:partikel("kilat", p + V(0, 1, 0), 1, ATAS, 1)
	kit:partikel("kerlip", p, 20, ATAS, 1.4)
	return true
end

-- ---------- Duri Obsidian ----------
Gambar["TIGA|api+es+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.r
	if umur < a.tunda then
		-- lava menggenang dulu, lalu kabut dingin menyapunya
		local u = umur / a.tunda
		alas(kit, "kolam", p, r * rampas(u * 1.2), e.id, 1 - lunak((u - 0.75) / 0.25) * 0.4, 0.2)
		alas(kit, "lingkar_es", p, r * (1.5 - 0.6 * u), -t * 4, u, 0.35)
		kit:sembur(e.id .. "uap", "uap", CF(p + V(0, 0.5, 0)), V(r * 1.4, 0.4, r * 1.4), 24 * u, 0.6)
		kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.5, 0)), V(r * 1.4, 0.4, r * 1.4), 40, 1)
		return
	end
	if e:sekali("tusuk") then
		e.sisa:pecah(kit, kit.kini, p + V(0, 2, 0), { "es", "tanah" }, r * 0.8)
		kit:getar(0.8, p)
	end
	local v = umur - a.tunda
	local hidup = a.lama - a.tunda
	-- hutan kaca hitam: yang tengah menjulang, tepinya rebah ke luar, uratnya masih membara
	for i = 1, 19 do
		local cincin = if i == 1 then 0 elseif i <= 7 then 1 else 2
		local w = i * (if cincin == 1 then 1.047 else 0.524) + e.id
		local d = V(cos(w), 0, sin(w))
		local q = pijak(kit, p + d * r * (if cincin == 0 then 0 elseif cincin == 1 then 0.38 else 0.78))
		local tinggi = (if cincin == 0 then 15 elseif cincin == 1 then 10.5 else 6.5) * (0.85 + 0.3 * acak(i))
		local naik = kenyal((v - 0.035 * cincin) / 0.16)
		local rebah = 0.12 + 0.24 * cincin
		if naik > 0.03 then
			local cf = CFrame.lookAt(q, q + d) * PUTAR(-rebah, 0, 0) * CF(0, -0.4 - 3 * (1 - math.min(1, naik)), 0)
			kit:utuh(if i % 3 == 0 then "kristal" else "taring", "obsidian", cf * PUTAR(0, i, 0), V(2.3 - 0.4 * cincin, tinggi / 3 * naik, 2.3 - 0.4 * cincin))
			if i % 2 == 1 then
				kit:utuh("retak", "retak_api", cf * CF(0, tinggi * 0.3, -0.95) * PUTAR(pi / 2, 0, i), V(0.55, 1, tinggi * 0.16), 0.5 + 0.5 * lunak((v - hidup + 0.7) / 0.6))
			end
		end
	end
	alas(kit, "gosong", p, r * 1.15, e.id, 1)
	alas(kit, "cahaya_api", p, r * 1.2, 0, 0.5 + 0.5 * lunak((v - hidup + 0.7) / 0.6), 0.25)
	kit:sembur(e.id .. "asap", "uap", CF(p + V(0, 1, 0)), V(r * 1.4, 0.4, r * 1.4), 14, 0.55)
end
Habis["TIGA|api+es+tanah"] = function(kit, e, p, kini)
	-- pecah jadi ribuan serpih kaca
	local r = e.angka.ledak
	local q = pijak(kit, p)
	e.sisa:pecah(kit, kini, q + V(0, 4, 0), { "api", "es" }, r)
	for i = 1, 3 do
		e.sisa:tambah("tanah", kini + 0.05 * (i - 1), { p = q + V(0, 3 * i, 0), r = 5 + 2 * i, rupa = "obsidian", n = 16 })
	end
	kit:partikel("keping", q + V(0, 5, 0), 26, ATAS, 1.4)
	kit:getar(1, q)
	return true
end

-- ---------- Garis Putih ----------
Gambar["TIGA|api+es+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local d = V(e.arah.X, 0, e.arah.Z).Unit
	local L = a.persegi[1]
	local dari = e.asal + V(0, 3, 0)
	local f = CFrame.lookAt(dari, dari + d)
	local tengah = f * CF(0, 0, -L / 2)
	if umur < a.tunda then
		-- setipis benang dan sunyi; makin terang menjelang meledak
		local u = umur / a.tunda
		local panjang = L * rampas(u * 3)
		kit:utuh("bola", "putih", f * CF(0, 0, -panjang / 2), V(0.05 + 0.10 * u ^ 3, 0.05 + 0.10 * u ^ 3, panjang / 2))
		for i = 1, 3 do
			local v = (t * 1.2 + i / 3) % 1
			kit:utuh("rok", if i == 1 then "api_pusar_inti" elseif i == 2 then "es_pusar" else "petir_pusar", f * CF(0, 0, -2 - 3 * i) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 8, 0), V(3, 1, 3) * (1.2 - v) * u, v)
		end
		kit:sembur(e.id .. "serap", "serap", f, V(8, 8, 8), 70 * u, 1.3)
		for i = 1, 6 do
			alas(kit, "cahaya_es", dari + d * L * (i - 0.5) / 6, 3 + 3 * u, 0, 0.25 + 0.5 * u, 0.2)
		end
		return
	end
	if e:sekali("ledak") then
		for i = 1, 7 do
			local q = pijak(kit, dari + d * L * (i - 0.5) / 7)
			kit:partikel("kilat", q + V(0, 3, 0), 1, ATAS, 1.8)
			kit:partikel(if i % 3 == 0 then "gelombang" elseif i % 3 == 1 then "gelombang_es" else "gelombang_petir", q + V(0, 0.5, 0), 1, ATAS, 0.9)
			kit:partikel("percik", q + V(0, 2, 0), 5, ATAS, 1.2)
			kit:partikel("percik_es", q + V(0, 2, 0), 6, ATAS, 1.2)
			kit:partikel("percik_petir", q + V(0, 2, 0), 5, ATAS, 1.2)
			e.sisa:tambah("bekas", kit.kini + 0.02 * i, { p = q, r = 8, rupa = if i % 2 == 0 then "gosong" else "beku", retak = if i % 2 == 0 then "retak_petir" else nil, umur = 2.4 })
		end
		kit:cahaya(tengah.Position, Color3.fromRGB(255, 250, 235), 8, 90, 0.3)
		kit:bunyi("ledak", dari + d * 30, 1)
		kit:bunyi("petir", dari + d * 40, 1)
		kit:getar(1, dari + d * 20)
		kit:jeda(0.11, dari + d * 20)
	end
	-- balok cahaya yang mekar lalu menipis
	local u = (umur - a.tunda) / (a.lama - a.tunda)
	local tebal = a.persegi[2] * (0.35 + 0.65 * rampas(u * 5)) * (1 - lunak((u - 0.25) / 0.6))
	if tebal > 0.05 then
		kit:utuh("bola", "putih", tengah, V(tebal * 0.32, tebal * 0.32, L / 2))
		kit:utuh("tiang", "es_pusar", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 7, 0), V(tebal * 0.55, L / 6.55, tebal * 0.55), 1 - u)
		kit:utuh("tiang", "api_pusar_inti", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 9, 0), V(tebal * 0.78, L / 6.55, tebal * 0.78), 0.8 * (1 - u))
		for i = 1, 4 do
			sambung(kit, (f * CF(0, 0, -L * (i - 1) / 4)).Position, (f * CF(0, 0, -L * i / 4)).Position, 1.1, t, i, 1 - u, "kilat_ungu")
		end
		for i = 1, 5 do
			local z = L * ((i / 5 + u * 0.6) % 1)
			kit:utuh("rok", if i % 2 == 0 then "es_pusar" else "api_pusar", f * CF(0, 0, -z) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 9, 0), V(1, 0.5, 1) * tebal * (1 + 2.4 * u), 1 - u)
		end
	end
end
Habis["TIGA|api+es+petir"] = ya

-- ---------- Palu Tempa ----------
Gambar["TIGA|api+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	-- pukulan berikutnya, dan seberapa jauh ancang-ancangnya
	local ke, lalu = 1, 0
	for i, q in a.pukul do
		if umur >= q[1] then
			ke, lalu = i + 1, q[1]
		end
	end
	local q = a.pukul[math.min(ke, #a.pukul)]
	local s = 3.1 + 0.55 * math.min(ke, 3)
	local u: number -- 1 = menancap
	if ke > #a.pukul then
		u = 1
	else
		local v = (umur - lalu) / (q[1] - lalu)
		u = if ke > 1 and v < 0.25 then 1 - 0.05 * v elseif v < 0.8 then 1 - lunak((v - 0.25) / 0.45) else ((v - 0.8) / 0.2) ^ 2
		if ke == 1 then
			u = if v < 0.8 then 0 else ((v - 0.8) / 0.2) ^ 2
		end
		alas(kit, "lingkar_api", p, q[2] * (1.3 - 0.3 * v), t * 3, 0.5 + 0.5 * v, 0.3)
		alas(kit, "cahaya_petir", p, q[2] * v, 0, 0.7, 0.2)
	end
	local pudar = kenyal(umur / 0.3) * (1 - lunak((umur - a.lama + 0.35) / 0.35))
	if pudar > 0.03 then
		-- diayun dari samping kanan, supaya tidak pernah lewat di depan kamera pemainnya
		local g = f * PUTAR(0, rad(72), 0) * CF(0, 1.2, 5.0 * s) * PUTAR(rad(58) - rad(148) * u, 0, 0)
		kit:utuh("palu", "besi_hitam", g, V(s, s, s) * pudar)
		-- kepalanya membara
		local kepala = g * CF(0, 4.1 * s * pudar, 0)
		for _, z in { -1, 1 } do
			kit:utuh("bongkah", "lava", kepala * CF(0, 0, z * 1.62 * s * pudar), V(0.76, 0.70, 0.16) * s * pudar)
		end
		for _, z in { -0.72, 0.72 } do
			kit:utuh("gelang", "retak_petir", kepala * CF(0, 0, z * s * pudar) * PUTAR(pi / 2, 0, 0), V(0.98, 0.42, 0.90) * s * pudar)
		end
		for i = 1, 4 do
			Hiasan.api(kit, CF((kepala * CF((i % 2 * 2 - 1) * 0.6 * s, 0.7 * s, (i - 2.5) * 0.7 * s)).Position), 1.5 * s * pudar, t, i)
			local w = acak(math.floor(t * 13) + i * 7) * 6.28
			sambung(kit, kepala.Position, kepala.Position + V(cos(w), sin(w * 2) * 0.6, sin(w)) * 2.3 * s, 0.7, t, i)
		end
		kit:sembur(e.id .. "bara", "bara", kepala, V(2.5, 2, 3) * s, 44, 1.4)
	end
	for _, k in e.ketukan do
		local h = a.pukul[k.n]
		if e:sekali("k" .. k.n) then
			e.sisa:pecah(kit, kit.kini, p + V(0, 2, 0), if k.n == #a.pukul then { "api", "petir", "tanah" } else { "tanah", "petir" }, h[2])
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = h[2] * 0.8, rupa = "lava_batu", n = 10 + 2 * k.n })
			e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 1, 0), r = h[2] * 1.4, arah = ATAS, rupa = "api_pusar" })
			kit:partikel("debu_tanah", p + V(0, 1, 0), 8, ATAS, 1.4)
		end
		-- lingkar lempeng yang terungkit makin luas
		local v = (kit.kini - k.t) / 0.5
		if v < 1 then
			for i = 1, 8 + k.n * 2 do
				local w = i * 6.283 / (8 + k.n * 2)
				local d = V(cos(w), 0, sin(w))
				local b = pijak(kit, p + d * h[2] * (0.35 + 0.6 * rampas(v)))
				kit:utuh("lempeng", if i % 2 == 0 then "lava_batu" else "batu_tua", CFrame.lookAt(b, b + d) * PUTAR(rad(-40), 0, 0), V(1.7, 1.6 * sin(v * pi), 1.2))
			end
		end
	end
end
Habis["TIGA|api+petir+tanah"] = ya

-- ---------- Bor Gletser ----------
Gambar["TIGA|angin+es+tanah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local s = kenyal(umur / 0.2) * e.angka.r / 3.2 * 1.35
	local f = CFrame.lookAt(p, p + e.arah)
	local putar = f * PUTAR(0, 0, -t * 19)
	kit:utuh("bor", "batu_es", putar, V(3.0, 3.0, 4.1) * s)
	kit:utuh("bor", "es_kaca", putar * PUTAR(0, 0, 0.5) * CF(0, 0, -0.6), V(3.25, 3.25, 4.4) * s)
	-- mahkota batu di pangkalnya dan pusaran angin yang mendorong
	for i = 1, 6 do
		local w = i * 1.047 - t * 9
		kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", f * CF(cos(w) * 3.1 * s, sin(w) * 3.1 * s, 4.2 * s) * PUTAR(w, i, 0), V(1.0, 0.9, 1.2) * s)
		kit:utuh("kristal", "es_terang", f * CF(cos(w + 0.5) * 2.7 * s, sin(w + 0.5) * 2.7 * s, 3 * s) * PUTAR(pi / 2 + 0.5 * sin(w), 0, 0), V(0.9, 1.0, 0.9) * s)
	end
	kit:utuh("heliks", "angin_tebas", f * CF(0, 0, 3 * s) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 17, 0), V(3.2, 1.9, 3.2) * s, 0.7)
	kit:utuh("corong", "angin_pusar", f * CF(0, 0, 3 * s) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(3.6, 2.6, 3.6) * s, 0.6)
	kit:utuh("rok", "es_pusar", f * CF(0, 0, -6 * s) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 16, 0), V(2.6, 14, 2.6) * s, 0.8)
	local ekor = f * PUTAR(pi / 2, 0, 0)
	kit:sembur(e.id .. "kabut", "kabut", ekor, V(5, 0.5, 5), 34, 1.2)
	kit:sembur(e.id .. "keping", "keping", ekor, V(6, 0.5, 6), 44, 1.3)
	kit:sembur(e.id .. "gores", "gores", ekor, V(8, 0.5, 8), 50, 2)
	kit:sembur(e.id .. "kerikil", "kerikil", ekor, V(5, 0.5, 5), 30, 1.1)
	if e:tiap("alur", kit.kini, 0.08) then
		-- parit beku yang terbelah di bawahnya
		local q = pijak(kit, p)
		e.sisa:tambah("bekas", kit.kini, { p = q, r = 5.5, rupa = if acak(umur * 9) > 0.5 then "beku" else "rengkah", umur = 2.6, lanjut = true })
		kit:partikel("debu_tanah", q + V(0, 0.6, 0), 1, ATAS, 1)
		kit:getar(0.2, p)
	end
	if e:tiap("deru", kit.kini, 0.4) then
		kit:bunyi("tanah", p, 0.7)
		kit:bunyi("es", p, 0.5)
	end
end
Habis["TIGA|angin+es+tanah"] = function(kit, e, p, kini)
	e.sisa:pecah(kit, kini, p, { "es", "tanah" }, 11)
	e.sisa:tambah("mahkota", kini, { p = pijak(kit, p), r = 9, elemen = { "es" }, n = 10 })
	e.sisa:tambah("tanah", kini, { p = p, r = 9, rupa = "batu_es", n = 14 })
	return true
end

-- ---------- Hujan Jarum ----------
Gambar["TIGA|angin+es+petir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local r = a.r
	local buka = rampas(umur / 0.5) * sisa(umur, a.lama, 0.5)
	local langit = 30
	-- awan putih berpusar dengan urat kilat
	for i = 1, 3 do
		kit:utuh("piring", if i == 2 then "es_pusar" else "tirai_salju", CF(p + V(0, langit + 1.6 * i, 0)) * PUTAR(0, t * (1.4 - 0.5 * i), 0), V(r * (1.15 - 0.22 * i), 14, r * (1.15 - 0.22 * i)) * buka)
	end
	kit:utuh("rok", "es_pusar", CF(p + V(0, langit - 1, 0)) * PUTAR(0, t * 1.6, 0), V(r * 0.95 * buka, 9, r * 0.95 * buka), 0.8)
	kit:sembur(e.id .. "awan", "kabut", CF(p + V(0, langit + 2, 0)), V(r * 1.6, 2, r * 1.6), 26 * buka, 1.9)
	for i = 1, 3 do
		local g = math.floor(t * 9 + i * 0.33)
		local w1, w2 = acak(g + i * 7) * 6.28, acak(g + i * 11) * 6.28
		sambung(kit, p + V(cos(w1) * r * 0.7, langit + 1, sin(w1) * r * 0.7) * V(1, 1, 1), p + V(cos(w2) * r * 0.6, langit - 0.5, sin(w2) * r * 0.6), 0.6, t, i, buka)
	end
	if umur > a.tunda * 0.6 then
		-- jarum: tiap butir punya jadwal jatuhnya sendiri, sebagian menancap sebentar
		for i = 1, 60 do
			local laju = 2.6 + 0.8 * acak(i)
			local v = (umur * laju + acak(i * 3)) % 1
			local putaran = math.floor(umur * laju + acak(i * 3))
			local w, z = acak(i * 5 + putaran * 1.7) * 6.28, math.sqrt(acak(i * 7 + putaran * 2.3)) * r * 0.97
			local dasar = p + V(cos(w) * z, 0, sin(w) * z)
			local y = langit * (1 - math.min(1, v * 1.25))
			local q = dasar + V(0.10 * y, y + 0.7, 0.06 * y)
			local pudar = if v > 0.8 then 1 - (v - 0.8) / 0.2 else 1
			kit:utuh("serpih", if i % 4 == 0 then "retak_petir" else "es_terang", CF(q) * PUTAR(0.06, i, 0.10), V(0.6, 3.4, 0.6) * buka * pudar)
			if i % 6 == 0 and v > 0.8 then
				sambung(kit, dasar + V(0, 0.3, 0), dasar + V(cos(w * 3) * 2.4, 0.5, sin(w * 3) * 2.4), 0.22, t, i, pudar)
			end
		end
		if e:tiap("rintik", kit.kini, 0.1) then
			for i = 1, 3 do
				local w, z = acak(umur * 31 + i) * 6.28, math.sqrt(acak(umur * 17 + i)) * r
				local q = pijak(kit, p + V(cos(w) * z, 0, sin(w) * z)) + V(0, 0.4, 0)
				kit:partikel("percik_es", q, 3, ATAS, 0.7)
				kit:partikel(if i == 1 then "sengat" else "keping", q, 2, ATAS, 0.7)
			end
		end
		if e:tiap("bunyi", kit.kini, 0.3) then
			kit:bunyi("es", p, 0.5)
		end
	end
	alas(kit, "beku", p, r * 1.02 * buka, e.id, 0.95)
	alas(kit, "lingkar_petir", p, r * 1.03 * buka, t * 0.7, 0.8, 0.35)
	alas(kit, "lingkar_es", p, r * 0.7 * buka, -t * 1.1, 0.7, 0.3)
end
Habis["TIGA|angin+es+petir"] = function(kit, e, p, kini)
	e.sisa:tambah("bekas", kini, { p = pijak(kit, p), r = e.angka.r, rupa = "beku", umur = 2, lanjut = true, benih = e.id })
	kit:partikel("keping", p + V(0, 3, 0), 24, ATAS, 1.3)
	kit:bunyi("pecah", p, 0.7)
	return true
end

-- ---------- Badai Besi ----------
local function bilahBesi(kit, cf: CFrame, s: number, menyala: number)
	kit:utuh("pedang", "besi_hitam", cf, V(6.4, 8, 4.6) * s)
	kit:utuh("pedang", "retak_petir", cf * CF(0, 0, -0.1), V(1.9, 9.5, 4.2) * s, 0.35 + 0.65 * menyala)
end
Gambar["TIGA|angin+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local badan = if e.badan then e.badan.Position else e.letak
	local p = pijak(kit, badan)
	local buka = kenyal(umur / 0.35) * sisa(umur, a.lama, 0.4)
	-- pasir hitam bermagnet: tiga cincin miring yang berlawanan arah
	for i = 1, 3 do
		kit:utuh("rok", if i == 2 then "petir_pusar2" else "badai_pusar", CF(badan) * PUTAR(0.35 * sin(t * 0.9 + i * 2), t * (3 + i) * (i % 2 * 2 - 1), 0.35 * cos(t * 0.8 + i * 2)) * CF(0, -0.7, 0), V(a.serap * (0.5 + 0.13 * i), 3.6, a.serap * (0.5 + 0.13 * i)) * buka, 0.85)
	end
	local lepas = a.lontar and math.clamp(math.floor((umur - a.lontar[2]) / a.lontar[3]) + 1, 0, a.lontar[1]) or 0
	for i = 1, 8 do
		-- bilah melayang menunggu giliran dilempar
		if i > lepas then
			local w = i * 0.785 + t * 1.7
			local q = badan + V(cos(w) * 5.2, 1.2 + 0.9 * sin(t * 2.4 + i), sin(w) * 5.2) * V(buka, 1, buka)
			bilahBesi(kit, CFrame.lookAt(q, q + V(-sin(w), 0.25 * sin(t * 2 + i), cos(w))) * CF(0, 0, 2) * PUTAR(0, 0, t * 2 + i), 0.75 * buka, if i == lepas + 1 then 1 else 0.3)
			if i % 3 == 0 then
				sambung(kit, badan, q, 0.3, t, i, 0.8, "kilat_ungu")
			end
		end
	end
	for i = 1, 10 do
		local w = i * 0.628 - t * 3.2
		local b = 0.28 + 0.2 * acak(i)
		kit:utuh("batu", "besi_hitam", CF(badan + V(cos(w) * a.serap * 0.72, 2.2 * sin(w * 2 + i), sin(w) * a.serap * 0.72)) * PUTAR(t * 4, i, t * 3), V(b, b, b) * buka)
	end
	kit:sembur(e.id .. "pasir", "awan_badai", CF(p + V(0, 0.8, 0)), V(a.serap * 1.3, 0.4, a.serap * 1.3), 14 * buka, 0.6)
	kit:sembur(e.id .. "sengat", "sengat", CF(badan), V(a.serap, 5, a.serap), 14 * buka, 0.7)
	alas(kit, "lingkar_petir", p, a.serap * buka, t * 1.2, 0.8, 0.3)
	alas(kit, "rengkah", p, a.serap * 0.7 * buka, e.id, 0.8)
end
Habis["TIGA|angin+petir+tanah"] = ya
Gambar["G.bilah"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	bilahBesi(kit, f * CF(0, 0, 2.2) * PUTAR(0, 0, t * 9), 1, 1)
	kit:utuh("rok", "petir_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(0.95, 7, 0.95), 0.7)
	local ekor = f * PUTAR(pi / 2, 0, 0)
	kit:sembur(e.id .. "percik", "percik_petir", ekor, V(0.6, 0.3, 0.6), 24, 0.7)
	kit:sembur(e.id .. "pasir", "awan_badai", ekor, V(0.6, 0.3, 0.6), 9, 0.3)
end
Habis["G.bilah"] = function(kit, e, p, kini)
	kit:partikel("percik_petir", p, 10, ATAS, 0.9)
	kit:partikel("kerikil", p, 6, ATAS, 0.7)
	e.sisa:tambah("tanah", kini, { p = p, r = 3, rupa = "besi_hitam", n = 5 })
	kit:bunyi("kena", p, 0.6)
	return true
end

-- ---------- Tugu Kutub ----------
Gambar["TIGA|es+petir+tanah"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local setengah, r = a.kutub[1], a.kutub[2]
	local turun = lunak((umur - a.lama + 0.4) / 0.4)
	local k = e.ketukan[#e.ketukan]
	local v = if k then kit.kini - k.t else 9
	local ujung = {}
	for i = 1, 2 do
		local sisi = if i == 1 then 1 else -1
		local biru = i == 1
		local q = pijak(kit, (f * CF(sisi * setengah, 0, 0)).Position)
		local naik = kenyal((umur - 0.08 * i) / 0.4) * (1 - turun)
		local h = a.tinggi * 1.15
		local cf = CF(q + V(0, -h * (1 - naik), 0)) * f.Rotation * PUTAR(0, 0, sisi * 0.10)
		local giliran = k and (k.n % 2 == 1) == biru
		local nyala = if giliran then math.max(0, 1 - v / 0.5) else 0
		-- tugu batu berlapis: biru membeku, merah membara
		kit:utuh("pilar", if biru then "batu_es" else "lava_batu", cf, V(2.1, h / 4.1, 2.1))
		for j = 0, 2 do
			kit:utuh("gelang", if biru then "kutub_biru" else "kutub_merah", cf * CF(0, h * (0.25 + 0.26 * j) + 0.2 * sin(t * 3 + j), 0) * PUTAR(0.08 * sin(t * 2 + j), t * 3 * sisi, 0), V(2.6, 2.4, 2.6) * (1 + 0.35 * nyala))
		end
		kit:utuh("permata", if biru then "kutub_biru" else "kutub_merah", cf * CF(0, h + 2.0 + 0.3 * sin(t * 2.4), 0) * PUTAR(0, t * 2, 0), V(1.9, 2.0, 1.9) * naik * (1 + 0.4 * nyala))
		for j = 1, 4 do
			local w = j * 1.571 + 0.4
			kit:utuh(if biru then "gugus" else "batu", if biru then "es" else "lava_batu", cf * CF(cos(w) * 2.2, 0, sin(w) * 2.2) * PUTAR(sin(w) * 0.4, j, -cos(w) * 0.4), V(1, 0.9, 1) * (if biru then 0.95 else 0.8))
		end
		alas(kit, if biru then "lingkar_es" else "lingkar_api", q, 6 * naik, t * sisi, 0.9, 0.3)
		alas(kit, if biru then "cahaya_es" else "cahaya_api", q, 9 * naik * (1 + 0.5 * nyala), 0, 0.8, 0.2)
		if e:sekali("berdiri" .. i) then
			hantam(kit, e, q + V(0, 1, 0), "tanah", 6, 0.8)
		end
		if naik > 0.05 then
			kit:sembur(e.id .. "u" .. i, if biru then "kabut" else "bara", CF(q + V(0, h * 0.6, 0)), V(4, h, 4), 12, 0.8)
		end
		ujung[i] = q + V(0, h * naik + 2, 0)
	end
	if umur > a.tunda and turun < 0.5 then
		-- garis medan melengkung di antara keduanya, seperti serbuk besi di sekitar magnet
		for j = 1, 4 do
			local lebar = (j - 2.5) * 4.4
			local lalu = nil
			for i = 0, 5 do
				local u = i / 5
				local q = (f * CF(setengah * (1 - 2 * u), 1.2 + (3 + 1.6 * math.abs(j - 2.5)) * sin(u * pi), lebar * sin(u * pi))).Position
				if lalu then
					local cf = CFrame.lookAt((lalu + q) / 2, q)
					kit:utuh("bola", if u < 0.55 then "kutub_biru" else "kutub_merah", cf, V(0.10, 0.10, (q - lalu).Magnitude / 2), 0.55 + 0.35 * sin(t * 6 + j + i))
				end
				lalu = q
			end
		end
		sambung(kit, ujung[1], ujung[2], 0.8, t, 5, 0.9, "kilat_ungu")
		if k and v < 0.5 and e:sekali("t" .. k.n) then
			local q = ujung[if k.n % 2 == 1 then 1 else 2]
			kit:partikel("kilat_petir", q, 1, ATAS, 1.5)
			kit:partikel("percik_petir", q, 16, ATAS, 1.2)
			e.sisa:tambah("cincin", kit.kini, { p = q, r = 12, arah = f.RightVector, rupa = if k.n % 2 == 1 then "es_pusar" else "api_pusar" })
			kit:bunyi("petir", q, 0.8)
			kit:getar(0.4, q)
		end
	end
	alas(kit, "rengkah", p, r * 0.75, e.id, 0.8 * (1 - turun))
end
Habis["TIGA|es+petir+tanah"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, p), e.arah)
	for i = 1, 2 do
		local q = (f * CF((if i == 1 then 1 else -1) * e.angka.kutub[1], 0, 0)).Position
		Alat.roboh(kit, e, kini, q, 5, e.angka.tinggi, if i == 1 then "batu_es" else "lava_batu")
	end
	return true
end

return { Gambar = Gambar, Habis = Habis }

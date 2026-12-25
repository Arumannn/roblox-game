--!strict
-- Gambar 30 skill dari simbol bertumpuk (ketupat, plus, sabit, kotak, mata, bidik) dan benda yang ditinggalkannya.
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam
local telapak, rantai, isyarat, roboh = Alat.telapak, Alat.rantai, Alat.isyarat, Alat.roboh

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
-- lidah api yang ujungnya menghadap "arah"
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end

-- ================== Belah ketupat: jatuh dari atas ==================
-- ---------- Tetes Lava ----------
Gambar["api:ketupat"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	if u < 1 then
		isyarat(kit, p, a.r, "api", u, t)
		-- menggantung dan memanjang dulu, lalu putus dan jatuh
		local tinggi = 34
		local y = if u < 0.45 then tinggi + 2.5 * (1 - u / 0.45) else tinggi * (1 - ((u - 0.45) / 0.55) ^ 2) + 2
		local ulur = if u < 0.45 then 0.7 + 0.8 * u / 0.45 else 1.5 + 0.5 * (u - 0.45)
		local b = 2.7 * kenyal(u / 0.3)
		local q = p + V(0, y, 0)
		kit:utuh("bola", "lava", CF(q) * PUTAR(0, t * 2, 0), V(b, b * ulur, b))
		kit:utuh("lidah", "lava", CF(q + V(0, b * ulur * 0.55, 0)) * PUTAR(0, t, 0), V(b * 1.6, b * (0.9 + 0.8 * ulur), b * 1.6))
		for i = 1, 3 do
			Hiasan.api(kit, CF(q + V(cos(i * 2.1 + t * 3) * b * 0.7, b * 0.3, sin(i * 2.1 + t * 3) * b * 0.7)), 5, t, i)
		end
		kit:sembur(e.id .. "tetes", "percik", CF(q) * PUTAR(pi, 0, 0), V(3, 1, 3), 26, 0.8)
		kit:sembur(e.id .. "asap", "asap", CF(q + V(0, 4, 0)), V(2, 1, 2), 12, 0.7)
		kit:cahaya(q, Hiasan.CORAK.api.cahaya, 3, 30)
		return
	end
	if e:sekali("jatuh") then
		hantam(kit, e, p + V(0, 1, 0), "api", a.r * 1.3, 1.3)
		kit:partikel("ledakan", p + V(0, 2, 0), 1, ATAS, 1.2)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = a.r, rupa = "lava", n = 12 })
	end
	-- mahkota lava: cipratan yang terangkat melingkar lalu jatuh kembali
	local v = (umur - a.tunda) / 0.6
	if v < 1 then
		for i = 1, 9 do
			local w = i * 0.698 + e.id
			local r = a.r * (0.35 + 0.65 * rampas(v))
			local h = 7 * sin(pi * v) * (0.7 + 0.5 * acak(i))
			local q = p + V(cos(w) * r, 0, sin(w) * r)
			kit:utuh("lidah", "lava", CFrame.lookAt(q, q + V(cos(w), 0, sin(w))) * PUTAR(-0.45 - 0.5 * v, 0, 0), V(1.9, h / 2.4, 1.9))
		end
	end
	alas(kit, "cahaya_api", p, a.r * 1.8, 0, sisa(umur, a.lama, 0.5), 0.25)
end
Habis["api:ketupat"] = ya

-- ---------- Tekanan Langit ----------
Gambar["angin:ketupat"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	-- cakram udara turun beruntun, makin lebar menjelang tanah
	for i = 0, 3 do
		local v = (umur - i * 0.13) / (a.tunda * 0.9)
		if v > 0 and v < 1.35 then
			local jatuh = math.min(1, v) ^ 2
			local r = a.r * (0.45 + 0.55 * jatuh) * (1 + 0.25 * math.max(0, v - 1))
			local pudar = math.min(1, v * 4) * (1 - lunak((v - 1) / 0.35))
			local q = p + V(0, 32 * (1 - jatuh) + 0.6, 0)
			kit:utuh("piring", if i % 2 == 0 then "angin_piring" else "angin_pusar", CF(q) * PUTAR(0, t * (5 - i), 0), V(r, 3, r), pudar)
			kit:utuh("rok", "angin_dua", CF(q) * PUTAR(0, -t * 6, 0), V(r, 5 * (1.3 - jatuh), r), pudar)
		end
	end
	-- kolom udara yang menghunjam tepat sebelum kena, lalu mekar ke samping
	local k = (umur - a.tunda + 0.16) / 0.16
	local lepas = lunak((umur - a.tunda - 0.12) / 0.4)
	if k > 0 and lepas < 1 then
		local tinggi = 40
		local kaki = p + V(0, tinggi * (1 - math.min(1, k)), 0)
		for i = 1, 3 do
			local r = a.r * (0.34 + 0.2 * i) * (1 + 0.5 * lepas)
			kit:utuh("tiang", if i == 1 then "angin_tebas" else "angin_dua", CF(kaki) * PUTAR(0, t * (i % 2 * 2 - 1) * (14 - 3 * i), 0), V(r / 1.6, tinggi / 6.55, r / 1.6), 1 - lepas)
		end
		kit:utuh("corong", "angin_dua", CF(kaki + V(0, 5, 0)) * PUTAR(pi, t * 12, 0), V(a.r * 0.75, 1.6, a.r * 0.75), 1 - lepas)
	end
	if u < 1 then
		alas(kit, "lingkar_angin", p, a.r * (1.25 - 0.25 * u), -t * 3, 1, 0.3)
		kit:sembur(e.id .. "turun", "gores", CF(p + V(0, 22, 0)) * PUTAR(pi, 0, 0), V(a.r * 1.5, 2, a.r * 1.5), 90, 2)
		return
	end
	if e:sekali("tekan") then
		hantam(kit, e, p + V(0, 0.8, 0), "angin", a.r * 1.4, 1.5)
		for i = 1, 10 do
			local w = i * 0.628
			kit:partikel("debu", p + V(cos(w), 0.1, sin(w)) * a.r * 0.8, 2, V(cos(w), 0.12, sin(w)), 1.1)
		end
		kit:partikel("daun", p + V(0, 1, 0), 16, ATAS, 1.3)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.6, 0), r = a.r * 0.8, rupa = "batu", n = 9 })
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r * 0.8, rupa = "rengkah", umur = 2.2 })
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = a.r * 1.5, arah = ATAS, rupa = "angin_pusar" })
	end
	-- rumput rebah: goresan menjari di tanah
	local v = umur - a.tunda
	for i = 1, 12 do
		local w = i * 0.524 + e.id
		local d = V(cos(w), 0, sin(w))
		local q = pijak(kit, p + d * a.r * (0.3 + 0.55 * rampas(v / 0.3))) + V(0, 0.35, 0)
		kit:utuh("tebas", "angin_tebas", CFrame.lookAt(q, q + d), V(2.2, 1, 3.4), 1 - lunak((v - 0.1) / 0.6))
	end
end
Habis["angin:ketupat"] = ya

-- ---------- Stalaktit ----------
local function taringGantung(kit, q: Vector3, s: number, t: number, benih: number)
	kit:utuh("taring", "es", CF(q) * PUTAR(pi, benih, 0), V(s * 1.25, s * 1.5, s * 1.3))
	for i = 1, 5 do
		local w = i * 1.257 + benih
		local k = s * (0.42 + 0.25 * acak(i + benih))
		kit:utuh("taring", if i % 2 == 0 then "es_terang" else "es", CF(q + V(cos(w) * s * 0.95, 0.4 * s * acak(i + 3), sin(w) * s * 0.95)) * PUTAR(pi + 0.12 * sin(w), w, 0.12 * cos(w)), V(k, k * 1.4, k))
	end
end
Gambar["es:ketupat"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tumbuh = kenyal((umur - 0.05) / a.tunda)
	local s = 2.3
	local kaki = e.terinjak and e.terinjak[1]
	local atas = p + V(0, a.tinggi + 1.5 + 0.25 * sin(t * 2), 0)
	if kaki then
		local v = (kit.kini - kaki.t) / a.jerat.tunda
		if v >= 1 then
			if e:sekali("jatuh") then
				hantam(kit, e, p + V(0, 1.5, 0), "es", a.jerat.jari * 1.6, 1.4)
				e.sisa:tambah("es", kit.kini, { p = p + V(0, 4, 0), r = 9, n = 18 })
				e.sisa:tambah("mahkota", kit.kini, { p = p, r = 5, elemen = { "es" }, n = 8 })
			end
			return
		end
		atas = p + V(0, (a.tinggi + 1.5) * (1 - v * v) + 3.8, 0)
		kit:sembur(e.id .. "desing", "gores", CF(atas + V(0, 3, 0)), V(5, 1, 5), 60, 1.4)
	end
	taringGantung(kit, atas, s * tumbuh, t, e.id % 7)
	-- kabut dingin tempatnya menggantung, dan bayangannya di tanah
	for i = 1, 3 do
		kit:utuh("rok", "es_pusar", CF(atas + V(0, 0.4 * i, 0)) * PUTAR(0, t * (1.2 + i) * (i % 2 * 2 - 1), 0), V(3 + i, 1.6, 3 + i) * tumbuh, 0.7)
	end
	kit:sembur(e.id .. "awan", "kabut", CF(atas + V(0, 1, 0)), V(6, 0.6, 6), 12, 0.9)
	kit:sembur(e.id .. "titik", "keping", CF(atas - V(0, 5, 0)) * PUTAR(pi, 0, 0), V(3, 0.5, 3), 5, 0.7)
	alas(kit, "lingkar_es", p, a.jerat.jari * (1 + 0.04 * sin(t * 4)), t * 0.8, 0.85 * tumbuh, 0.3)
	alas(kit, "cahaya_es", p, a.jerat.jari * 1.2, 0, 0.7, 0.2)
end
Habis["es:ketupat"] = function(kit, e, p, kini, sebab)
	if not e.catat.jatuh then
		local q = pijak(kit, p) + V(0, e.angka.tinggi, 0)
		e.sisa:tambah("es", kini, { p = q, r = 6 })
		kit:partikel("keping", q, 14, ATAS, 1.1)
		kit:partikel("kabut", q, 6, ATAS, 1)
		kit:bunyi("pecah", q, 0.5)
	end
	return true
end

-- ---------- Kilat Pemburu ----------
local function sasaranKilat(kit, e, umur, t, benih: number)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	if u < 1 then
		-- bidikan yang mengunci: lingkaran menyempit, empat taji berputar masuk
		alas(kit, "lingkar_petir", p, a.r * (2.1 - 1.2 * rampas(u)), t * 7, 1, 0.3)
		alas(kit, "cahaya_petir", p, a.r * (0.5 + 0.8 * u), 0, 1, 0.2)
		for i = 1, 4 do
			local w = i * 1.571 + 3 * u + benih
			local d = V(cos(w), 0, sin(w))
			local q = p + d * a.r * (2.2 - 1.3 * u) + V(0, 0.4, 0)
			kit:utuh("sabit", "retak_petir", CFrame.lookAt(q, q - d), V(1.1, 0.8, 1.5))
		end
		kit:sembur(e.id .. "naik", "sengat", CF(p + V(0, 0.6, 0)), V(a.r * 1.5, 0.3, a.r * 1.5), 34 * u, 0.6)
		return
	end
	if e:sekali("sambar") then
		Alat.petirLangit(kit, e, p, 58, 1.7)
		hantam(kit, e, p + V(0, 1, 0), "petir", a.r * 1.4, 1.1)
		e.sisa:tambah("petir", kit.kini, { p = p + V(0, 0.8, 0), r = a.r * 1.4 })
	end
end
Gambar["petir:ketupat"] = function(kit, e, umur, m, t)
	sasaranKilat(kit, e, umur, t, 0)
	-- tiga butir di atas tanda pertama padam satu per satu, jadi terlihat masih ada berapa sambaran lagi
	local p = pijak(kit, e.letak) + V(0, 9, 0)
	for i = 1, e.angka.buru[1] do
		local pakai = umur > e.angka.tunda + (i - 1) * e.angka.buru[2]
		if not pakai then
			local w = t * 3 + i * 2.094
			kit:utuh("bola", "arus", CF(p + V(cos(w) * 1.9, 0, sin(w) * 1.9)), V(0.62, 0.62, 0.62) * kenyal(umur / 0.2))
		end
	end
	if umur < e.angka.tunda + 2 * e.angka.buru[2] then
		kit:utuh("rok", "petir_pusar", CF(p) * PUTAR(0, t * 9, 0), V(2.4, 1.6, 2.4), 0.8)
	end
end
Habis["petir:ketupat"] = ya
Gambar["G.buru"] = function(kit, e, umur, m, t)
	sasaranKilat(kit, e, umur, t, e.id)
end
Habis["G.buru"] = ya

-- ---------- Batu Runtuh ----------
Gambar["tanah:ketupat"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.35)
	if umur < a.tunda then
		isyarat(kit, p, a.r, "tanah", umur / a.tunda, t)
	end
	for i, q in a.padat do
		local dasar = pijak(kit, (f * CF(q[5] or 0, 0, q[4])).Position)
		local v = (umur - 0.10 * (i - 1)) / (a.tunda * 0.98)
		local r = q[1] * 0.56
		if v < 1 then
			local y = 46 * (1 - math.max(0, v) ^ 2)
			alas(kit, "cahaya_tanah", dasar, r * (0.6 + 1.2 * math.max(0, v)), 0, 1, 0.35)
			if v > 0 then
				kit:utuh("batu", if i == 1 then "batu" else "batu_tua", CF(dasar + V(0, r + y, 0)) * PUTAR(v * 5 + i, i, v * 3), V(r, r, r) * 1.05)
				kit:sembur(e.id .. "ekor" .. i, "debu_tanah", CF(dasar + V(0, 2 * r + y, 0)), V(r, 0.5, r), 26, 0.9)
			end
		else
			if e:sekali("darat" .. i) then
				hantam(kit, e, dasar + V(0, 1, 0), "tanah", r * 2.6, if i == 1 then 1.4 else 0.9)
				e.sisa:tambah("tanah", kit.kini, { p = dasar + V(0, 1, 0), r = r * 1.6, n = 8 })
			end
			local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
			local h = r * (0.86 - 0.12 * (1 - rampas((v - 1) * 4))) * tutup
			kit:utuh("batu", if i == 1 then "batu" else "batu_tua", CF(dasar + V(0, h * 0.86, 0)) * PUTAR(5 + i + goyah * 0.05 * sin(t * 60), i, 3), V(r, r, r) * 1.05 * tutup)
			for k = 1, 3 do
				local w = k * 2.1 + i
				local b = r * (0.22 + 0.14 * acak(k + i * 5)) * tutup
				kit:utuh("batu", "batu_tua", CF(pijak(kit, dasar + V(cos(w), 0, sin(w)) * r * 1.15) + V(0, b * 0.4, 0)) * PUTAR(k, w, i), V(b, b, b))
			end
			alas(kit, "rengkah", dasar, r * 1.7, i, tutup)
		end
	end
end
Habis["tanah:ketupat"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for _, q in e.angka.padat do
		roboh(kit, e, kini, (f * CF(q[5] or 0, 0, q[4])).Position, q[1], q[2])
	end
	return true
end

-- ================== Plus: mendorong ==================
-- ---------- Semburan Api ----------
Gambar["api:plus"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = telapak(e)
	local buka = rampas(umur / 0.18) * sisa(umur, a.lama, 0.22)
	local L = a.jarak * buka
	-- napas berlapis: inti terang di dalam, lidah besar menggulung keluar
	kit:utuh("corong", "api_inti", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 9, 0), V(L * 0.24, L * 0.29, L * 0.20), 0.9)
	kit:utuh("corong", "api_pusar", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 12, 0), V(L * 0.36, L * 0.32, L * 0.30), 0.75)
	for i = 1, 11 do
		local u = (i / 11 + t * 1.9) % 1
		local w = i * 2.4 + t * 2
		local r = u * a.jarak * 0.34
		local q = f * CF(cos(w) * r, sin(w) * r * 0.55 + u * 0.8, -u * a.jarak * 0.92 * buka)
		lidahKe(kit, q.Position, f.LookVector + V(0, 0.25 * u, 0) + f.RightVector * cos(w) * 0.5 * u, (2 + 5.5 * u) * (1 - u ^ 5) * buka, t, i)
	end
	for i = 1, 2 do
		local u = (i / 2 + t * 1.6) % 1
		kit:utuh("rok", "api_pusar_inti", f * CF(0, 0, -u * L) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 14, 0), V(1 + u * 5.5, 2.4, 1 + u * 4), (1 - u) * buka)
	end
	kit:sembur(e.id .. "napas", "semburan", f * PUTAR(-pi / 2, 0, 0), V(1.2, 0.4, 1.2), 80 * buka, 1.15)
	kit:sembur(e.id .. "gulung", "kobar", f * CF(0, 0.3, -a.jarak * 0.62), V(a.jarak * 0.3, 1.5, a.jarak * 0.6), 15 * buka, 0.7)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, 1, -a.jarak * 0.6), V(9, 2, 10), 34 * buka, 1.1)
	kit:cahaya(f.Position + f.LookVector * 8, Hiasan.CORAK.api.cahaya, 4, 36)
	if e:tiap("gosong", kit.kini, 0.3) and umur > 0.25 then
		e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, f.Position + f.LookVector * a.jarak * 0.6), r = 5.5, rupa = "gosong", umur = 2, lanjut = true })
		kit:bunyi("api", f.Position, 0.5)
	end
end
Habis["api:plus"] = ya

-- ---------- Hembusan ----------
Gambar["angin:plus"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = hadap(e.asal, e.arah)
	local jauh = (e.letak - e.asal).Magnitude
	local pudar = sisa(umur, a.lama, 0.16)
	-- tiga lapis dinding udara melengkung yang menyapu ke depan
	for lapis = 0, 2 do
		local r = jauh - lapis * 3.2
		if r > 1.5 then
			local n = 5
			for i = 1, n do
				local w = rad(a.sudut) * ((i - 0.5) / n * 2 - 1) * 1.05
				local d = (f * PUTAR(0, w, 0)).LookVector
				local q = pijak(kit, e.asal + d * r)
				local lebar = r * rad(a.sudut) / n * 1.25
				kit:utuh("lembar", "angin_tirai", CFrame.lookAt(q, q + d) * PUTAR(-0.18 - 0.10 * lapis, 0, 0), V(lebar, (8.5 - 2 * lapis) * math.min(1, r / 8), 1), pudar * (0.95 - 0.25 * lapis))
			end
			local g = e.asal + f.LookVector * r
			kit:utuh("tebas", "angin_tebas", hadap(V(g.X, e.asal.Y + 0.4 - lapis, g.Z), e.arah), V(r * 0.62, 4, r * 0.5), pudar)
		end
	end
	local muka = f * CF(0, -1.6, -jauh)
	kit:sembur(e.id .. "debu", "debu", muka, V(jauh * 1.1, 0.6, 2), 90, 1)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, 0.5, -jauh * 0.6) * PUTAR(-pi / 2, 0, 0), V(jauh * 0.9, 0.5, 6), 80, 2)
	kit:sembur(e.id .. "daun", "daun", muka, V(jauh, 2, 2), 30, 1.1)
	if e:sekali("dorong") then
		kit:getar(0.35, e.asal)
		e.sisa:tambah("cincin", kit.kini, { p = e.asal + f.LookVector * 3, r = 6, arah = e.arah, rupa = "angin_pusar" })
	end
end
Habis["angin:plus"] = ya

-- ---------- Balok Luncur ----------
local function balokEs(kit, cf: CFrame, x: number, y: number, z: number, t: number, i: number)
	kit:utuh("bongkah", "es", cf * CF(0, y / 2, 0), V(x, y, z) / 2)
	-- urat beku di dalamnya dan kristal kecil di kakinya
	for k = 1, 4 do
		local sx, sz = if k % 2 == 0 then 1 else -1, if k < 3 then 1 else -1
		local s = 0.55 + 0.3 * acak(k + i)
		kit:utuh("gugus", "es_terang", cf * CF(sx * x * 0.5, -0.1, sz * z * 0.46) * PUTAR(sz * 0.3, k, -sx * 0.35), V(s, s * 0.9, s))
	end
	kit:utuh("retak", "retak_es", cf * CF(0.3, y * 0.52, -z * 0.505) * PUTAR(pi / 2, 0, i), V(x * 0.42, 1.2, y * 0.42), 0.8)
end
Gambar["es:plus"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local k = kenyal(umur / 0.18)
	balokEs(kit, f * CF(0.06 * sin(t * 31), 0.05, 0) * PUTAR(0.02 * sin(t * 23), 0, 0), a.lebar * k, a.tinggi * k, 5 * k, t, e.id)
	for sisi = -1, 1, 2 do
		-- salju terbelah di kedua sisi
		kit:utuh("ombak", "tirai_salju", f * CF(sisi * a.lebar * 0.62, 0, 0.5) * PUTAR(0, sisi * 0.9, 0), V(2.2, 2.6, 1.5), 0.85)
		kit:sembur(e.id .. "salju" .. sisi, "kabut", f * CF(sisi * a.lebar * 0.55, 0.6, -1), V(1, 0.6, 4), 22, 0.8)
		kit:sembur(e.id .. "keping" .. sisi, "keping", f * CF(sisi * a.lebar * 0.55, 0.8, -2), V(1, 0.6, 2), 24, 1)
	end
	if e:tiap("jejak", kit.kini, 0.09) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.lebar * 0.62, rupa = "beku", umur = 2.2, lanjut = true })
	end
	alas(kit, "cahaya_es", p, a.lebar * 1.1, 0, 0.8, 0.3)
end
Habis["es:plus"] = function(kit, e, p, kini)
	hantam(kit, e, p + V(0, 2, 0), "es", 8, 1)
	return true
end
Gambar["G.balok"] = function(kit, e, umur, m, t)
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local s = sisa(umur, e.angka.lama, 0.4)
	balokEs(kit, f, 7 * s, 6 * s, 5 * s, t, e.id)
	alas(kit, "beku", p, 6 * s, e.id, 1)
	kit:sembur(e.id .. "dingin", "kabut", CF(p + V(0, 0.4, 0)), V(8, 0.3, 6), 6, 0.6)
end
local function pecahEs(tinggi: number, r: number)
	return function(kit, e, p, kini)
		e.sisa:tambah("es", kini, { p = p + V(0, tinggi, 0), r = r, n = 16 })
		kit:partikel("keping", p + V(0, tinggi, 0), 16, ATAS, 1.1)
		kit:partikel("kabut", p + V(0, 1, 0), 6, ATAS, 1)
		kit:bunyi("pecah", p, 0.7)
		return true
	end
end
Habis["G.balok"] = pecahEs(3, 6)

-- ---------- Tangkis Kilat ----------
Gambar["petir:plus"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = telapak(e, 2.2)
	local buka = kenyal(umur / 0.12)
	local pudar = sisa(umur, a.lama, 0.2)
	-- perisai telapak: piringan berputar di depan tangan dan cangkang yang membuka ke depan
	local tegak = f * PUTAR(-pi / 2, 0, 0)
	kit:utuh("kubah", "petir_pusar", tegak * PUTAR(0, t * 7, 0), V(4.6, 2.2, 4.6) * buka, pudar * 0.9)
	kit:utuh("alas", "lingkar_petir", tegak * CF(0, 1.4, 0) * PUTAR(0, -t * 9, 0), V(3.9, 3, 3.9) * buka, pudar)
	kit:utuh("alas", "lingkar_petir", tegak * CF(0, 2.6, 0) * PUTAR(0, t * 12, 0), V(2.1, 3, 2.1) * buka, pudar)
	for i = 1, 7 do
		local w = i * 0.898 + math.floor(t * 16) * 1.3
		local q = tegak * CF(cos(w) * 4.8 * buka, 0.3, sin(w) * 4.8 * buka)
		sambung(kit, f.Position, q.Position, 0.32, t, i, pudar)
	end
	if e:sekali("letup") then
		kit:partikel("kilat_petir", f.Position, 1, ATAS, 0.9)
		kit:partikel("percik_petir", f.Position, 14, e.arah, 1)
		e.sisa:tambah("cincin", kit.kini, { p = f.Position, r = 7, arah = e.arah, rupa = "petir_pusar" })
		kit:getar(0.2, f.Position)
	end
	kit:sembur(e.id .. "sengat", "sengat", f, V(6, 6, 1), 40 * pudar, 0.8)
end
Habis["petir:plus"] = ya

-- ---------- Ombak Tanah ----------
Gambar["tanah:plus"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local jauh = (e.letak - e.asal).Magnitude
	-- punggung tanah: tiga baris lempeng yang naik turun bergantian saat puncaknya lewat
	for baris = 0, 3 do
		local x0 = -baris * 2.6 -- di belakang puncak
		local n = 6 - baris % 2
		for i = 1, n do
			local x = ((i - 0.5) / n - 0.5) * a.lebar
			local q = pijak(kit, (f * CF(x, 0, -x0 - 0.10 * math.abs(x))).Position)
			local h = a.tinggi * (if baris == 0 then 1 else 0.86 ^ baris * (1 - 0.18 * baris)) * (0.85 + 0.3 * acak(i + baris * 7)) * math.min(1, umur / 0.15)
			if jauh > baris * 2.6 then
				kit:utuh("lempeng", if (i + baris) % 2 == 0 then "batu" else "batu_tua", CF(q + V(0, h * 0.32, 0)) * f.Rotation * PUTAR(-0.62 + 0.42 * baris + 0.06 * sin(t * 20 + i), 0.12 * (i % 3 - 1), 0), V(a.lebar / n / 2 * 1.15, h / 3, 1.7))
			end
		end
	end
	kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 1.4, 2), V(a.lebar, 0.6, 5), 46, 1.1)
	kit:sembur(e.id .. "kerikil", "kerikil", f * CF(0, a.tinggi * 0.8, -1), V(a.lebar, 0.4, 1), 60, 1.1)
	if e:tiap("jejak", kit.kini, 0.13) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.lebar * 0.46, rupa = "rengkah", umur = 2 })
		kit:getar(0.13, p)
	end
end
Habis["tanah:plus"] = function(kit, e, p, kini)
	hantam(kit, e, p + V(0, 1, 0), "tanah", 9, 0.9)
	e.sisa:tambah("tanah", kini, { p = p + V(0, 1, 0), r = 7 })
	return true
end

-- ================== Sabit: menarik ==================
-- letak ujung kait: melesat, menancap, lalu pulang bersama yang tersangkut
local function ujungKait(e, umur: number, sampai: number): (Vector3, Vector3)
	local dari = telapak(e).Position
	local k = e.kenai
	if k then
		return dari, k.p
	end
	local u = umur / sampai
	local j = e.angka.jarak * (if u < 1 then rampas(u) else math.max(0, 1 - (u - 1) * 1.6))
	return dari, dari + e.arah * j
end
-- ---------- Kait Api ----------
Gambar["api:sabit"] = function(kit, e, umur, m, t)
	local dari, ke = ujungKait(e, umur, 0.22)
	local d = ke - dari
	if d.Magnitude < 0.8 then
		return
	end
	rantai(kit, dari, ke, "lava", 1.0, t, 0.02)
	local f = CFrame.lookAt(ke, ke + d)
	kit:utuh("kait", "lava", f * PUTAR(0, 0, 0.6 + t * (if e.kenai then 0 else 9)), V(1.5, 1.7, 1.5))
	for i = 1, 5 do
		lidahKe(kit, dari + d * (i / 5.5) + V(0, 0.3, 0), -d.Unit + V(0, 0.9, 0), 2.1, t, i)
	end
	kit:sembur(e.id .. "bara", "bara", CFrame.lookAt(dari + d / 2, ke), V(0.6, 0.4, d.Magnitude), 40, 0.9)
	kit:sembur(e.id .. "kobar", "kobar", CF(ke), V(1.5, 1, 1.5), 16, 0.5)
	if e.kenai and e:sekali("cengkam") then
		hantam(kit, e, ke, "api", 4, 0.8)
	end
end
Habis["api:sabit"] = ya

-- ---------- Hirup ----------
Gambar["angin:sabit"] = function(kit, e, umur, m, t)
	local a = e.angka
	local f = telapak(e)
	local buka = rampas(umur / 0.2) * sisa(umur, a.lama, 0.25)
	local L = a.jarak * buka
	-- pusaran terbalik: mulut lebar di depan, ujungnya di telapak, semuanya bergerak masuk
	kit:utuh("corong", "angin_pusar", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 13, 0), V(L * 0.40, L * 0.32, L * 0.32), 0.85)
	kit:utuh("corong", "angin_dua", f * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 17, 0), V(L * 0.36, L * 0.32, L * 0.29))
	kit:utuh("heliks", "angin_tebas", f * CF(0, 0, -L * 0.2) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 15, 0), V(L * 0.07, L * 0.13, L * 0.07))
	for i = 1, 4 do
		local u = 1 - (i / 4 + t * 1.8) % 1
		kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", f * CF(0, 0, -u * L * 0.95) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, -t * 12, 0), V(0.6 + u * L * 0.34, 2.5, 0.6 + u * L * 0.27), (1 - u) * buka)
	end
	for i = 1, 9 do
		local u = 1 - (i / 9 + t * 1.5) % 1
		local w = i * 2.2 - t * 6
		Hiasan.layang.angin(kit, f * CF(cos(w) * u * L * 0.3, sin(w) * u * L * 0.24, -u * L * 0.9), 1.4, t, i)
	end
	kit:sembur(e.id .. "masuk", "gores", f * CF(0, 0, -a.jarak * 0.8) * PUTAR(pi / 2, 0, 0), V(a.jarak * 0.5, 2, a.jarak * 0.35), 90 * buka, 1.8)
	-- debu lantai ikut tersedot, jadi arah hisapnya terbaca
	kit:sembur(e.id .. "debu", "debu", CF(pijak(kit, f.Position + f.LookVector * a.jarak * 0.65) + V(0, 1, 0)), V(a.jarak * 0.55, 0.6, a.jarak * 0.4), 34 * buka, 0.7)
	kit:sembur(e.id .. "daun", "daun", f * CF(0, 0, -a.jarak * 0.7) * PUTAR(pi / 2, 0, 0), V(a.jarak * 0.35, 2, a.jarak * 0.25), 26 * buka, 1.4)
	kit:sembur(e.id .. "serap", "serap", f, V(5, 5, 5), 50 * buka, 1.2)
	-- peluru yang tersimpan mengitari tangan
	for i = 1, e.isi or 0 do
		local w = t * 8 + i * 2.094
		kit:utuh("bola", "angin_piring", f * CF(cos(w) * 1.5, sin(w) * 1.5, 0), V(0.6, 0.6, 0.6))
	end
end
Habis["angin:sabit"] = ya

-- ---------- Rantai Es ----------
local function rantaiEs(kit, id: any, dari: Vector3, ke: Vector3, t: number, tegang: number)
	rantai(kit, dari, ke, "es", 1.15, t, 0.05 * (1 - tegang))
	local d = ke - dari
	kit:utuh("gelang", "es_terang", CF(ke) * PUTAR(0.15, t * 1.4, 0.1), V(1.75, 2.2, 1.75))
	for i = 1, 4 do
		local w = i * 1.571 + t * 1.4
		kit:utuh("kristal", "es_terang", CF(ke + V(cos(w) * 1.8, -0.4, sin(w) * 1.8)) * PUTAR(sin(w) * 0.8, 0, -cos(w) * 0.8), V(0.7, 0.5, 0.7))
	end
	if d.Magnitude > 1 then
		kit:sembur(id .. "beku", "keping", CFrame.lookAt(dari + d / 2, ke), V(0.6, 0.3, d.Magnitude), 14, 0.6)
		kit:sembur(id .. "kabut", "kabut", CFrame.lookAt(dari + d / 2, ke), V(0.6, 0.3, d.Magnitude), 9, 0.35)
	end
end
Gambar["es:sabit"] = function(kit, e, umur, m, t)
	local dari, ke = ujungKait(e, umur, 0.28)
	if (ke - dari).Magnitude > 1 then
		rantaiEs(kit, e.id, dari, ke, t, 0.5)
	end
	if e.kenai and e:sekali("borgol") then
		hantam(kit, e, ke, "es", 4, 0.7)
	end
end
Habis["es:sabit"] = function(kit, e, p, kini)
	if e.kenai then
		e.sisa:tambah("rantai", kini, { e = e, umur = 3 - math.min(1, kini - e.kenai.t), gambar = rantaiEs })
	end
	return true
end

-- ---------- Tali Petir ----------
Gambar["petir:sabit"] = function(kit, e, umur, m, t)
	local badan = (if e.badan then e.badan.Position else e.letak) + V(0, 0.6, 0)
	local ke = e.ke or (badan + e.arah * 10)
	local d = ke - badan
	if d.Magnitude > 1.2 then
		for i = 1, 3 do
			sambung(kit, badan, ke, 1 - 0.25 * i, t + i, i, 1, if i == 3 then "kilat_ungu" else nil)
		end
		-- gulungan yang mengecil di ujung tujuannya
		kit:utuh("heliks", "petir_pusar", CFrame.lookAt(ke, badan) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 20, 0), V(1.8, math.min(1.4, d.Magnitude / 12), 1.8))
	end
	alas(kit, "lingkar_petir", ke, 3.6, t * 8, 1, 0.3)
	kit:utuh("rok", "petir_pusar", CFrame.lookAt(badan, badan + d + V(0, 0, 0.01)) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(2, 6, 2), 0.9)
	kit:sembur(e.id .. "percik", "percik_petir", CF(badan), V(2, 3, 2), 60, 0.8)
	kit:sembur(e.id .. "sengat", "sengat", CF(badan), V(3, 4, 3), 26, 0.8)
end
Habis["petir:sabit"] = function(kit, e, p, kini)
	local q = e.ke or p
	kit:partikel("kilat_petir", q, 1, ATAS, 0.9)
	kit:partikel("gelombang_petir", pijak(kit, q) + V(0, 0.4, 0), 1, ATAS, 0.7)
	return true
end

-- ---------- Panggil Batu ----------
Gambar["tanah:sabit"] = function(kit, e, umur, m, t)
	local badan = if e.badan then e.badan.Position else e.letak
	local p = pijak(kit, badan)
	local u = umur / e.angka.lama
	local pudar = sisa(umur, e.angka.lama, 0.25)
	-- tangan memanggil: cincin menyusut ke badan dan kerikil terangkat gemetar
	for i = 0, 2 do
		local v = (u * 1.6 + i / 3) % 1
		alas(kit, "lingkar_tanah", p, 16 * (1 - v) + 1.5, -t * 3 + i, math.min(1, v * 3) * pudar, 0.25 + 0.06 * i)
	end
	for i = 1, 9 do
		local w = i * 0.698 + t * 2.2
		local r = 4.2 - 1.4 * u
		local b = 0.35 + 0.3 * acak(i)
		kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", CF(p + V(cos(w) * r, 1.2 + 3.4 * u + 0.5 * sin(t * 13 + i), sin(w) * r)) * PUTAR(t * 3, i, t * 2), V(b, b, b) * pudar)
	end
	kit:sembur(e.id .. "getar", "kerikil", CF(p + V(0, 0.2, 0)), V(14, 0.2, 14), 50 * pudar, 0.7)
	kit:utuh("rok", "tanah_pusar", CF(p) * PUTAR(0, -t * 7, 0), V(3.6, 6 * u + 1, 3.6), pudar * 0.7)
	if e:sekali("panggil") then
		kit:bunyi("tanah", p, 1)
		kit:getar(0.3, p)
	end
end
Habis["tanah:sabit"] = ya
Gambar["G.pulang"] = function(kit, e, umur, m, t)
	local p, r = e.letak, e.angka.r * kenyal(umur / 0.15)
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("batu", "batu", f * PUTAR(-t * 9, 0.3, t * 3), V(r, r, r) * 1.05)
	for i = 1, 3 do
		local w = i * 2.09 + t * 7
		kit:utuh("batu", "batu_tua", f * CF(cos(w) * r * 1.3, sin(w) * r * 1.3, r * 0.9 * i) * PUTAR(w, i, 0), V(r, r, r) * 0.24)
	end
	kit:utuh("rok", "tanah_pusar", f * CF(0, 0, r * 0.2) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(r * 1.35, r * 4, r * 1.35), 0.75)
	local ekor = f * PUTAR(pi / 2, 0, 0)
	kit:sembur(e.id .. "debu", "debu_tanah", ekor, V(r, 0.4, r), 22, 0.8)
	kit:sembur(e.id .. "pasir", "pasir", ekor, V(r * 2, 0.4, r * 2), 34, 1.3)
	alas(kit, "cahaya_tanah", p, r * 2.6, 0, 0.7, 0.3)
end
Habis["G.pulang"] = function(kit, e, p, kini)
	hantam(kit, e, p, "tanah", 5, 0.7)
	e.sisa:tambah("tanah", kini, { p = p, r = 4, n = 7 })
	return true
end

-- ================== Kotak: mengurung ==================
-- ---------- Tungku ----------
Gambar["api:kotak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local naik = kenyal((umur - 0.05) / a.tunda) * sisa(umur, a.lama, 0.35)
	local ketuk = e.ketukan[#e.ketukan]
	local v = if ketuk then kit.kini - ketuk.t else 9
	local lawan = if ketuk then hadap(p, e.arah) else hadap(p, e.arah)
	local pencet = 1 - 0.16 * math.max(0, 1 - v / 0.22) + 0.012 * sin(t * 9)
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
	local cf = lawan * CF(goyah * 0.15 * sin(t * 70), -6 * (1 - naik), 0)
	local s = 2.5
	kit:utuh("tungku", "batu", cf, V(s * (2 - pencet), s * pencet, s * (2 - pencet)))
	-- api di mulut dan di cerobongnya
	local besar = naik * (1 + 0.7 * math.max(0, 1 - v / 0.3))
	for i = -1, 1 do
		Hiasan.api(kit, cf * CF(i * 0.62, 0.7, -s * 0.72), 2.5 * besar, t, i + 5)
	end
	kit:utuh("bola", "api_bola", cf * CF(0, 1.5, -s * 0.45), V(1.15, 1.2, 0.8) * naik)
	for i = 1, 3 do
		Hiasan.api(kit, cf * CF(cos(i * 2.1) * 0.35, s * 2.9, sin(i * 2.1) * 0.35), 3.2 * besar, t, i + 11)
	end
	for i = 1, 3 do
		kit:utuh("retak", "retak_api", cf * PUTAR(0, 1.1 * i + 0.5, 0) * CF(0, s * 1.0, -s * 1.09) * PUTAR(pi / 2, 0, i), V(0.8, 1, 1.0), 0.6 + 0.4 * sin(t * 4 + i))
	end
	kit:sembur(e.id .. "asap", "asap", cf * CF(0, s * 3.5, 0), V(0.8, 0.3, 0.8), 9 * naik, 0.75)
	kit:sembur(e.id .. "bara", "bara", cf * CF(0, s * 3.1, 0), V(0.8, 0.3, 0.8), 12 * naik, 1)
	alas(kit, "cahaya_api", p, 8, 0, 0.8 * naik, 0.25)
	alas(kit, "gosong", p, 4.4 * naik, e.id, 0.9)
	if e:sekali("bangun") then
		kit:partikel("debu_tanah", p + V(0, 0.8, 0), 8, ATAS, 1)
		kit:partikel("kerikil", p + V(0, 0.8, 0), 14, ATAS, 1)
		kit:bunyi("tanah", p, 0.7)
	end
	if ketuk and ketuk.n ~= e.ketukLalu then
		e.ketukLalu = ketuk.n
		kit:partikel("kilat", (cf * CF(0, s * 2.2, -s)).Position, 1, ATAS, 0.6)
		kit:partikel("percik", (cf * CF(0, s * 2.9, 0)).Position, 8, ATAS, 0.8)
		kit:bunyi("api", p, 0.6)
	end
end
Habis["api:kotak"] = function(kit, e, p, kini)
	roboh(kit, e, kini, p, 5, 6)
	kit:partikel("ledakan", p + V(0, 3, 0), 1, ATAS, 0.9)
	kit:partikel("bara", p + V(0, 3, 0), 18, ATAS, 1.1)
	return true
end
Gambar["G.percik"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("bola", "api_bola", f * PUTAR(t * 9, 0, t * 5), V(0.8, 0.8, 0.8))
	for i = 1, 3 do
		lidahKe(kit, p, -e.arah + V(0, 0.2 * sin(t * 20 + i), 0), 3.4 - 0.4 * i, t, i, if i == 3 then "api_inti" else nil)
	end
	kit:sembur(e.id .. "bara", "bara", f * PUTAR(pi / 2, 0, 0), V(0.6, 0.3, 0.6), 24, 0.8)
end
Habis["G.percik"] = function(kit, e, p, kini)
	e.sisa:tambah("api", kini, { p = p, r = 3 })
	kit:partikel("percik", p, 9, ATAS, 0.8)
	kit:partikel("ledakan", p, 1, ATAS, 0.5)
	kit:bunyi("kena", p, 0.4)
	return true
end

-- ---------- Ruang Hampa ----------
Gambar["angin:kotak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = rampas((umur - 0.02) / 0.35) * sisa(umur, a.lama, 0.3)
	local s, h = a.r * 0.92 * buka, a.tinggi * 0.86 * buka
	local f = hadap(p, e.arah) * PUTAR(0, 0.12 * sin(t * 0.8), 0) * CF(0, 0.3, 0)
	-- empat dinding udara dan rusuk tipisnya
	for i = 1, 4 do
		local w = f * PUTAR(0, i * pi / 2, 0)
		kit:utuh("lembar", "hampa_isi", w * CF(0, 0, -s), V(s, h, 1))
		kit:utuh("lembar", "angin_dua", w * CF(0, 0, -s * 0.99), V(s, h, 1), 0.7 + 0.2 * sin(t * 2 + i))
		kit:utuh("bola", "rusuk_angin", w * CF(s, h / 2, -s), V(0.24, h / 2, 0.24))
		kit:utuh("bola", "rusuk_angin", w * CF(0, h, -s), V(s, 0.2, 0.2))
		kit:utuh("bola", "rusuk_angin", w * CF(0, 0, -s), V(s, 0.2, 0.2))
		kit:utuh("permata", "rusuk_angin", w * CF(s, h, -s) * PUTAR(0, t, 0), V(0.5, 0.42, 0.5) * buka)
	end
	-- persegi tekanan yang merapat ke tengah: udara di dalamnya ditarik keluar
	for i = 0, 2 do
		local v = (t * 0.55 + i / 3) % 1
		for k = 1, 4 do
			local w = f * CF(0, h * (0.15 + 0.7 * v), 0) * PUTAR(0, k * pi / 2, 0)
			local r = s * (1 - 0.85 * v)
			kit:utuh("bola", "rusuk_angin", w * CF(0, 0, -r), V(r, 0.13, 0.13), 1 - v)
		end
	end
	-- debu dan daun yang nyaris diam
	for i = 1, 8 do
		local q = f * CF((acak(i) - 0.5) * s * 1.6, h * (0.15 + 0.7 * acak(i + 9)) + 0.3 * sin(t * 0.7 + i), (acak(i + 21) - 0.5) * s * 1.6)
		kit:utuh("serpih", "daun", q * PUTAR(t * 0.3 + i, i, 0), V(0.42, 0.75, 0.3) * buka)
	end
	alas(kit, "lingkar_angin", p, a.r * 1.05 * buka, t * 0.6, 0.9, 0.25)
	kit:sembur(e.id .. "kerlip", "kerlip", f * CF(0, h / 2, 0), V(s * 1.5, h, s * 1.5), 9 * buka, 0.6)
	if e:sekali("buka") then
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, h * 0.5 + 3, 0), r = a.r * 1.4, arah = ATAS, rupa = "angin_pusar" })
		kit:partikel("gelombang_angin", p + V(0, 0.4, 0), 1, ATAS, a.r / 9)
	end
end
Habis["angin:kotak"] = function(kit, e, p, kini)
	-- udara masuk kembali sekaligus
	local q = pijak(kit, p) + V(0, 4, 0)
	kit:partikel("gelombang_angin", q - V(0, 3.5, 0), 1, ATAS, 0.9)
	kit:partikel("gores", q, 20, ATAS, 1.4)
	kit:partikel("daun", q, 8, ATAS, 1.1)
	kit:bunyi("angin", q, 0.8)
	return true
end

-- ---------- Peti Es ----------
Gambar["es:kotak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local s = kenyal(umur / 0.16)
	kit:utuh("bongkah", "es_kaca", f * CF(0, a.tinggi / 2 * s, 0), V(2.7, a.tinggi / 2, 2.4) * s)
	-- rangka kristal di keempat sudut dan mahkota di atasnya
	for i = 1, 4 do
		local sx, sz = if i % 2 == 0 then 1 else -1, if i < 3 then 1 else -1
		kit:utuh("kristal", "es", f * CF(sx * 2.6, -0.3, sz * 2.3) * PUTAR(sz * 0.10, i, -sx * 0.10), V(1.7, a.tinggi / 2.95 * (0.95 + 0.25 * acak(i)), 1.7) * s)
		kit:utuh("gugus", "es_terang", f * CF(sx * 3.0, -0.2, sz * 0.4) * PUTAR(0, i, -sx * 0.5), V(0.9, 0.8, 0.9) * s)
		kit:utuh("kristal", "es_terang", f * CF(sx * 1.4, a.tinggi * 0.93 * s, sz * 1.2) * PUTAR(sz * 0.25, i, -sx * 0.25), V(0.95, 0.6, 0.95) * s)
	end
	kit:utuh("retak", "retak_es", f * CF(0.2, a.tinggi * 0.55, -2.45) * PUTAR(pi / 2, 0, 0.7), V(1.2, 1, 1.8), lunak((umur - 1) / 1))
	alas(kit, "beku", p, 6 * s, e.id, 1)
	alas(kit, "lingkar_es", p, 4.6 * s, t, 0.9, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.5, 0)), V(7, 0.4, 7), 12, 0.7)
	if e:sekali("bungkus") then
		hantam(kit, e, p + V(0, 2, 0), "es", 6, 0.8)
	end
end
Habis["es:kotak"] = pecahEs(4, 8)

-- ---------- Kurungan Kilat ----------
Gambar["petir:kotak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah) * PUTAR(0, pi / 4, 0)
	local tutup = sisa(umur, a.lama, 0.3)
	local tiang = {}
	for i = 1, 4 do
		-- tiang menancap satu per satu, baru busurnya menyala
		local v = (umur - 0.05 * (i - 1)) / 0.16
		local w = f * PUTAR(0, i * pi / 2, 0)
		local q = pijak(kit, (w * CF(0, 0, -a.r)).Position)
		local jatuh = 14 * (1 - rampas(v))
		local h = a.tinggi * tutup
		if v > 0 then
			kit:utuh("pilar", "besi_hitam", CF(q + V(0, jatuh - 0.3, 0)) * PUTAR(0, i, 0), V(0.62, h / 4.1, 0.62))
			kit:utuh("gelang", "retak_petir", CF(q + V(0, jatuh + h * 0.55, 0)) * PUTAR(0.1, t * 4, 0), V(0.95, 0.9, 0.95))
			kit:utuh("bola", "arus", CF(q + V(0, jatuh + h + 0.5, 0)) * PUTAR(t * 3, t * 4, 0), V(0.85, 0.85, 0.85) * (1 + 0.1 * sin(t * 20 + i)))
			if v > 1 and e:sekali("tancap" .. i) then
				kit:partikel("percik_petir", q + V(0, 1, 0), 9, ATAS, 0.9)
				kit:partikel("debu", q + V(0, 0.5, 0), 3, ATAS, 0.8)
				kit:bunyi("petir", q, 0.4)
			end
		end
		tiang[i] = q
	end
	if umur > a.tunda then
		if e:sekali("nyala") then
			kit:partikel("kilat_petir", p + V(0, a.tinggi, 0), 1, ATAS, 1.4)
			kit:getar(0.3, p)
		end
		for i = 1, 4 do
			local a1, b1 = tiang[i], tiang[i % 4 + 1]
			for k = 1, 3 do
				local y = a.tinggi * (0.16 + 0.36 * (k - 1)) + 0.25 * sin(t * 6 + k + i)
				sambung(kit, a1 + V(0, y, 0), b1 + V(0, y, 0), 0.55, t, i * 5 + k, tutup)
			end
		end
		-- silang di atas sebagai tutupnya
		for i = 1, 2 do
			sambung(kit, tiang[i] + V(0, a.tinggi + 0.5, 0), tiang[i + 2] + V(0, a.tinggi + 0.5, 0), 0.8, t, 40 + i, tutup, "kilat_ungu")
		end
		kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, a.tinggi * 0.5, 0)), V(a.r * 1.5, a.tinggi, a.r * 1.5), 18 * tutup, 0.8)
	end
	alas(kit, "sambar", p, a.r * 1.05, e.id, 0.7 * tutup)
	alas(kit, "lingkar_petir", p, a.r * 1.12, t * 1.5, 0.9 * tutup, 0.3)
end
Habis["petir:kotak"] = function(kit, e, p, kini)
	kit:partikel("kilat_petir", p + V(0, 5, 0), 1, ATAS, 1)
	kit:partikel("percik_petir", p + V(0, 4, 0), 16, ATAS, 1)
	kit:bunyi("petir", p, 0.6)
	return true
end

-- ---------- Benteng Kecil ----------
Gambar["tanah:kotak"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.4)
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
	for i, q in a.padat do
		local dinding = f * CF(q[5] or 0, 0, q[4]) * PUTAR(0, rad(q[6] or 0), 0)
		local n = if q[1] > 7 then 4 else 3
		for baris = 0, 2 do
			-- bata disusun berselang, tiap baris naik sesudah yang di bawahnya
			local v = kenyal((umur - 0.07 * baris - 0.03 * i) / 0.2) * tutup
			local h = q[2] / 3.1
			local banyak = if baris == 2 then math.ceil(n / 2) else n
			for k = 1, banyak do
				local x = if baris == 2 then ((k - 1) * 2 - (n - 1) / 2 + (if n == 4 then 0.5 else 0)) * q[1] / n else ((k - 0.5) / n - 0.5) * q[1]
				local dasar = pijak(kit, (dinding * CF(x, 0, 0)).Position)
				local cf = CF(dasar + V(0, h * (baris + 0.5) * v - 1.6 * (1 - v), 0)) * dinding.Rotation * PUTAR(0, 0.05 * (acak(k + baris * 3 + i) - 0.5), 0.03 * (acak(k * 3 + i) - 0.5)) * CF(goyah * 0.15 * sin(t * 70 + k), 0, 0)
				if v > 0.05 then
					kit:utuh("bongkah", if (k + baris + i) % 2 == 0 then "batu" else "batu_tua", cf, V(q[1] / n / 2 * 1.02, h / 2 * 1.02, q[3] / 2 * (1.1 - 0.05 * baris)) * math.min(1, v))
				end
			end
		end
		alas(kit, "rengkah", (dinding).Position, q[1] * 0.62, i, tutup)
	end
	kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 0.6, 4), V(a.lebar, 0.4, 10), if umur < 0.5 then 46 else 0, 0.9)
	-- lambang tanah menyala di lantainya
	alas(kit, "lingkar_tanah", (f * CF(0, 0, 5)).Position, 5, t * 0.6, 0.75 * tutup, 0.25)
	if e:sekali("guncang") then
		kit:bunyi("tanah", p, 1)
		kit:getar(0.4, p)
	end
end
Habis["tanah:kotak"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for _, q in e.angka.padat do
		roboh(kit, e, kini, (f * CF(q[5] or 0, 0, q[4])).Position, q[1], q[2] * 0.9)
	end
	return true
end

-- ================== Mata: menipu ==================
-- ---------- Jejak Bara ----------
Gambar["api:mata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local j = a.setapak
	local titik = e.titik or {}
	e.titik = titik
	local badan = if e.badan then e.badan.Position else e.letak
	local kaki = pijak(kit, badan)
	local kini = kit.kini
	if umur < j.lari then
		local akhir = titik[#titik]
		if not akhir or (akhir.p - kaki).Magnitude > 1.8 then
			table.insert(titik, { p = kaki, t = kini, n = (akhir and akhir.n or 0) + 1 })
			kit:partikel("percik", kaki + V(0, 0.4, 0), 2, ATAS, 0.6)
		end
		-- api di kedua tumit
		for sisi = -1, 1, 2 do
			local f = hadap(kaki, e.arah)
			Hiasan.api(kit, f * CF(sisi * 0.6, 0.1, 0.5) * PUTAR(0.7, 0, 0), 2.6, t, sisi + 3)
		end
		kit:sembur(e.id .. "lari", "bara", CF(kaki + V(0, 0.6, 0)), V(1.5, 0.4, 1.5), 26, 1)
	end
	while titik[1] and kini - titik[1].t > j.umur do
		table.remove(titik, 1)
	end
	for i, q in titik do
		local v = kini - q.t
		local s = kenyal(v / 0.2) * sisa(v, j.umur, 0.7)
		if q.n % 2 == 0 or #titik < 16 then
			Hiasan.api(kit, CF(q.p + V(0.5 * sin(q.n * 2.3), 0, 0.5 * cos(q.n * 2.3))), (2.7 + 1.1 * acak(q.n)) * s, t, q.n)
		end
		if q.n % 2 == 1 then
			alas(kit, "gosong", q.p, 2.7 * s, q.n, 0.95)
			alas(kit, "cahaya_api", q.p, 3.8 * s, 0, 0.6, 0.3)
		end
	end
	if #titik > 1 then
		local q = titik[1 + math.floor(t * 23) % #titik]
		if e:tiap("kobar", kini, 0.05) then
			kit:partikel("kobar", q.p + V(0, 0.8, 0), 1, ATAS, 0.42)
		end
	end
end
Habis["api:mata"] = ya

-- ---------- Putar Angin ----------
Gambar["angin:mata"] = function(kit, e, umur, m, t)
	local badan = if e.badan then e.badan.Position else e.letak
	local lari = badan - (e.lalu or badan)
	e.lalu = badan
	e.laju = if lari.Magnitude > 0.05 then lari.Unit else (e.laju or e.arah)
	local f = CFrame.lookAt(badan, badan + e.laju)
	-- badannya terurai jadi pita yang melilit jalannya
	kit:utuh("heliks", "angin_tebas", f * CF(0, 0, -2) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 22, 0), V(1.7, 1.9, 1.7))
	kit:utuh("heliks", "angin_dua", f * CF(0, 0, -1) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 16 + 2, 0), V(2.5, 2.3, 2.5))
	kit:utuh("corong", "angin_dua", f * CF(0, 0, -2) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(2.6, 3.4, 2.6), 0.9)
	for i = 1, 4 do
		kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", CF(badan + V(0, -3 + 1.3 * i, 0)) * PUTAR(0.15 * sin(t * 9 + i), t * (14 + i), 0), V(1.1 + 0.35 * i, 2.6, 1.1 + 0.35 * i))
	end
	local ekor = f * PUTAR(pi / 2, 0, 0)
	kit:sembur(e.id .. "gores", "gores", ekor, V(3, 0.5, 4), 60, 1.6)
	kit:sembur(e.id .. "daun", "daun", ekor, V(3, 0.5, 4), 40, 1.3)
	kit:sembur(e.id .. "debu", "debu", CF(pijak(kit, badan) + V(0, 0.8, 0)), V(3, 0.4, 3), 46, 0.75)
	if e:tiap("bayang", kit.kini, 0.07) then
		e.sisa:tambah("cincin", kit.kini, { p = badan, r = 3, arah = e.laju, rupa = "angin_dua", umur = 0.7 })
	end
	alas(kit, "cahaya_angin", badan, 4.5, 0, 0.8, 0.3)
end
Habis["angin:mata"] = function(kit, e, p, kini)
	kit:partikel("debu", pijak(kit, p) + V(0, 0.5, 0), 6, ATAS, 0.9)
	kit:partikel("daun", p, 10, ATAS, 1.1)
	e.sisa:tambah("angin", kini, { p = p, r = 5 })
	return true
end

-- ---------- Bayangan Es ----------
Gambar["es:mata"] = function(kit, e, umur, m, t)
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local s = 0.90
	local goyah = e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
	kit:utuh("patung", "es", f * CF(goyah * 0.2 * sin(t * 60), -0.1, 0), V(s, s * kenyal(umur / 0.14), s))
	for i = 1, 6 do
		local w = i * 1.047 + 0.4
		local b = 0.55 + 0.3 * acak(i)
		kit:utuh("gugus", "es_terang", CF(p + V(cos(w) * 1.7, -0.2, sin(w) * 1.7)) * PUTAR(sin(w) * 0.5, i, -cos(w) * 0.5), V(b, b * 0.8, b))
	end
	-- mata patungnya menyala, dan retaknya melebar menjelang pecah
	kit:utuh("retak", "retak_es", f * CF(0, 3 * s, -1.0) * PUTAR(pi / 2, 0, 0.5), V(0.8, 1, 1.4), lunak((umur - e.angka.lama + 1.2) / 1))
	alas(kit, "beku", p, 3.6, e.id, 1)
	alas(kit, "lingkar_es", p, 3 + 0.15 * sin(t * 5), t * 1.4, 0.8, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.4, 0)), V(4, 0.3, 4), 7, 0.55)
	if e:sekali("tinggal") then
		kit:partikel("kilat_es", p + V(0, 3, 0), 1, ATAS, 0.9)
		kit:partikel("kabut", p + V(0, 2.5, 0), 12, ATAS, 1)
		kit:partikel("keping", p + V(0, 3, 0), 14, ATAS, 1)
	end
end
Habis["es:mata"] = function(kit, e, p, kini)
	hantam(kit, e, p + V(0, 3, 0), "es", e.angka.ledak, 0.9)
	e.sisa:tambah("es", kini, { p = p + V(0, 3.4, 0), r = 7, n = 18 })
	return true
end

-- ---------- Pulang Kilat ----------
Gambar["petir:mata"] = function(kit, e, umur, m, t)
	local p = pijak(kit, e.letak)
	local sisaWaktu = 1 - umur / e.angka.lama
	local s = kenyal(umur / 0.2)
	-- rune mata di tanah; cincin luarnya menyusut seiring waktunya
	alas(kit, "lingkar_petir", p, 3.6 * s, t * 1.6, 1, 0.3)
	alas(kit, "lingkar_petir", p, (3.6 + 3.2 * sisaWaktu) * s, -t * 1.1, 0.7, 0.24)
	alas(kit, "cahaya_petir", p, 4.6 * s, 0, 0.8, 0.2)
	for sisi = -1, 1, 2 do
		kit:utuh("tebas", "petir_tebas", CF(p + V(0, 0.45, 0)) * PUTAR(0, if sisi > 0 then 0 else pi, 0) * CF(0, 0, 1.5), V(2.2, 1.5, 1.9) * s)
	end
	local q = p + V(0, 2.6 + 0.35 * sin(t * 3), 0)
	kit:utuh("permata", "arus", CF(q) * PUTAR(0, t * 3, 0), V(1.0, 1.15, 1.0) * s)
	kit:utuh("rok", "petir_pusar", CF(q - V(0, 0.5, 0)) * PUTAR(0.2, t * 8, 0), V(1.5, 1.6, 1.5) * s, 0.9)
	local w = acak(math.floor(t * 10)) * 6.28
	sambung(kit, q, pijak(kit, p + V(cos(w), 0, sin(w)) * 3.3) + V(0, 0.2, 0), 0.28, t, 1)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 1, 0)), V(4, 1.5, 4), 8, 0.5)
end
Habis["petir:mata"] = function(kit, e, p, kini)
	kit:partikel("kilat_petir", p + V(0, 1.5, 0), 1, ATAS, 0.7)
	kit:partikel("percik_petir", p + V(0, 1, 0), 9, ATAS, 0.8)
	return true
end
Gambar["G.kembali"] = function(kit, e, umur, m, t)
	local ke = e.ke or e.letak
	if e:sekali("lesat") then
		e.sisa:tambah("kilat", kit.kini, { h = { e.asal, ke }, tebal = 1.6, umur = 0.5 })
		for _, q in { e.asal, ke } do
			kit:partikel("kilat_petir", q, 1, ATAS, 1)
			kit:partikel("percik_petir", q, 14, ATAS, 1)
			kit:partikel("gelombang_petir", pijak(kit, q) + V(0, 0.4, 0), 1, ATAS, 0.6)
		end
		kit:bunyi("petir", ke, 0.9)
	end
	local badan = if e.badan then e.badan.Position else e.letak
	kit:utuh("bola", "arus", CF(badan) * PUTAR(t * 5, t * 7, 0), V(1.5, 1.5, 1.5))
	kit:utuh("rok", "petir_pusar", CFrame.lookAt(badan, badan + e.arah) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 20, 0), V(1.9, 7, 1.9))
end
Habis["G.kembali"] = ya

-- ---------- Gali ----------
Gambar["tanah:mata"] = function(kit, e, umur, m, t)
	local badan = if e.badan then e.badan.Position else e.letak
	local p = pijak(kit, badan)
	local f = hadap(p, e.arah)
	if e:sekali("masuk") then
		hantam(kit, e, p + V(0, 0.6, 0), "tanah", 5, 0.9)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 0.8, 0), r = 4, n = 9 })
	end
	-- gundukan yang berjalan: bongkah terungkit di kiri kanan punggungnya
	for i = 1, 9 do
		local z = (i % 3 - 1) * 1.5 + 0.8
		local x = (math.floor((i - 1) / 3) - 1) * 1.35
		local gerak = 0.5 + 0.5 * sin(t * 21 + i * 2.1)
		local b = (1.15 - 0.22 * math.abs(x)) * (0.85 + 0.3 * acak(i))
		kit:utuh("batu", if i % 2 == 0 then "batu" else "batu_tua", CF(pijak(kit, (f * CF(x, 0, z)).Position) + V(0, 0.15 + 0.55 * gerak * (1.3 - math.abs(x) * 0.5), 0)) * f.Rotation * PUTAR(0.5 * gerak, i, x * 0.4), V(b, b * 0.8, b))
	end
	for sisi = -1, 1, 2 do
		kit:utuh("lempeng", "batu_tua", f * CF(sisi * 2.3, 0.4, -0.6) * PUTAR(-0.5, sisi * 0.5, -sisi * 0.8), V(1.0, 0.75, 1.0))
	end
	kit:sembur(e.id .. "debu", "debu_tanah", f * CF(0, 0.8, 1.5), V(4, 0.4, 3), 34, 0.8)
	kit:sembur(e.id .. "kerikil", "kerikil", f * CF(0, 0.8, -1), V(3, 0.4, 2), 44, 0.9)
	if e:tiap("jejak", kit.kini, 0.11) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = 3.6, rupa = "rengkah", umur = 2.4, lanjut = true })
		kit:getar(0.1, p)
	end
end
Habis["tanah:mata"] = function(kit, e, p, kini)
	local q = pijak(kit, if e.badan then e.badan.Position else p)
	hantam(kit, e, q + V(0, 1, 0), "tanah", e.angka.ledak * 1.1, 1.5)
	e.sisa:tambah("tanah", kini, { p = q + V(0, 1, 0), r = e.angka.ledak, n = 14 })
	kit:partikel("debu_tanah", q + V(0, 2, 0), 9, ATAS, 1.4)
	return true
end

-- ================== Bidikan: menandai ==================
local function ekor(kit, e, f: CFrame, a: string, b: string)
	local k = f * PUTAR(pi / 2, 0, 0)
	kit:sembur(e.id .. "a", a, k, V(0.8, 0.3, 0.8), 26, 0.8)
	kit:sembur(e.id .. "b", b, k, V(1.2, 0.3, 1.2), 18, 0.9)
end
local function tempel(elemen: string)
	return function(kit, e, p, kini)
		hantam(kit, e, p, elemen, 3.4, 0.6)
		e.sisa:tambah("cincin", kini, { p = p, r = 4.5, arah = e.arah, rupa = Hiasan.CORAK[elemen].pusar })
		return true
	end
end
-- ---------- Cap Api: cap bundar yang terbang tegak ----------
Gambar["api:bidik"] = function(kit, e, umur, m, t)
	local p, s = e.letak, kenyal(umur / 0.12)
	local f = CFrame.lookAt(p, p + e.arah)
	for i = 0, 2 do
		kit:utuh("alas", "lingkar_api", f * CF(0, 0, i * 0.9) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * (6 - 4 * i), 0), V(1.9 - 0.45 * i, 4, 1.9 - 0.45 * i) * s)
	end
	kit:utuh("bola", "api_bola", f * PUTAR(t * 5, 0, 0), V(0.65, 0.65, 0.65) * s)
	for i = 1, 4 do
		local w = i * 1.571 + t * 9
		lidahKe(kit, (f * CF(cos(w) * 1.5, sin(w) * 1.5, 0.3)).Position, -e.arah, 2.4, t, i)
	end
	ekor(kit, e, f, "bara", "percik")
end
Habis["api:bidik"] = tempel("api")
-- ---------- Bisik Angin: benang yang melilit udara ----------
Gambar["angin:bidik"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	local jauh = math.min(13, (p - e.asal).Magnitude)
	kit:utuh("heliks", "angin_tebas", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(0.75, jauh / 5.3, 0.75))
	kit:utuh("heliks", "angin_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, -t * 9, 0), V(1.25, jauh / 6.4, 1.25), 0.8)
	kit:utuh("piring", "angin_piring", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 14, 0), V(1.0, 1.6, 1.0))
	ekor(kit, e, f, "gores", "gores")
end
Habis["angin:bidik"] = tempel("angin")
-- ---------- Kunci Es: gembok ----------
Gambar["es:bidik"] = function(kit, e, umur, m, t)
	local p, s = e.letak, kenyal(umur / 0.12)
	local f = CFrame.lookAt(p, p + e.arah) * PUTAR(0, 0, 0.3 * sin(t * 9))
	kit:utuh("bongkah", "es", f * CF(0, -0.35, 0), V(0.95, 0.75, 0.42) * s)
	kit:utuh("gelang", "es_terang", f * CF(0, 0.55, 0) * PUTAR(pi / 2, 0, 0), V(0.62, 0.8, 0.8) * s)
	kit:utuh("alas", "lingkar_es", f * CF(0, -0.3, -0.5) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 4, 0), V(1.5, 3, 1.5) * s)
	for i = 1, 3 do
		local w = i * 2.09 + t * 7
		kit:utuh("serpih", "es_terang", f * CF(cos(w) * 1.5, sin(w) * 1.5, 0.8 * i) * PUTAR(w, t * 4, 0), V(0.6, 0.9, 0.6))
	end
	ekor(kit, e, f, "keping", "kabut")
end
Habis["es:bidik"] = tempel("es")
-- ---------- Tanda Petir: bola kecil berderak ----------
Gambar["petir:bidik"] = function(kit, e, umur, m, t)
	local p, s = e.letak, kenyal(umur / 0.1)
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("bola", "arus", f * PUTAR(t * 6, t * 8, 0), V(0.85, 0.85, 0.85) * s)
	for i = 1, 3 do
		local w = i * 2.094 + t * 11
		local q = f * CF(cos(w) * 1.8, sin(w) * 1.8, 0.2)
		kit:utuh("bola", "arus", q, V(0.32, 0.32, 0.32) * s)
		sambung(kit, p, q.Position, 0.25, t, i)
	end
	kit:utuh("rok", "petir_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 16, 0), V(1.3, 5, 1.3), 0.85)
	ekor(kit, e, f, "percik_petir", "sengat")
end
Habis["petir:bidik"] = tempel("petir")
-- ---------- Beban Batu: sepasang gelang yang berguling ----------
Gambar["tanah:bidik"] = function(kit, e, umur, m, t)
	local p, s = e.letak, kenyal(umur / 0.12)
	local f = CFrame.lookAt(p, p + e.arah)
	for sisi = -1, 1, 2 do
		local q = f * PUTAR(0, 0, t * 5) * CF(sisi * 1.0, 0, 0)
		kit:utuh("gelang", if sisi > 0 then "batu" else "batu_tua", q * PUTAR(t * 9, 0, pi / 2), V(1.05, 1.9, 1.05) * s)
	end
	rantai(kit, (f * PUTAR(0, 0, t * 5) * CF(-1, 0, 0)).Position, (f * PUTAR(0, 0, t * 5) * CF(1, 0, 0)).Position, "besi_hitam", 0.5, 0, 0)
	kit:utuh("rok", "tanah_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 10, 0), V(1.7, 5, 1.7), 0.7)
	ekor(kit, e, f, "debu_tanah", "pasir")
end
Habis["tanah:bidik"] = tempel("tanah")
Gambar["G.cap"] = function(kit, e, umur, m, t)
	local p = pijak(kit, e.letak)
	local r = e.angka.r
	if umur < e.angka.tunda then
		alas(kit, "lingkar_api", p, r * (1 - umur * 6), t * 9, 1, 0.3)
	elseif e:sekali("letup") then
		e.sisa:pecah(kit, kit.kini, p + V(0, 2.5, 0), { "api" }, r)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = r * 0.7, elemen = { "api" }, n = 8 })
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 3, 0), r = r * 1.2, arah = ATAS, rupa = "api_pusar" })
	end
	alas(kit, "lingkar_api", p, r * 1.1, t * 5, 1 - umur / e.angka.lama, 0.35)
end
Habis["G.cap"] = ya

return { Gambar = Gambar, Habis = Habis }

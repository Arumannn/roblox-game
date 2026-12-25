--!strict
-- Gambar skill bab 4 bagian kedua: penjaga (gerbang), hantaman dari langit (gada), dan gelang berlapis (lingkaran ganda).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam, isyarat = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam, Alat.isyarat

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
local function tubuh(kit, e): (CFrame, Vector3)
	local b = if e.badan then e.badan else hadap(e.letak, e.arah)
	return hadap(b.Position, b.LookVector), pijak(kit, b.Position)
end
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
-- Arah muka yang berputar halus. Penjaga dibelokkan server beberapa kali per detik, jadi mukanya menyusul pelan.
local function muka(kit, e): Vector3
	local d = V(e.arah.X, 0, e.arah.Z)
	local ke = if d.Magnitude > 1e-6 then d.Unit else V(0, 0, -1)
	local lalu = e.mukaLalu
	if lalu then
		local a = 1 - math.exp(-math.max(0, kit.kini - e.mukaWaktu) * 9)
		local c = lalu:Lerp(ke, a)
		ke = if c.Magnitude > 0.05 then c.Unit else ke
	end
	e.mukaLalu, e.mukaWaktu = ke, kit.kini
	return ke
end
-- langkah kaki dihitung dari jarak yang sungguh ditempuh, jadi telapaknya tidak meluncur
local function langkah(e, p: Vector3): number
	e.tempuh = (e.tempuh or 0) + (if e.pLalu then math.min(3, V(p.X - e.pLalu.X, 0, p.Z - e.pLalu.Z).Magnitude) else 0)
	e.pLalu = p
	return e.tempuh
end

-- ================== Gerbang: penjaga ==================
-- ---------- Serigala Bara: badan lava bersurai api, berlari lalu menerkam ----------
Gambar["api:gerbang"] = function(kit, e, umur, m, t)
	local p = pijak(kit, e.letak)
	local d = muka(kit, e)
	local jalan = langkah(e, p)
	local k = e.ketukan[1]
	local v = if k then math.clamp((kit.kini - k.t) / 0.7, 0, 1) else 0
	local lahir = rampas(umur / 0.35)
	local fase = jalan * 0.62
	-- menderap: punggung naik turun, dan saat menggigit badannya terangkat ke depan
	local loncat = math.abs(sin(fase)) * 0.55 + (if k then 1.9 * sin(pi * math.min(1, v * 1.25)) else 0)
	local angguk = 0.10 * cos(fase * 2) + (if k then 0.55 * cos(pi * math.min(1, v * 1.25)) else 0)
	local S = 2.15 * (0.4 + 0.6 * lahir)
	local f = CFrame.lookAt(p, p + d)
	local g = f * CF(0, (1.62 + loncat) * S, 0) * PUTAR(angguk, 0, 0.05 * sin(fase))
	if e:sekali("lahir") then
		hantam(kit, e, p + V(0, 1, 0), "api", 6, 1.1)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 0.8, 0), r = 9, arah = ATAS, rupa = "api_pusar" })
	end
	kit:utuh("serigala", "lava_batu", g, V(S * 1.12, S, S))
	for i = 1, 4 do
		local depan = i <= 2
		local sisi = if i % 2 == 0 then 1 else -1
		-- derap: dua kaki depan hampir bersamaan, dua kaki belakang menyusul
		local w = fase * 2 + (if depan then 0 else 2.5) + sisi * 0.35
		local ayun = if k then (if depan then -1.1 * sin(pi * v) else 0.6 * sin(pi * v)) else 0.85 * sin(w)
		kit:utuh("kakihewan", "lava_batu", g * CF(sisi * 0.33 * S, -0.12 * S, (if depan then -0.72 else 0.92) * S) * PUTAR(ayun, 0, 0), V(S * 1.15, S * (1 - 0.13 * math.max(0, cos(w))), S))
	end
	-- mata dan mulut menyala
	for sisi = -1, 1, 2 do
		kit:utuh("bola", "putih", g * CF(sisi * 0.25 * S, 1.10 * S, -2.08 * S), V(0.09, 0.07, 0.11) * S)
		kit:utuh("lidah", "api_inti", g * CF(sisi * 0.27 * S, 1.10 * S, -2.0 * S) * PUTAR(1.25, 0, sisi * 0.35), V(0.32, 0.36, 0.32) * S)
	end
	lidahKe(kit, (g * CF(0, 0.74 * S, -2.3 * S)).Position, d + V(0, 0.15, 0), 1.0 * S * (if k then 1.9 else 1), t, 3, "api_inti")
	-- surai, punggung, dan ekor dari api yang tertiup ke belakang
	local belakang = -d
	for i = 1, 7 do
		local u = i / 7
		local q = (g * CF(0.16 * sin(i * 2.1), (1.42 - 0.95 * u) * S, (-1.75 + 2.75 * u) * S)).Position
		lidahKe(kit, q, belakang * 1.3 + V(0.12 * sin(t * 9 + i), 0.42 + 0.12 * sin(t * 13 + i * 2), 0), (1.75 - 0.6 * u) * S * lahir, t, i, if i % 3 == 1 then "api_inti" else nil)
	end
	for i = 1, 3 do
		lidahKe(kit, (g * CF(0, 0.12 * S, (1.5 + 0.55 * i) * S)).Position, belakang + V(0.35 * sin(t * 7), 0.35, 0.35 * cos(t * 6)), (2.7 - 0.5 * i) * S, t, i + 10)
	end
	for sisi = -1, 1, 2 do
		lidahKe(kit, (g * CF(sisi * 0.42 * S, 0.45 * S, -0.85 * S)).Position, belakang + (g.RightVector * sisi) * 0.35 + V(0, 0.2, 0), 1.15 * S, t, sisi + 20)
	end
	kit:sembur(e.id .. "bara", "bara", g * CF(0, 0.6, 1), V(2, 1.5, 4), 46, 1.1)
	kit:sembur(e.id .. "asap", "asap", g * CF(0, 1.5, 3), V(1.4, 1, 1), 9, 0.8)
	alas(kit, "cahaya_api", p, 5, 0, 0.9, 0.25)
	if e:tiap("jejak", kit.kini, 0.16) then
		e.sisa:tambah("bekas", kit.kini, { p = p, r = 1.9, rupa = "gosong", umur = 1.8 })
	end
	if baru(e, k) then
		hantam(kit, e, p + d * 2.4 + V(0, 2, 0), "api", 4, 0.9)
	end
	if k then
		isyarat(kit, p, e.hasil.angka.buruan.ledak, "api", v, t)
	end
end
Habis["api:gerbang"] = function(kit, e, p, kini)
	local r = e.hasil.angka.buruan.ledak
	local q = pijak(kit, p)
	hantam(kit, e, q + V(0, 2, 0), "api", r * 1.5, 1.7)
	e.sisa:pecah(kit, kini, q + V(0, 2.4, 0), { "api" }, r * 1.3)
	e.sisa:tambah("mahkota", kini, { p = q, r = r, elemen = { "api" }, n = 9 })
	e.sisa:tambah("tanah", kini, { p = q + V(0, 2, 0), r = r, rupa = "lava_batu", n = 14 })
	return true
end

-- ---------- Elang Angin: terbang berkeliling, lalu melipat sayap dan menukik ----------
-- k = 1 sayap terentang, 0 terlipat; kepak = sudut naik turun
local function elang(kit, g: CFrame, s: number, k: number, kepak: number, pudar: number)
	kit:utuh("elang", "angin_padat", g, V(s, s, s), pudar)
	for sisi = -1, 1, 2 do
		-- sayap kirinya sayap kanan yang dibalik rebah, supaya tepi depannya tetap di depan
		local pangkal = g * CF(sisi * 0.22 * s, 0.14 * s, -0.25 * s) * PUTAR(0, -sisi * 1.15 * (1 - k), sisi * kepak)
		if sisi < 0 then
			pangkal *= PUTAR(0, 0, pi)
		end
		kit:utuh("sayap", "angin_padat", pangkal, V(s * (0.75 + 0.25 * k), s, s), pudar)
		kit:utuh("sayap", "angin_dua", pangkal * CF(0.1 * s, if sisi < 0 then -0.12 * s else 0.12 * s, 0.35 * s), V(s * (0.8 + 0.3 * k), s, s * 1.15), pudar * 0.8)
	end
	for sisi = -1, 1, 2 do
		kit:utuh("bola", "putih", g * CF(sisi * 0.19 * s, 0.27 * s, -1.12 * s), V(0.05, 0.05, 0.07) * s, pudar)
	end
end
Gambar["angin:gerbang"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local k = e.ketukan[#e.ketukan]
	local tukik = a.elang[3]
	local v = if k then (kit.kini - k.t) / tukik else 99
	local tutup = sisa(umur, a.lama, 0.5)
	local s = 1.5 * kenyal(umur / 0.45) * math.max(0.05, tutup)
	-- lingkaran di atas pemiliknya
	local w = t * 1.7 + e.id
	local r = 5.2
	local putar = f.Position + V(cos(w) * r, 6.2 + 0.8 * sin(t * 1.3) - 5 * (1 - rampas(umur / 0.6)), sin(w) * r)
	local arahPutar = V(-sin(w), 0.1 * cos(t * 1.3), cos(w))
	if e:sekali("lahir") then
		kit:partikel("daun", f.Position + V(0, 3, 0), 24, ATAS, 1.4)
		kit:partikel("gelombang_angin", kaki + V(0, 0.5, 0), 1, ATAS, 1.3)
		e.sisa:tambah("angin", kit.kini, { p = f.Position + V(0, 3, 0), r = 6 })
		kit:bunyi("angin", f.Position, 1)
	end
	local g, buka, kepak
	if v < 1.9 then
		if baru(e, k) then
			e.dariTukik = e.elangLalu or putar
			kit:bunyi("angin", k.a, 0.9)
		end
		local target = k.a
		if v < 1 then
			-- naik sedikit, lalu jatuh lurus dengan sayap terlipat
			local u = v ^ 1.8
			local p = e.dariTukik:Lerp(target, u) + V(0, 3.4 * sin(pi * math.min(1, v * 1.25)) * (1 - v), 0)
			g = CFrame.lookAt(p, target + V(0, 0.01, 0.02))
			buka, kepak = 0.25 + 0.75 * (1 - lunak(v * 2.5)), 0.5 * (1 - v)
			for i = 1, 3 do
				kit:utuh("tebas", "angin_dua", g * CF(0, 0, 0.5 + 1.1 * i) * PUTAR(0, 0, i * 1.05 + t * 9), V(1.6 + 0.4 * i, 8, 2.4), v)
			end
			kit:utuh("corong", "angin_dua", g * PUTAR(-pi / 2, 0, 0) * CF(0, -1.5, 0) * PUTAR(0, t * 18, 0), V(1.6, 2.1, 1.6), v)
			alas(kit, "lingkar_angin", pijak(kit, target), 4.5 * (1.6 - 0.6 * v), t * 5, 1, 0.3)
		else
			local u = (v - 1) / 0.9
			if k.sudah == nil then
				k.sudah = true
				hantam(kit, e, target, "angin", 5, 1)
				e.sisa:tambah("angin", kit.kini, { p = target, r = 5 })
				for sisi = -1, 1 do
					e.sisa:tambah("cincin", kit.kini, { p = target, r = 5, arah = V(sisi, 0.4, 0.3), rupa = "angin_dua" })
				end
				kit:partikel("daun", target, 14, ATAS, 1.3)
			end
			local p = target:Lerp(putar, lunak(u)) + V(0, 2.5 * sin(pi * u), 0)
			g = CFrame.lookAt(p, p + (putar - target).Unit:Lerp(arahPutar, u))
			buka, kepak = 1, 0.75 * sin(t * 19)
		end
	else
		g = CFrame.lookAt(putar, putar + arahPutar) * PUTAR(0, 0, 0.42) -- miring ke dalam lingkaran
		buka, kepak = 1, 0.18 + 0.32 * sin(t * 7.5) * (0.6 + 0.4 * sin(t * 0.9))
	end
	e.elangLalu = g.Position
	elang(kit, g, s, buka, kepak, 1)
	-- pita angin di ujung sayap
	e.ujungSayap = e.ujungSayap or {}
	for sisi = -1, 1, 2 do
		local q = (g * CF(sisi * 3.2 * s * buka, sisi * 0 + 3.0 * sin(kepak) * s, 0.4 * s)).Position
		kit:sembur(e.id .. "ujung" .. sisi, "gores", CFrame.lookAt(q, q - g.LookVector) * PUTAR(-pi / 2, 0, 0), V(0.4, 0.3, 0.4), 30, 1.2)
	end
	kit:sembur(e.id .. "daun", "daun", g, V(4, 1, 2), 7, 0.9)
	alas(kit, "lingkar_angin", kaki, 3.4 * tutup, -t * 1.6, 0.9, 0.3)
	-- bayangannya di tanah
	alas(kit, "lingkar_angin", pijak(kit, g.Position), 2.2 * tutup, t * 2, 0.6, 0.28)
	for i = (if k then k.n else 0) + 1, a.elang[1] do
		-- bulu yang tersisa = tukikan yang tersisa
		local x = t * 1.4 + i * 2.094
		kit:utuh("serpih", "angin_padat", f * CF(cos(x) * 1.9, 2.9 + 0.2 * sin(t * 3 + i), sin(x) * 1.9) * PUTAR(0.3, x, 0.4), V(0.5, 0.95, 0.2) * tutup)
	end
end
Habis["angin:gerbang"] = function(kit, e, p, kini)
	local q = e.elangLalu or p
	e.sisa:tambah("angin", kini, { p = q, r = 5 })
	kit:partikel("daun", q, 18, ATAS, 1.3)
	kit:partikel("gores", q, 16, ATAS, 1.4)
	return true
end

-- ---------- Penjaga Es: kesatria es bertombak dan berperisai kristal ----------
Gambar["es:gerbang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local k = e.ketukan[#e.ketukan]
	local v = if k then (kit.kini - k.t) / 0.75 else 99
	if k and v < 1 then
		local ke = V(k.a.X - p.X, 0, k.a.Z - p.Z)
		if ke.Magnitude > 0.5 then
			e.arah = ke.Unit
		end
	end
	local d = muka(kit, e)
	local naik = rampas((umur - 0.1) / 0.45)
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) * 0.05 else 0
	local turun = lunak((umur - a.lama + 0.3) / 0.3)
	-- mengayun ke belakang lalu menghentak ke depan saat menembak
	local condong = if v < 1 then (if v < 0.5 then 0.16 * lunak(v * 2) else 0.16 - 0.34 * sin(pi * (v - 0.5) * 2)) else 0.02 * sin(t * 1.7)
	local S = 1.28
	local g = CFrame.lookAt(p, p + d) * CF(0, -8 * (1 - naik) - 3 * turun, 0) * PUTAR(condong + goyah * sin(t * 80), 0, goyah * sin(t * 71))
	kit:utuh("kesatria", "es_zirah", g, V(S, S, S))
	-- lapis terang di dada, bahu, dan mata
	for sisi = -1, 1, 2 do
		kit:utuh("gugus", "es_terang", g * CF(sisi * 1.25 * S, 4.15 * S, 0.1) * PUTAR(0, sisi, -sisi * 0.5), V(0.62, 0.6, 0.62) * S)
		kit:utuh("bola", "putih", g * CF(sisi * 0.17 * S, 4.92 * S, -0.62 * S), V(0.11, 0.045, 0.06) * S)
	end
	kit:utuh("permata", "es_terang", g * CF(0, 3.5 * S, -0.72 * S), V(0.62, 0.7, 0.4) * S)
	-- mata tombak dan perisai
	kit:utuh("kristal", "es_terang", g * CF(-0.88 * S, 5.7 * S, -1.1 * S) * PUTAR(0, t, 0), V(0.9, 0.62, 0.9) * S)
	for sisi = -1, 1, 2 do
		kit:utuh("kristal", "es", g * CF(-0.88 * S, 5.75 * S, -1.1 * S) * PUTAR(0, 0, sisi * 0.9), V(0.5, 0.36, 0.5) * S)
	end
	local tangan = g * CF(1.10 * S, 3.6 * S, -2.0 * S)
	kit:utuh("permata", "es", tangan, V(1.7, 1.75, 0.4) * S)
	kit:utuh("permata", "es_terang", tangan * CF(0, 0, -0.14), V(1.2, 1.25, 0.5) * S)
	kit:utuh("gelang", "es_terang", tangan * PUTAR(pi / 2, 0, 0), V(0.82, 0.6, 0.86) * S)
	-- es di kakinya
	for i = 1, 6 do
		local w = i * 1.047 + e.id
		local h = (0.6 + 0.4 * acak(i)) * kenyal((umur - 0.03 * i) / 0.3) * (1 - turun)
		kit:utuh("taring", if i % 2 == 0 then "es" else "es_terang", CFrame.lookAt(p + V(cos(w) * 2, -0.2, sin(w) * 2), p + V(cos(w) * 5, -0.2, sin(w) * 5)) * PUTAR(-0.2, 0, 0), V(0.8, h, 0.8))
	end
	alas(kit, "beku", p, 4.6 * naik * (1 - turun), e.id, 1)
	alas(kit, "lingkar_es", p, 4.2 * naik * (1 - turun), t * 0.8, 1, 0.3)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.5, 0)), V(5, 0.3, 5), 9 * naik, 0.7)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 4, 0)), V(4, 6, 4), 6 * naik, 0.7)
	if e:sekali("lahir") then
		hantam(kit, e, p + V(0, 1.5, 0), "es", 6, 1.2)
		e.sisa:tambah("es", kit.kini, { p = p + V(0, 1.5, 0), r = 6, n = 14 })
	end
	if v < 1 then
		-- mengisi di perisainya lalu lepas
		local isi = math.min(1, v / 0.53)
		kit:utuh("rok", "es_pusar", tangan * CF(0, 0, -0.8) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 14, 0), V(2.8 - 1.4 * isi, 2.5, 2.8 - 1.4 * isi), 1 - v * 0.5)
		if isi >= 1 and e:sekali("tembak" .. k.n) then
			kit:partikel("kilat_es", tangan.Position + d * 1.5, 1, ATAS, 1.4)
			kit:partikel("percik_es", tangan.Position, 18, d, 1.3)
			e.sisa:tambah("cincin", kit.kini, { p = tangan.Position + d * 1.5, r = 6, arah = d, rupa = "es_pusar" })
			kit:getar(0.2, p)
		end
	end
	for i = (if k then k.n else 0) + 1, a.tiru[1] do
		local w = t * 1.5 + i * pi
		kit:utuh("kristal", "es_terang", CF(p + V(cos(w) * 2.4, 8.6 + 0.2 * sin(t * 2 + i), sin(w) * 2.4)) * PUTAR(0.2, t * 2, 0), V(0.7, 0.4, 0.7) * naik * (1 - turun))
	end
end
Habis["es:gerbang"] = function(kit, e, p, kini, sebab)
	for i = 0, 2 do
		e.sisa:tambah("es", kini, { p = p + V(0, 1.5 + 2.4 * i, 0), r = 5 + i, n = 12 })
	end
	hantam(kit, e, p + V(0, 4, 0), "es", 5, 1)
	kit:partikel("keping", p + V(0, 4, 0), 22, ATAS, 1.2)
	return true
end

-- ---------- Bola Penjaga: inti kilat dalam sangkar gelang, menyengat yang mendekat ----------
Gambar["petir:gerbang"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.35)
	local s = kenyal(umur / 0.35) * tutup
	local w = t * 2.3
	local k = e.ketukan[#e.ketukan]
	local v = if k then (kit.kini - k.t) / 0.3 else 99
	local pusat = f.Position + V(cos(w) * 2.6, 2.3 + 0.35 * sin(t * 3), sin(w) * 2.6)
	if v < 1 then
		pusat = pusat:Lerp(k.a, 0.22 * sin(pi * v))
	end
	kit:utuh("bola", "arus", CF(pusat) * PUTAR(t * 5, t * 7, 0), V(0.95, 0.95, 0.95) * s * (1 + 0.35 * math.max(0, 1 - v)))
	for i = 1, 3 do
		if i == 2 then
			kit:utuh("gelang", "tembaga", CF(pusat) * PUTAR(i * 1.1 + t * (2 + i), t * (3 - i) + i, 0.6 * i), V(1.35, 0.55, 1.35) * s)
		else
			kit:utuh("rok", "petir_pusar", CF(pusat) * PUTAR(i * 1.1 + t * (2 + i), t * (3 - i) + i, 0.6 * i), V(1.7 + 0.16 * i, 1.5, 1.7 + 0.16 * i) * s)
		end
	end
	for i = 1, 4 do
		-- empat taji di luar sangkarnya
		local g = CF(pusat) * PUTAR(t * 1.7, i * pi / 2 + t * 1.2, 0)
		kit:utuh("kristal", "tembaga", g * CF(0, 0, -1.65 * s) * PUTAR(-pi / 2, 0, 0), V(0.55, 0.34, 0.55) * s)
		if acak(math.floor(t * 14) + i * 3) > 0.4 then
			sambung(kit, pusat, (g * CF(0, 0, -2.6)).Position, 0.35, t, i, s)
		end
	end
	kit:utuh("rok", "petir_pusar2", CF(pusat) * PUTAR(0.4, t * 9, 0), V(2.1, 1.8, 2.1) * s, 0.8)
	sambung(kit, pusat, f.Position + V(0, 1, 0), 0.25, t, 9, tutup)
	if v < 1 then
		sambung(kit, pusat, k.a, 1.3, t, k.n, 1 - v)
		sambung(kit, pusat, k.a, 0.8, t, k.n + 9, 1 - v, "kilat_ungu")
	end
	if baru(e, k) then
		hantam(kit, e, k.a, "petir", 3.4, 0.6)
		e.sisa:tambah("petir", kit.kini, { p = k.a, r = 3 })
	end
	alas(kit, "lingkar_petir", kaki, a.sengat.jari * 0.92 * s, t * 0.7, 0.75, 0.3)
	alas(kit, "lingkar_petir", kaki, 3.2 * s, -t * 2, 0.9, 0.34)
	kit:sembur(e.id .. "sengat", "sengat", CF(pusat), V(2, 2, 2), 14 * s, 0.7)
	-- sisa sengatan: kunang kecil
	for i = (if k then k.n else 0) + 1, a.sengat.kali do
		local x = -t * 3 + i * 1.047
		kit:utuh("permata", "retak_petir", CF(pusat + V(cos(x) * 2.2, 0.3 * sin(t * 4 + i), sin(x) * 2.2)), V(0.26, 0.26, 0.26) * s)
	end
end
Habis["petir:gerbang"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position + V(0, 2.4, 0)
	hantam(kit, e, q, "petir", 4, 0.7)
	e.sisa:tambah("petir", kini, { p = q, r = 5 })
	return true
end

-- ---------- Golem: bangun dari tanah, berjalan berat, menghentakkan dua kepalan ----------
Gambar["tanah:gerbang"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local d = muka(kit, e)
	local jalan = langkah(e, p)
	local k = e.ketukan[#e.ketukan]
	local v = if k then (kit.kini - k.t) / 0.95 else 99
	local naik = rampas((umur - 0.1) / 0.55)
	local turun = lunak((umur - a.lama + 0.4) / 0.4)
	local fase = jalan * 0.75
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) * 0.04 else 0
	local S = 1.55
	-- angkat kedua tangan sampai 0,47 bagian, lalu banting
	local angkat = if v < 1 then (if v < 0.36 then lunak(v / 0.36) elseif v < 0.47 then 1 - ((v - 0.36) / 0.11) ^ 2 * 1.5 elseif v < 0.7 then -0.5 else -0.5 * (1 - lunak((v - 0.7) / 0.3))) else 0
	local f = CFrame.lookAt(p, p + d) * CF(0, -9 * (1 - naik) - 5 * turun, 0)
	local g = f * CF(0.16 * sin(fase) * S, (3.55 + 0.12 * math.abs(cos(fase)) - 0.35 * math.max(0, -angkat)) * S, 0) * PUTAR(0.22 * angkat - 0.08 + goyah * sin(t * 80), 0.06 * sin(fase), 0.06 * sin(fase))
	kit:utuh("golem", "batu", g, V(S, S, S))
	for sisi = -1, 1, 2 do
		local ayun = if v < 1 then 2.7 * math.max(0, angkat) - 0.9 * math.min(0, angkat) * 1.6 else 0.42 * sin(fase + (if sisi > 0 then 0 else pi)) + 0.12
		-- lengannya menggantung lebar, jauh dari badan, dan kepalannya besar: dari belakang pun terbaca sebagai raksasa
		local bahu = g * CF(sisi * 1.98 * S, 0.62 * S, 0) * PUTAR(ayun, 0, sisi * (0.44 - 0.36 * math.abs(angkat)))
		kit:utuh("lengan", "batu", bahu, V(S * 1.24, S * 1.04, S * 1.24))
		kit:utuh("gelang", "emas", bahu * CF(0, -1.36 * S, 0), V(0.70, 0.8, 0.68) * S)
		kit:utuh("bongkah", "batu_tua", g * CF(sisi * 1.86 * S, 0.94 * S, 0.04 * S) * PUTAR(0, sisi, sisi * 0.3), V(0.74, 0.52, 0.74) * S)
		-- lumut di pundak dan punggung kepalan
		kit:utuh("batu", "daun", g * CF(sisi * 1.86 * S, 1.34 * S, 0.06 * S) * PUTAR(0, sisi * 2, sisi * 0.3), V(0.66, 0.22, 0.64) * S)
		-- kaki: lengan yang dipendekkan, kepalannya jadi telapak
		local kaki = sin(fase + (if sisi > 0 then pi else 0))
		kit:utuh("lengan", "batu_tua", f * CF(sisi * 0.72 * S, (2.55 + 0.25 * math.max(0, cos(fase + (if sisi > 0 then pi else 0)))) * S, 0.1) * PUTAR(0.38 * kaki, 0, 0), V(S * 0.98, S * 0.83, S * 0.98))
	end
	-- mata, inti dada, dan retakan menyala
	local nyala = 0.75 + 0.25 * sin(t * 3)
	for sisi = -1, 1, 2 do
		kit:utuh("bola", "emas", g * CF(sisi * 0.24 * S, 1.56 * S, -1.12 * S), V(0.17, 0.10, 0.09) * S)
	end
	kit:utuh("permata", "emas", g * CF(0, 0.12 * S, -0.92 * S), V(0.7, 0.8, 0.36) * S)
	kit:utuh("retak", "retak_tanah", g * CF(0, 0.05 * S, -0.82 * S) * PUTAR(pi / 2, 0, 0.5), V(0.95, 1.6, 0.9) * S, nyala)
	kit:utuh("retak", "retak_tanah", g * CF(0, 0.4 * S, 1.12 * S) * PUTAR(-pi / 2, 0, 1.5), V(0.9, 1.6, 0.8) * S, nyala)
	-- lumut dan batu kecil melayang di bahu
	for i = 1, 4 do
		local w = t * 1.1 + i * pi / 2
		local b = 0.32 + 0.14 * acak(i)
		kit:utuh("batu", "batu_tua", g * CF(cos(w) * 3.4 * S * 0.8, (1.2 + 0.25 * sin(t * 2 + i)) * S, sin(w) * 2.2 * S * 0.8) * PUTAR(t + i, t * 1.3, 0), V(b, b, b))
	end
	if e:sekali("bangun") then
		hantam(kit, e, p + V(0, 1, 0), "tanah", 8, 1.4)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = 7, n = 16 })
	end
	local tapak = math.floor(fase / pi)
	if tapak ~= (e.tapak or 0) and naik >= 1 then
		e.tapak = tapak
		local q = pijak(kit, p + (f.RightVector * (if tapak % 2 == 0 then 1 else -1)) * 1.1 + d * 0.8)
		kit:partikel("debu_tanah", q + V(0, 0.4, 0), 4, ATAS, 0.9)
		kit:partikel("kerikil", q + V(0, 0.4, 0), 6, ATAS, 0.8)
		e.sisa:tambah("bekas", kit.kini, { p = q, r = 2.2, rupa = "rengkah", umur = 2.4 })
		kit:getar(0.16, q)
		kit:bunyi("tanah", q, 0.4)
	end
	alas(kit, "rengkah", p, 5 * naik * (1 - turun), e.id, 1)
	alas(kit, "lingkar_tanah", p, 4.4 * naik * (1 - turun), t * 0.5, 0.9, 0.3)
	kit:sembur(e.id .. "pasir", "pasir", g * PUTAR(pi, 0, 0), V(4, 1, 3), 14 * naik, 0.7)
	if v < 0.47 then
		isyarat(kit, pijak(kit, k.a), a.golem.r, "tanah", v / 0.47, t)
	elseif k and k.hentak == nil and v < 1 then
		k.hentak = true
		local q = pijak(kit, k.a)
		hantam(kit, e, q + V(0, 1, 0), "tanah", a.golem.r * 1.3, 1.5)
		e.sisa:tambah("tanah", kit.kini, { p = q + V(0, 1, 0), r = a.golem.r, n = 16 })
		e.sisa:tambah("bekas", kit.kini, { p = q, r = a.golem.r, rupa = "rengkah", retak = "retak_tanah" })
		e.sisa:tambah("cincin", kit.kini, { p = q + V(0, 0.8, 0), r = a.golem.r * 1.4, arah = ATAS, rupa = "tanah_pusar" })
	end
end
Habis["tanah:gerbang"] = function(kit, e, p, kini)
	for i = 0, 2 do
		e.sisa:tambah("tanah", kini, { p = p + V(0, 1.5 + 2.6 * i, 0), r = 5, n = 11 })
	end
	Alat.roboh(kit, e, kini, p, 5, 8)
	kit:partikel("debu_tanah", p + V(0, 4, 0), 12, ATAS, 1.5)
	return true
end

-- ================== Gada: hantaman dari langit ==================
-- ---------- Palu Matahari: palu berkepala matahari menggantung, makin lama makin besar, lalu diayun ----------
Gambar["api:permata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local k = e.ketukan[1]
	if k and not e.jatuhDari then
		e.jatuhDari = umur
	end
	local mulai = if e.jatuhDari then e.jatuhDari else a.tunda - 0.25
	local jatuh = math.clamp((umur - mulai) / 0.25, 0, 1)
	local isi = math.clamp(math.min(umur, mulai) / (a.tunda - 0.25), 0, 1)
	if not e.darat then
		local s = (1.5 + 1.5 * isi) * kenyal(umur / 0.4)
		isyarat(kit, p, a.r, "api", isi, t)
		-- diayun dari belakang atas; poros di ujung gagang
		local arah = hadap(p, e.arah)
		local sudut = (0.45 + 0.3 * isi) * (1 - jatuh ^ 2)
		local poros = arah * CF(0, 1 + 5 * (1 - jatuh), 13)
		local g = poros * PUTAR(sudut, 0, 0)
		local kepala = g * CF(0, 0, -13)
		-- gagang dari emas menyala dengan lilitan api
		for i = 0, 5 do
			local q = g * CF(0, 0, -13 + 2.4 * i + s)
			kit:utuh("bongkah", "besi_hitam", q * PUTAR(0, 0, t * 0.5), V(0.42, 0.42, 1.36))
			kit:utuh("gelang", "tembaga", q * PUTAR(pi / 2, 0, 0), V(0.55, 1, 0.55))
		end
		-- kepala: matahari di antara dua mahkota logam
		kit:utuh("bola", "fajar", kepala * PUTAR(t * 0.8, t * 1.1, 0), V(s, s, s))
		kit:utuh("bola", "fajar_tepi", kepala * PUTAR(-t, t * 0.6, 0), V(s, s, s) * 1.12, 0.5)
		for sisi = -1, 1, 2 do
			kit:utuh("gelang", "besi_hitam", kepala * CF(0, sisi * s * 0.72, 0), V(s * 0.82, s * 1.2, s * 0.82))
			kit:utuh("gelang", "tembaga", kepala * CF(0, sisi * s * 0.98, 0), V(s * 0.55, s * 0.9, s * 0.55))
		end
		for i = 1, 10 do
			-- lidah korona
			local w = i * 0.628 + t * 0.9
			local x = kepala * PUTAR(0, w, 0) * PUTAR(0.5 * sin(i * 2 + t), 0, 0)
			lidahKe(kit, (x * CF(0, 0, -s * 0.9)).Position, x.LookVector + V(0, 0.35, 0), (3.2 + 2.2 * isi) * (0.8 + 0.4 * acak(i)), t, i, if i % 3 == 0 then "api_inti" else nil)
		end
		kit:utuh("rok", "api_pusar_inti", kepala * PUTAR(0.3, t * 3, 0), V(s * 1.7, s * 1.5, s * 1.7), 0.85)
		kit:sembur(e.id .. "bara", "bara", kepala, V(s * 2, s * 2, s * 2), 40 + 50 * isi, 1.2)
		kit:sembur(e.id .. "serap", "serap", kepala, V(9, 9, 9), 40 * isi, 1.3)
		kit:cahaya(kepala.Position, Hiasan.CORAK.api.cahaya, 2 + 5 * isi, 46)
		if jatuh > 0 then
			for i = 1, 3 do
				kit:utuh("tebas", "api_tebas", poros * PUTAR(sudut + 0.18 * i, 0, 0) * CF(0, 0, -11) * PUTAR(0, 0, pi / 2), V(3, 18, 5), 1 - 0.25 * i)
			end
		end
		return
	end
	local v = kit.kini - e.darat
	if e:sekali("hantam") then
		hantam(kit, e, p + V(0, 1.5, 0), "api", a.r * 1.7, 2.2)
		e.sisa:pecah(kit, kit.kini, p + V(0, 3, 0), { "api" }, a.r * 1.5)
		e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1.5, 0), r = a.r * 1.2, rupa = "lava", n = 18 })
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = a.r, elemen = { "api" }, n = 12 })
		e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r * 1.3, rupa = "gosong", retak = "retak_api" })
		for i = 1, 3 do
			e.sisa:tambah("cincin", kit.kini + 0.07 * i, { p = p + V(0, 0.8, 0), r = a.r * (0.7 + 0.45 * i), arah = ATAS, rupa = if i == 2 then "api_pusar_inti" else "api_pusar" })
		end
	end
	-- matahari pecah: berkas cahaya memancar ke segala arah
	local u = v / 0.8
	if u < 1 then
		local h = rampas(u * 3)
		for i = 1, 12 do
			local w = i * 0.5236 + e.id
			local d = V(cos(w), 0.25 + 0.6 * acak(i), sin(w))
			kit:utuh("lidah", "fajar_tepi", CFrame.lookAt(p + V(0, 1, 0), p + V(0, 1, 0) + d) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, i, 0), V(1.7 * (1 - u), (3 + 3.4 * acak(i + 4)) * h, 1.7 * (1 - u)), 1 - u)
		end
		kit:utuh("bola", "fajar", CF(p + V(0, 1.5, 0)), V(4, 3, 4) * (1 - u) * h)
	end
	alas(kit, "cahaya_api", p, a.r * 1.8, 0, 1 - lunak(u), 0.25)
end
Habis["api:permata"] = ya

-- ---------- Kapak Langit: bilah angin raksasa jatuh memanjang dari langit ----------
Gambar["angin:permata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local jauh = a.persegi[1]
	local f = hadap(pijak(kit, e.asal), e.arah)
	local u = umur / a.tunda
	local v = umur - a.tunda
	-- garis tanda di tanah
	if u < 1 then
		for i = 1, 8 do
			local q = (f * CF(0, 0, -(i - 0.5) * jauh / 8)).Position
			alas(kit, "lingkar_angin", q, a.persegi[2] * (1.9 - 0.9 * u), t * 4 * (i % 2 * 2 - 1), 1, 0.3)
		end
		kit:sembur(e.id .. "sedot", "gores", f * CF(0, 3, -jauh / 2), V(9, 6, jauh), 60, 1.3)
	end
	local jatuh = math.clamp((u - 0.45) / 0.55, 0, 1) ^ 2.4
	local pudar = math.min(1, u * 3) * (1 - lunak((v - 0.12) / 0.45))
	if pudar > 0.02 then
		-- satu mata kapak raksasa sepanjang jalurnya: perutnya ke bawah, kedua ujungnya melengkung naik
		local tinggi = 13 * (1 - jatuh)
		local muncul = rampas(u / 0.5)
		local g = f * CF(0, tinggi + 14, -jauh * 0.46) * PUTAR(0, pi / 2, 0) * PUTAR(-pi / 2, 0, 0)
		kit:utuh("sabit", "angin_dua", g, V(jauh * 0.5, 5, 17) * muncul, pudar)
		kit:utuh("sabit", "angin_padat", g * CF(0, 0, -0.5), V(jauh * 0.49, 7, 10) * muncul, pudar)
		kit:utuh("tebas", "angin_tebas", g * CF(0, 0, -1.2), V(jauh * 0.51, 60, 18) * muncul, pudar)
		for i = 1, 3 do
			kit:utuh("tebas", if i == 2 then "angin_dua" else "angin_tebas", g * CF(0, 0, 3.2 * i - 2) * PUTAR(0, 0, 0.05 * (i - 2)), V(jauh * (0.52 - 0.03 * i), 40, 18) * muncul, pudar * (1.1 - 0.2 * i))
		end
		-- gagangnya: dua untai angin memilin ke langit
		for i = 1, 2 do
			kit:utuh("heliks", if i == 1 then "angin_dua" else "angin_tebas", f * CF(0, tinggi + 14, -jauh * 0.46) * PUTAR(0, t * 9 * (i * 2 - 3), 0), V(2.6, 4, 2.6) * muncul, pudar)
		end
		kit:sembur(e.id .. "daun", "daun", f * CF(0, tinggi + 7, -jauh / 2), V(4, 6, jauh), 40 * pudar, 1.3)
	end
	if v >= 0 then
		if e:sekali("belah") then
			for i = 1, 6 do
				local q = pijak(kit, (f * CF(0, 0, -(i - 0.5) * jauh / 6)).Position)
				hantam(kit, e, q + V(0, 1, 0), "angin", 6, if i == 1 then 1.6 else 0.7)
				e.sisa:tambah("cincin", kit.kini + 0.02 * i, { p = q + V(0, 2.5, 0), r = 9, arah = f.RightVector, rupa = "angin_dua" })
			end
			kit:getar(0.7, f.Position)
		end
		-- dua dinding debu terbelah ke kiri dan kanan
		local w = v / (a.lama - a.tunda)
		if w < 1 then
			for i = 1, 6 do
				local z = -(i - 0.5) * jauh / 6
				for sisi = -1, 1, 2 do
					local g = f * CF(sisi * (1.5 + 8 * rampas(w)), 0, z)
					kit:utuh("lembar", "angin_tirai", CF(pijak(kit, g.Position)) * f.Rotation * PUTAR(0, pi / 2, 0) * PUTAR(sisi * 0.5 * w, 0, 0), V(jauh / 12 * 1.1, 6 * sin(pi * math.min(1, 0.2 + w)), 1), 1 - w)
				end
				alas(kit, "cahaya_angin", (f * CF(0, 0, z)).Position, 6, 0, 1 - w, 0.2)
			end
			kit:sembur(e.id .. "debu", "debu", f * CF(0, 1, -jauh / 2), V(8, 1, jauh), 46 * (1 - w), 1.1)
		end
	end
end
Habis["angin:permata"] = ya

-- ---------- Bongkah Langit: gunung es terbalik jatuh dan tertancap ----------
Gambar["es:permata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	local tutup = lunak((umur - a.lama + 0.4) / 0.4)
	local jatuh = math.clamp((u - 0.25) / 0.75, 0, 1) ^ 2.2
	local y = 44 * (1 - jatuh)
	if u < 1 then
		isyarat(kit, p, a.r, "es", u, t)
		kit:sembur(e.id .. "ekor", "kabut", CF(p + V(0, y + 9, 0)), V(6, 4, 6), 40, 1.4)
		kit:sembur(e.id .. "keping", "keping", CF(p + V(0, y + 6, 0)), V(8, 5, 8), 50, 1.1)
		for i = 1, 3 do
			kit:utuh("rok", "es_pusar", CF(p + V(0, y + 3 + 4 * i, 0)) * PUTAR(0, t * (5 + i), 0), V(5.4 - 0.7 * i, 5, 5.4 - 0.7 * i), jatuh)
		end
	elseif e:sekali("tancap") then
		hantam(kit, e, p + V(0, 1.5, 0), "es", a.r * 1.4, 1.9)
		e.sisa:tambah("es", kit.kini, { p = p + V(0, 2, 0), r = a.r * 1.1, n = 22 })
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = a.r * 0.85, elemen = { "es" }, n = 11 })
		for i = 1, 2 do
			e.sisa:tambah("cincin", kit.kini + 0.08 * i, { p = p + V(0, 0.8, 0), r = a.r * (0.8 + 0.5 * i), arah = ATAS, rupa = "es_pusar" })
		end
	end
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) * 0.03 else 0
	local s = kenyal(umur / 0.35) * (1 - tutup)
	local g = CF(p + V(0, y, 0)) * PUTAR(goyah * sin(t * 80), e.id + 1.5 * (1 - jatuh), 0.06 + goyah * cos(t * 70))
	-- badan gunung: bongkah besar bertumpuk, mahkota kristal di atas, akar runcing di bawah
	kit:utuh("bongkah", "es", g * CF(0, 4.6, 0) * PUTAR(0.08, 0.5, 0.05), V(3.9, 4.4, 3.7) * s)
	kit:utuh("bongkah", "es", g * CF(1.4, 2.8, 1.1) * PUTAR(0.1, 1.2, -0.12), V(2.9, 3.0, 2.7) * s)
	kit:utuh("bongkah", "es_terang", g * CF(-1.7, 3.2, -0.9) * PUTAR(-0.1, 0.2, 0.14), V(2.4, 3.2, 2.6) * s)
	for i = 1, 8 do
		local w = i * 0.785
		local h = 1.0 + 0.9 * acak(i)
		kit:utuh("kristal", if i % 3 == 0 then "es_terang" else "es", g * CF(cos(w) * 2.4, 7.2, sin(w) * 2.4) * PUTAR(sin(w) * 0.4, i, -cos(w) * 0.4), V(2.1, h, 2.1) * s)
		if u < 1 then
			kit:utuh("kristal", "es", g * CF(cos(w) * 1.9, 1.4, sin(w) * 1.9) * PUTAR(pi + sin(w) * 0.2, i, 0), V(2.4, 1.5 + acak(i + 3), 2.4) * s)
		else
			kit:utuh("taring", if i % 2 == 0 then "es_terang" else "es", CFrame.lookAt(p + V(cos(w) * 4, -0.3, sin(w) * 4), p + V(cos(w) * 9, -0.3, sin(w) * 9)) * PUTAR(-0.35, 0, 0), V(1.3, 1.1 + 0.6 * acak(i + 7), 1.3) * kenyal((umur - a.tunda) / 0.2) * (1 - tutup))
		end
	end
	kit:utuh("kristal", "es_terang", g * CF(0, 7.6, 0), V(3.2, 1.9, 3.2) * s)
	if u >= 1 then
		alas(kit, "beku", p, a.r * 1.15 * (1 - tutup), e.id, 1)
		alas(kit, "lingkar_es", p, a.r * (1 - tutup), t * 0.5, 0.8, 0.3)
		kit:sembur(e.id .. "dingin", "kabut", CF(p + V(0, 0.6, 0)), V(14, 0.4, 14), 12, 0.9)
	end
end
Habis["es:permata"] = function(kit, e, p, kini)
	for i = 0, 2 do
		e.sisa:tambah("es", kini, { p = p + V(0, 1.5 + 3 * i, 0), r = 7, n = 14 })
	end
	hantam(kit, e, p + V(0, 3, 0), "es", 7, 1)
	return true
end

-- ---------- Tombak Guntur: tombak petir raksasa dibidikkan dari awan, lalu menghunjam ----------
Gambar["petir:permata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	local v = umur - a.tunda
	local miring = hadap(p, e.arah)
	local atas = (miring * CF(0, 21, 9)).Position
	local arah = (p - atas).Unit
	local pudar = 1 - lunak((v - 0.55) / 0.45)
	-- awan badai berputar di atas
	if v < 0.5 then
		local s = kenyal(umur / 0.4) * (1 - lunak(v / 0.5))
		for i = 1, 6 do
			local w = i * 1.047 + t * 0.8
			kit:utuh("bola", "awan_badai", CF(atas + V(cos(w) * 5, sin(i * 2) * 0.8 + 6, sin(w) * 5)) * PUTAR(0, i, 0), V(4.4, 2.2, 4.4) * math.max(0.02, s))
		end
		kit:utuh("piring", "badai_pusar", CF(atas + V(0, 4.4, 0)) * PUTAR(0, t * 3, 0), V(9, 6, 9) * math.max(0.02, s))
	end
	if u < 1 then
		isyarat(kit, p, a.r, "petir", u, t)
		sambung(kit, atas, p, 0.25 + 0.3 * u, t, 3, 0.7)
	end
	local lempar = math.clamp((u - 0.8) / 0.2, 0, 1) ^ 1.6
	local ujung = if u < 1 then atas:Lerp(p, 0.42 * lunak(u / 0.8) * (1 - lempar) + lempar) else p - arah * -0.8
	if pudar > 0.02 then
		-- batang: arus terang, dua ulir tembaga, mata tombak berlapis
		local g = CFrame.lookAt(ujung, ujung + arah)
		local getar = if v >= 0 then 0.05 * sin(t * 70) * (1 - math.min(1, v * 3)) else 0
		g *= PUTAR(getar, getar * 0.7, 0)
		local s = kenyal(umur / 0.35)
		kit:utuh("tombak", "arus", g * CF(0, 0, 2.4), V(6.4, 6.4, 3.0) * s, pudar)
		for sisi = -1, 1, 2 do
			-- dua sirip emas di pangkal mata tombaknya
			kit:utuh("taring", "emas", g * CF(sisi * 1.0, 0, 4.2) * PUTAR(pi / 2, 0, 0) * PUTAR(0, sisi * pi / 2, -0.35 * sisi), V(0.9, 1.1, 0.7) * s, pudar)
		end
		kit:utuh("pilar", "tembaga", g * CF(0, 0, 5) * PUTAR(pi / 2, 0, 0), V(0.55, 3.4 * s, 0.55), pudar)
		kit:utuh("heliks", "petir_tebas", g * CF(0, 0, 4) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 9, 0), V(1.7, 2.7 * s, 1.7), pudar)
		for i = 1, 5 do
			kit:utuh("gelang", if i % 2 == 0 then "tembaga" else "emas", g * CF(0, 0, 4.5 + 2.6 * i) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 8, 0), V(1.05 - 0.08 * i, 0.9, 1.05 - 0.08 * i) * s, pudar)
		end
		for i = 1, 3 do
			local w = t * 6 + i * 2.094
			local q = (g * CF(cos(w) * 1.6, sin(w) * 1.6, 3)).Position
			local r = (g * CF(cos(w + 2.5) * 1.6, sin(w + 2.5) * 1.6, 17)).Position
			sambung(kit, q, r, 0.8, t, i, pudar, if i == 1 then "kilat_ungu" else nil)
		end
		kit:sembur(e.id .. "sengat", "sengat", g * CF(0, 0, 6), V(3, 3, 12), 26 * pudar, 1)
	end
	if v >= 0 then
		if e:sekali("hunjam") then
			hantam(kit, e, p + V(0, 1.5, 0), "petir", a.r * 1.6, 2)
			for i = 1, 6 do
				local w = i * 1.047 + e.id
				local q = pijak(kit, p + V(cos(w), 0, sin(w)) * a.r * (0.6 + 0.4 * acak(i)))
				e.sisa:tambah("kilat", kit.kini + 0.03 * i, { h = { p + V(0, 5, 0), q }, tebal = 1.2, umur = 0.4 })
			end
			Alat.petirLangit(kit, e, p, 60, 1)
			e.sisa:tambah("petir", kit.kini, { p = p + V(0, 2, 0), r = a.r })
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1, 0), r = a.r, n = 10 })
			for i = 1, 3 do
				e.sisa:tambah("cincin", kit.kini + 0.06 * i, { p = p + V(0, 0.8, 0), r = a.r * (0.6 + 0.5 * i), arah = ATAS, rupa = if i == 2 then "petir_pusar2" else "petir_pusar" })
			end
		end
		alas(kit, "sambar", p, a.r * 1.3 * rampas(v / 0.1), e.id, pudar, 0.2)
		alas(kit, "cahaya_petir", p, a.r * 1.5, 0, pudar, 0.24)
	end
end
Habis["petir:permata"] = ya

-- ---------- Palu Gunung: puncak gunung terbalik jadi kepala palu ----------
Gambar["tanah:permata"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local u = umur / a.tunda
	local v = umur - a.tunda
	local f = hadap(p, e.arah)
	local turun = lunak((v - 0.6) / 0.5)
	if turun < 1 then
		-- bongkahan berkumpul jadi palu di udara, diam sekejap, lalu diayun jatuh
		local kumpul = rampas(u / 0.45)
		local jatuh = math.clamp((u - 0.68) / 0.32, 0, 1) ^ 2.6
		local sudut = 0.6 * lunak(u / 0.6) * (1 - jatuh)
		local g = f * CF(0, 1.5 + 3 * (1 - jatuh) - 4 * turun, 18) * PUTAR(sudut, 0, 0) * CF(0, 0, -18)
		-- kepala: gunung utuh di atas lempeng penghantam, puncaknya bersalju
		local jauh = 1 + 2.4 * (1 - kumpul)
		kit:utuh("panggung", "batu_tua", g * CF(0, 0.2 - 9 * (1 - kumpul), 0) * PUTAR(0, 0.4, 0), V(5.4, 3.6, 5.4))
		for i = 0, 6 do
			local w = i * 1.047 + 0.5
			local r = if i == 0 then 0 else 3.0
			local h = if i == 0 then 3.7 else 1.7 + 0.9 * acak(i + 2)
			local q = g * CF(cos(w) * r * jauh, 2.4 + (if i == 0 then 10 * (1 - kumpul) else 0), sin(w) * r * jauh) * PUTAR(if i == 0 then 0 else sin(w) * 0.13, w + 5 * (1 - kumpul), if i == 0 then 0 else -cos(w) * 0.13)
			kit:utuh("taring", if i % 2 == 0 then "batu" else "batu_tua", q, V(if i == 0 then 4.4 else 3.0, h, if i == 0 then 4.8 else 3.3))
			if i == 0 or i % 2 == 1 then
				-- salju menempel di puncaknya
				kit:utuh("taring", "es_terang", q * CF(0, h * 1.92, 0), V(if i == 0 then 1.75 else 1.2, h * 0.4, if i == 0 then 1.9 else 1.3))
			end
		end
		kit:utuh("retak", "retak_tanah", g * CF(0, 0.1, 0), V(4.6, 3, 4.6) * kumpul)
		for i = 1, 6 do
			-- rune menyala di pinggir lempengnya
			local w = i * 1.047
			kit:utuh("permata", "emas", g * CF(cos(w) * 5.3 * jauh, 1.5, sin(w) * 5.3 * jauh), V(0.9, 1.1, 0.9))
		end
		-- gagang dari ruas batu ke arah pemiliknya
		for i = 1, 5 do
			local x = rampas((u - 0.06 * i) / 0.4)
			kit:utuh("lempeng", if i % 2 == 0 then "batu" else "batu_tua", g * CF(0, 3.2 + 9 * (1 - x), 4 + 2.7 * i) * PUTAR(pi / 2, 0, 0), V(0.95, 1.0, 1.25))
		end
		if u < 1 then
			isyarat(kit, p, a.r, "tanah", u, t)
			kit:sembur(e.id .. "pasir", "pasir", g * CF(0, 1, 0) * PUTAR(pi, 0, 0), V(8, 1, 8), 46, 1.2)
			kit:sembur(e.id .. "kerikil", "kerikil", g * CF(0, 4, 0), V(10, 6, 10), 30, 1.1)
		end
		if jatuh > 0.05 and u < 1 then
			for i = 1, 3 do
				kit:utuh("tebas", "tanah_tebas", g * CF(0, 2 + 3 * i, -3) * PUTAR(pi / 2, 0, 0), V(5.5, 20, 6), jatuh * (1 - 0.25 * i))
			end
		end
	end
	if v >= 0 then
		if e:sekali("hantam") then
			hantam(kit, e, p + V(0, 1.5, 0), "tanah", a.r * 1.4, 2.4)
			e.sisa:tambah("tanah", kit.kini, { p = p + V(0, 1.5, 0), r = a.r * 1.1, n = 22 })
			e.sisa:tambah("bekas", kit.kini, { p = p, r = a.r * 1.25, rupa = "rengkah", retak = "retak_tanah" })
			kit:partikel("debu_tanah", p + V(0, 2, 0), 18, ATAS, 1.9)
			for i = 1, 3 do
				e.sisa:tambah("cincin", kit.kini + 0.07 * i, { p = p + V(0, 0.8, 0), r = a.r * (0.5 + 0.4 * i), arah = ATAS, rupa = if i == 2 then "tanah_pusar2" else "tanah_pusar" })
			end
		end
		-- lempeng tanah terungkit melingkar
		local w = 1 - lunak((v - 0.5) / 0.55)
		for i = 1, 12 do
			local x = i * 0.5236 + e.id
			local d = V(cos(x), 0, sin(x))
			local r = a.r * (0.62 + 0.3 * acak(i))
			local s = kenyal((v - 0.02 * (i % 4)) / 0.18) * w
			if s > 0.05 then
				kit:utuh("lempeng", if i % 3 == 0 then "batu_tua" else "batu", CFrame.lookAt(pijak(kit, p + d * r), pijak(kit, p + d * r) + d) * CF(0, 0.9 * s, 0) * PUTAR(-0.55, 0, 0.2 * (acak(i + 3) - 0.5)), V(1.7, 1.3 + 0.6 * acak(i + 5), 1.2) * s)
			end
		end
	end
end
Habis["tanah:permata"] = ya

-- ================== Lingkaran ganda: area berlapis ==================
-- ---------- Cincin Kobar: pagar lidah api yang menutup ke tengah ----------
Gambar["api:lingkaran2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local g = a.gelang[1]
	local r = Lintas.gelang(g, umur) or (if umur < g[1] then g[2] else g[3])
	local buka = kenyal(umur / 0.3) * (1 - lunak((umur - g[1] - g[4]) / 0.25))
	local n = 22
	for i = 1, n do
		local w = i / n * 6.283 + t * 0.7
		local d = V(cos(w), 0, sin(w))
		local q = pijak(kit, p + d * r)
		-- condong searah putaran dan ke dalam, makin ke tengah makin tinggi
		local s = (4.4 + 2.6 * (1 - r / g[2]) + 1.1 * acak(i)) * buka
		lidahKe(kit, q - V(0, 0.2, 0), V(-d.Z * 0.5 - d.X * 0.35, 1, d.X * 0.5 - d.Z * 0.35), s, t, i, if i % 4 == 0 then "api_inti" else nil)
	end
	kit:utuh("rok", "api_pusar", CF(p) * PUTAR(0, t * 2.4, 0), V(r + 0.7, 5.5, r + 0.7) * buka, 0.95)
	kit:utuh("rok", "api_pusar_inti", CF(p) * PUTAR(0, -t * 3.1, 0), V(math.max(0.3, r - 0.9), 3.5, math.max(0.3, r - 0.9)) * buka, 0.85)
	alas(kit, "lingkar_api", p, g[2], t * 0.5, 0.8 * buka, 0.3)
	alas(kit, "lingkar_api", p, g[3] * 2.2, -t * 1.5, buka, 0.32)
	alas(kit, "cahaya_api", p, r * 1.2, 0, 0.75 * buka, 0.22)
	local k = math.floor(t * 5) % 8
	for i = 0, 1 do
		local w = (k + i * 4) * 0.785 + t
		kit:sembur(e.id .. "kobar" .. i, "kobar", CF(p + V(cos(w) * r, 1, sin(w) * r)), V(3, 0.6, 3), 26 * buka, 0.8)
	end
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 1.4, 0)), V(r * 2, 1, r * 2), 40 * buka, 1)
	if umur > g[1] + g[4] and e:sekali("tutup") then
		hantam(kit, e, p + V(0, 1.5, 0), "api", 5, 1.2)
		e.sisa:pecah(kit, kit.kini, p + V(0, 2.5, 0), { "api" }, 5)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = 5, elemen = { "api" }, n = 8 })
	end
end
Habis["api:lingkaran2"] = ya

-- ---------- Angin Silang: dua cincin angin berputar berlawanan ----------
Gambar["angin:lingkaran2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = kenyal(umur / 0.35) * sisa(umur, a.lama, 0.4)
	for lapis = 1, 2 do
		local r = a.r * (if lapis == 1 then 0.86 else 0.42)
		local arah = if lapis == 1 then 1 else -1
		local n = if lapis == 1 then 9 else 6
		for i = 1, n do
			-- sirip angin melengkung mengejar satu sama lain
			local w = i / n * 6.283 + arah * t * 3.1
			local d = V(cos(w), 0, sin(w))
			local q = pijak(kit, p + d * r * buka) + V(0, 1.1 + 0.6 * lapis, 0)
			local g = CFrame.lookAt(q, q + V(-d.Z, 0, d.X) * arah)
			kit:utuh("tebas", "angin_tebas", g * PUTAR(0, 0, arah * 0.75), V(2.6, 12, 4.4) * buka)
			kit:utuh("tebas", "angin_dua", g * CF(0, 0.7, 1.6) * PUTAR(0, 0, arah * 0.75), V(2.6, 12, 5.2) * buka)
		end
		for k = 1, 2 do
			kit:utuh("rok", if k == 1 then "angin_dua" else "angin_pusar", CF(p + V(0, 0.5 + 2.4 * (k - 1), 0)) * PUTAR(0.03 * k, arah * t * (4 + k), 0), V(r + 1.2 * k, 7 + 2 * lapis, r + 1.2 * k) * buka)
		end
		alas(kit, "lingkar_angin", p, r * 1.15 * buka, arah * t * 2.4, 1, 0.28 + 0.05 * lapis)
	end
	-- daun dan batu kecil memperlihatkan dua arah putarannya
	for i = 1, 14 do
		local luar = i % 3 ~= 0
		local w = i * 1.7 + (if luar then 1 else -1) * t * 3.4
		local r = a.r * (if luar then 0.7 + 0.25 * acak(i) else 0.3 + 0.15 * acak(i))
		local q = p + V(cos(w) * r, 1 + 4.5 * acak(i + 5) + 0.5 * sin(t * 3 + i), sin(w) * r) * V(buka, 1, buka)
		if i % 5 == 0 then
			kit:utuh("batu", "batu_tua", CF(q) * PUTAR(t * 5, i, t * 3), V(0.36, 0.3, 0.36))
		else
			Hiasan.layang.angin(kit, CF(q), 1.6, t, i)
		end
	end
	kit:sembur(e.id .. "debu", "debu", CF(p + V(0, 0.7, 0)), V(a.r * 1.6, 0.4, a.r * 1.6), 20 * buka, 0.9)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 2, 0)), V(a.r * 1.7, 3, a.r * 1.7), 40 * buka, 1.1)
	if e:sekali("mulai") then
		kit:partikel("gelombang_angin", p + V(0, 0.5, 0), 1, ATAS, 1.8)
	end
end
Habis["angin:lingkaran2"] = function(kit, e, p, kini)
	e.sisa:tambah("angin", kini, { p = p + V(0, 2, 0), r = 8 })
	kit:partikel("daun", p + V(0, 2, 0), 16, ATAS, 1.2)
	return true
end

-- ---------- Cincin Beku: cincin taring es menyapu dari tepi ke pusat, lalu mekar jadi bunga ----------
Gambar["es:lingkaran2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local g = a.gelang[1]
	local r = Lintas.gelang(g, umur)
	if umur < g[1] then
		local u = umur / g[1]
		alas(kit, "lingkar_es", p, g[2] * (1.15 - 0.15 * u), t * 3, 1, 0.3)
		alas(kit, "lingkar_es", p, g[2] * 0.5 * u, -t * 4, 0.8, 0.34)
		kit:sembur(e.id .. "awal", "kabut", CF(p + V(0, 0.5, 0)), V(g[2] * 2, 0.3, g[2] * 2), 40, 0.8)
	end
	-- jejak: tiga baris taring; yang terdepan paling tinggi, yang tertinggal menyusut
	for baris = 0, 3 do
		local x = umur - baris * 0.13
		local rb = Lintas.gelang(g, x)
		if rb and rb > 0.8 then
			local n = math.clamp(math.floor(rb * 1.25), 5, 16)
			for i = 1, n do
				local w = i / n * 6.283 + baris * 0.3 + e.id
				local d = V(cos(w), 0, sin(w))
				local q = pijak(kit, p + d * rb)
				local h = (1.35 - 0.3 * baris) * (0.8 + 0.4 * acak(i + baris * 7)) * lunak((x - g[1]) / 0.1)
				kit:utuh("taring", if (i + baris) % 3 == 0 then "es_terang" else "es", CFrame.lookAt(q - V(0, 0.3, 0), q - V(0, 0.3, 0) - d) * PUTAR(-0.35, 0, 0), V(0.9, h, 0.95))
			end
		end
	end
	if r then
		kit:utuh("rok", "es_pusar", CF(p) * PUTAR(0, t * 5, 0), V(r + 0.8, 6, r + 0.8), 0.95)
		alas(kit, "cahaya_es", p, r * 1.15, 0, 0.8, 0.24)
		kit:sembur(e.id .. "percik", "percik_es", CF(p + V(0, 1, 0)), V(r * 2, 0.6, r * 2), 60, 1)
	end
	alas(kit, "beku", p, g[2] * 1.05 * lunak((umur - g[1]) / 0.3), e.id, sisa(umur, a.lama, 0.4))
	local v = umur - g[1] - g[4]
	if v > 0 then
		if e:sekali("mekar") then
			hantam(kit, e, p + V(0, 1.5, 0), "es", 6, 1.3)
			e.sisa:tambah("es", kit.kini, { p = p + V(0, 2, 0), r = 6, n = 16 })
		end
		local s = kenyal(v / 0.2) * sisa(umur, a.lama, 0.25)
		for i = 1, 8 do
			local w = i * 0.785
			local d = V(cos(w), 0, sin(w))
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", CFrame.lookAt(p + d * 0.6, p + d * 4) * PUTAR(-0.75 - 0.25 * (i % 2), 0, 0), V(1.7, 1.7 + 0.5 * (i % 2), 1.7) * s)
		end
		kit:utuh("kristal", "es_terang", CF(p), V(2, 2.4, 2) * s)
	end
end
Habis["es:lingkaran2"] = ya

-- ---------- Gelombang Kejut: dua cincin petir melebar, yang kedua mengejar ----------
Gambar["petir:lingkaran2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	for ke, g in a.gelang do
		local r = Lintas.gelang(g, umur)
		if umur >= g[1] and e:sekali("lepas" .. ke) then
			hantam(kit, e, p + V(0, 1, 0), "petir", 6, 1)
			Alat.petirLangit(kit, e, p, 40, 1.4)
		end
		if r then
			local u = (umur - g[1]) / g[4]
			local pudar = 1 - lunak((u - 0.75) / 0.25)
			local n = 9
			for i = 1, n do
				local w1, w2 = i / n * 6.283 + ke, (i + 1) / n * 6.283 + ke
				local q1, q2 = pijak(kit, p + V(cos(w1), 0, sin(w1)) * r) + V(0, 1.1, 0), pijak(kit, p + V(cos(w2), 0, sin(w2)) * r) + V(0, 1.1, 0)
				sambung(kit, q1, q2, 1.0, t, i + ke * 11, pudar, if ke == 2 then "kilat_ungu" else nil)
				if (i + ke) % 3 == 0 then
					sambung(kit, q1, q1 + V(0, 4.5 + 2 * acak(i + math.floor(t * 9)), 0), 0.7, t, i + 40, pudar)
				end
			end
			kit:utuh("rok", if ke == 1 then "petir_pusar" else "petir_pusar2", CF(p) * PUTAR(0, t * 5, 0), V(r, 8, r), pudar)
			kit:utuh("rok", "petir_pusar", CF(p) * PUTAR(0, -t * 7, 0), V(r * 0.93, 4, r * 0.93), pudar * 0.7)
			alas(kit, "lingkar_petir", p, r * 1.04, t * 2, pudar, 0.3)
			alas(kit, "cahaya_petir", p, r * 0.8, 0, 0.6 * pudar, 0.22)
			kit:sembur(e.id .. "percik" .. ke, "percik_petir", CF(p + V(0, 0.8, 0)), V(r * 2, 0.4, r * 2), 50 * pudar, 1)
		end
	end
end
Habis["petir:lingkaran2"] = ya

-- ---------- Cincin Tembok: delapan menara lempeng naik bergiliran, terkunci jadi gelanggang ----------
Gambar["tanah:lingkaran2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = lunak((umur - a.lama + 0.4) / 0.4)
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) * 0.05 else 0
	for i, q in a.padat do
		local v = (umur - 0.035 * i) / (a.tunda + 0.05)
		if v > 0 then
			local u = kenyal(v) * (1 - tutup)
			local dasar = pijak(kit, (f * CF(q[5], 0, q[4])).Position)
			local g = CF(dasar) * f.Rotation * CF(0, q[2] * (u - 1), 0) * PUTAR(goyah * sin(t * 80 + i), rad(q[6]), goyah * sin(t * 71 + i))
			local h = q[2]
			for sisi = -1, 1, 2 do
				local beda = 0.12 * acak(i * 2 + sisi)
				kit:utuh("lempeng", if (i + sisi) % 4 == 0 then "batu_tua" else "batu", g * CF(sisi * q[1] * 0.25, h * (0.5 + beda), 0) * PUTAR(0, if sisi > 0 then 0 else pi, 0), V(q[1] * 0.26, h * (0.335 + beda * 0.6), q[3] / 1.25))
			end
			-- kaki tembok, mahkota gerigi, dan rune menyala di sisi dalam
			kit:utuh("lempeng", "batu_tua", g * CF(0, 0.9, 0) * PUTAR(0, 0, pi / 2), V(1.1, q[1] / 3.1, q[3] / 0.95))
			kit:utuh("retak", "retak_tanah", g * CF(0, h * 0.5, q[3] * 0.62) * PUTAR(-pi / 2, 0, i), V(1.5, 2, 1.7), 0.7 + 0.3 * sin(t * 2.4 + i))
			kit:utuh("retak", "retak_tanah", g * CF(0, h * 0.5, -q[3] * 0.62) * PUTAR(pi / 2, 0, i), V(1.5, 2, 1.7), 0.7 + 0.3 * sin(t * 2.4 + i))
			-- pilar pengunci di antara dua tembok
			local w = rad(q[6]) + pi / 8
			local s = pijak(kit, (f * CF(sin(w) * a.r * 1.04, 0, cos(w) * a.r * 1.04)).Position)
			kit:utuh("pilar", "batu_tua", CF(s + V(0, (h + 2) * (u - 1), 0)) * PUTAR(0, i, 0), V(1.35, (h + 1.6) / 4.1, 1.35))
			kit:utuh("permata", "emas", CF(s + V(0, (h + 2) * u + 0.6, 0)) * PUTAR(0, t * 2 + i, 0), V(1, 1, 1) * math.max(0.02, u))
			if v >= 1 and e:sekali("kunci" .. i) then
				kit:partikel("debu_tanah", dasar + V(0, 1, 0), 4, ATAS, 1.1)
				kit:partikel("kerikil", dasar + V(0, 1, 0), 7, ATAS, 1)
				kit:getar(0.16, dasar)
				if i % 2 == 0 then
					kit:bunyi("tanah", dasar, 0.7)
				end
			end
		end
	end
	alas(kit, "rengkah", p, a.r * 1.2 * rampas(umur / 0.4) * (1 - tutup), e.id, 1)
	alas(kit, "lingkar_tanah", p, a.r * 0.8 * (1 - tutup), t * 0.4, 0.9, 0.3)
	alas(kit, "lingkar_tanah", p, a.r * 0.4 * (1 - tutup), -t * 0.6, 0.9, 0.32)
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.5, 0)), V(a.r * 1.8, 0.3, a.r * 1.8), if umur < 0.8 then 40 else 5, 0.9)
end
Habis["tanah:lingkaran2"] = function(kit, e, p, kini)
	local f = hadap(pijak(kit, p), e.arah)
	for i, q in e.angka.padat do
		if i % 2 == 0 then
			Alat.roboh(kit, e, kini, (f * CF(q[5], 0, q[4])).Position, q[1], q[2])
		end
	end
	return true
end

return { Gambar = Gambar, Habis = Habis }

--!strict
-- Gambar skill bab 5 bagian pertama: segel di tanah (salib), kubah tim (segienam), dan tiga pusaran kecil (tiga pusar).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local pijak, rampas, sisa, hantam = Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam

local sin, cos, pi = math.sin, math.cos, math.pi
local V = Vector3.new
local CF = CFrame.new
local PUTAR = CFrame.Angles
local ATAS = V(0, 1, 0)

local Gambar: { [string]: (kit: any, e: any, umur: number, m: number, t: number) -> () } = {}
local Habis: { [string]: (kit: any, e: any, p: Vector3, kini: number, sebab: string) -> boolean } = {}
local function lidahKe(kit, p: Vector3, arah: Vector3, s: number, t: number, i: number, rupa: string?)
	kit:utuh("lidah", rupa or "api", CFrame.lookAt(p, p + arah) * PUTAR(-pi / 2, 0, 0) * PUTAR(0, t * 8 + i, 0), V(s * 0.9, s * (1 + 0.15 * sin(t * 17 + i)), s * 0.9) / 2.4)
end
local function tegakKe(kit, mesh: string, rupa: string, p: Vector3, arah: Vector3, s: Vector3, putar: number?, pudar: number?)
	-- mesh yang tumbuh ke atas dari pangkalnya, dimiringkan ke "arah"
	local d = arah.Unit
	local cf = if d.Y > 0.999 then CF(p) else CFrame.lookAt(p, p + d) * PUTAR(-pi / 2, 0, 0)
	kit:utuh(mesh, rupa, cf * PUTAR(0, putar or 0, 0), s, pudar)
end
-- ketukan yang belum digambar, satu per satu
local function ketukanBaru(e): any?
	local n = e.ketukSudah or 0
	if #e.ketukan > n then
		e.ketukSudah = n + 1
		return e.ketukan[n + 1]
	end
	return nil
end
local function lingkar(p: Vector3, r: number, w: number, y: number?): Vector3
	return p + V(cos(w) * r, y or 0, sin(w) * r)
end

-- ================== Salib: segel yang digambar di tanah ==================
-- Mata anginnya dilukis dulu: jari-jari kompas tumbuh dari tengah, lalu lingkarnya menutup.
local function ukir(kit, rupa: string, p: Vector3, r: number, putar: number, umur: number, tutup: number, naik: number?)
	local u = kenyal(umur / 0.45) * tutup
	if u > 0.03 then
		kit:utuh("kompas", rupa, CF(p + V(0, naik or 0.32, 0)) * PUTAR(0, putar + 1.6 * (1 - rampas(umur / 0.5)), 0), V(r * u, 2.4, r * u))
	end
end

-- ---------- Segel Pembakar: palang api di dalam lingkar bara, empat tungku di ujungnya ----------
Gambar["api:salib"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.5)
	local k = e.ketukan[#e.ketukan]
	local bakar = if k then math.max(0, 1 - (kit.kini - k.t) / 1.2) else 0
	-- api membesar tepat saat segelnya membakar
	local ke = (umur - a.tunda) / a.detak[1]
	local denyut = if ke > 0 then math.max(0, 1 - (ke - math.floor(ke)) * 2.4) else 0
	ukir(kit, "retak_api", p, a.r * 0.92, t * 0.18, umur, tutup)
	alas(kit, "gosong", p, a.r * 1.02 * rampas(umur / 0.4), 0.3, tutup)
	alas(kit, "cahaya_api", p, a.r * (0.9 + 0.35 * denyut), 0, 0.55 * tutup, 0.2)
	alas(kit, "lingkar_api", p, a.r * 1.08 * tutup, -t * 0.5, 1, 0.4)
	-- palang: api merayap dari tengah ke empat ujung
	local jauh = rampas((umur - 0.15) / 0.5)
	for q = 0, 3 do
		local w = q * pi / 2 + t * 0.18
		for i = 1, 5 do
			local u = i / 5.4
			if u < jauh then
				local s = (1.7 + 0.5 * acak(i + q * 5) + 1.7 * denyut + 2.2 * bakar) * tutup
				lidahKe(kit, lingkar(p, a.r * u, w, 0.1), V(0.15 * sin(t * 6 + i), 1, 0.15 * cos(t * 5 + q)), s, t, i + q * 5, if i % 2 == 0 then "api_inti" else nil)
			end
		end
		-- tungku di ujung palang
		local g = lingkar(p, a.r * 0.98, w)
		local naik = kenyal((umur - 0.25 - 0.06 * q) / 0.3) * tutup
		if naik > 0.03 then
			kit:utuh("tungku", "lava_batu", CF(g) * PUTAR(0, -w, 0), V(0.62, 0.72, 0.62) * naik)
			for i = 1, 2 do
				lidahKe(kit, g + V(0, 1.7 * naik, 0), V(0.2 * sin(t * 7 + q), 1, 0.2 * cos(t * 6 + i)), (2.9 - 0.9 * i + 2.2 * denyut) * naik, t, i + q * 3, if i == 2 then "api_inti" else nil)
			end
		end
	end
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.6, 0)), V(a.r * 1.3, 0.4, a.r * 1.3), 42 * tutup, 1.1)
	kit:sembur(e.id .. "asap", "asap", CF(p + V(0, 1.4, 0)), V(a.r, 0.5, a.r), 5 * tutup, 0.8)
	local baru = ketukanBaru(e)
	if baru then
		-- ada api yang diletakkan di atasnya: seluruh segel menjilat naik ke sana
		local q = pijak(kit, baru.a)
		e.sisa:tambah("cincin", kit.kini, { p = q + V(0, 1, 0), r = a.r, arah = ATAS, rupa = "api_pusar" })
		e.sisa:tambah("tiang", kit.kini, { p = q, r = 6, rupa = { "api_pusar", "api_pusar_inti" } })
		hantam(kit, e, q + V(0, 2, 0), "api", 5, 1.1)
	end
end
Habis["api:salib"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("bekas", kini, { p = q, r = e.angka.r, rupa = "gosong", umur = 2.4, retak = "retak_api" })
	kit:partikel("bara", q + V(0, 1, 0), 20, ATAS, 1.3)
	kit:partikel("asap", q + V(0, 1, 0), 6, ATAS, 1.2)
	return true
end

-- ---------- Segel Sunyi: genta angin raksasa yang membungkam ----------
-- Suara berhenti: riaknya berjalan mundur, dari tepi masuk ke genta.
Gambar["angin:salib"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local buka = kenyal(umur / 0.4) * tutup
	ukir(kit, "rusuk_angin", p, a.r * 0.96, -t * 0.25, umur, tutup)
	alas(kit, "lingkar_angin", p, a.r * 1.05 * buka, t * 0.6, 1, 0.45)
	alas(kit, "cahaya_angin", p, a.r * buka, 0, 0.8, 0.2)
	-- riak yang masuk dan meredup
	for i = 0, 3 do
		local u = (umur * 0.85 + i / 4) % 1
		local r = a.r * (1.04 - 0.86 * u)
		kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", CF(p + V(0, 0.5 + 5.2 * u, 0)) * PUTAR(0, -t * 3 - i, 0), V(r, 3.4 * (1 - 0.4 * u), r), tutup * math.min(1, u * 5) * (1 - 0.35 * u))
	end
	-- genta: badan corong terbalik dari angin padat dengan tiga sabuk, bergoyang pelan tanpa suara
	local ayun = 0.13 * sin(t * 2.2)
	local g = CF(p + V(0, 10.4, 0)) * PUTAR(ayun, t * 0.4, ayun * 0.6)
	local s = 1.75 * buka
	kit:utuh("kubah", "angin_padat", g * CF(0, -0.9 * s, 0), V(1.7, 1.9, 1.7) * s)
	kit:utuh("tiang", "angin_padat", g * CF(0, -0.7 * s, 0) * PUTAR(pi, 0, 0), V(1.55, 0.42, 1.55) * s)
	kit:utuh("rok", "rusuk_angin", g * CF(0, -2.6 * s, 0) * PUTAR(pi, 0, 0), V(2.7, 2.2, 2.7) * s)
	kit:utuh("gelang", "rusuk_angin", g * CF(0, -3.2 * s, 0), V(2.25, 1.0, 2.25) * s)
	kit:utuh("gelang", "rusuk_angin", g * CF(0, -0.9 * s, 0), V(1.42, 0.8, 1.42) * s)
	kit:utuh("gelang", "rusuk_angin", g * CF(0, 1.4 * s, 0) * PUTAR(0, 0, pi / 2), V(0.55, 0.6, 0.55) * s)
	-- palang tanda bungkam mengikat genta: dua pita bersilang
	for i = 0, 1 do
		kit:utuh("rok", "angin_tebas", g * CF(0, -1.5 * s, 0) * PUTAR(if i == 0 then 0.75 else -0.75, t * (1.4 - 2.8 * i), 0), V(3.1, 1.5, 3.1) * s, 0.95)
	end
	-- empat bulu penanda di mata angin
	for i = 0, 3 do
		local w = i * pi / 2 - t * 0.25
		local q = lingkar(p, a.r * 0.92, w, 0.2)
		tegakKe(kit, "sayap", "angin_padat", q, V(0.25 * cos(w), 1, 0.25 * sin(w)) , V(0.9, 0.9, 0.9) * buka, 0)
		kit:utuh("bola", "rusuk_angin", CF(q + V(0, 0.3, 0)), V(0.4, 0.4, 0.4) * buka)
	end
	kit:sembur(e.id .. "serap", "serap", CF(p + V(0, 5.6, 0)), V(9, 6, 9), 34 * tutup, 1.4)
	kit:sembur(e.id .. "daun", "daun", CF(p + V(0, 1.6, 0)), V(a.r * 1.4, 1, a.r * 1.4), 7 * tutup, 0.9)
end
Habis["angin:salib"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("angin", kini, { p = q + V(0, 3, 0), r = e.angka.r * 0.8 })
	e.sisa:tambah("cincin", kini, { p = q + V(0, 5, 0), r = e.angka.r * 1.3, arah = ATAS, rupa = "angin_pusar" })
	kit:partikel("daun", q + V(0, 4, 0), 14, ATAS, 1.2)
	kit:bunyi("angin", q, 0.8)
	return true
end

-- ---------- Segel Beku: kepingan salju raksasa, menguncup jadi peti es saat diinjak ----------
Gambar["es:salib"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local kena = e.terinjak and e.terinjak[1]
	local v = if kena then kit.kini - kena.t else -1
	local kuncup = if kena then kenyal(v / 0.2) else 0
	local buka = kenyal(umur / 0.4) * tutup
	ukir(kit, "retak_es", p, a.r * 0.9, 0.2 * sin(t * 0.4), umur, tutup)
	alas(kit, "beku", p, a.r * 1.12 * buka, 0.4, 1, 0.18)
	alas(kit, "cahaya_es", p, a.r * (0.9 + 0.1 * sin(t * 2.4)) * buka, 0, 0.8, 0.22)
	alas(kit, "lingkar_es", p, a.r * 1.0 * buka, t * 0.7, 1, 0.42)
	-- enam lengan kepingan salju: batang, dua ranting, dan pucuk yang berdiri miring menunggu
	for i = 0, 5 do
		local w = i * pi / 3 + 0.2 * sin(t * 0.4)
		local d = V(cos(w), 0, sin(w))
		local lebar = V(-d.Z, 0, d.X)
		local u = kenyal((umur - 0.08 - 0.03 * i) / 0.35) * tutup
		if u > 0.03 then
			tegakKe(kit, "kristal", "es", p + d * 0.8 + V(0, 0.15, 0), d + V(0, 0.03, 0), V(0.5, a.r * 0.30 * u, 0.42))
			for sisi = -1, 1, 2 do
				tegakKe(kit, "kristal", "es_terang", p + d * a.r * 0.5 + V(0, 0.15, 0), d * 0.7 + lebar * sisi * 0.7 + V(0, 0.05, 0), V(0.36, a.r * 0.13 * u, 0.32))
			end
			-- cakar es: rebah keluar, lalu menutup di atas korbannya
			local cakar = d * (0.75 - 1.25 * kuncup) + V(0, 0.55 + 0.75 * kuncup, 0)
			local s = (1.05 + 1.35 * kuncup) * u
			tegakKe(kit, "taring", if i % 2 == 0 then "es" else "es_terang", p + d * a.r * (0.84 - 0.18 * kuncup) - V(0, 0.3, 0), cakar, V(s * 0.9, s * 1.05, s * 0.9), i)
		end
	end
	if kena then
		kit:utuh("gugus", "es_kaca", CF(pijak(kit, kena.p)) * PUTAR(0, 0.7, 0), V(2.5, 3.0 * kuncup, 2.5) * tutup)
		if e:sekali("tutup") then
			hantam(kit, e, kena.p + V(0, 2, 0), "es", a.r * 0.9, 1.4)
			e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 1, 0), r = a.r * 1.5, arah = ATAS, rupa = "es_pusar" })
			kit:partikel("keping", p + V(0, 3, 0), 22, ATAS, 1.3)
		end
	end
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, 0.8, 0)), V(a.r * 1.5, 0.6, a.r * 1.5), 20 * tutup, 0.9)
	kit:sembur(e.id .. "kabut", "kabut", CF(p + V(0, 0.5, 0)), V(a.r * 1.4, 0.3, a.r * 1.4), 6 * tutup, 0.7)
end
Habis["es:salib"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("es", kini, { p = q + V(0, 2, 0), r = e.angka.r * 0.9, n = 16 })
	kit:partikel("kabut", q + V(0, 1, 0), 8, ATAS, 1.1)
	kit:bunyi("pecah", q, 0.8)
	return true
end

-- ---------- Segel Petir: tiga cakram bertingkat dan mata plasma yang mengincar ----------
Gambar["petir:salib"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local k = e.ketukan[#e.ketukan]
	local v = if k then kit.kini - k.t else 9
	local marah = math.max(0, 1 - v / 0.5)
	local buka = kenyal(umur / 0.4) * tutup
	ukir(kit, "retak_petir", p, a.r * 0.94, t * 0.5, umur, tutup)
	alas(kit, "cahaya_petir", p, a.r * buka, 0, 0.7 + 0.3 * marah, 0.2)
	alas(kit, "lingkar_petir", p, a.r * 1.06 * buka, -t * 1.6, 1, 0.45)
	-- dua cakram lagi melayang makin kecil makin cepat, seperti jam yang dibongkar
	local tinggi = { 2.6, 4.9 }
	for i, y in tinggi do
		local naik = rampas((umur - 0.2 * i) / 0.4)
		local r = a.r * (0.62 - 0.22 * i) * (1 + 0.25 * marah)
		kit:utuh("kompas", if i == 1 then "retak_petir" else "bayang_ungu", CF(p + V(0, y * naik + 0.4 + 0.2 * sin(t * 2 + i), 0)) * PUTAR(0.08 * sin(t * 1.7 + i), t * (1.2 + i) * (if i == 1 then -1 else 1), 0.08 * cos(t * 1.5)), V(r, 2, r) * tutup * math.max(0.01, naik))
	end
	local mata = p + V(0, 8.1 + 0.3 * sin(t * 2.3), 0)
	local s = (1.25 + 0.6 * marah) * buka
	kit:utuh("bola", "arus", CF(mata) * PUTAR(t * 2, t * 3, 0), V(s, s, s))
	kit:utuh("rok", "petir_pusar", CF(mata) * PUTAR(0.5, t * 9, 0), V(2.4, 1.6, 2.4) * s * 0.8)
	kit:utuh("rok", "petir_pusar2", CF(mata) * PUTAR(-0.6, -t * 7, 0.4), V(2.0, 1.4, 2.0) * s * 0.8)
	-- jangkar listrik ke empat mata angin
	for i = 0, 3 do
		local w = i * pi / 2 + t * 0.5
		local q = lingkar(p, a.r * 0.9, w, 0.4)
		local w2 = w - t * 1.7
		sambung(kit, lingkar(p, a.r * 0.4, w2, tinggi[1] + 0.4), q, 0.35 + 0.4 * marah, t, i, tutup, if i % 2 == 0 then nil else "kilat_ungu")
		if acak(math.floor(t * 7) + i) > 0.45 then
			sambung(kit, mata, lingkar(p, a.r * 0.4, w2 + 0.8, tinggi[1] + 0.5), 0.35, t, i + 9, tutup)
		end
	end
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 0.8, 0)), V(a.r * 1.5, 0.4, a.r * 1.5), 16 * tutup, 0.8)
	kit:sembur(e.id .. "pijar", "pijar_petir", CF(mata), V(0.1, 0.1, 0.1), 12 * tutup, 1.2)
	local baru = ketukanBaru(e)
	if baru then
		-- mantra lawan memicunya: mata menembak satu kilat tebal
		e.sisa:tambah("kilat", kit.kini + 0.18, { h = { mata, baru.a }, tebal = 1.5, umur = 0.45 })
		e.sisa:tambah("cincin", kit.kini, { p = mata, r = 7, arah = ATAS, rupa = "petir_pusar" })
		e.sisa:tambah("petir", kit.kini + 0.2, { p = baru.a, r = 6 })
		hantam(kit, e, baru.a, "petir", 5, 1.1)
	end
end
Habis["petir:salib"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("petir", kini, { p = q + V(0, 5, 0), r = e.angka.r * 0.8 })
	kit:partikel("kilat_petir", q + V(0, 7, 0), 1, ATAS, 1.1)
	kit:partikel("percik_petir", q + V(0, 7, 0), 16, ATAS, 1)
	kit:bunyi("petir", q, 0.6)
	return true
end

-- ---------- Segel Bumi: pelataran batu berukir dengan delapan nisan yang tumbuh di tepinya ----------
Gambar["tanah:salib"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.5)
	local buka = rampas(umur / 0.35) * tutup
	alas(kit, "rengkah", p, a.r * 1.15 * buka, 0.5, 1, 0.14)
	kit:utuh("piring", "batu", CF(p + V(0, -0.45 + 0.45 * buka, 0)) * PUTAR(0, 0.4, 0), V(a.r * 0.95, 3.0, a.r * 0.95) * math.max(0.05, buka))
	ukir(kit, "retak_tanah", p, a.r * 0.82, 0.39, umur, tutup, 0.62)
	alas(kit, "cahaya_tanah", p, a.r * 0.9 * buka, 0, 0.8 + 0.2 * sin(t * 3), 0.72)
	alas(kit, "lingkar_tanah", p, a.r * (0.35 + 0.1 * sin(t * 2)) * buka, t * 0.8, 1, 0.8)
	for i = 0, 7 do
		local w = i * pi / 4 + 0.39
		local u = kenyal((umur - 0.1 - 0.035 * i) / 0.32) * tutup
		if u > 0.03 then
			local besar = if i % 2 == 0 then 1 else 0.68
			local q = lingkar(p, a.r * 0.98, w, -1.1 + 2.3 * besar * u)
			local g = CFrame.lookAt(q, V(p.X, q.Y, p.Z)) * PUTAR(-0.14, 0, 0)
			kit:utuh("lempeng", if i % 2 == 0 then "batu" else "batu_tua", g, V(1.05, 1.55, 0.8) * besar)
			-- rune yang menyala di muka nisan, berdenyut bergiliran
			local nyala = 0.55 + 0.45 * sin(t * 3 - i * 0.8)
			kit:utuh("gelang", "retak_tanah", g * CF(0, 0.7 * besar, -0.62 * besar) * PUTAR(pi / 2, 0, 0), V(0.42, 0.5, 0.42) * besar * (0.8 + 0.3 * nyala))
			kit:utuh("permata", "emas", g * CF(0, 0.7 * besar, -0.66 * besar), V(0.4, 0.42, 0.4) * besar * nyala)
			if u < 1 and e:sekali("nisan" .. i) then
				kit:partikel("debu_tanah", q, 2, ATAS, 0.8)
				kit:partikel("kerikil", q, 4, ATAS, 0.9)
				kit:bunyi("tanah", q, 0.35)
			end
		end
	end
	-- kerikil yang tertarik turun: di sini berat badannya berlipat
	for i = 1, 8 do
		local u = (t * 0.9 + i / 8) % 1
		local w = i * 2.4
		local b = 0.34 * tutup * (1 - u * 0.4)
		kit:utuh("batu", "batu_tua", CF(lingkar(p, a.r * (0.25 + 0.5 * acak(i)), w, 5.5 * (1 - u * u) + 0.7)) * PUTAR(i, t, i), V(b, b, b))
	end
	kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.8, 0)), V(a.r * 1.8, 0.2, a.r * 1.8), 6 * tutup, 0.6)
end
Habis["tanah:salib"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("tanah", kini, { p = q + V(0, 1.6, 0), r = e.angka.r * 0.9, n = 14 })
	kit:partikel("debu_tanah", q + V(0, 1, 0), 9, ATAS, 1.3)
	kit:bunyi("tanah", q, 0.7)
	return true
end

-- ================== Segi enam: kubah untuk satu tim ==================
-- titik di permukaan kubah: w = arah mata angin, u = 0 di tanah sampai 1 di puncak
local function kulit(p: Vector3, r: number, h: number, w: number, u: number): Vector3
	local v = u * pi / 2
	return p + V(cos(w) * cos(v) * r, sin(v) * h, sin(w) * cos(v) * r)
end
-- dilihat dari dalam kubahnya sendiri, dindingnya dibuat bening supaya arenanya tetap kelihatan
local function didalam(e, p: Vector3, r: number): boolean
	local b = e.badan
	return not e.lawan and b ~= nil and V(b.Position.X - p.X, 0, b.Position.Z - p.Z).Magnitude < r
end

-- ---------- Kubah Bara: enam rusuk lava yang apinya menjilat ke mahkota ----------
Gambar["api:segienam"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local naik = rampas(umur / 0.4)
	local R, H = a.r, a.tinggi
	kit:utuh("kubah", "api_pusar", CF(p) * PUTAR(0, t * 0.7, 0), V(R * 0.97, H * 0.97 * naik, R * 0.97), 0.32 * tutup)
	for i = 0, 5 do
		local w = i * pi / 3 + 0.3
		for j = 0, 4 do
			local u = j / 5
			if u < naik then
				local q, q2 = kulit(p, R, H, w, u), kulit(p, R, H, w, u + 0.19)
				kit:utuh("ruas", "lava", CFrame.lookAt((q + q2) / 2, q2, kulit(p, R, H, w, u + 0.1) - p), V(1.15 - 0.13 * j, 0.85 - 0.08 * j, 2.5) * tutup)
				-- api menjilat ke atas mengikuti lengkungnya
				lidahKe(kit, q2, (q2 - q).Unit + (q2 - p).Unit * 0.35, (3.4 - 0.35 * j + 0.5 * sin(t * 9 + i + j)) * tutup, t, i * 5 + j, if j % 2 == 0 then nil else "api_inti")
			end
		end
	end
	-- bibir api di tanah dan mahkota di puncak
	kit:utuh("rok", "api_pusar", CF(p + V(0, 0.2, 0)) * PUTAR(0, t * 2.4, 0), V(R * 1.02, 6.5 * tutup, R * 1.02), 0.8)
	kit:utuh("rok", "api_pusar_inti", CF(p + V(0, 0.2, 0)) * PUTAR(0, -t * 3.1, 0), V(R * 0.99, 3.4 * tutup, R * 0.99), 0.8)
	for i = 1, 6 do
		local w = i * pi / 3 + t * 0.8
		lidahKe(kit, p + V(cos(w) * 0.9, H * naik, sin(w) * 0.9), V(cos(w) * 0.55, 1, sin(w) * 0.55), (4.2 + 0.6 * sin(t * 8 + i)) * tutup, t, i + 40, if i % 2 == 0 then "api_inti" else nil)
	end
	alas(kit, "cahaya_api", p, R * 1.05 * tutup, 0, 0.5, 0.2)
	alas(kit, "lingkar_api", p, R * 1.03 * tutup, t * 0.6, 1, 0.35)
	kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 1, 0)), V(R * 1.8, 0.6, R * 1.8), 44 * tutup, 1.2)
	kit:sembur(e.id .. "puncak", "kobar", CF(p + V(0, H + 1, 0)), V(1, 0.4, 1), 9 * tutup, 0.7)
	local k = ketukanBaru(e)
	if k then
		hantam(kit, e, k.a, "api", 4, 0.8)
		e.sisa:tambah("api", kit.kini, { p = k.a, r = 4.5 })
	end
end
Habis["api:segienam"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	for i = 0, 5 do
		local w = i * pi / 3 + 0.3
		kit:partikel("bara", kulit(q, e.angka.r, e.angka.tinggi, w, 0.4), 6, V(cos(w), 0.6, sin(w)), 1.2)
	end
	kit:partikel("asap", q + V(0, e.angka.tinggi, 0), 6, ATAS, 1.4)
	e.sisa:tambah("cincin", kini, { p = q + V(0, 1, 0), r = e.angka.r * 1.3, arah = ATAS, rupa = "api_pusar" })
	return true
end

-- ---------- Kubah Angin: pita angin bertingkat yang berputar berlawanan, peluru terbawa lalu terlempar ----------
Gambar["angin:segienam"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local R, H = a.r, a.tinggi
	-- enam pita, tiap pita melingkari satu ketinggian kubah
	for i = 1, 6 do
		local u = (i - 0.7) / 6
		local buka = kenyal((umur - 0.04 * i) / 0.35) * tutup
		local v = u * pi / 2
		local r = R * cos(v) * 1.02
		local balik = if i % 2 == 0 then -1 else 1
		if buka > 0.03 then
			kit:utuh("rok", if i % 2 == 0 then "angin_dua" else "angin_pusar", CF(p + V(0, sin(v) * H - 0.6, 0)) * PUTAR(0, balik * t * (3 + 0.5 * i), 0), V(r * buka, 4.6, r * buka), 0.75)
			-- sabit tegas di tiap pita, terbaca juga di siang hari
			-- pita tipis yang tegas menandai tiap tingkat
			kit:utuh("rok", if i % 3 == 1 then "rusuk_angin" else "angin_dua", CF(p + V(0, sin(v) * H, 0)) * PUTAR(0.05 * sin(t * 2 + i), balik * t * 2, 0.05 * cos(t * 2 + i)), V(r * 1.02 * buka, 0.9, r * 1.02 * buka))
			for j = 0, 2 do
				local w = balik * t * (2.6 + 0.4 * i) + j * 2.094 + i
				local q = kulit(p, R * 1.03, H * 1.03, w, u)
				kit:utuh("tebas", "angin_tebas", CFrame.lookAt(q, q + V(cos(w), 0, sin(w))) * PUTAR(0.9 * u, 0, 0) * CF(0, 0, 0.6 * r / R), V(r * 0.62, 6, r * 0.36) * buka)
			end
		end
	end
	alas(kit, "lingkar_angin", p, R * 1.06 * tutup, t * 2, 1, 0.4)
	alas(kit, "cahaya_angin", p, R * tutup, 0, 0.8, 0.2)
	kit:sembur(e.id .. "daun", "daun", CF(p + V(0, 4, 0)), V(R * 1.9, 5, R * 1.9), 16 * tutup, 1)
	kit:sembur(e.id .. "gores", "gores", CF(p + V(0, 1, 0)), V(R * 1.9, 1, R * 1.9), 22 * tutup, 1)
	-- peluru yang sedang dibawa berputar
	local k = ketukanBaru(e)
	if k then
		e.bawa = e.bawa or {}
		table.insert(e.bawa, k)
		kit:partikel("kilat_es", k.a, 1, ATAS, 0.9)
		kit:partikel("gores", k.a, 12, ATAS, 1.3)
		kit:bunyi("angin", k.a, 0.9)
	end
	for _, q in e.bawa or {} do
		local u = (kit.kini - q.t) / a.lemparBalik
		if u < 1 then
			local mulai = math.atan2(q.a.Z - p.Z, q.a.X - p.X)
			for j = 0, 6 do
				local x = u - j * 0.07
				if x > 0 then
					local g = lingkar(p, R + 0.4, mulai + 2.4 * x, math.max(2.4, q.a.Y - p.Y))
					local s = 1.25 * (1 - j * 0.12)
					kit:utuh("bola", if j == 0 then "putih" else "angin_piring", CF(g), V(s, s, s) * 0.8, 1 - j * 0.12)
				end
			end
		elseif not q.lepas then
			q.lepas = true
			local w = math.atan2(q.a.Z - p.Z, q.a.X - p.X) + 2.4
			local g = lingkar(p, R + 1, w, math.max(3, q.a.Y - p.Y))
			e.sisa:tambah("cincin", kit.kini, { p = g, r = 6, arah = V(cos(w), 0, sin(w)), rupa = "angin_pusar" })
			kit:partikel("gores", g, 16, V(cos(w), 0, sin(w)), 1.6)
		end
	end
	kit:dengung(e.id, p + V(0, 4, 0))
end
Habis["angin:segienam"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	kit:dengung(e.id, nil)
	hantam(kit, e, q + V(0, 2, 0), "angin", e.angka.r, 1)
	e.sisa:tambah("angin", kini, { p = q + V(0, 3, 0), r = e.angka.r })
	kit:partikel("daun", q + V(0, 5, 0), 20, ATAS, 1.4)
	return true
end

-- ---------- Kubah Kristal: bidang-bidang es bening di dalam rangka kristal bersegi enam ----------
Gambar["es:segienam"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.35)
	local R, H = a.r, a.tinggi
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.3) else 0
	local bening = if didalam(e, p, R) then 0.55 else 1
	kit:utuh("kubah", "es_kaca", CF(p) * PUTAR(0, 0.52, 0), V(R * 0.95, H * 0.95 * rampas(umur / 0.4), R * 0.95), (0.42 + 0.4 * goyah) * tutup * bening)
	for i = 0, 5 do
		local w = i * pi / 3
		for j = 0, 2 do
			local u = kenyal((umur - 0.05 * i - 0.1 * j) / 0.3) * tutup
			if u > 0.03 then
				-- rangka: batang kristal dari simpul ke simpul, segi enam di tiap ketinggian
				local h1, h2 = j * 0.33, (j + 1) * 0.33
				local q1, q2 = kulit(p, R, H, w + 0.52 * (j % 2), h1), kulit(p, R, H, w + 0.52 * ((j + 1) % 2), h2)
				local q3 = kulit(p, R, H, w + 0.52 * (j % 2) + pi / 3, h1)
				local d1, d2 = q2 - q1, q3 - q1
				tegakKe(kit, "kristal", "es_terang", q1, d1, V(0.62, d1.Magnitude / 2.95 * u, 0.62))
				if j > 0 then
					tegakKe(kit, "kristal", "es", q1, d2, V(0.5, d2.Magnitude / 2.95 * u, 0.5))
				end
				kit:utuh("permata", if goyah > 0.1 then "putih" else "es_terang", CF(q1) * PUTAR(0, t * 0.6 + i, 0), V(0.85, 0.85, 0.85) * u * (1 + goyah * 0.5))
			end
		end
		-- gugusan di kaki kubah
		local q = lingkar(p, R + 0.5, w + 0.52, -0.2)
		local s = kenyal((umur - 0.05 * i) / 0.3) * tutup
		tegakKe(kit, "gugus", if i % 2 == 0 then "es" else "es_terang", q, V(cos(w + 0.52) * 0.35, 1, sin(w + 0.52) * 0.35), V(0.95, 0.85, 0.95) * math.max(0.02, s), i)
	end
	kit:utuh("gugus", "es_terang", CF(p + V(0, H * 0.97, 0)) * PUTAR(0, 0.4, 0), V(0.95, 1.15, 0.95) * math.max(0.02, kenyal((umur - 0.4) / 0.3) * tutup))
	alas(kit, "beku", p, R * 1.12 * tutup, 0.5, 1, 0.15)
	alas(kit, "lingkar_es", p, R * 1.02 * tutup, t * 0.5, 0.9, 0.35)
	kit:sembur(e.id .. "keping", "keping", CF(p + V(0, H * 0.6, 0)), V(R * 1.6, 1, R * 1.6), 14 * tutup, 0.8)
	kit:sembur(e.id .. "kerlip", "kerlip", CF(p + V(0, H * 0.5, 0)), V(R * 1.8, H, R * 1.8), 6 * tutup, 0.8)
end
Habis["es:segienam"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	local r = e.angka.r
	for i = 0, 2 do
		e.sisa:tambah("es", kini, { p = kulit(q, r * 0.8, e.angka.tinggi, i * 2.1, 0.4), r = r * 0.6, n = 12 })
	end
	kit:partikel("percik_es", q + V(0, 5, 0), 24, ATAS, 1.4)
	kit:partikel("kabut", q + V(0, 3, 0), 9, ATAS, 1.5)
	kit:bunyi("pecah", q, 1)
	kit:getar(0.35, q)
	return true
end

-- ---------- Sangkar Petir: tiga lingkaran kilat yang berputar seperti giroskop ----------
Gambar["petir:segienam"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.35)
	local R, H = a.r, a.tinggi
	local buka = rampas(umur / 0.35)
	kit:utuh("kubah", "arus", CF(p) * PUTAR(0, t * 0.9, 0), V(R * 0.96, H * 0.96 * buka, R * 0.96), 0.22 * tutup * (0.8 + 0.2 * sin(t * 13)))
	-- lingkaran besar: tiap ruasnya kilat, hanya bagian di atas tanah yang tergambar
	for i = 1, 3 do
		local g = CF(p) * PUTAR(0, t * (0.7 + 0.25 * i) * (if i % 2 == 0 then -1 else 1) + i * 1.05, 0) * PUTAR(0, 0, 1.571 - 0.34 * (i - 2))
		local lalu: Vector3? = nil
		for j = 0, 10 do
			local w = j / 10 * 2 * pi * 0.5
			local q = (g * CF(sin(w) * R, 0, cos(w) * R)).Position
			q = V(q.X, math.max(p.Y + 0.3, q.Y), q.Z)
			if lalu and j / 10 <= buka then
				sambung(kit, lalu, q, 0.42, t, i * 11 + j, tutup, if i == 2 then "kilat_ungu" else nil)
			end
			lalu = q
		end
	end
	-- enam pancang tembaga dengan bola di pucuknya
	for i = 0, 5 do
		local w = i * pi / 3
		local s = kenyal((umur - 0.04 * i) / 0.3) * tutup
		if s > 0.03 then
			local q = lingkar(p, R + 0.2, w)
			kit:utuh("pilar", "besi_hitam", CF(q), V(0.55, 0.62, 0.55) * s)
			kit:utuh("gelang", "tembaga", CF(q + V(0, 1.7 * s, 0)), V(0.62, 1, 0.62) * s)
			kit:utuh("bola", "arus", CF(q + V(0, 3.1 * s, 0)) * PUTAR(t * 3, i, 0), V(0.62, 0.62, 0.62) * s * (1 + 0.15 * sin(t * 11 + i)))
			if acak(math.floor(t * 6) + i * 1.7) > 0.5 then
				sambung(kit, q + V(0, 3.1, 0), lingkar(p, R + 0.2, w + pi / 3, 3.1), 0.35, t, i + 60, tutup)
			end
		end
	end
	local puncak = p + V(0, H * buka + 0.3, 0)
	kit:utuh("bola", "arus", CF(puncak) * PUTAR(t * 4, t * 3, 0), V(1.1, 1.1, 1.1) * tutup)
	kit:utuh("rok", "petir_pusar", CF(puncak) * PUTAR(0, t * 9, 0), V(2.5, 1.4, 2.5) * tutup)
	alas(kit, "cahaya_petir", p, R * tutup, 0, 0.7, 0.2)
	alas(kit, "lingkar_petir", p, R * 1.03 * tutup, -t * 1.5, 1, 0.4)
	kit:sembur(e.id .. "sengat", "sengat", CF(p + V(0, 2, 0)), V(R * 1.9, 3, R * 1.9), 14 * tutup, 0.8)
	local k = ketukanBaru(e)
	if k then
		hantam(kit, e, k.a, "petir", 4, 0.8)
		e.sisa:tambah("kilat", kit.kini, { h = { puncak, k.a }, tebal = 1.1, umur = 0.35 })
		e.sisa:tambah("petir", kit.kini, { p = k.a, r = 4.5 })
	end
end
Habis["petir:segienam"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("petir", kini, { p = q + V(0, 5, 0), r = e.angka.r * 0.9 })
	kit:partikel("kilat_petir", q + V(0, 6, 0), 1, ATAS, 1.5)
	kit:partikel("percik_petir", q + V(0, 6, 0), 22, ATAS, 1.2)
	kit:bunyi("petir", q, 0.8)
	return true
end

-- ---------- Kubah Batu: cangkang yang disusun dari lempeng, tertutup rapat ----------
Gambar["tanah:segienam"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.3)
	local R, H = a.r, a.tinggi
	local pudar = if didalam(e, p, R) then 0.5 else 1
	local goyah = if e.goyah then math.max(0, 1 - (kit.kini - e.goyah) / 0.25) else 0
	-- tiga lapis lempeng saling menutup celah lapis di bawahnya
	local LAPIS = { { 10, 0.13, 1.42, 1.5 }, { 8, 0.45, 1.30, 1.42 }, { 5, 0.75, 1.15, 1.2 } }
	for j, l in LAPIS do
		for i = 0, l[1] - 1 do
			local u = rampas((umur - 0.02 * i - 0.1 * (j - 1)) / 0.28) * tutup
			if u > 0.02 then
				local w = i / l[1] * 2 * pi + 0.31 * j
				local q = kulit(p, R + 0.1 * (i % 2), H, w, l[2])
				local keluar = (q - p - V(0, H * 0.1, 0)).Unit
				q -= keluar * (0.25 * goyah * acak(i + math.floor(t * 20))) + V(0, (1 - u) * (5 + 3 * j), 0)
				local g = CFrame.lookAt(q, q + keluar) * PUTAR(0, 0, 0.12 * (acak(i * 3 + j) - 0.5))
				kit:utuh("lempeng", if (i + j) % 3 == 0 then "batu_tua" else "batu", g, V(l[3] * 1.95, l[4] * 1.1, 1.15) * (0.4 + 0.6 * u), pudar)
			end
		end
	end
	local atas = rampas((umur - 0.3) / 0.2) * tutup
	kit:utuh("bongkah", "batu", CF(p + V(0, H * 0.94 + 5 * (1 - atas), 0)) * PUTAR(0, 0.6, 0), V(3.0, 1.0, 3.0) * math.max(0.05, atas), pudar)
	-- celahnya menyala emas, tanda masih kokoh
	for i = 0, 4 do
		local w = i * 1.257 + 0.4
		local q = kulit(p, R * 1.03, H * 1.03, w, 0.28)
		kit:utuh("permata", "emas", CFrame.lookAt(q, p), V(0.75, 0.8, 0.75) * tutup * (0.8 + 0.2 * sin(t * 3 + i)), pudar)
	end
	kit:utuh("gelang", "batu_tua", CF(p + V(0, 0.3, 0)) * PUTAR(0, 0.2, 0), V(R * 1.0, 3.4, R * 1.0) * math.max(0.05, rampas(umur / 0.25) * tutup), pudar)
	alas(kit, "rengkah", p, R * 1.35 * tutup, 0.7, 1, 0.14)
	alas(kit, "lingkar_tanah", p, R * 1.12 * tutup, t * 0.4, 0.9, 0.35)
	if e:sekali("rapat") then
		kit:bunyi("tanah", p, 1)
		kit:getar(0.4, p)
	end
	if umur < 0.6 then
		kit:sembur(e.id .. "debu", "debu_tanah", CF(p + V(0, 0.8, 0)), V(R * 2, 0.4, R * 2), 60, 1.1)
		kit:sembur(e.id .. "kerikil", "kerikil", CF(p + V(0, 0.8, 0)), V(R * 2, 0.4, R * 2), 70, 1)
	end
end
Habis["tanah:segienam"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	for i = 0, 2 do
		e.sisa:tambah("tanah", kini, { p = kulit(q, e.angka.r * 0.8, e.angka.tinggi, i * 2.1, 0.35), r = e.angka.r * 0.7, n = 11 })
	end
	kit:partikel("debu_tanah", q + V(0, 3, 0), 14, ATAS, 1.7)
	kit:partikel("kerikil", q + V(0, 5, 0), 22, ATAS, 1.3)
	kit:bunyi("tanah", q, 1)
	kit:getar(0.45, q)
	return true
end

-- ================== Tiga pusar ==================
-- letak pusaran ke-i; yang memburu datang dari server beberapa kali per detik dan dihaluskan di sini
local function pusarKe(kit, e, i: number, umur: number): Vector3
	local q = e.angka.pusar
	if e.titik and e.titik[i] then
		e.halus = e.halus or {}
		local lalu = e.halus[i] or e.titik[i]
		local a = 1 - math.exp(-math.clamp(kit.kini - (e.halusWaktu or kit.kini), 0, 0.1) * 9)
		e.halus[i] = lalu:Lerp(e.titik[i], a)
		return pijak(kit, e.halus[i])
	end
	return pijak(kit, e.letak + Lintas.pusar(q, umur, i))
end

-- ---------- Tiga Pusar Api: tiga gasing api yang memburu, meninggalkan jejak ----------
Gambar["api:pusar3"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.35)
	local r = a.pusar.r
	for i = 1, 3 do
		local p = pusarKe(kit, e, i, umur)
		local s = kenyal((umur - 0.07 * i) / 0.35) * tutup
		if s > 0.03 then
			local lalu = e["jejak" .. i] or p
			local gerak = V(p.X - lalu.X, 0, p.Z - lalu.Z)
			e["condong" .. i] = (e["condong" .. i] or V(0, 0, 0)):Lerp(gerak.Magnitude > 1e-3 and gerak.Unit or V(0, 0, 0), 0.12)
			e["jejak" .. i] = p
			local c = e["condong" .. i]
			-- gasing: lancip di bawah, kepalanya mekar, badannya condong ke arah larinya
			local g = CF(p) * PUTAR(c.Z * 0.35, 0, -c.X * 0.35)
			kit:utuh("corong", "api_pusar", g * PUTAR(0, t * 9 + i, 0), V(r * 0.62, 2.0, r * 0.62) * s, 0.95)
			kit:utuh("corong", "api_pusar_inti", g * PUTAR(0, t * 13 + i, 0), V(r * 0.36, 1.8, r * 0.36) * s)
			for j = 1, 5 do
				local w = j * 1.257 + t * 8 + i
				local y = 1 + 1.05 * j
				local q = (g * CF(cos(w) * r * (0.12 + 0.11 * j), y * s, sin(w) * r * (0.12 + 0.11 * j))).Position
				lidahKe(kit, q, V(-sin(w), 0.7, cos(w)), (2.4 + 0.25 * j) * s, t, i * 7 + j, if j % 2 == 0 then "api_inti" else nil)
			end
			alas(kit, "lingkar_api", p, r * s, t * 5 + i, 1, 0.35)
			alas(kit, "cahaya_api", p, r * 1.3 * s, 0, 0.7, 0.2)
			kit:sembur(e.id .. "bara" .. i, "bara", g * CF(0, 5 * s, 0), V(r, 1, r), 15 * tutup, 1)
			kit:sembur(e.id .. "kobar" .. i, "kobar", g * CF(0, 1.4, 0), V(1.4, 0.4, 1.4), 5 * tutup, 0.55)
			if e:tiap("jejak" .. i, kit.kini, 0.3) and e.titik then
				e.sisa:tambah("bekas", kit.kini, { p = p, r = r * 0.7, rupa = "gosong", umur = 1.6 })
			end
		end
	end
	e.halusWaktu = kit.kini
end
Habis["api:pusar3"] = function(kit, e, p, kini)
	for i = 1, 3 do
		local q = if e.halus and e.halus[i] then pijak(kit, e.halus[i]) else pijak(kit, p + Lintas.pusar(e.angka.pusar, e.angka.lama, i))
		e.sisa:tambah("api", kini, { p = q + V(0, 1.6, 0), r = 5 })
		kit:partikel("ledakan", q + V(0, 1.6, 0), 1, ATAS, 0.9)
		kit:partikel("bara", q + V(0, 2, 0), 9, ATAS, 1.1)
	end
	kit:bunyi("ledak", p, 0.7)
	return true
end

-- ---------- Tiga Tornado: tiga pilin tinggi yang saling menyilang ----------
Gambar["angin:pusar3"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.4)
	local r, H = a.pusar.r, a.tinggi
	local pusat = pijak(kit, e.letak)
	for i = 1, 3 do
		local p = pusarKe(kit, e, i, umur)
		local s = rampas((umur - 0.08 * i) / 0.4) * tutup
		if s > 0.03 then
			local dari = p - pusat
			-- badannya meliuk: tiap tingkat menyusul yang di bawahnya
			for j = 1, 6 do
				local u = (j - 1) / 5
				local lambat = pusat + Lintas.pusar(a.pusar, umur - 0.16 * u, i)
				local q = V(lambat.X, p.Y + u * H * 0.86 * s, lambat.Z) + V(sin(t * 3 + j) * 0.5 * u, 0, cos(t * 2.6 + j) * 0.5 * u)
				local rr = r * (0.24 + 0.66 * u ^ 1.3) * s
				kit:utuh("rok", if (i + j) % 2 == 0 then "angin_dua" else "angin_pusar", CF(q) * PUTAR(0.08 * sin(t * 4 + j), t * (11 - j) + i, 0), V(rr, 9.5 * s, rr))
				if j % 2 == 0 then
					local w = t * 8 + j + i * 2
					kit:utuh("rok", "rusuk_angin", CF(q + V(0, 1.2, 0)) * PUTAR(0.16, w, 0), V(rr * 1.1, 1.3, rr * 1.1))
				end
			end
			for j = 1, 3 do
				local w = t * 6 + j * 2.1 + i
				Hiasan.layang.angin(kit, CF(lingkar(p, r * 0.8, w, 3 + 3 * j)), 1.7, t, j + i * 3)
			end
			alas(kit, "lingkar_angin", p, r * s, t * 4, 1, 0.35)
			kit:sembur(e.id .. "debu" .. i, "debu", CF(p + V(0, 0.5, 0)), V(r * 1.4, 0.3, r * 1.4), 14 * tutup, 0.8)
			kit:sembur(e.id .. "daun" .. i, "daun", CF(p + V(0, 4, 0)), V(r, 5, r), 6 * tutup, 1)
			-- berpapasan di tengah: percikan angin
			if dari.Magnitude < 3 and e:tiap("silang", kit.kini, 0.5) then
				e.sisa:tambah("cincin", kit.kini, { p = pusat + V(0, 4, 0), r = 11, arah = ATAS, rupa = "angin_pusar" })
				kit:partikel("gores", pusat + V(0, 3, 0), 16, ATAS, 1.5)
				kit:getar(0.18, pusat)
			end
		end
	end
	kit:dengung(e.id, pusat + V(0, 5, 0))
end
Habis["angin:pusar3"] = function(kit, e, p, kini)
	kit:dengung(e.id, nil)
	for i = 1, 3 do
		local q = pijak(kit, p + Lintas.pusar(e.angka.pusar, e.angka.lama, i))
		e.sisa:tambah("angin", kini, { p = q + V(0, 4, 0), r = 5.5 })
		kit:partikel("daun", q + V(0, 6, 0), 8, ATAS, 1.2)
	end
	return true
end

-- ---------- Tiga Pusar Salju: tiga galaksi salju pipih di atas tanah ----------
Gambar["es:pusar3"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.4)
	local r = a.pusar.r
	for i = 1, 3 do
		local p = pusarKe(kit, e, i, umur)
		local s = kenyal((umur - 0.1 * i) / 0.4) * tutup
		local arah = if i % 2 == 0 then -1 else 1
		if s > 0.03 then
			alas(kit, "beku", p, r * 1.05 * s, i, 1, 0.16)
			kit:utuh("piring", "angin_piring", CF(p + V(0, 1.0, 0)) * PUTAR(0, arah * t * 3.2, 0), V(r, 6, r) * s, 0.85)
			kit:utuh("piring", "es_pusar", CF(p + V(0, 1.7, 0)) * PUTAR(0, arah * t * 4.6, 0), V(r * 0.72, 5, r * 0.72) * s, 0.85)
			-- lengan spiral dari kristal salju, melayang dan makin tinggi ke tengah
			for l = 0, 2 do
				for j = 1, 4 do
					local u = j / 4.2
					local w = arah * (t * 2.6 + 2.1 * (1 - u)) + l * 2.094 + i
					local q = lingkar(p, r * u, w, 1.1 + 2.6 * (1 - u) ^ 1.4 + 0.25 * sin(t * 4 + j))
					local b = (0.62 + 0.5 * (1 - u)) * s
					kit:utuh(if j % 2 == 0 then "permata" else "serpih", if (l + j) % 2 == 0 then "es_terang" else "es", CF(q) * PUTAR(t * 2 + j, w, t), V(b, b, b) * 1.2)
				end
			end
			-- inti: kepingan salju tegak yang berputar
			kit:utuh("kompas", "retak_es", CF(p + V(0, 5.0 + 0.3 * sin(t * 2 + i), 0)) * PUTAR(pi / 2, 0, 0) * PUTAR(0, 0, t * arah * 1.6), V(1.7, 2.6, 1.7) * s)
			kit:utuh("rok", "es_pusar", CF(p + V(0, 0.5, 0)) * PUTAR(0, arah * t * 6, 0), V(r * 0.62, 9, r * 0.62) * s, 0.9)
			kit:utuh("corong", "tirai_salju", CF(p) * PUTAR(0, arah * t * 7, 0), V(r * 0.42, 1.7, r * 0.42) * s, 0.85)
			alas(kit, "lingkar_es", p, r * s, -t * arah, 1, 0.35)
			kit:sembur(e.id .. "salju" .. i, "keping", CF(p + V(0, 3, 0)), V(r * 1.6, 2, r * 1.6), 20 * tutup, 0.9)
			kit:sembur(e.id .. "kabut" .. i, "kabut", CF(p + V(0, 1, 0)), V(r * 1.4, 0.4, r * 1.4), 7 * tutup, 0.9)
		end
	end
end
Habis["es:pusar3"] = function(kit, e, p, kini)
	for i = 1, 3 do
		local q = pijak(kit, p + Lintas.pusar(e.angka.pusar, 0, i))
		e.sisa:tambah("es", kini, { p = q + V(0, 2, 0), r = 5, n = 10 })
		kit:partikel("kabut", q + V(0, 1.5, 0), 5, ATAS, 1.1)
	end
	kit:bunyi("pecah", p, 0.6)
	return true
end

-- ---------- Tiga Pusar Plasma: tiga bola plasma yang terikat segitiga kilat ----------
Gambar["petir:pusar3"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.3)
	local di = {}
	for i = 1, 3 do
		local p = pusarKe(kit, e, i, umur)
		local s = kenyal((umur - 0.07 * i) / 0.3) * tutup
		di[i] = p + V(0, 3.4 + 0.5 * sin(t * 3 + i * 2), 0)
		if s > 0.03 then
			kit:utuh("bola", "arus", CF(di[i]) * PUTAR(t * 3, t * 4 + i, 0), V(1.75, 1.75, 1.75) * s)
			kit:utuh("bola", "kilat_inti", CF(di[i]), V(0.95, 0.95, 0.95) * s * (1 + 0.15 * sin(t * 21 + i)))
			kit:utuh("rok", "petir_pusar", CF(di[i] - V(0, 0.4, 0)) * PUTAR(0.45, t * 11, 0), V(3.0, 2.6, 3.0) * s)
			kit:utuh("rok", "petir_pusar2", CF(di[i]) * PUTAR(-0.5, -t * 9, 0.5), V(2.5, 2.2, 2.5) * s)
			sambung(kit, di[i], lingkar(p, 1.6, t * 7 + i * 2), 0.3, t, i, tutup)
			alas(kit, "lingkar_petir", p, 3.2 * s, t * 3, 1, 0.35)
			alas(kit, "cahaya_petir", p, 4.6 * s, 0, 0.8, 0.2)
			kit:sembur(e.id .. "sengat" .. i, "sengat", CF(di[i]), V(2.6, 2.6, 2.6), 11 * tutup, 0.9)
			if e:tiap("sambar" .. i, kit.kini, 0.35) then
				e.sisa:tambah("bekas", kit.kini, { p = p, r = 2.6, rupa = "sambar", umur = 1.1 })
			end
		end
	end
	if umur > a.tunda then
		for i = 1, 3 do
			sambung(kit, di[i], di[i % 3 + 1], 0.85, t, i + 20, tutup)
			sambung(kit, di[i], di[i % 3 + 1], 0.55, t + 0.7, i + 30, tutup * 0.8, "kilat_ungu")
		end
	end
	local tengah = (di[1] + di[2] + di[3]) / 3
	kit:utuh("piring", "petir_pusar2", CF(pijak(kit, tengah) + V(0, 0.6, 0)) * PUTAR(0, t * 3, 0), V(a.pusar.sebar * 0.9, 3, a.pusar.sebar * 0.9) * tutup, 0.35)
end
Habis["petir:pusar3"] = function(kit, e, p, kini)
	local q = pijak(kit, p) + V(0, 3, 0)
	for i = 1, 3 do
		local d = q + Lintas.pusar(e.angka.pusar, e.angka.lama, i)
		e.sisa:tambah("kilat", kini, { h = { d, q }, tebal = 1, umur = 0.3 })
		kit:partikel("kilat_petir", d, 1, ATAS, 0.9)
		kit:partikel("percik_petir", d, 9, ATAS, 1)
	end
	e.sisa:tambah("petir", kini, { p = q, r = 7 })
	kit:bunyi("petir", q, 0.9)
	return true
end

-- ---------- Tiga Pusar Pasir: tiga mulut pasir hisap yang giginya batu ----------
Gambar["tanah:pusar3"] = function(kit, e, umur, m, t)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.4)
	local r = a.pusar.r
	for i = 1, 3 do
		local p = pusarKe(kit, e, i, umur)
		local s = rampas((umur - 0.08 * i) / 0.45) * tutup
		if s > 0.03 then
			-- mulutnya: cekungan berlapis yang makin gelap dan makin cepat ke tengah
			kit:utuh("rok", "tanah_pusar", CF(p + V(0, 1.6, 0)) * PUTAR(pi, t * 2.4, 0), V(r, 2.6, r) * s)
			kit:utuh("piring", "pasir_putar", CF(p + V(0, 0.5, 0)) * PUTAR(0, -t * 2.6, 0), V(r * 0.96, 3.5, r * 0.96) * s)
			kit:utuh("piring", "pasir_gelap", CF(p + V(0, 0.85, 0)) * PUTAR(0, -t * 4.4, 0), V(r * 0.74, 3, r * 0.74) * s)
			kit:utuh("piring", "besi_hitam", CF(p + V(0, 1.15, 0)) * PUTAR(0, -t * 7, 0), V(r * 0.42, 2, r * 0.42) * s)
			-- gigi batu di bibirnya, mengatup bergantian
			for j = 0, 8 do
				local w = j * 0.698 - t * 1.3
				local gigit = 0.35 + 0.45 * (0.5 + 0.5 * sin(t * 5 + j * 0.7))
				local q = lingkar(p, r * 0.98 * s, w, 0.2)
				tegakKe(kit, "taring", if j % 3 == 0 then "batu_tua" else "batu", q, V(-cos(w) * gigit, 1, -sin(w) * gigit), V(0.78, 0.85 + 0.25 * acak(j), 0.78) * s, j)
			end
			-- bongkah kecil yang terseret masuk
			for j = 1, 4 do
				local u = (t * 0.55 + j / 4 + i * 0.13) % 1
				local w = -t * 3 - u * 5 + j * 1.6
				local b = 0.55 * (1 - 0.6 * u) * s
				kit:utuh("batu", "batu_tua", CF(lingkar(p, r * 0.92 * (1 - u), w, 1.5 - 0.6 * u)) * PUTAR(t * 3 + j, j, t * 2), V(b, b, b))
			end
			alas(kit, "rengkah", p, r * 1.3 * s, i, 1, 0.13)
			kit:sembur(e.id .. "pasir" .. i, "pasir", CF(p + V(0, 1.4, 0)), V(r * 1.7, 0.6, r * 1.7), 34 * tutup, 1)
			kit:sembur(e.id .. "debu" .. i, "debu_tanah", CF(p + V(0, 1, 0)), V(r * 1.3, 0.3, r * 1.3), 8 * tutup, 0.8)
		end
	end
end
Habis["tanah:pusar3"] = function(kit, e, p, kini)
	for i = 1, 3 do
		local q = pijak(kit, p + Lintas.pusar(e.angka.pusar, e.angka.lama, i))
		e.sisa:tambah("tanah", kini, { p = q + V(0, 1, 0), r = 5, n = 9 })
		kit:partikel("debu_tanah", q + V(0, 1, 0), 6, ATAS, 1.2)
	end
	kit:bunyi("tanah", p, 0.7)
	return true
end

return { Gambar = Gambar, Habis = Habis }

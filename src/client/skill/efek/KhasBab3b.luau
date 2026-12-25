--!strict
-- Gambar skill bab 3 bagian kedua: tiga serentak (trisula), benteng berlapis (segitiga ganda), dan waktu (jam).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lintas = require(ReplicatedStorage:WaitForChild("Skill"):WaitForChild("Lintas")) :: any
local Hiasan = require(script.Parent.Hiasan) :: any
local Alat = require(script.Parent.Alat) :: any
local acak, lunak, kenyal, alas, sambung = Hiasan.acak, Hiasan.lunak, Hiasan.kenyal, Hiasan.alas, Hiasan.sambung
local hadap, pijak, rampas, sisa, hantam = Alat.hadap, Alat.pijak, Alat.rampas, Alat.sisa, Alat.hantam
local roboh = Alat.roboh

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
local function goyah(kit, e): number
	return e.goyah and math.max(0, 1 - (kit.kini - e.goyah) / 0.25) or 0
end
-- Jam pasir: dua corong bertemu di leher. g = lehernya, s = besar, isi = sisa pasir di atas 0 sampai 1
local function jamPasir(kit, g: CFrame, s: number, isi: number, kaca: string, pasir: string, rangka: string, t: number)
	for sisi = -1, 1, 2 do
		local h = if sisi > 0 then g else g * PUTAR(pi, 0, 0)
		kit:utuh("corong", kaca, h, V(s * 0.62, s * 0.42, s * 0.62), 0.8)
		kit:utuh("gelang", rangka, h * CF(0, s * 1.3, 0), V(s * 0.62, s * 0.62, s * 0.62))
		local penuh = if sisi > 0 then isi else 1 - isi
		if penuh > 0.03 then
			local r = s * 0.5 * (if sisi > 0 then penuh ^ 0.5 else 1)
			kit:utuh("bola", pasir, h * CF(0, if sisi > 0 then s * 1.1 * penuh * 0.6 else s * (1.24 - 0.35 * penuh), 0), V(r, s * 0.42 * penuh, r))
		end
	end
	for i = 1, 3 do
		kit:utuh("bola", rangka, g * PUTAR(0, i * 2.094, 0) * CF(0, 0, s * 0.72), V(0.09 * s, s * 1.3, 0.09 * s))
	end
	if isi > 0.02 then
		kit:utuh("bola", pasir, g * CF(0, -s * 0.55, 0), V(0.06 * s, s * 0.6, 0.06 * s))
	end
end

-- ================== Trisula: tiga serentak ==================
-- ---------- Tiga Ranjau: tiga cap bara yang nyaris padam di tanah ----------
Gambar["api:salju"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local samar = if e.lawan then 0.32 else 1 -- lawan hanya melihat bara redup
	local tutup = sisa(umur, a.lama, 0.5)
	for i = 1, a.jerat.banyak do
		local q = pijak(kit, p + Lintas.jerat(a.jerat, i))
		local injak = e.terinjak and e.terinjak[i]
		if injak then
			local v = kit.kini - injak.t - a.jerat.tunda
			if v > 0 and e:sekali("letus" .. i) then
				hantam(kit, e, q + V(0, 1.5, 0), "api", a.jerat.jari * 1.7, 1.3)
				e.sisa:pecah(kit, kit.kini, q + V(0, 2, 0), { "api" }, a.jerat.jari * 1.3)
				e.sisa:tambah("mahkota", kit.kini, { p = q, r = a.jerat.jari, elemen = { "api" }, n = 7 })
				e.sisa:tambah("batu", kit.kini, { p = q, r = 2.6 })
			elseif v <= 0 then
				alas(kit, "lingkar_api", q, a.jerat.jari * 1.3, t * 14, 1, 0.35)
			end
			continue
		end
		-- jatuh dari udara lalu membenamkan diri
		local u = (umur - 0.09 * (i - 1)) / a.tunda
		if u < 1 then
			local dari = e.asal + V(0, 11, 0)
			local r = dari:Lerp(q, math.max(0, u)) + V(0, 5 * sin(pi * math.max(0, u)), 0)
			kit:utuh("bongkah", "lava", CF(r) * PUTAR(t * 9 + i, t * 6, 0), V(0.75, 0.55, 0.75))
			kit:sembur(e.id .. "jatuh" .. i, "bara", CF(r), V(0.6, 0.6, 0.6), 22, 0.8)
		else
			if e:sekali("benam" .. i) then
				kit:partikel("debu", q + V(0, 0.4, 0), 4, ATAS, 0.7)
				kit:partikel("percik", q + V(0, 0.5, 0), 7, ATAS, 0.7)
				kit:bunyi("tanah", q, 0.4)
			end
			local denyut = 0.75 + 0.25 * sin(t * 2.6 + i * 2)
			alas(kit, "gosong", q, 2.1 * tutup, i, 0.7 * samar + 0.15)
			alas(kit, "cahaya_api", q, 2.4 * tutup * denyut, 0, 0.8 * samar, 0.25)
			alas(kit, "lingkar_api", q, a.jerat.jari * 0.62 * tutup, t * 0.8 * (i % 2 * 2 - 1), 0.9 * samar * denyut, 0.3)
			if not e.lawan then
				kit:utuh("bongkah", "lava", CF(q + V(0, 0.05, 0)) * PUTAR(0, i, 0), V(0.72, 0.24, 0.72) * tutup)
				for j = 1, 3 do
					local w = j * 2.094 + i
					kit:utuh("taring", "lava_batu", CF(q + V(cos(w) * 0.95, -0.1, sin(w) * 0.95)) * PUTAR(sin(w) * 0.6, w, -cos(w) * 0.6), V(0.36, 0.26, 0.36) * tutup)
				end
				alas(kit, "lingkar_api", q, a.jerat.jari * tutup, -t * 0.5, 0.35, 0.28)
			end
		end
	end
	-- garis tipis penghubung untuk pemiliknya
	if not e.lawan and umur > a.tunda + 0.2 then
		kit:sembur(e.id .. "bara", "bara", CF(p + V(0, 0.4, 0)), V(14, 0.2, 14), 5, 0.7)
	end
end
Habis["api:salju"] = ya

-- ---------- Tiga Bilah: tiga sabit angin tegak mengorbit badan ----------
local function bilahAngin(kit, g: CFrame, s: number, t: number, pudar: number)
	kit:utuh("sabit", "angin_tebas", g, V(1.35, 1.8, 1.3) * s, pudar)
	kit:utuh("tebas", "angin_tebas", g * CF(0, 0, 0.12), V(1.6, 5, 1.7) * s, pudar)
	kit:utuh("tebas", "angin_dua", g * CF(0, 0, 0.6 * s), V(1.35, 4, 1.4) * s, 0.7 * pudar)
end
Gambar["angin:salju"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local tutup = sisa(umur, e.angka.lama, 0.4)
	local k = e.ketukan[#e.ketukan]
	local pakai = if k then k.n else 0
	for i = pakai + 1, 3 do
		local v = kenyal((umur - 0.1 * i) / 0.3) * tutup
		local w = t * 2.6 + i * 2.094
		local d = V(cos(w), 0, sin(w))
		local q = f.Position + d * 2.7 + V(0, 0.4 + 0.35 * sin(t * 2.4 + i), 0)
		-- mata pisaunya menghadap searah putaran, berdiri tegak
		bilahAngin(kit, CFrame.lookAt(q, q + V(-d.Z, 0, d.X)) * PUTAR(0, 0, pi / 2 + 0.25 * sin(t * 2 + i)), 1.05 * v, t, 1)
		kit:sembur(e.id .. "ekor" .. i, "gores", CFrame.lookAt(q, q + V(-d.Z, 0, d.X)) * PUTAR(pi / 2, 0, 0), V(0.4, 0.3, 2), 12 * tutup, 0.8)
	end
	kit:utuh("rok", "angin_pusar", CF(f.Position - V(0, 0.6, 0)) * PUTAR(0.1, t * 4, 0), V(2.9, 2, 2.9) * tutup, 0.6)
	alas(kit, "lingkar_angin", kaki, 3.3 * tutup * kenyal(umur / 0.3), -t * 1.6, 0.9, 0.3)
	if baru(e, k) then
		kit:partikel("gores", f.Position, 12, e.arah, 1.4)
		kit:bunyi("angin", f.Position, 0.8)
		e.sisa:tambah("cincin", kit.kini, { p = f.Position, r = 4.5, arah = ATAS, rupa = "angin_pusar" })
	end
end
Habis["angin:salju"] = function(kit, e, p, kini)
	kit:partikel("daun", tubuh(kit, e).Position, 9, ATAS, 1)
	return true
end
Gambar["G.bilahangin"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	bilahAngin(kit, f * PUTAR(0, 0, t * 13 + e.id), 1.35 * kenyal(umur / 0.12), t, 1)
	kit:utuh("heliks", "angin_pusar", f * CF(0, 0, 0.4) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 15, 0), V(0.7, 1.3, 0.7), 0.7)
	kit:sembur(e.id .. "gores", "gores", f * PUTAR(pi / 2, 0, 0), V(1.6, 0.3, 1.6), 40, 1.2)
end
Habis["G.bilahangin"] = function(kit, e, p, kini)
	kit:partikel("kilat_es", p, 1, ATAS, 0.6)
	kit:partikel("gores", p, 9, e.arah, 1.2)
	e.sisa:tambah("angin", kini, { p = p, r = 3 })
	kit:bunyi("angin", p, 0.5)
	return true
end

-- ---------- Tiga Cermin: tiga lembar es berbingkai yang saling memandang ----------
Gambar["es:salju"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local tutup = sisa(umur, a.lama, 0.4)
	local tengah = p + V(0, 4, 0)
	for i = 1, a.pantulan.banyak do
		local q = pijak(kit, p + Lintas.jerat(a.pantulan, i))
		local v = kenyal((umur - 0.08 * (i - 1)) / 0.3) * tutup
		local nyala = 0
		for _, k in e.ketukan do
			if k.n == i then
				nyala = math.max(nyala, 1 - (kit.kini - k.t) / 0.4)
			end
		end
		local g = hadap(q, p - q) * PUTAR(0, 0.22 * sin(t * 0.9 + i), 0)
		local H, L = 7.6 * v, 2.1 * v
		local muka = g * CF(0, 0.5 + H / 2, 0)
		kit:utuh("bongkah", "es_kaca", muka, V(L, H / 2, 0.16))
		kit:utuh("bongkah", if nyala > 0 then "putih" else "es_terang", muka * CF(0, 0, -0.1), V(L * 0.86, H * 0.43, 0.10), 0.35 + 0.65 * nyala)
		-- bingkai kristal: tiga di atas, dua di sisi, dudukan di bawah
		for j = -1, 1 do
			kit:utuh("kristal", if j == 0 then "es_terang" else "es", g * CF(j * L * 0.62, H * 0.93, 0) * PUTAR(0, 0, -j * 0.4), V(0.85, 0.62 - 0.14 * math.abs(j), 0.85) * v)
		end
		for sisi = -1, 1, 2 do
			kit:utuh("kristal", "es", g * CF(sisi * L * 1.02, 0, 0) * PUTAR(0, sisi, -sisi * 0.04), V(0.72, H / 2.95 * 0.98, 0.72) * math.min(1, v))
			kit:utuh("gugus", "es_terang", g * CF(sisi * L * 0.8, -0.2, 0) * PUTAR(0, i, -sisi * 0.5), V(0.8, 0.6, 0.8) * v)
		end
		-- kilau yang menyapu mukanya
		local s = (t * 0.45 + i / 3) % 1
		kit:utuh("bola", "putih", muka * CF((s * 2 - 1) * L * 0.8, 0, -0.22) * PUTAR(0, 0, 0.5), V(0.07, H * 0.42, 0.04), sin(pi * s) * 0.8)
		alas(kit, "beku", q, 2.8 * v, i, 1)
		if nyala > 0 then
			kit:utuh("rok", "es_pusar", muka * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(L * (2 - nyala), 1.4, L * (2 - nyala)), nyala)
		end
	end
	for _, k in e.ketukan do
		if not k.sudah then
			k.sudah = true
			kit:partikel("kilat_es", k.a, 1, ATAS, 1)
			kit:partikel("percik_es", k.a, 14, ATAS, 1)
			kit:partikel("kerlip", k.a, 10, ATAS, 1)
			kit:bunyi("es", k.a, 0.9)
			kit:getar(0.15, k.a)
		end
	end
	alas(kit, "lingkar_es", p, a.pantulan.sebar * 1.25 * tutup, t * 0.5, 0.9, 0.3)
	alas(kit, "lingkar_es", p, a.pantulan.sebar * 0.6 * tutup, -t * 0.9, 0.7, 0.34)
	kit:utuh("permata", "es_terang", CF(tengah + V(0, 0.4 * sin(t * 2), 0)) * PUTAR(0, t * 2, 0), V(0.6, 0.75, 0.6) * tutup)
	kit:sembur(e.id .. "kilau", "keping", CF(tengah), V(9, 6, 9), 9 * tutup, 0.6)
end
Habis["es:salju"] = function(kit, e, p, kini)
	for i = 1, e.angka.pantulan.banyak do
		local q = pijak(kit, p + Lintas.jerat(e.angka.pantulan, i)) + V(0, 4, 0)
		e.sisa:tambah("es", kini, { p = q, r = 4, n = 9 })
		kit:partikel("keping", q, 9, ATAS, 1)
	end
	kit:bunyi("pecah", p, 0.7)
	return true
end

-- ---------- Percik Pantul: bola kenyal yang gepeng tiap memantul ----------
Gambar["petir:salju"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	if e.mulai ~= e.pantulLalu then
		if e.pantulLalu then
			-- baru memantul: cincin di dinding dan percikan
			e.gepeng = kit.kini
			local q = e.asal
			kit:partikel("percik_petir", q, 14, e.arah, 1)
			kit:partikel("kilat_petir", q, 1, ATAS, 0.7)
			e.sisa:tambah("cincin", kit.kini, { p = q, r = 4.5, arah = e.arah, rupa = "petir_pusar" })
			e.sisa:tambah("petir", kit.kini, { p = q, r = 3 })
			kit:bunyi("petir", q, 0.5)
		end
		e.pantulLalu = e.mulai
	end
	local v = if e.gepeng then math.clamp((kit.kini - e.gepeng) / 0.22, 0, 1) else 1
	local tekan = 1 - 0.45 * cos(v * pi * 1.5) * (1 - v)
	local s = 0.85 * kenyal(umur / 0.12)
	kit:utuh("bola", "arus", f * PUTAR(0, 0, t * 9), V(s / tekan ^ 0.5, s / tekan ^ 0.5, s * tekan * 1.15))
	kit:utuh("gelang", "retak_petir", f * PUTAR(t * 8, 0.6, t * 5), V(0.95, 0.5, 0.95) * s)
	kit:utuh("gelang", "retak_petir", f * PUTAR(0.8, t * 9, 1.2), V(0.95, 0.5, 0.95) * s)
	-- jejak patah-patah dari titik pantul terakhir
	local jauh = (p - e.asal).Magnitude
	if jauh > 1 then
		sambung(kit, p - e.arah * math.min(jauh, 13), p, 0.62, t, e.id)
		sambung(kit, p - e.arah * math.min(jauh, 8), p, 0.4, t + 2, e.id + 5, 1, "kilat_ungu")
	end
	kit:utuh("rok", "petir_pusar", f * CF(0, 0, 0.4) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 18, 0), V(1.25, 3.5, 1.25), 0.85)
	kit:sembur(e.id .. "percik", "percik_petir", f * PUTAR(pi / 2, 0, 0), V(0.7, 0.3, 0.7), 20, 0.7)
	kit:sembur(e.id .. "sengat", "sengat", CF(p), V(1, 1, 1), 10, 0.5)
	alas(kit, "cahaya_petir", p, 2.6, 0, 0.7, 0.3)
end
Habis["petir:salju"] = function(kit, e, p, kini)
	hantam(kit, e, p, "petir", 4, 0.7)
	e.sisa:tambah("petir", kini, { p = p, r = 4 })
	return true
end

-- ---------- Batu Pijak: tiga lempeng melayang jadi tangga ----------
local function lempengPijak(kit, g: CFrame, q: any, t: number, i: number)
	local s = q[1] / 2.117
	kit:utuh("panggung", "batu", g * CF(0, -q[2] * 0.42, 0), V(s, q[2] * 1.1, s))
	-- perutnya runcing ke bawah, dengan rune menyala
	kit:utuh("batu", "batu_tua", g * CF(0, -q[2] * 0.75, 0) * PUTAR(0.2, i, pi), V(q[1] * 0.33, q[2] * 0.72, q[1] * 0.33))
	kit:utuh("alas", "lingkar_tanah", g * CF(0, q[2] / 2 + 0.05, 0) * PUTAR(0, t * 0.7, 0), V(q[1] * 0.42, 2, q[1] * 0.42), 0.8)
	kit:utuh("rok", "tanah_pusar", g * CF(0, -q[2] * 1.3, 0) * PUTAR(pi, t * 5, 0), V(q[1] * 0.3, 2.6, q[1] * 0.3), 0.7)
end
Gambar["tanah:salju"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	e.lepas = e.lepas or {}
	for _, k in e.ketukan do
		if not k.sudah then
			k.sudah, e.lepas[k.n] = true, true
			kit:partikel("debu_tanah", k.a, 5, ATAS, 1)
			kit:partikel("kerikil", k.a, 12, ATAS, 1)
			e.sisa:tambah("cincin", kit.kini, { p = k.a, r = 5, arah = e.arah, rupa = "tanah_pusar" })
			kit:bunyi("tanah", k.a, 0.8)
		end
	end
	for i, q in a.padat do
		if not e.lepas[i] then
			local v = (umur - a.tunda * 0.5 - 0.07 * (i - 1)) / 0.35
			local turun = lunak((umur - a.lama + 0.3) / 0.3)
			local u = rampas(v) * (1 - turun)
			if v > 0 then
				local g = f * CF(q[5], q[2] / 2 + (q[7] + q[2]) * u - q[2], q[4]) * PUTAR(0.02 * sin(t * 1.6 + i), rad(q[6]), 0.02 * cos(t * 1.4 + i))
				lempengPijak(kit, g, q, t, i)
				local bawah = pijak(kit, g.Position)
				alas(kit, "cahaya_tanah", bawah, q[1] * 0.6, 0, 0.8, 0.25)
				kit:sembur(e.id .. "pasir" .. i, "pasir", CF(g.Position - V(0, q[2] * 1.6, 0)) * PUTAR(pi, 0, 0), V(q[1] * 0.5, 0.3, q[1] * 0.5), 7, 0.6)
				if e:sekali("cabut" .. i) then
					hantam(kit, e, bawah + V(0, 0.6, 0), "tanah", 4, 0.6)
				end
			end
		end
	end
	alas(kit, "rengkah", p, 7 * rampas(umur / 0.3), e.id, sisa(umur, a.lama, 0.4))
end
Habis["tanah:salju"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for i, q in e.angka.padat do
		if not (e.lepas and e.lepas[i]) then
			local g = f * CF(q[5], 1.5, q[4])
			e.sisa:tambah("tanah", kini, { p = g.Position, r = 4, n = 7 })
			kit:partikel("debu_tanah", g.Position, 3, ATAS, 0.9)
		end
	end
	return true
end
Gambar["G.tendang"] = function(kit, e, umur, m, t)
	local p = e.letak
	local f = CFrame.lookAt(p, p + e.arah)
	kit:utuh("panggung", "batu", f * PUTAR(-t * 14, 0, 0) * PUTAR(0, 0, 0.3), V(2.0, 1.9, 2.0))
	kit:utuh("batu", "batu_tua", f * PUTAR(-t * 14, 0, 0) * CF(0, -0.5, 0), V(1.3, 0.8, 1.3))
	kit:utuh("rok", "tanah_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 12, 0), V(2.5, 6, 2.5), 0.7)
	for i = 1, 3 do
		kit:utuh("batu", "batu_tua", f * CF(cos(i * 2.1 + t * 6) * 1.7, sin(i * 2.1 + t * 6) * 1.7, 1.2 * i) * PUTAR(t * 7, i, 0), V(0.4, 0.35, 0.4))
	end
	kit:sembur(e.id .. "debu", "debu_tanah", f * PUTAR(pi / 2, 0, 0), V(1.6, 0.4, 1.6), 24, 0.7)
end
Habis["G.tendang"] = function(kit, e, p, kini)
	hantam(kit, e, p, "tanah", 5.5, 1)
	e.sisa:tambah("tanah", kini, { p = p, r = 5, n = 10 })
	return true
end

-- ================== Segitiga ganda: benteng ==================
-- ---------- Benteng Api: tembok bergerigi dari batu bara, dan barisan perisai api yang maju ----------
Gambar["api:segitiga2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.45)
	local n = 7
	for i = 1, n do
		local x = ((i - 0.5) / n - 0.5) * a.lebar
		local v = kenyal((umur - 0.045 * math.abs(i - 4)) / 0.3) * tutup
		local q = pijak(kit, (f * CF(x, 0, 0)).Position)
		local menara = i % 2 == 1
		local H = (if menara then 6.6 else 4.4) * v
		local L = a.lebar / n / 2
		local g = CF(q) * f.Rotation
		-- badan benteng: dua susun bongkah berpijar dengan celah lava
		kit:utuh("bongkah", if menara then "lava_batu" else "lava", g * CF(0, H * 0.28 - 1.2 * (1 - v), 0) * PUTAR(0, i, 0), V(L * 1.2, H * 0.32, 1.35))
		kit:utuh("bongkah", "lava_batu", g * CF(0, H * 0.74 - 1.2 * (1 - v), 0) * PUTAR(0, i * 2, 0), V(L * (if menara then 1.05 else 0.95), H * 0.27, 1.05))
		if menara then
			for sisi = -1, 1, 2 do
				kit:utuh("taring", "lava_batu", g * CF(sisi * L * 0.66, H * 0.94, 0) * PUTAR(0, 0, -sisi * 0.1), V(0.62, 0.5, 0.8) * v)
			end
		end
		-- api di puncaknya
		Hiasan.api(kit, g * CF(0, H * 0.95, 0), (if menara then 5.4 else 7) * v, t, i)
		if not menara then
			Hiasan.api(kit, g * CF(0.7, H * 0.8, 0.5), 4.4 * v, t, i + 9)
		end
	end
	kit:sembur(e.id .. "kobar", "kobar", f * CF(0, 6, 0), V(a.lebar, 0.8, 1.2), 14 * tutup, 0.7)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, 4, 0), V(a.lebar, 3, 2), 22 * tutup, 1.1)
	kit:sembur(e.id .. "asap", "asap", f * CF(0, 9, 0), V(a.lebar * 0.8, 1, 1), 4 * tutup, 0.9)
	for i = -1, 1 do
		alas(kit, "gosong", (f * CF(i * 7, 0, 0)).Position, 5.4 * tutup, i, 1)
		alas(kit, "cahaya_api", (f * CF(i * 7, 0, 0)).Position, 7 * tutup, 0, 0.8, 0.25)
	end
	if e:sekali("bangun") then
		kit:bunyi("api", p, 1)
		kit:getar(0.35, p)
		for i = -2, 2 do
			kit:partikel("ledakan", (f * CF(i * 4.4, 2, 0)).Position, 1, ATAS, 0.6)
		end
	end
end
Habis["api:segitiga2"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for i = -1, 1 do
		roboh(kit, e, kini, (f * CF(i * 7, 0, 0)).Position, 7, 6, "lava")
	end
	return true
end
Gambar["G.bentengmaju"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.35)
	local n = 7
	-- barisan maju dengan langkah bergantian, tombaknya condong ke depan
	for i = 1, n do
		local x = ((i - 0.5) / n - 0.5) * a.lebar
		local derap = math.abs(sin(t * 5 + (i % 2) * pi / 2))
		local v = kenyal((umur - 0.03 * i) / 0.25) * tutup
		local q = pijak(kit, (f * CF(x, 0, -0.35 * derap)).Position) + V(0, 0.45 * derap, 0)
		local g = CF(q) * f.Rotation
		kit:utuh("lempeng", "lava", g * CF(0, 1.7 * v, 0) * PUTAR(-0.12, 0, 0), V(1.35, 1.1 * v, 0.75))
		kit:utuh("taring", "lava_batu", g * CF(0, 2.6 * v, -0.9) * PUTAR(-1.0, 0, 0), V(0.5, 1.0 * v, 0.5))
		lidahKe(kit, q + V(0, 3.3 * v, 0) - f.LookVector * 0.4, V(0, 1, 0) - f.LookVector * 0.7, 5.2 * v, t, i)
		if i % 2 == 0 then
			lidahKe(kit, q + V(0, 0.6, 0) - f.LookVector * 0.9, V(0, 0.8, 0) - f.LookVector, 4 * v, t, i + 9)
		end
	end
	kit:utuh("ombak", "api_pusar", f * CF(0, 0, 0.6), V(a.lebar / 2.4, 2.4, 1.1), 0.5 * tutup)
	kit:sembur(e.id .. "bara", "bara", f * CF(0, 1.6, 1), V(a.lebar, 1.6, 2), 30 * tutup, 1.1)
	kit:sembur(e.id .. "kobar", "kobar", f * CF(0, 1.6, 1), V(a.lebar, 0.8, 1), 12 * tutup, 0.55)
	if e:tiap("jejak", kit.kini, 0.32) then
		for i = -1, 1 do
			e.sisa:tambah("bekas", kit.kini, { p = pijak(kit, (f * CF(i * 7, 0, 1)).Position), r = 4.4, rupa = "gosong", umur = 2.2 })
		end
		kit:getar(0.1, p)
	end
end
Habis["G.bentengmaju"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for i = -1, 1 do
		local q = pijak(kit, (f * CF(i * 7, 0, 0)).Position) + V(0, 2, 0)
		e.sisa:tambah("api", kini, { p = q, r = 6 })
		kit:partikel("ledakan", q, 1, ATAS, 0.7)
	end
	kit:bunyi("ledak", p, 0.6)
	return true
end

-- ---------- Dinding Badai: gulungan awan setinggi rumah yang menggelinding maju ----------
Gambar["angin:segitiga2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local buka = rampas(umur / 0.4) * sisa(umur, a.lama, 0.4)
	local L, H = a.lebar * 0.5 * buka, a.tinggi * buka
	-- tiga gulungan mendatar bertumpuk, masing-masing berputar ke depan
	for i = 0, 2 do
		local r = H * (0.36 - 0.07 * i)
		local y = H * (0.26 + 0.31 * i)
		local g = f * CF(0, y, -0.9 * i + 0.8) * PUTAR(0, 0, pi / 2)
		kit:utuh("heliks", if i == 1 then "angin_pusar" else "angin_tebas", g * PUTAR(0, t * (5 + i), 0) * CF(0, -L * 1.02, 0), V(r, L * 2 / 5.23, r), 0.95)
		kit:utuh("heliks", "angin_dua", g * PUTAR(0, t * (6 + i) + 2.6, 0) * CF(0, -L * 0.97, 0), V(r * 0.86, L * 1.9 / 5.23, r * 0.86), 0.85)
	end
	-- muka dindingnya: tirai awan melengkung yang bergerak
	for i = 1, 5 do
		local x = ((i - 0.5) / 5 - 0.5) * a.lebar * buka
		local q = pijak(kit, (f * CF(x, 0, 0.12 * math.abs(x))).Position)
		local ayun = 0.10 * sin(t * 3 + i * 1.7)
		kit:utuh("lembar", "angin_tirai", CF(q) * f.Rotation * PUTAR(-0.16 + ayun, -x * 0.02, 0), V(a.lebar / 5 * 0.62, H * (0.92 + 0.08 * sin(t * 2 + i)), 1), 0.8)
	end
	for i = 1, 6 do
		local w = t * 6 + i * 1.05
		Hiasan.layang.angin(kit, f * CF((acak(i) - 0.5) * a.lebar, H * (0.5 + 0.36 * sin(w)), -H * 0.3 * cos(w)), 1.6, t, i)
	end
	-- bibir bawahnya menggulung debu
	kit:utuh("ombak", "angin_tirai", f * CF(0, 0, -0.6), V(L / 1.1, 3.4, 1.3), 0.85)
	kit:sembur(e.id .. "awan", "kabut", f * CF(0, H * 0.72, 0.5), V(a.lebar, H * 0.4, 1.5), 20 * buka, 1.1)
	kit:sembur(e.id .. "debu", "debu", f * CF(0, 0.8, -1.5), V(a.lebar, 0.6, 1.5), 34 * buka, 1)
	kit:sembur(e.id .. "gores", "gores", f * CF(0, H * 0.45, 2) * PUTAR(-pi / 2, 0, 0), V(a.lebar, 0.4, H * 0.8), 60 * buka, 1.7)
	alas(kit, "cahaya_angin", p, L * 1.05, 0, 0.7, 0.3)
	if e:tiap("deru", kit.kini, 0.7) then
		kit:bunyi("angin", p, 0.8)
		kit:getar(0.12, p)
	end
end
Habis["angin:segitiga2"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for i = -1, 1 do
		local q = pijak(kit, (f * CF(i * 8, 0, 0)).Position)
		kit:partikel("debu", q + V(0, 1.5, 0), 5, e.arah, 1.3)
		kit:partikel("gores", q + V(0, 4, 0), 8, e.arah, 1.8)
		kit:partikel("daun", q + V(0, 3, 0), 6, ATAS, 1.2)
		e.sisa:tambah("angin", kini, { p = q + V(0, 3, 0), r = 5 })
	end
	return true
end

-- ---------- Tembok Gletser: tiga lapis, yang terluar pecah lebih dulu ----------
Gambar["es:segitiga2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.35)
	local g0 = goyah(kit, e)
	e.runtuh = e.runtuh or {}
	for _, k in e.ketukan do
		if not e.runtuh[k.n] then
			e.runtuh[k.n] = k.t
			local z = a.padat[k.n][4]
			for i = -1, 1 do
				local q = (f * CF(i * a.lebar * 0.33, 5, z)).Position
				e.sisa:tambah("es", kit.kini, { p = q, r = 7, n = 9 })
				kit:partikel("percik_es", q, 8, e.arah, 1.2)
				kit:partikel("kabut", q, 2, ATAS, 1)
			end
			kit:partikel("kilat_es", (f * CF(0, 5, z)).Position, 1, ATAS, 1.4)
			kit:bunyi("pecah", p, 1)
			kit:getar(0.4, p)
			kit:jeda(0.05, p)
		end
		-- serpihannya menghujani ke depan
		local v = (kit.kini - k.t) / 0.42
		if v < 1 then
			for i = 1, 9 do
				local w = rad(a.lapis.sudut) * ((i - 0.5) / 9 * 2 - 1)
				local d = (f * PUTAR(0, -w, 0)).LookVector
				local q = p + d * a.lapis.jarak * v + V(0, 4.5 * (1 - v * v) + 0.8 + acak(i + k.n) * 1.5, 0)
				kit:utuh("tombak", if i % 2 == 0 then "es_terang" else "es", CFrame.lookAt(q, q + d - V(0, 0.35 * v, 0)) * PUTAR(0, 0, t * 9 + i), V(1.3, 1.3, 1.05))
			end
			kit:sembur(e.id .. "hujan" .. k.n, "keping", f * CF(0, 3, -a.lapis.jarak * v), V(a.lapis.jarak * v * 1.4, 2, 3), 60, 1)
		end
	end
	for lapis, q in a.padat do
		if not e.runtuh[lapis] then
			local n = if lapis == 2 then 5 else 6
			for i = 1, n do
				local x = ((i - 0.5) / n - 0.5) * q[1]
				local v = kenyal((umur - 0.08 * (3 - lapis) - 0.02 * math.abs(i - n / 2)) / 0.28) * tutup
				local H = q[2] * (0.82 + 0.28 * acak(i + lapis * 7)) * v
				local g = CF(pijak(kit, (f * CF(x, 0, q[4])).Position)) * f.Rotation * CF(g0 * 0.12 * sin(t * 70 + i), 0, 0)
				kit:utuh("bongkah", if lapis == 1 then "es_terang" else "es", g * CF(0, H * 0.30, 0) * PUTAR(0, 0, 0.06 * (acak(i) - 0.5)), V(q[1] / n * 0.56, H * 0.34, q[3] * 0.62))
				kit:utuh("taring", if (i + lapis) % 2 == 0 then "es_terang" else "es", g * CF(0, H * 0.34, 0) * PUTAR(0.05 * (acak(i + 3) - 0.5), i, 0.12 * (acak(i + 5) - 0.5)), V(q[1] / n * 0.66, H * 0.23, q[3] * 0.62))
			end
		end
	end
	for i = -1, 1 do
		alas(kit, "beku", (f * CF(i * 7, 0, 0)).Position, 6 * tutup * kenyal(umur / 0.3), i, 1)
	end
	kit:sembur(e.id .. "kabut", "kabut", f * CF(0, 0.8, -2), V(a.lebar, 0.5, 5), 16 * tutup, 1)
	kit:sembur(e.id .. "salju", "keping", f * CF(0, a.tinggi * 0.9, 0), V(a.lebar, 1, 4), 9 * tutup, 0.8)
	if e:sekali("tumbuh") then
		kit:bunyi("es", p, 1)
		kit:getar(0.4, p)
	end
end
Habis["es:segitiga2"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for lapis, q in e.angka.padat do
		if not (e.runtuh and e.runtuh[lapis]) then
			for i = -1, 1, 2 do
				e.sisa:tambah("es", kini, { p = (f * CF(i * 5, 4, q[4])).Position, r = 6, n = 8 })
			end
		end
	end
	kit:partikel("kabut", p + V(0, 2, 0), 9, ATAS, 1.3)
	kit:bunyi("pecah", p, 0.8)
	return true
end

-- ---------- Pagar Ganda: dua baris tiang, arus melompat di antaranya ----------
Gambar["petir:segitiga2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.3)
	local tiang: { any } = { {}, {} }
	local n = 4
	for baris = 1, 2 do
		local z = if baris == 1 then -a.antara else a.antara
		for i = 1, n do
			local x = ((i - 1) / (n - 1) - 0.5) * a.lebar
			local q = pijak(kit, (f * CF(x, 0, z)).Position)
			local v = (umur - 0.04 * i - 0.05 * baris) / 0.16
			local jatuh = 12 * (1 - rampas(v))
			tiang[baris][i] = q
			if v > 0 then
				local H = a.tinggi * tutup
				kit:utuh("pilar", "besi_hitam", CF(q + V(0, jatuh - 0.3, 0)) * PUTAR(0, i, 0), V(0.5, H / 4.1, 0.5))
				kit:utuh("gelang", "retak_petir", CF(q + V(0, jatuh + H * 0.75, 0)) * PUTAR(0.1, t * 5, 0), V(0.72, 0.8, 0.72))
				kit:utuh("bola", "arus", CF(q + V(0, jatuh + H + 0.45, 0)) * PUTAR(t * 3, t * 4, 0), V(0.72, 0.72, 0.72) * (1 + 0.12 * sin(t * 19 + i)))
				if v > 1 and e:sekali("tancap" .. baris .. i) then
					kit:partikel("percik_petir", q + V(0, 1, 0), 6, ATAS, 0.8)
					kit:partikel("debu", q + V(0, 0.5, 0), 2, ATAS, 0.7)
				end
			end
		end
	end
	if umur > 0.36 then
		if e:sekali("nyala") then
			kit:partikel("kilat_petir", p + V(0, 5, 0), 1, ATAS, 1.6)
			kit:bunyi("petir", p, 0.9)
			kit:getar(0.3, p)
		end
		for baris = 1, 2 do
			for i = 1, n - 1 do
				for k = 1, 2 do
					local y = a.tinggi * (0.28 + 0.44 * (k - 1)) + 0.2 * sin(t * 7 + k + i)
					sambung(kit, tiang[baris][i] + V(0, y, 0), tiang[baris][i + 1] + V(0, y, 0), 0.62, t, baris * 20 + i * 5 + k, tutup)
				end
			end
		end
		-- arus di antaranya: empat lompatan yang berganti tempat, dan jala di lantai
		for i = 1, 4 do
			local g = math.floor(t * 9) + i * 7
			local a1, a2 = math.floor(acak(g) * n) + 1, math.floor(acak(g + 3) * n) + 1
			sambung(kit, tiang[1][a1] + V(0, a.tinggi * (0.3 + 0.7 * acak(g + 1)), 0), tiang[2][a2] + V(0, a.tinggi * (0.3 + 0.7 * acak(g + 2)), 0), 0.85, t, i + 60, tutup, if i % 2 == 0 then "kilat_ungu" else nil)
		end
		for i = 1, 3 do
			local x = (acak(math.floor(t * 7) + i) - 0.5) * a.lebar
			alas(kit, "sambar", (f * CF(((i - 2) * 0.33) * a.lebar, 0, 0)).Position, a.antara * 0.95, i, 0.8 * tutup)
			sambung(kit, pijak(kit, (f * CF(x, 0, -a.antara)).Position) + V(0, 0.3, 0), pijak(kit, (f * CF(x + 2, 0, a.antara)).Position) + V(0, 0.3, 0), 0.4, t, i + 80, tutup)
		end
		kit:sembur(e.id .. "sengat", "sengat", f * CF(0, 3, 0), V(a.lebar, 5, a.antara * 1.8), 34 * tutup, 0.9)
		kit:sembur(e.id .. "percik", "percik_petir", f * CF(0, 1, 0), V(a.lebar, 0.5, a.antara * 1.8), 14 * tutup, 0.8)
	end
end
Habis["petir:segitiga2"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	for i = -1, 1, 2 do
		local q = (f * CF(0, 3, i * e.angka.antara)).Position
		kit:partikel("kilat_petir", q, 1, ATAS, 0.9)
		kit:partikel("percik_petir", q, 14, ATAS, 1.1)
	end
	kit:bunyi("petir", p, 0.6)
	return true
end

-- ---------- Tembok Raksasa: tebing yang menjalar dari tengah ke dua ujung arena ----------
Gambar["tanah:segitiga2"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local f = hadap(p, e.arah)
	local tutup = sisa(umur, a.lama, 0.5)
	local n = math.max(6, math.floor(a.lebar / 6.2))
	local g0 = goyah(kit, e)
	for i = 1, n do
		local x = ((i - 0.5) / n - 0.5) * a.lebar
		-- tumbuh berurutan dari tengah, tiap ruas naik sambil melewati tingginya sedikit
		local v = (umur - 0.011 * math.abs(x)) / 0.42
		if v > 0 then
			local naik = kenyal(v) * tutup
			local L = a.lebar / n
			local H = a.tinggi * (0.78 + 0.34 * acak(i * 3 + e.id % 5)) * naik
			local q = pijak(kit, (f * CF(x, 0, 0)).Position)
			local g = CF(q) * f.Rotation * CF(g0 * 0.1 * sin(t * 60 + i), 0, 0.9 * (acak(i + 2) - 0.5))
			local miring = 0.05 * (acak(i + 9) - 0.5)
			kit:utuh("pilar", if i % 3 == 0 then "batu_tua" else "batu", g * CF(0, -0.6, 0) * PUTAR(0, i * 1.3, miring), V(L * 0.66, H / 4.1, 3.1))
			kit:utuh("pilar", "batu_tua", g * CF(L * 0.4, -0.6, 0.9) * PUTAR(0, i * 2.1 + 1, -miring), V(L * 0.5, H / 4.1 * 0.84, 2.6))
			-- undakan dan bongkah di kakinya
			local s = 1.2 + 0.9 * acak(i + 5)
			kit:utuh("batu", "batu_tua", g * CF(-L * 0.2, s * 0.35, -2.9) * PUTAR(i, i * 2, 0), V(s, s * 0.8, s) * math.min(1, naik))
			if i % 2 == 0 then
				kit:utuh("lempeng", "batu", g * CF(0, H * 0.52, -2.5) * PUTAR(0.25, 0, 0.2 * (acak(i) - 0.5)), V(L * 0.34, H * 0.12, 0.8))
				-- rumput di bibir tebing
				kit:utuh("gugus", "daun", g * CF(0, H * 0.96, -0.4) * PUTAR(0, i, 0), V(0.9, 0.42, 0.9) * math.min(1, naik))
			end
			alas(kit, "rengkah", q, L * 1.15, i, tutup)
			if v < 1.1 then
				kit:sembur(e.id .. "naik" .. i, "debu_tanah", CF(q + V(0, 1, 0)), V(L, 0.6, 6), 18, 1.1)
			end
			if e:sekali("ruas" .. i) then
				kit:partikel("kerikil", q + V(0, 2, 0), 7, ATAS, 1.3)
				kit:getar(0.3, q)
				if i % 3 == 0 then
					kit:bunyi("tanah", q, 0.8)
				end
			end
		end
	end
	kit:sembur(e.id .. "runtuhan", "kerikil", f * CF(0, a.tinggi * 0.8, -2.5) * PUTAR(pi, 0, 0), V(a.lebar, 0.4, 1), 12 * tutup, 0.8)
end
Habis["tanah:segitiga2"] = function(kit, e, p, kini)
	local f = hadap(p, e.arah)
	local n = math.floor(e.angka.lebar / 14)
	for i = 1, n do
		roboh(kit, e, kini + 0.05 * i, (f * CF(((i - 0.5) / n - 0.5) * e.angka.lebar, 0, 0)).Position, 14, 15)
	end
	kit:getar(0.6, p)
	return true
end

-- ================== Jam: waktu ==================
-- ---------- Bom Waktu: jam pasir bara yang berputar di udara ----------
Gambar["api:jampasir"] = function(kit, e, umur, m, t)
	local p, s = e.letak, kenyal(umur / 0.12)
	local f = CFrame.lookAt(p, p + e.arah)
	jamPasir(kit, f * PUTAR(-t * 9, 0, 0), 1.05 * s, 0.6, "api_pusar", "api_inti", "besi_hitam", t)
	for i = 1, 4 do
		lidahKe(kit, p - e.arah * 0.5, -e.arah + V(0.3 * cos(i * 1.571 + t * 7), 0.3 * sin(i * 1.571 + t * 7), 0), 3.4, t, i)
	end
	kit:utuh("alas", "lingkar_api", f * CF(0, 0, 0.6) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 6, 0), V(2, 4, 2) * s)
	kit:sembur(e.id .. "bara", "bara", f * PUTAR(pi / 2, 0, 0), V(1, 0.3, 1), 30, 0.9)
	kit:sembur(e.id .. "asap", "asap", f * PUTAR(pi / 2, 0, 0), V(0.6, 0.3, 0.6), 6, 0.4)
end
Habis["api:jampasir"] = function(kit, e, p, kini)
	kit:partikel("kilat", p, 1, ATAS, 0.7)
	kit:partikel("percik", p, 10, ATAS, 0.8)
	e.sisa:tambah("cincin", kini, { p = p, r = 4, arah = e.arah, rupa = "api_pusar" })
	kit:bunyi("kena", p, 0.6)
	return true
end
Gambar["G.bomwaktu"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	if e:sekali("ledak") then
		hantam(kit, e, p + V(0, 2.5, 0), "api", a.r * 1.25, 2)
		e.sisa:pecah(kit, kit.kini, p + V(0, 3, 0), { "api" }, a.r)
		e.sisa:tambah("mahkota", kit.kini, { p = p, r = a.r * 0.75, elemen = { "api" }, n = 12 })
		e.sisa:tambah("batu", kit.kini, { p = p, r = 4 })
		for i = 0, 1 do
			e.sisa:tambah("cincin", kit.kini + 0.06 * i, { p = p + V(0, 3, 0), r = a.r * (1.5 - 0.4 * i), arah = if i == 0 then ATAS else V(0, 0, 1), rupa = "api_pusar" })
		end
	end
	-- muka jam yang terbakar di tanah: dua belas tanda dan dua jarum yang berhenti
	local v = 1 - umur / a.lama
	alas(kit, "lingkar_api", p, a.r, 0, v, 0.35)
	alas(kit, "cahaya_api", p, a.r * 1.4, 0, v, 0.25)
	for i = 1, 12 do
		local w = i * pi / 6
		Hiasan.api(kit, CF(pijak(kit, p + V(cos(w) * a.r * 0.92, 0, sin(w) * a.r * 0.92))), (if i % 3 == 0 then 5 else 3) * v, t, i)
	end
	for i = 0, 1 do
		local d = V(cos(1.2 + i * 2.2), 0, sin(1.2 + i * 2.2))
		local L = a.r * (0.8 - 0.3 * i)
		kit:utuh("bola", "retak_api", CFrame.lookAt(p + d * L / 2 + V(0, 0.6, 0), p + d * L + V(0, 0.6, 0)), V(0.22, 0.08, L / 2), v)
	end
end
Habis["G.bomwaktu"] = ya

-- ---------- Angin Kemarin: bayangan-bayangan sendiri yang ditarik mundur ----------
Gambar["angin:jampasir"] = function(kit, e, umur, m, t)
	local badan = if e.badan then e.badan.Position else e.letak
	local ke = e.ke or e.asal
	local d = ke - e.asal
	local u = math.clamp(umur / e.angka.lama, 0, 1)
	-- bayangan berjajar dari sekarang ke tiga detik lalu, padam begitu dilewati
	local n = math.clamp(math.floor(d.Magnitude / 5) + 2, 2, 7)
	for i = 0, n do
		local v = i / n
		local pudar = if v < u then math.max(0, 1 - (u - v) * 3) else 0.9
		if pudar > 0.03 then
			local q = e.asal + d * v
			kit:utuh("patung", if i == n then "angin_tebas" else "hampa_isi", hadap(pijak(kit, q), if d.Magnitude > 1 then -d else e.arah), V(0.85, 0.85, 0.85), pudar)
		end
	end
	if d.Magnitude > 2 then
		local f = CFrame.lookAt(badan, badan + d)
		kit:utuh("heliks", "angin_tebas", f * CF(0, 0, -2) * PUTAR(pi / 2, 0, 0) * PUTAR(0, -t * 20, 0), V(1.6, 1.7, 1.6))
		kit:utuh("rok", "angin_pusar", f * PUTAR(pi / 2, 0, 0) * PUTAR(0, -t * 16, 0), V(2.4, 7, 2.4), 0.85)
		kit:sembur(e.id .. "gores", "gores", f * PUTAR(-pi / 2, 0, 0), V(3, 0.4, 4), 60, 1.6)
	end
	-- muka jam di tempat tujuannya, jarumnya berputar mundur
	local kaki = pijak(kit, ke)
	alas(kit, "lingkar_angin", kaki, 4.4, t * 5, 1, 0.3)
	alas(kit, "cahaya_angin", kaki, 5, 0, 0.9, 0.2)
	for i = 0, 1 do
		local w = -t * (16 - 10 * i)
		local a = V(cos(w), 0, sin(w))
		local L = 3.6 - 1.2 * i
		kit:utuh("bola", "lingkar_putih", CFrame.lookAt(kaki + a * L / 2 + V(0, 0.5, 0), kaki + a * L + V(0, 0.5, 0)), V(0.13, 0.06, L / 2))
	end
	for i = 1, 8 do
		local w = i * pi / 4
		kit:utuh("serpih", "daun", CF(kaki + V(cos(w) * 3.9, 0.5, sin(w) * 3.9)) * PUTAR(0, -w, 1.571), V(0.5, 0.9, 0.35))
	end
	kit:sembur(e.id .. "daun", "daun", CF(badan), V(3, 4, 3), 26, 1.1)
end
Habis["angin:jampasir"] = function(kit, e, p, kini)
	local q = e.ke or p
	hantam(kit, e, pijak(kit, q) + V(0, 1, 0), "angin", 6, 0.8)
	e.sisa:tambah("angin", kini, { p = q, r = 5 })
	e.sisa:tambah("cincin", kini, { p = q, r = 7, arah = ATAS, rupa = "angin_pusar" })
	return true
end

-- ---------- Detik Beku: salju berhenti di udara, jarum jam membeku ----------
Gambar["es:jampasir"] = function(kit, e, umur, m, t)
	local a = e.angka
	local p = pijak(kit, e.letak)
	local buka = rampas((umur - 0.02) / 0.3)
	local lepas = lunak((umur - a.lama + 0.25) / 0.25)
	local R = a.r * buka
	alas(kit, "cahaya_es", p, R * 1.15, 0, 1 - lepas, 0.2)
	alas(kit, "lingkar_es", p, R, 0.15 * umur, 1 - lepas, 0.34)
	alas(kit, "beku", p, R * 0.97, e.id, 0.8)
	-- kubah tipis yang membatasi waktunya
	kit:utuh("kubah", "es_kaca", CF(p) * PUTAR(0, 0.3 * umur, 0), V(R, R * 0.82, R), 0.42 * (1 - lepas))
	-- muka jam: tanda jam dari kristal, jarumnya melambat lalu berhenti
	for i = 1, 12 do
		local w = i * pi / 6
		local s = (if i % 3 == 0 then 1.25 else 0.75) * kenyal((umur - 0.02 * i) / 0.25)
		kit:utuh("kristal", if i % 3 == 0 then "es_terang" else "es", CF(pijak(kit, p + V(cos(w) * R * 0.9, 0, sin(w) * R * 0.9)) - V(0, 0.2, 0)) * PUTAR(sin(w) * 0.3, w, -cos(w) * 0.3), V(s, s * 0.62, s))
	end
	local henti = 2.4 * rampas(umur / 0.7)
	for i = 0, 1 do
		local w = e.id + henti * (3 - 2 * i) + i
		local d = V(cos(w), 0, sin(w))
		local L = R * (0.74 - 0.28 * i)
		kit:utuh("tombak", if i == 0 then "es_terang" else "es", CFrame.lookAt(p + d * L * 0.45 + V(0, 0.75 + 0.3 * i, 0), p + d * L + V(0, 0.75 + 0.3 * i, 0)), V(0.9 + 0.4 * i, 0.5, L / 3.1), 1 - lepas)
	end
	kit:utuh("permata", "es_terang", CF(p + V(0, 1.2, 0)), V(0.9, 0.7, 0.9) * buka, 1 - lepas)
	-- kepingan salju yang diam menggantung; jatuh serentak saat waktunya jalan lagi
	for i = 1, 22 do
		local w, r = i * 2.4, R * math.sqrt(acak(i)) * 0.92
		local y = 1.2 + 8 * acak(i + 30) * math.sqrt(math.max(0.05, 1 - (r / a.r) ^ 2))
		local s = (0.38 + 0.4 * acak(i + 11)) * buka
		kit:utuh("serpih", "es_terang", CF(p + V(cos(w) * r, y * (1 - 0.7 * lepas), sin(w) * r)) * PUTAR(i, i * 2 + 0.1 * umur, i * 0.7), V(s, s * 1.5, s))
	end
	if umur < 0.35 then
		kit:sembur(e.id .. "hembus", "kabut", CF(p + V(0, 1, 0)), V(R * 1.5, 0.6, R * 1.5), 60, 1.1)
	end
	if e:sekali("berhenti") then
		kit:partikel("kilat_es", p + V(0, 3, 0), 1, ATAS, 1.4)
		kit:partikel("gelombang_es", p + V(0, 0.5, 0), 1, ATAS, a.r / 9)
		e.sisa:tambah("cincin", kit.kini, { p = p + V(0, 3, 0), r = a.r, arah = ATAS, rupa = "es_pusar" })
		kit:bunyi("es", p, 1)
	end
end
Habis["es:jampasir"] = function(kit, e, p, kini)
	local q = pijak(kit, p)
	e.sisa:tambah("es", kini, { p = q + V(0, 6, 0), r = 10, n = 18 })
	e.sisa:tambah("cincin", kini, { p = q + V(0, 2, 0), r = e.angka.r * 1.2, arah = ATAS, rupa = "es_pusar" })
	kit:partikel("keping", q + V(0, 4, 0), 24, ATAS, 1.2)
	kit:bunyi("pecah", q, 0.8)
	return true
end

-- ---------- Gema Kilat: sepasang tangan bayangan mengulang gerak tadi ----------
Gambar["petir:jampasir"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka.gemaUlang
	local u = math.clamp(umur / a[1], 0, 1)
	local tutup = sisa(umur, e.angka.lama, 0.18)
	-- tangan besar tembus pandang: tertarik ke belakang, lalu menghentak ke depan
	local hentak = lunak((u - 0.86) / 0.14)
	for sisi = -1, 1, 2 do
		local z = 1.6 + 1.6 * rampas(u) * (1 - hentak) - 5.4 * hentak
		local g = f * CF(sisi * (3.1 - 0.9 * hentak), 0.9 + 0.3 * sin(t * 2.4 + sisi), z) * PUTAR(0.1, sisi * 0.12, -sisi * 0.3)
		local s = 0.82 * kenyal(umur / 0.3) * tutup
		kit:utuh("kepalan", "petir_pusar2", g, V(s, s, s), 0.75)
		kit:utuh("kepalan", "arus", g, V(s, s, s) * 0.93, 0.35 + 0.5 * hentak)
		kit:utuh("gelang", "retak_petir", g * CF(0, 0, 1.6 * s) * PUTAR(pi / 2, 0, 0) * PUTAR(0, t * 4, 0), V(0.75, 0.9, 0.75) * s)
		-- benang yang menghubungkannya ke tangan sendiri
		sambung(kit, (f * CF(sisi * 1.4, 0.2, 0)).Position, g.Position, 0.28, t, sisi + 5)
	end
	-- lingkaran mantra yang diulang, berisi warna elemennya
	local g = f * CF(0, 1.4, 2.6)
	local kode = e.kodeUlang
	local isi = if kode then e.elemenUlang else { "petir" }
	for i, el in isi do
		kit:utuh("alas", Hiasan.CORAK[el].lingkar, g * CF(0, 0, 0.3 * i) * PUTAR(pi / 2, 0, 0) * PUTAR(0, -t * (2 + i), 0), V(3.3 - 0.8 * i, 3, 3.3 - 0.8 * i) * tutup)
	end
	-- jarum hitung mundurnya
	for i = 1, 8 do
		if i / 8 > u then
			local w = i * pi / 4 + pi / 2
			kit:utuh("bola", "retak_petir", g * CF(cos(w) * 2.9, sin(w) * 2.9, 0), V(0.2, 0.2, 0.2))
		end
	end
	alas(kit, "lingkar_petir", kaki, 3.4 * tutup, -t * 2, 0.9, 0.3)
	alas(kit, "lingkar_petir", kaki, 3.4 + 4 * (1 - u), t * 1.5, 0.7 * tutup, 0.36)
	kit:sembur(e.id .. "sengat", "sengat", f * CF(0, 0.6, 1.6), V(6, 3, 2), 14 * tutup, 0.7)
	local k = e.ketukan[1]
	if baru(e, k) then
		kit:partikel("kilat_petir", (f * CF(0, 0.8, -2.5)).Position, 1, ATAS, 1.3)
		e.sisa:tambah("cincin", kit.kini, { p = (f * CF(0, 0.8, -2.5)).Position, r = 6, arah = f.LookVector, rupa = "petir_pusar2" })
		kit:bunyi("petir", f.Position, 0.8)
	end
end
Habis["petir:jampasir"] = function(kit, e, p, kini)
	kit:partikel("percik_petir", tubuh(kit, e).Position, 10, e.arah, 0.9)
	return true
end

-- ---------- Pasir Waktu: jam pasir emas di atas kepala, pasirnya mengalir ke benda sendiri ----------
Gambar["tanah:jampasir"] = function(kit, e, umur, m, t)
	local f, kaki = tubuh(kit, e)
	local a = e.angka
	local tutup = sisa(umur, a.lama, 0.3)
	local s = kenyal(umur / 0.25) * tutup
	-- dibalik setengah putaran, lalu pasirnya turun
	local balik = pi * lunak((umur - 0.15) / 0.4)
	local g = CF(f.Position + V(0, 6.2, 0)) * PUTAR(0, t * 0.8, 0) * PUTAR(0, 0, balik)
	jamPasir(kit, g, 1.9 * s, math.clamp(if balik > 1.5 then 1 - (umur - 0.35) / 1.2 else 0.15, 0, 1), "tanah_pusar", "emas", "batu", t)
	kit:utuh("rok", "tanah_pusar", CF(g.Position) * PUTAR(0.15, t * 6, 0), V(3.4, 1.8, 3.4) * s, 0.8)
	-- aliran pasir melengkung ke tiap benda yang waktunya dipanjangkan
	for i, q in e.tujuan or {} do
		local ke = pijak(kit, q.p) + V(0, 2.5, 0)
		local dari = g.Position
		for j = 1, 9 do
			local v = (j / 9 + t * 1.3) % 1
			if v < (umur - 0.3) * 2.4 then
				local r = dari:Lerp(ke, v) + V(sin(v * 9 + t * 4) * 0.6, 7 * sin(pi * v), cos(v * 9 + t * 4) * 0.6)
				local d = (ke - dari) + V(0, 7 * pi * cos(pi * v), 0)
				kit:utuh("bola", "emas", CFrame.lookAt(r, r + d), V(0.26, 0.2, 0.85) * tutup)
			end
		end
		alas(kit, "lingkar_tanah", ke, 5 + 1.5 * sin(t * 5), t * 2, 0.9 * tutup, 0.4)
		kit:sembur(e.id .. "tiba" .. i, "kerlip", CF(ke), V(6, 4, 6), 14 * tutup, 0.9)
	end
	alas(kit, "lingkar_tanah", kaki, 3.8 * s, t * 1.2, 0.95, 0.3)
	alas(kit, "cahaya_tanah", kaki, 5.5 * s, 0, 0.8, 0.2)
	kit:sembur(e.id .. "pasir", "pasir", CF(g.Position - V(0, 2.4, 0)) * PUTAR(pi, 0, 0), V(1.2, 0.3, 1.2), 30 * tutup, 0.8)
	kit:sembur(e.id .. "kerlip", "kerlip", CF(g.Position), V(4, 5, 4), 12 * tutup, 0.8)
	if e:sekali("balik") then
		kit:bunyi("tanah", f.Position, 0.6)
	end
end
Habis["tanah:jampasir"] = function(kit, e, p, kini)
	local q = tubuh(kit, e).Position + V(0, 6, 0)
	kit:partikel("kerlip", q, 16, ATAS, 1.1)
	kit:partikel("pasir", q, 12, ATAS, 1)
	return true
end

return { Gambar = Gambar, Habis = Habis }

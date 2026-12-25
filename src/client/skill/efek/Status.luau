--!strict
-- Tanda status di badan yang kena: terbakar, beku, lambat, retak, licin, terangkat, kabur, basah, gesit, perisai. Dipakai boneka dan petarung.
local Hiasan = require(script.Parent.Hiasan) :: any
local V = Vector3.new
local PUTAR = CFrame.Angles

local Status = {}
-- lama tampilnya di HP, sama dengan aturan server
Status.LAMA = { Terbakar = 3, Lambat = 1.5, Beku = 1.2, Licin = 1, Retak = 4, Tertarik = 0.5, Terangkat = 0.8, Kabur = 1.5, Basah = 4, Gesit = 3, Perisai = 6, Tersetrum = 0.7, Terikat = 2.2 } :: { [string]: number }

function Status.punya(b: any, nama: string, kini: number): boolean
	local s = b.status[nama]
	return s ~= nil and s > kini
end
local punya = Status.punya

-- daftar = nama status dari server
function Status.beri(b: any, daftar: { string }, kini: number)
	for _, nama in daftar do
		if Status.LAMA[nama] then
			b.status[nama] = math.max(b.status[nama] or 0, kini + Status.LAMA[nama])
		end
	end
end

-- tegak = tempat berpijak, arah atasnya ikut miring badan; dasar = titik di lantai; s = ukuran badan (boneka kecil 1)
function Status.gambar(kit: any, b: any, tegak: CFrame, dasar: Vector3, s: number, kini: number)
	local id = tostring(b.id)
	local acak = b.id % 7
	local cf = CFrame.new(dasar)
	if punya(b, "Terbakar", kini) then
		for i = 1, 3 do
			local a = i * 2.094 + 0.5
			local r = 0.8 * s
			Hiasan.api(kit, tegak * CFrame.new(math.cos(a) * r, (1.3 + 0.8 * (i % 3)) * s, math.sin(a) * r), 2.3 * s, kini, i + acak)
		end
		local kotak = tegak * CFrame.new(0, 2.6 * s, 0)
		kit:sembur("status" .. id .. "api", "kobar", kotak, V(1.6, 2.6, 1.6) * s, 11, 0.41 * s)
		kit:sembur("status" .. id .. "bara", "bara", kotak, V(1.6, 2.6, 1.6) * s, 8, 0.8)
		kit:sembur("status" .. id .. "asap", "asap", kotak * CFrame.new(0, 2.4 * s, 0), V(1, 0.5, 1) * s, 2.5, 0.5)
		Hiasan.alas(kit, "cahaya_api", dasar, 4 * s, 0, 0.7, 0.25)
	end
	if punya(b, "Beku", kini) then
		-- terkurung kristal
		for i = 1, 6 do
			local a = i * 1.047 + acak
			local r = 1.0 * s
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * r, -0.2, math.sin(a) * r) * PUTAR(-math.sin(a) * 0.10, a, math.cos(a) * 0.10), V(0.95, (1.45 + 0.35 * (i % 3)), 0.95) * s)
		end
		Hiasan.alas(kit, "beku", dasar, 3 * s, acak, 1, 0.2)
		kit:sembur("status" .. id .. "kabut", "kabut", cf * CFrame.new(0, 1.3, 0), V(3, 0.5, 3) * s, 5, 0.6)
	elseif punya(b, "Lambat", kini) then
		for i = 1, 5 do
			local a = i * 1.257 + acak
			kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * 1.15 * s, -0.15, math.sin(a) * 1.15 * s) * PUTAR(math.sin(a) * 0.4, a, -math.cos(a) * 0.4), V(0.5, 0.42 + 0.12 * (i % 3), 0.5) * s)
		end
		Hiasan.alas(kit, "beku", dasar, 2.3 * s, acak, 0.8, 0.2)
	end
	if punya(b, "Retak", kini) then
		-- garis retak putih menempel di depan dan belakang badan
		for _, sisi in { -1, 1 } do
			kit:utuh("retak", "putih", tegak * CFrame.new(0, 2.9 * s, sisi * 0.86 * s) * PUTAR(1.571, 0, 0), V(0.95, 2.2, 1.25) * s)
		end
	end
	if punya(b, "Terangkat", kini) then
		kit:sembur("status" .. id .. "naik", "gores", tegak, V(2, 0.5, 2) * s, 26, 1.1)
		kit:utuh("rok", "angin_pusar", CFrame.new(tegak.Position) * PUTAR(math.pi, kini * 13, 0), V(1.5, 2.6, 1.5) * s, 0.7)
	end
	if punya(b, "Kabur", kini) then
		kit:sembur("status" .. id .. "uap", "uap", tegak * CFrame.new(0, 4.8 * s, 0), V(1.2, 0.6, 1.2) * s, 9, 0.24 * s)
	end
	if punya(b, "Basah", kini) then
		kit:sembur("status" .. id .. "tetes", "tetes", tegak * CFrame.new(0, 3 * s, 0) * PUTAR(math.pi, 0, 0), V(1.8, 2.4, 1.8) * s, 14, 0.5)
		Hiasan.alas(kit, "genangan", dasar, 2 * s, acak, 0.8, 0.2)
	end
	if punya(b, "Gesit", kini) then
		Hiasan.alas(kit, "lingkar_angin", dasar, 1.9 * s, -kini * 6, 0.9, 0.2)
		kit:sembur("status" .. id .. "gesit", "gores", tegak * CFrame.new(0, 1.2 * s, 0), V(1.4, 1.6, 1.4) * s, 10, 0.7)
	end
	if punya(b, "Perisai", kini) then
		-- dua gelang bening yang mengitari badan
		for i = 0, 1 do
			kit:utuh("rok", if i == 0 then "es_pusar" else "angin_pusar", CFrame.new(tegak.Position + V(0, (2.9 - 2.4 * i) * s, 0)) * PUTAR(i * math.pi * 0, kini * (4 - 8 * i), 0), V(2.3, 3.1, 2.3) * s, 0.75)
		end
		Hiasan.alas(kit, "lingkar_es", dasar, 2.6 * s, kini * 2, 0.9, 0.2)
	end
	if punya(b, "Tersetrum", kini) then
		-- busur yang menggelepar di sekujur badan, dan mantra yang putus di atas kepala
		for i = 1, 3 do
			local g = math.floor(kini * 14) * 2.3 + i * 5.1 + acak
			local a1, a2 = Hiasan.acak(g) * 6.28, Hiasan.acak(g + 1) * 6.28
			local dari = (tegak * CFrame.new(math.cos(a1) * 1.1 * s, (0.6 + 4 * Hiasan.acak(g + 2)) * s, math.sin(a1) * 1.1 * s)).Position
			Hiasan.sambung(kit, dari, (tegak * CFrame.new(math.cos(a2) * 1.2 * s, (0.6 + 4 * Hiasan.acak(g + 3)) * s, math.sin(a2) * 1.2 * s)).Position, 0.2, kini, i)
		end
		kit:sembur("status" .. id .. "setrum", "sengat", tegak * CFrame.new(0, 2.6 * s, 0), V(2, 4, 2) * s, 22, 0.62 * s)
	end
	if punya(b, "Terikat", kini) then
		-- tali kilat dari kaki ke empat titik di tanah
		for i = 1, 4 do
			local a = i * 1.571 + acak
			local q = dasar + V(math.cos(a), 0, math.sin(a)) * 3.4 * s
			Hiasan.sambung(kit, V(q.X, kit.tinggi(q.X, q.Z) + 0.1, q.Z), tegak.Position + V(0, 1.6 * s, 0), 0.25, kini, i)
		end
		Hiasan.alas(kit, "lingkar_petir", dasar, 3.6 * s, kini * 2, 0.9, 0.2)
	end
	if punya(b, "Licin", kini) then
		Hiasan.alas(kit, "beku", dasar, 2 * s, acak, 0.9, 0.2)
	end
end

return Status

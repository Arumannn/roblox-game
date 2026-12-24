--!strict
-- Boneka latihan di HP ini: gerak halus, goyang saat kena, status di badan, tumbang dan berdiri lagi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local bersama = ReplicatedStorage:WaitForChild("Skill")
local Arena = require(bersama:WaitForChild("Arena")) :: any
local Hiasan = require(script.Parent.efek.Hiasan) :: any
local lunak, kenyal = Hiasan.lunak, Hiasan.kenyal

local V = Vector3.new
local PUTAR = CFrame.Angles
local LAMA = { Terbakar = 3, Lambat = 1.5, Beku = 1.2, Licin = 1, Retak = 4 }

local Boneka = {}
Boneka.__index = Boneka

function Boneka.baru(kit: any): any
	local daftar = {}
	for _, b in Arena.BONEKA do
		local p = Arena.dunia(b.x, b.z)
		daftar[b.id] = {
			id = b.id, jenis = b.jenis, skala = b.skala, hadap = math.rad(b.hadap), darah = b.darah, maks = b.darah,
			x = p.X, z = p.Z, tx = p.X, tz = p.Z, status = {} :: { [string]: number },
			miring = Vector3.zero, laju = Vector3.zero, jatuh = nil, bangun = -9, arahJatuh = V(0, 0, -1), kejut = -9, tembak = -9,
		}
	end
	return setmetatable({ kit = kit, daftar = daftar }, Boneka)
end

function Boneka.geser(self: any, id: number, x: number, z: number)
	local b = self.daftar[id]
	if b then
		b.tx, b.tz = x, z
	end
end

function Boneka.kabar(self: any, k: any, kini: number)
	local b = self.daftar[k.s]
	if not b then
		return
	end
	if k.j == "kena" then
		b.darah = k.h
		for _, nama in k.st do
			if LAMA[nama] then
				b.status[nama] = math.max(b.status[nama] or 0, kini + LAMA[nama])
			end
		end
		b.kejut = kini
		-- dorongan pegas ke arah pukulan
		b.laju += V(k.x, 0, k.z) * math.clamp(1.6 + k.l * 0.28, 1.6, 6) / b.skala
	elseif k.j == "jatuh" then
		b.jatuh, b.status = kini, {}
		local d = V(k.x, 0, k.z)
		b.arahJatuh = if d.Magnitude > 0.1 then d.Unit else V(0, 0, -1)
	elseif k.j == "bangun" then
		b.jatuh, b.bangun, b.darah, b.status = nil, kini, b.maks, {}
		b.x, b.z, b.tx, b.tz = k.x, k.z, k.x, k.z
		b.miring, b.laju = Vector3.zero, Vector3.zero
	elseif k.j == "pulih" then
		b.darah = k.h
	elseif k.j == "tembak" then
		b.tembak = kini
	elseif k.j == "boneka" then
		b.x, b.z, b.tx, b.tz, b.darah = k.x, k.z, k.x, k.z, k.h
		b.jatuh = if k.jatuh then kini - 1 else nil
	end
end

local function punya(b: any, nama: string, kini: number): boolean
	local s = b.status[nama]
	return s ~= nil and s > kini
end
Boneka.punya = punya

function Boneka.kepala(self: any, b: any): Vector3
	return V(b.x, self.kit.tinggi(b.x, b.z) + 6.6 * b.skala, b.z)
end

function Boneka.gambar(self: any, kini: number, dt: number)
	local kit = self.kit
	for _, b in self.daftar do
		local ikut = 1 - math.exp(-dt * 14)
		b.x += (b.tx - b.x) * ikut
		b.z += (b.tz - b.z) * ikut
		local beku = punya(b, "Beku", kini)
		-- pegas teredam: goyang lalu tegak lagi; saat beku diam total
		if beku then
			b.laju = Vector3.zero
		else
			for _ = 1, 2 do
				local h = math.min(dt, 1 / 20) / 2
				b.laju += (b.miring * -140 - b.laju * 7) * h
				b.miring += b.laju * h
			end
		end
		local s = b.skala
		local dasar = V(b.x, kit.tinggi(b.x, b.z), b.z)
		local cf = CFrame.new(dasar)
		local tumbang = 0
		if b.jatuh then
			-- tumbang ke belakang, memantul kecil di tanah
			local u = math.clamp((kini - b.jatuh) / 0.45, 0, 1)
			tumbang = u * u * 1.45
			if u >= 1 then
				local v = math.clamp((kini - b.jatuh - 0.45) / 0.3, 0, 1)
				tumbang = 1.45 - 0.16 * math.sin(v * math.pi)
			end
		end
		local besar = if b.jatuh then 1 else kenyal((kini - b.bangun) / 0.4)
		local arah = if b.jatuh then b.arahJatuh else (if b.miring.Magnitude > 1e-3 then b.miring.Unit else V(0, 0, -1))
		local sudut = if b.jatuh then tumbang else math.min(b.miring.Magnitude, 0.5)
		local sumbu = V(arah.Z, 0, -arah.X)
		local tegak = cf * CFrame.fromAxisAngle(sumbu, sudut)
		local badan = tegak * PUTAR(0, b.hadap, 0)
		-- penyet sesaat saat kena
		local k = math.clamp((kini - b.kejut) / 0.16, 0, 1)
		local pipih = 1 - 0.10 * math.sin(k * math.pi)
		kit:utuh("boneka", "kayu", badan, V(s * (2 - pipih), s * pipih, s * (2 - pipih)) * math.max(0.05, besar))
		if b.jenis == "penembak" and not b.jatuh then
			-- tanda di dada yang memerah sebelum menembak
			local isi = lunak(1 - (kini - b.tembak) / 0.5)
			kit:utuh("permata", if isi > 0.05 then "retak_api" else "panah", badan * CFrame.new(0, 3.05 * s, -0.86 * s) * PUTAR(1.57, 0, 0), V(0.5, 0.22, 0.5) * s * (1 + 0.5 * isi))
		end
		if b.jatuh then
			continue
		end
		if punya(b, "Terbakar", kini) then
			for i = 1, 3 do
				local a = i * 2.094 + 0.5
				local r = 0.8 * s
				Hiasan.api(kit, tegak * CFrame.new(math.cos(a) * r, (1.3 + 0.8 * (i % 3)) * s, math.sin(a) * r), 2.3 * s, kini, i + b.id)
			end
			local kotak = tegak * CFrame.new(0, 2.6 * s, 0)
			kit:sembur("boneka" .. b.id .. "api", "kobar", kotak, V(1.6, 2.6, 1.6) * s, 11, 0.41 * s)
			kit:sembur("boneka" .. b.id .. "bara", "bara", kotak, V(1.6, 2.6, 1.6) * s, 8, 0.8)
			kit:sembur("boneka" .. b.id .. "asap", "asap", kotak * CFrame.new(0, 2.4 * s, 0), V(1, 0.5, 1) * s, 2.5, 0.5)
			Hiasan.alas(kit, "cahaya_api", dasar, 4 * s, 0, 0.7, 0.25)
		end
		if beku then
			-- terkurung kristal
			for i = 1, 6 do
				local a = i * 1.047 + b.id
				local r = 1.0 * s
				kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * r, -0.2, math.sin(a) * r) * PUTAR(-math.sin(a) * 0.10, a, math.cos(a) * 0.10), V(0.95, (1.45 + 0.35 * (i % 3)), 0.95) * s)
			end
			Hiasan.alas(kit, "beku", dasar, 3 * s, b.id, 1, 0.2)
			kit:sembur("boneka" .. b.id .. "kabut", "kabut", cf * CFrame.new(0, 1.3, 0), V(3, 0.5, 3) * s, 5, 0.6)
		elseif punya(b, "Lambat", kini) then
			for i = 1, 5 do
				local a = i * 1.257 + b.id
				kit:utuh("kristal", if i % 2 == 0 then "es_terang" else "es", cf * CFrame.new(math.cos(a) * 1.15 * s, -0.15, math.sin(a) * 1.15 * s) * PUTAR(math.sin(a) * 0.4, a, -math.cos(a) * 0.4), V(0.5, 0.42 + 0.12 * (i % 3), 0.5) * s)
			end
			Hiasan.alas(kit, "beku", dasar, 2.3 * s, b.id, 0.8, 0.2)
		end
		if punya(b, "Retak", kini) then
			-- garis retak putih menempel di depan dan belakang badan
			for _, sisi in { -1, 1 } do
				kit:utuh("retak", "putih", badan * CFrame.new(0, 2.9 * s, sisi * 0.86 * s) * PUTAR(1.571, 0, 0), V(0.95, 2.2, 1.25) * s)
			end
		end
		if punya(b, "Licin", kini) then
			Hiasan.alas(kit, "beku", dasar, 2 * s, b.id, 0.9, 0.2)
		end
	end
	-- api unggun
	local u = Arena.dunia(Arena.UNGGUN.x, Arena.UNGGUN.z)
	kit:utuh("kayubakar", "kayu", CFrame.new(u), V(1, 1, 1))
	for i = 1, 4 do
		local a = i * 1.571
		Hiasan.api(kit, CFrame.new(u + V(math.cos(a) * 0.45, 0.3, math.sin(a) * 0.45)), 2.7 + 0.9 * Hiasan.acak(i), kini, i)
	end
	kit:sembur("unggun", "kobar", CFrame.new(u + V(0, 1.5, 0)), V(1, 0.4, 1), 9, 0.41)
	kit:sembur("unggunbara", "bara", CFrame.new(u + V(0, 1.6, 0)), V(1, 0.4, 1), 6, 0.8)
	Hiasan.alas(kit, "cahaya_api", u, 7, 0, 0.6, 0.15)
	kit:cahaya(u + V(0, 3, 0), Hiasan.CORAK.api.cahaya, 1.6, 22)
end

return Boneka

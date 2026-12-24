--!strict
-- Ancang-ancang: lingkaran sihir di kaki, tenaga elemen yang terkumpul mengitari badan, dan lingkaran waktu yang mengecil.
local Hiasan = require(script.Parent.efek.Hiasan) :: any
local lunak, kenyal, alas = Hiasan.lunak, Hiasan.kenyal, Hiasan.alas
local V = Vector3.new
local PUTAR = CFrame.Angles

local Racikan = {}

-- r: { k = daftar kunci skill, t = mulai, u = saat keluar, tambah = waktu tiap elemen masuk }, cf = badan tokoh, id = pemain
function Racikan.gambar(kit: any, r: any, cf: CFrame, kini: number, id: any)
	local n = #r.k
	local kaki = V(cf.X, kit.tinggi(cf.X, cf.Z), cf.Z)
	local sisa = math.clamp((r.u - kini) / 1.2, 0, 1)
	-- menjelang keluar, tenaganya merapat ke tangan
	local rapat = lunak((kini - (r.u - 0.2)) / 0.2)
	for i, kunci in r.k do
		local e = string.match(kunci, "^(%a+):") :: string
		local c = Hiasan.CORAK[e]
		local masuk = lunak((kini - r.tambah[i]) / 0.25)
		local a = kini * 5.5 + i * 6.283 / n
		local jari = (3.4 - 1.0 * masuk) * (1 - rapat * 0.85)
		local p = cf.Position + V(math.cos(a) * jari, 0.7 + 0.35 * math.sin(kini * 4 + i * 2) + rapat * 0.8, math.sin(a) * jari)
		local kunciSembur = "racik" .. tostring(id) .. e
		if e == "api" then
			kit:utuh("bola", "api_bola", CFrame.new(p) * PUTAR(kini * 5, kini * 4, 0), V(1, 1, 1) * 0.52 * masuk)
			Hiasan.api(kit, CFrame.new(p), 1.5 * masuk, kini, i)
			kit:sembur(kunciSembur, "bara", CFrame.new(p), V(0.6, 0.4, 0.6), 14, 0.8)
		elseif e == "angin" then
			kit:utuh("rok", "angin_pusar", CFrame.new(p - V(0, 0.3, 0)) * PUTAR(0.2, kini * 13, 0), V(0.85, 2.0, 0.85) * masuk)
			kit:utuh("rok", "angin_dua", CFrame.new(p) * PUTAR(math.pi, kini * 11, 0), V(0.7, 1.6, 0.7) * masuk, 0.8)
			kit:sembur(kunciSembur, "daun", CFrame.new(p), V(1, 0.5, 1), 5, 0.6)
		else
			kit:utuh("permata", "es_terang", CFrame.new(p) * PUTAR(0.3, kini * 4, 0.2), V(1, 1.25, 1) * 0.85 * masuk)
			for k = 1, 3 do
				local w = kini * 6 + k * 2.09
				kit:utuh("serpih", "es", CFrame.new(p + V(math.cos(w), 0.2 * math.sin(w * 2), math.sin(w)) * 1.05) * PUTAR(w, w, 0), V(0.4, 0.55, 0.4) * masuk)
			end
			kit:sembur(kunciSembur, "keping", CFrame.new(p), V(0.8, 0.5, 0.8), 10, 0.7)
		end
		kit:sembur(kunciSembur .. "pijar", c.pijar, CFrame.new(p), V(0.1, 0.1, 0.1), 20, 0.5 * masuk + 0.2)
		-- satu lingkaran sihir per elemen, yang baru membuka di luar yang lama
		alas(kit, c.lingkar, kaki, (3.4 + 1.1 * (i - 1)) * kenyal((kini - r.tambah[i]) / 0.3), kini * (if i % 2 == 0 then -1.4 else 1.4), 0.95, 0.05 + 0.08 * i)
		kit:cahaya(p, c.cahaya, 1.4, 14)
	end
	kit:sembur("racik" .. tostring(id) .. "serap", "serap", cf, V(8, 8, 8), 22 + 26 * (1 - sisa), 1)
	-- lingkaran waktu mengecil sampai jurusnya keluar
	alas(kit, "lingkar_putih", kaki, 1.2 + (3.6 + 1.1 * n) * sisa, -kini * 3, 0.75, 0.3)
end

return Racikan

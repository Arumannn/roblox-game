--!strict
-- Batu elemen yang mengitari tokoh selama meracik, dan lingkaran waktunya di tanah.
local Hiasan = require(script.Parent.efek.Hiasan) :: any
local lunak = Hiasan.lunak
local V = Vector3.new

local Racikan = {}

-- r: { k = daftar kunci skill, t = mulai, u = saat keluar, tambah = waktu tiap elemen masuk }, cf = badan tokoh
function Racikan.gambar(kit: any, r: any, cf: CFrame, kini: number)
	local n = #r.k
	local kaki = V(cf.X, kit.tinggi(cf.X, cf.Z), cf.Z)
	local sisa = math.clamp((r.u - kini) / 1.2, 0, 1)
	-- menjelang keluar, batu merapat ke tangan
	local rapat = lunak((kini - (r.u - 0.18)) / 0.18)
	for i, kunci in r.k do
		local e = string.match(kunci, "^(%a+):") :: string
		local c = Hiasan.CORAK[e]
		local masuk = lunak((kini - r.tambah[i]) / 0.25)
		local a = kini * 5.5 + i * 6.283 / n
		local jari = (3.4 - 1.0 * masuk) * (1 - rapat * 0.8)
		local p = cf.Position + V(math.cos(a) * jari, 0.7 + 0.35 * math.sin(kini * 4 + i * 2) + rapat * 0.8, math.sin(a) * jari)
		local b = 0.78 * masuk
		kit:utuh("permata", c.utama, CFrame.new(p) * CFrame.Angles(0.3, kini * 6, 0.2), V(b, b, b))
		if e == "api" then
			Hiasan.api(kit, CFrame.new(p + V(0, 0.15, 0)), 1.1 * masuk, kini, i)
		elseif e == "angin" then
			kit:utuh("pita", "angin_dua", CFrame.new(p) * CFrame.Angles(0.3, kini * 13, 0), V(0.75, 0.9, 0.75) * masuk)
		else
			kit:utuh("serpih", c.dua, CFrame.new(p + V(0, 0.75, 0)) * CFrame.Angles(0, kini * 5, 0), V(0.4, 0.4, 0.4) * masuk)
		end
		local lebar = 2.2 + 0.45 * (i - 1)
		kit:utuh("cincin", c.tanda, Hiasan.datar(kit, kaki, lebar, 0.22 + 0.05 * i), V(lebar, 7, lebar))
		kit:cahaya(p, c.cahaya, 1.2, 12)
	end
	-- lingkaran waktu mengecil sampai jurusnya keluar
	local w = 1.0 + 3.2 * sisa
	kit:utuh("cincin", "putih", Hiasan.datar(kit, kaki, w, 0.45), V(w, 8, w))
end

return Racikan

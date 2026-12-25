--!strict
-- Alat kecil yang dipakai semua gambar jurus: tempat berpijak, ayunan waktu, dan hantaman yang seragam.
local Hiasan = require(script.Parent.Hiasan) :: any

local Alat = {}
local V = Vector3.new
local ATAS = V(0, 1, 0)

function Alat.hadap(p: Vector3, arah: Vector3): CFrame
	local d = V(arah.X, 0, arah.Z)
	return if d.Magnitude > 1e-3 then CFrame.lookAt(p, p + d) else CFrame.new(p)
end
function Alat.pijak(kit: any, p: Vector3): Vector3
	return V(p.X, kit.tinggi(p.X, p.Z), p.Z)
end
-- cepat di awal, lalu menetap
function Alat.rampas(u: number): number
	u = math.clamp(u, 0, 1)
	return 1 - (1 - u) ^ 3
end
-- 1 selama hidup, turun ke 0 di "akhir" detik terakhirnya
function Alat.sisa(umur: number, lama: number, akhir: number): number
	return 1 - Hiasan.lunak((umur - lama + akhir) / akhir)
end

-- Hantaman satu elemen: kilat, cincin di tanah, serpihan, awan, cahaya, bunyi, getar. kuat 1 = skill biasa.
function Alat.hantam(kit: any, e: any, p: Vector3, elemen: string, r: number, kuat: number)
	local c = Hiasan.CORAK[elemen]
	local dasar = Alat.pijak(kit, p)
	kit:partikel(c.kilat, p, 1, ATAS, 0.9 * kuat + 0.2)
	if p.Y - dasar.Y < 5 then
		kit:partikel(c.gelombang, dasar + V(0, 0.5, 0), 1, ATAS, r / 9)
		if c.bekas and r > 2 then
			e.sisa:tambah("bekas", kit.kini, { p = dasar, r = r, rupa = c.bekas })
		end
	end
	kit:partikel(c.percik, p, math.floor(12 * kuat + 4), ATAS, 0.7 + 0.4 * kuat)
	kit:partikel(c.awan, p, math.floor(4 * kuat + 2), ATAS, 0.6 + 0.4 * kuat)
	kit:cahaya(p + V(0, 2, 0), c.cahaya, 2.5 + 2.5 * kuat, r * 3.5 + 8, 0.2)
	kit:bunyi(c.pecah, p, math.min(1, 0.5 + 0.3 * kuat))
	kit:getar(math.clamp(0.28 * kuat, 0.1, 1), p)
	if kuat >= 1 then
		kit:jeda(0.035 * kuat, p)
	end
end

-- Kilat dari langit ke titik p
function Alat.petirLangit(kit: any, e: any, p: Vector3, tinggi: number, tebal: number)
	local atas = p + V(tinggi * 0.18, tinggi, -tinggi * 0.12)
	e.sisa:tambah("kilat", kit.kini, { h = { atas, p }, tebal = tebal, umur = 0.34, langit = true })
end

return Alat

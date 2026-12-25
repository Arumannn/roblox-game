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

-- Telapak yang meracik: di depan dada pemiliknya, menghadap arah jurusnya
function Alat.telapak(e: any, maju: number?): CFrame
	local b = e.badan
	local p = if b then b.Position else e.asal
	local d = V(e.arah.X, 0, e.arah.Z)
	d = if d.Magnitude > 1e-3 then d.Unit elseif b then b.LookVector else V(0, 0, -1)
	return CFrame.lookAt(p + d * (maju or 1.7) + V(0, 0.7, 0), p + d * 20 + V(0, 0.7, 0))
end

-- Rantai dari a ke b: mata rantai yang bergantian rebah dan tegak, melendut sedikit
function Alat.rantai(kit: any, a: Vector3, b: Vector3, rupa: string, besar: number, t: number, lendut: number?)
	local d = b - a
	local jauh = d.Magnitude
	if jauh < 0.5 then
		return
	end
	local n = math.clamp(math.floor(jauh / (besar * 1.5)), 1, 26)
	local turun = (lendut or 0.04) * jauh
	local function titik(u: number): Vector3
		return a + d * u + V(0, -turun * 4 * u * (1 - u) + 0.12 * math.sin(u * 14 - t * 16) * besar, 0)
	end
	for i = 1, n do
		local p, q = titik((i - 0.5) / n), titik(math.min(1, (i - 0.2) / n))
		if (q - p).Magnitude > 1e-3 then
			kit:utuh("gelang", rupa, CFrame.lookAt(p, q) * CFrame.Angles(0, 0, if i % 2 == 0 then 0 else 1.571), V(besar * 0.52, besar * 1.1, jauh / n * 0.56))
		end
	end
end

-- Tanda di tanah tempat sesuatu akan jatuh: dua lingkaran yang menyempit berlawanan arah. u = 0 sampai 1
function Alat.isyarat(kit: any, p: Vector3, r: number, elemen: string, u: number, t: number)
	local c = Hiasan.CORAK[elemen]
	Hiasan.alas(kit, c.lingkar, p, r * (1.7 - 0.7 * u), t * 4, 1, 0.3)
	Hiasan.alas(kit, c.lingkar, p, r * (1.15 - 0.45 * u), -t * 6, 0.8, 0.4)
	Hiasan.alas(kit, c.cahayaTanah, p, r * (0.4 + 0.9 * u), 0, 1, 0.2)
end

-- Dinding atau pilar batu yang roboh
function Alat.roboh(kit: any, e: any, kini: number, p: Vector3, lebar: number, tinggi: number, rupa: string?)
	local d = V(e.arah.X, 0, e.arah.Z)
	e.sisa:tambah("runtuh", kini, { p = Alat.pijak(kit, p), arah = if d.Magnitude > 0.1 then d.Unit else V(0, 0, -1), lebar = lebar, tinggi = tinggi, rupa = rupa })
	kit:partikel("debu_tanah", p + V(0, tinggi * 0.4, 0), 7, ATAS, 1.2)
	kit:partikel("kerikil", p + V(0, tinggi * 0.5, 0), 14, ATAS, 1.2)
	kit:bunyi("tanah", p, 0.8)
end

return Alat

--!strict
-- Mengenali bentuk yang digambar jempol: garis, segitiga, lingkaran, zigzag, dan bintang (disimpan untuk mantra besar).
-- Cara kerjanya mengikuti Protractor (Li 2010): titik goresan dibandingkan berurutan dengan bentuk acuan pada putaran terbaiknya,
-- yang langsung didapat dari rumus. Di sini titik mulai, arah goresan, dan cermin juga bebas. Sebelum dibandingkan, gambarnya
-- diregangkan sampai sama lebar ke semua arah, jadi segitiga gepeng dan lingkaran lonjong tetap dikenali.
-- Tidak menyentuh Instance, jadi bisa dites di luar Roblox.
local Goresan = {}

export type Hasil = {
	nama: string?, -- bentuk yang dikenali, nil kalau tidak jelas
	mirip: string?, -- bentuk terdekat, juga saat gagal
	kedua: string?, -- saingannya kalau gambarnya ada di antara dua bentuk
	alasan: string?, -- "kecil", "antara", "asing"
	jarak: number, -- makin kecil makin mirip
}

Goresan.PERAN = { garis = "serang", segitiga = "tahan", lingkaran = "area", zigzag = "gerak" } :: { [string]: string }
Goresan.DAFTAR = { "garis", "segitiga", "lingkaran", "zigzag" }
Goresan.NAMA = { garis = "garis", segitiga = "segitiga", lingkaran = "lingkaran", zigzag = "zigzag", bintang = "bintang" } :: { [string]: string }
Goresan.DARI_PERAN = {} :: { [string]: string }
for bentuk, peran in Goresan.PERAN do
	Goresan.DARI_PERAN[peran] = bentuk
end

local N = 32 -- titik per gambar saat dicocokkan
local KECIL = 0.27 -- gambar terkecil, dibanding jari-jari lingkaran gambar
local LURUS = { 0.88, 0.72, 0.2 } -- jarak ujung ke ujung dibagi panjang goresan; yang lebih goyang boleh asal pipih
local BATAS = { lingkaran = 0.45, segitiga = 0.45, bintang = 0.45, zigzag = 0.62 } :: { [string]: number } -- lebih jauh dari ini berarti tidak mirip
local SELISIH = 0.03 -- dua bentuk yang bedanya kurang dari ini dianggap meragukan

type Titik = { Vector2 }

local function panjang(p: Titik): number
	local l = 0
	for i = 2, #p do
		l += (p[i] - p[i - 1]).Magnitude
	end
	return l
end

-- n titik berjarak sama sepanjang goresan
function Goresan.ratakan(p: Titik, n: number): Titik
	local langkah = panjang(p) / (n - 1)
	local hasil = { p[1] }
	if langkah <= 0 then
		return table.create(n, p[1])
	end
	local sisa = langkah
	for i = 2, #p do
		local a, b = p[i - 1], p[i]
		local d = (b - a).Magnitude
		while d >= sisa and #hasil < n do
			a = a:Lerp(b, sisa / d)
			table.insert(hasil, a)
			d = (b - a).Magnitude
			sisa = langkah
		end
		sisa -= d
	end
	while #hasil < n do
		table.insert(hasil, p[#p])
	end
	return hasil
end

-- getar kecil jempol dihaluskan
local function haluskan(p: Titik): Titik
	local h = table.clone(p)
	for i = 2, #p - 1 do
		h[i] = (p[i - 1] + p[i] * 2 + p[i + 1]) / 4
	end
	return h
end

-- sebaran titik: pusat, lalu tiga angka kovarian
local function sebaran(p: Titik): (Vector2, number, number, number)
	local c = Vector2.zero
	for _, q in p do
		c += q
	end
	c /= #p
	local xx, xy, yy = 0, 0, 0
	for _, q in p do
		local d = q - c
		xx += d.X * d.X
		xy += d.X * d.Y
		yy += d.Y * d.Y
	end
	return c, xx / #p, xy / #p, yy / #p
end

-- Diregangkan supaya sebarannya sama ke semua arah
local function regang(p: Titik): Titik
	local c, a, b, d = sebaran(p)
	local s = math.sqrt(math.max(1e-9, a * d - b * b))
	local t = math.sqrt(math.max(1e-9, a + d + 2 * s))
	-- akar matriks kovarian lalu dibalik; peregangannya dibatasi supaya gambar pipih tidak meledak
	local ma, mb, md = (a + s) / t, b / t, (d + s) / t
	local det = math.max(1e-9, ma * md - mb * mb)
	local h = {}
	for i, q in p do
		local v = q - c
		h[i] = Vector2.new((md * v.X - mb * v.Y) / det, (ma * v.Y - mb * v.X) / det)
	end
	return h
end

local function siapkan(p: Titik): Titik
	return regang(Goresan.ratakan(regang(p), N))
end

-- berapa derajat goresannya berbelok ke satu arah: lingkaran dan segitiga penuh sekitar 360, zigzag saling meniadakan
local function belok(p: Titik): number
	local q = Goresan.ratakan(p, 20)
	local jumlah, lalu = 0, nil :: number?
	for i = 2, #q do
		local d = q[i] - q[i - 1]
		if d.Magnitude > 1e-6 then
			local a = math.atan2(d.Y, d.X)
			if lalu then
				jumlah += (a - lalu + math.pi) % (2 * math.pi) - math.pi
			end
			lalu = a
		end
	end
	return math.abs(math.deg(jumlah))
end

-- ---------- bentuk acuan ----------
local function sudutan(n: number, lompat: number, putar: number): Titik
	local p = {}
	for i = 0, n do
		local a = putar + i * lompat * 2 * math.pi / n
		table.insert(p, Vector2.new(math.cos(a), math.sin(a)))
	end
	return p
end
local function gerigi(ruas: number): Titik
	local p = {}
	for i = 0, ruas do
		table.insert(p, Vector2.new(i / ruas * 2 - 1, if i % 2 == 0 then -0.6 else 0.6))
	end
	return p
end

-- Bentuk rapi untuk panduan dan lingkaran sihir, muat di lingkaran berjari-jari 1, y ke bawah
Goresan.RAPI = {
	garis = { Vector2.new(-0.62, 0.5), Vector2.new(0.62, -0.5) },
	segitiga = sudutan(3, 1, -math.pi / 2),
	lingkaran = sudutan(28, 1, -math.pi / 2),
	zigzag = { Vector2.new(0.42, -0.85), Vector2.new(-0.5, 0.02), Vector2.new(0.5, -0.02), Vector2.new(-0.42, 0.85) },
	bintang = sudutan(5, 2, -math.pi / 2),
} :: { [string]: Titik }

-- Titik yang sudah diregangkan, disimpan sebagai angka supaya hitungannya ringan; panjang keseluruhannya 1
type Awan = { x: { number }, y: { number } }
local function awan(p: Titik): Awan
	local q = siapkan(p)
	local c, xx, _, yy = sebaran(q)
	local k = 1 / math.sqrt((xx + yy) * #q)
	local x, y = table.create(N, 0), table.create(N, 0)
	for i, v in q do
		x[i], y[i] = (v.X - c.X) * k, (v.Y - c.Y) * k
	end
	return { x = x, y = y }
end

local TERTUTUP = { lingkaran = { awan(sudutan(48, 1, 0)) }, segitiga = { awan(Goresan.RAPI.segitiga) }, bintang = { awan(Goresan.RAPI.bintang) } }
local TERBUKA = { zigzag = { awan(gerigi(3)), awan(gerigi(4)), awan(gerigi(5)) } }

-- ---------- mencocokkan ----------
-- Jarak dua gambar pada putaran terbaiknya, 0 berarti sama persis. geser = titik mulai acuan digeser sekian titik.
local function beda(a: Awan, b: Awan, geser: number): number
	local ax, ay, bx, by = a.x, a.y, b.x, b.y
	local xx, yy, xy, yx = 0, 0, 0, 0
	local j = geser
	for i = 1, N do
		j = j % N + 1
		local px, py, qx, qy = ax[i], ay[i], bx[j], by[j]
		xx += px * qx
		yy += py * qy
		xy += px * qy
		yx += py * qx
	end
	-- searah, atau dicerminkan
	local s = math.max((xx + yy) ^ 2 + (xy - yx) ^ 2, (xx - yy) ^ 2 + (xy + yx) ^ 2)
	return math.sqrt(math.max(0, 2 - 2 * math.sqrt(s)))
end

local function cocokkan(p: Awan, daftar: { [string]: { Awan } }, bebasMulai: boolean, jarak: { [string]: number })
	for nama, semua in daftar do
		local terbaik = math.huge
		for _, t in semua do
			for geser = 0, if bebasMulai then N - 1 else 0 do
				terbaik = math.min(terbaik, beda(p, t, geser))
			end
		end
		jarak[nama] = terbaik
	end
end

-- p sudah rata 48 titik; longgar mengalikan batas kemiripannya
local function nilai(p: Titik, longgar: number): Hasil
	local lurus = (p[#p] - p[1]).Magnitude / panjang(p)
	local _, xx, xy, yy = sebaran(p)
	local beda2 = math.sqrt((xx - yy) ^ 2 + 4 * xy * xy)
	local pipih = math.sqrt(math.max(0, xx + yy - beda2) / (xx + yy + beda2))
	if lurus > LURUS[1] or (lurus > LURUS[2] and pipih < LURUS[3]) then
		return { nama = "garis", mirip = "garis", kedua = nil, alasan = nil, jarak = 1 - lurus }
	end
	local q = awan(p)
	local putar = belok(p)
	local jarak: { [string]: number } = {}
	if putar > 170 then
		cocokkan(q, TERTUTUP, true, jarak)
	end
	if putar < 250 then
		cocokkan(q, TERBUKA, false, jarak)
	end
	local a: string?, b: string? = nil, nil
	for nama, d in jarak do
		if not a or d < jarak[a] then
			a, b = nama, a
		elseif not b or d < jarak[b] then
			b = nama
		end
	end
	local terdekat = a :: string
	if jarak[terdekat] > BATAS[terdekat] * longgar then
		-- bintang belum jadi mantra, jadi yang disarankan selalu salah satu dari empat bentuk
		if terdekat == "bintang" and b then
			terdekat = b
		end
		return { nama = nil, mirip = terdekat, kedua = nil, alasan = "asing", jarak = jarak[terdekat] }
	elseif b and jarak[b] - jarak[terdekat] < SELISIH then
		return { nama = nil, mirip = terdekat, kedua = b, alasan = "antara", jarak = jarak[terdekat] }
	end
	return { nama = terdekat, mirip = terdekat, kedua = nil, alasan = nil, jarak = jarak[terdekat] }
end

-- titik = letak jari di layar, jari = jari-jari lingkaran gambar dalam satuan yang sama
function Goresan.kenali(titik: Titik, jari: number): Hasil
	local p: Titik = {}
	for _, q in titik do
		if #p == 0 or (q - p[#p]).Magnitude > 0.5 then
			table.insert(p, q)
		end
	end
	local min, maks = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
	for _, q in p do
		min, maks = min:Min(q), maks:Max(q)
	end
	if #p < 3 and (#p < 2 or (maks - min).Magnitude < jari * KECIL) or (maks - min).Magnitude < jari * KECIL then
		return { nama = nil, mirip = nil, kedua = nil, alasan = "kecil", jarak = math.huge }
	end
	p = haluskan(haluskan(Goresan.ratakan(p, 48)))
	local h = nilai(p, 1)
	if h.nama then
		return h
	end
	-- jari sering tergeser saat menyentuh atau diangkat: coba lagi tanpa ekor di ujungnya
	for _, buang in { { 5, 0 }, { 0, 5 }, { 5, 5 } } do
		local sisa = {}
		table.move(p, 1 + buang[1], #p - buang[2], 1, sisa)
		local lagi = nilai(sisa, 0.72) -- sudah dipotong, jadi harus lebih mirip
		if lagi.nama and (not h.nama or lagi.jarak < h.jarak) then
			h = lagi
		end
	end
	return h
end

return Goresan

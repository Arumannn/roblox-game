--!strict
-- Mengenali satu goresan jempol: garis, segitiga, lingkaran, zigzag, puncak, lembah, kotak, sabit, spiral, delapan, bintang, atau ketukan.
-- Simbol bertumpuk dikenali goresan demi goresan: goresan pertama memberi simbol induknya, goresan berikutnya menambahinya (lihat "sambung").
-- Cara kerjanya mengikuti Protractor (Li 2010): titik goresan dibandingkan berurutan dengan bentuk acuan pada putaran terbaiknya,
-- yang langsung didapat dari rumus. Di sini titik mulai, arah goresan, dan cermin juga bebas. Sebelum dibandingkan, gambarnya
-- diregangkan sampai sama lebar ke semua arah, jadi segitiga gepeng dan lingkaran lonjong tetap dikenali.
-- Puncak dan lembah bentuknya sama, hanya terbalik, jadi keduanya dikenali dari arah sudutnya di layar (lihat "siku").
-- Tidak menyentuh Instance, jadi bisa dites di luar Roblox.
local Simbol = require(script.Parent.Simbol)
local Goresan = {}

export type Hasil = {
	nama: string?, -- jenis goresan yang dikenali, nil kalau tidak jelas
	mirip: string?, -- jenis terdekat, juga saat gagal
	kedua: string?, -- saingannya kalau gambarnya ada di antara dua bentuk
	alasan: string?, -- "kecil", "antara", "asing"
	jarak: number, -- makin kecil makin mirip
}
type Titik = { Vector2 }

Goresan.NAMA = {} :: { [string]: string } -- nama simbol tiap peran
Goresan.RAPI = {} :: { [string]: { Titik } } -- goresan rapi tiap peran, untuk panduan dan lingkaran sihir
Goresan.BENTUK = {} :: { [string]: Titik } -- goresan rapi tiap jenis
Goresan.NAMA_JENIS = {} :: { [string]: string }
Goresan.INDUK = {} :: { [string]: string }
local ISI = {} :: { [string]: any }
for _, s in Simbol do
	ISI[s.peran], Goresan.NAMA[s.peran], Goresan.RAPI[s.peran] = s, s.nama, s.garis
	if s.dari then
		Goresan.INDUK[s.peran] = s.dari
	else
		Goresan.BENTUK[s.tambah], Goresan.NAMA_JENIS[s.tambah] = s.garis[1], s.nama
	end
end

-- Simbol yang terjadi kalau goresan sejenis ini ditambahkan di atas simbol "dari" (nil = goresan pertama)
function Goresan.sambung(dari: string?, jenis: string): string?
	for _, s in Simbol do
		if s.dari == dari and s.tambah == jenis then
			return s.peran
		end
	end
	return nil
end
-- Jenis goresan yang berguna sekarang, kalau hanya simbol di daftar ini yang boleh keluar
function Goresan.boleh(daftar: { string }, dari: string?): { [string]: boolean }
	local hasil = {}
	for _, peran in daftar do
		local s = ISI[peran]
		while s do
			if s.dari == dari then
				hasil[s.tambah] = true
				break
			end
			s = if s.dari then ISI[s.dari] else nil
		end
	end
	return hasil
end

local N = 32 -- titik per gambar saat dicocokkan
local KECIL = 0.27 -- gambar terkecil, dibanding jari-jari lingkaran gambar
local LURUS = { 0.88, 0.72, 0.2 } -- jarak ujung ke ujung dibagi panjang goresan; yang lebih goyang boleh asal pipih
local BATAS = { lingkaran = 0.45, segitiga = 0.45, kotak = 0.42, bintang = 0.45, zigzag = 0.62, sabit = 0.42, delapan = 0.5 } :: { [string]: number } -- lebih jauh dari ini berarti tidak mirip
local SELISIH = 0.03 -- dua bentuk yang bedanya kurang dari ini dianggap meragukan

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
local function lingkaran(n: number): Titik
	local p = {}
	for i = 0, n do
		local a = i * 2 * math.pi / n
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

-- busur lingkaran sekian derajat
local function busur(derajat: number): Titik
	local p = {}
	for i = 0, 24 do
		local a = math.rad(derajat) * (i / 24 - 0.5)
		table.insert(p, Vector2.new(math.cos(a), math.sin(a)))
	end
	return p
end
local B = Goresan.BENTUK
local TERTUTUP = { lingkaran = { awan(lingkaran(48)) }, segitiga = { awan(B.segitiga) }, kotak = { awan(B.kotak) }, bintang = { awan(B.bintang) } }
local TERLIPAT = { delapan = { awan(B.delapan) } } -- tertutup, tapi belokannya saling meniadakan
local TERBUKA = { zigzag = { awan(gerigi(3)), awan(gerigi(4)), awan(gerigi(5)) } }
local LENGKUNG = { sabit = { awan(busur(130)), awan(busur(180)), awan(busur(235)) } }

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

local function cocokkan(p: Awan, daftar: { [string]: { Awan } }, bebasMulai: boolean, jarak: { [string]: number }, boleh: { [string]: boolean }?)
	for nama, semua in daftar do
		if boleh and not boleh[nama] then
			continue
		end
		local terbaik = math.huge
		for _, t in semua do
			for geser = 0, if bebasMulai then N - 1 else 0 do
				terbaik = math.min(terbaik, beda(p, t, geser))
			end
		end
		jarak[nama] = terbaik
	end
end

-- Satu sudut dengan dua kaki yang cukup lurus. Hasilnya arah ujung sudutnya dari tengah alasnya, atau nil kalau bukan bentuk itu.
local KAKI = 0.105 -- melengkung sejauh ini dari kaki lurusnya masih dianggap kaki
local function siku(p: Titik): Vector2?
	local a, b = p[1], p[#p]
	local alas = b - a
	local l = alas.Magnitude
	if l < 1e-6 then
		return nil
	end
	local k, jauh = 1, 0
	for i, q in p do
		local d = math.abs((q.X - a.X) * alas.Y - (q.Y - a.Y) * alas.X) / l
		if d > jauh then
			k, jauh = i, d
		end
	end
	local c = p[k]
	local ka, kb = (c - a).Magnitude, (c - b).Magnitude
	-- kakinya tidak timpang, sudutnya tidak terlalu tumpul, dan ujungnya tidak hampir bertemu
	if math.min(ka, kb) < math.max(ka, kb) * 0.42 or jauh < l * 0.24 or l < math.max(ka, kb) * 0.32 then
		return nil
	end
	local geser = 0
	for i, q in p do
		local u, v = if i < k then a else c, if i < k then c else b
		local d = v - u
		geser += (((q.X - u.X) * d.Y - (q.Y - u.Y) * d.X) / d.Magnitude) ^ 2
	end
	if math.sqrt(geser / #p) > (ka + kb) / 2 * KAKI or panjang(p) > (ka + kb) * 1.16 then
		return nil
	end
	return (c - (a + b) / 2).Unit
end
-- arah sudut tiap simbolnya, dibaca dari rancangannya
local ARAH = {} :: { [string]: Vector2 }
for _, jenis in { "puncak", "lembah" } do
	local arah = siku(Goresan.ratakan(B[jenis], 48))
	if arah then
		ARAH[jenis] = arah
	end
end
local MIRING = math.cos(math.rad(52)) -- sejauh ini gambarnya boleh miring

-- sisi terpanjang kotaknya
local function lebar(p: Titik): number
	local a, b = p[1], p[1]
	for _, q in p do
		a, b = Vector2.new(math.min(a.X, q.X), math.min(a.Y, q.Y)), Vector2.new(math.max(b.X, q.X), math.max(b.Y, q.Y))
	end
	return math.max(b.X - a.X, b.Y - a.Y)
end

-- Seberapa bersudut empat: jari-jari kotak naik turun empat kali sekeliling, jari-jari lingkaran rata
local function bersudutEmpat(q: Awan): number
	local rata, c, s = 0, 0, 0
	for i = 1, N do
		rata += math.sqrt(q.x[i] ^ 2 + q.y[i] ^ 2) / N
	end
	for i = 1, N do
		local r, a = math.sqrt(q.x[i] ^ 2 + q.y[i] ^ 2) / rata - 1, math.atan2(q.y[i], q.x[i]) * 4
		c += r * math.cos(a)
		s += r * math.sin(a)
	end
	return math.sqrt(c * c + s * s) / N
end
local EMPAT = 0.033

-- Berputar beberapa kali sambil menjauh dari tengahnya; bintang juga berputar dua kali, tapi mulainya dari ujung luar
local function pilin(p: Titik, putar: number): boolean
	if putar < 430 then
		return false
	end
	local c = sebaran(p)
	local maks = 0
	for _, q in p do
		maks = math.max(maks, (q - c).Magnitude)
	end
	local a, b = (p[1] - c).Magnitude / maks, (p[#p] - c).Magnitude / maks
	return math.min(a, b) < 0.45 and math.max(a, b) > 0.6
end

-- p sudah rata 48 titik; longgar mengalikan batas kemiripannya; boleh = jenis yang berguna sekarang, nil = semua
local function nilai(p: Titik, longgar: number, boleh: { [string]: boolean }?): Hasil
	local function ada(jenis: string): boolean
		return boleh == nil or boleh[jenis] == true
	end
	local lurus = (p[#p] - p[1]).Magnitude / panjang(p)
	local _, xx, xy, yy = sebaran(p)
	local beda2 = math.sqrt((xx - yy) ^ 2 + 4 * xy * xy)
	local pipih = math.sqrt(math.max(0, xx + yy - beda2) / (xx + yy + beda2))
	if ada("garis") and (lurus > LURUS[1] or (lurus > LURUS[2] and pipih < LURUS[3])) then
		return { nama = "garis", mirip = "garis", kedua = nil, alasan = nil, jarak = 1 - lurus }
	end
	local putar = belok(p)
	if ada("spiral") and pilin(p, putar) then
		return { nama = "spiral", mirip = "spiral", kedua = nil, alasan = nil, jarak = 0.2 }
	end
	local ujung = if ada("puncak") or ada("lembah") then siku(p) else nil
	if ujung then
		local pilih, u = nil :: string?, -1
		for id, arah in ARAH do
			if ada(id) and ujung:Dot(arah) > u then
				pilih, u = id, ujung:Dot(arah)
			end
		end
		if pilih and (u > MIRING or not ada("sabit")) then
			-- sudut yang menghadap ke samping bukan keduanya
			return { nama = if u > MIRING then pilih else nil, mirip = pilih, kedua = nil, alasan = if u > MIRING then nil else "asing", jarak = 1 - u }
		end
	end
	local q = awan(p)
	local jarak: { [string]: number } = {}
	-- ujung yang terbuka lebar tidak pernah berarti bentuk tertutup
	local terbuka = (p[#p] - p[1]).Magnitude > 0.7 * lebar(p)
	if putar > 170 and not terbuka then
		cocokkan(q, TERTUTUP, true, jarak, boleh)
	end
	if putar < 170 and not terbuka then
		cocokkan(q, TERLIPAT, true, jarak, boleh)
	end
	if putar < 250 or terbuka then
		cocokkan(q, TERBUKA, false, jarak, boleh)
	end
	if terbuka and putar > 80 and putar < 300 then
		cocokkan(q, LENGKUNG, false, jarak, boleh)
	end
	local a: string?, b: string? = nil, nil
	for nama, d in jarak do
		if not a or d < jarak[a] then
			a, b = nama, a
		elseif not b or d < jarak[b] then
			b = nama
		end
	end
	if not a then
		-- tidak satu pun yang boleh keluar sekarang berbentuk seperti ini
		local mirip = nil
		for _, jenis in { "garis", "puncak", "lembah", "lingkaran", "segitiga", "sabit", "kotak" } do
			mirip = mirip or (if boleh and boleh[jenis] then jenis else nil)
		end
		return { nama = nil, mirip = mirip, kedua = nil, alasan = "asing", jarak = math.huge }
	end
	local terdekat = a :: string
	if jarak[terdekat] > BATAS[terdekat] * longgar then
		return { nama = nil, mirip = terdekat, kedua = nil, alasan = "asing", jarak = jarak[terdekat] }
	elseif b and (terdekat == "kotak" or terdekat == "lingkaran") and (b == "kotak" or b == "lingkaran") and jarak[b] - jarak[terdekat] < 0.12 then
		-- keduanya hampir sama kalau sudutnya membulat, jadi ditentukan dari sudutnya
		local e = bersudutEmpat(q)
		if math.abs(e - EMPAT) > 0.002 then
			local pilih = if e > EMPAT then "kotak" else "lingkaran"
			return { nama = pilih, mirip = pilih, kedua = nil, alasan = nil, jarak = jarak[pilih] }
		end
		return { nama = nil, mirip = terdekat, kedua = b, alasan = "antara", jarak = jarak[terdekat] }
	elseif b and jarak[b] - jarak[terdekat] < SELISIH then
		return { nama = nil, mirip = terdekat, kedua = b, alasan = "antara", jarak = jarak[terdekat] }
	end
	return { nama = terdekat, mirip = terdekat, kedua = nil, alasan = nil, jarak = jarak[terdekat] }
end

-- titik = letak jari di layar, jari = jari-jari lingkaran gambar dalam satuan yang sama
function Goresan.kenali(titik: Titik, jari: number, boleh: { [string]: boolean }?): Hasil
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
		if boleh and boleh.titik and #titik > 0 then
			return { nama = "titik", mirip = "titik", kedua = nil, alasan = nil, jarak = 0 }
		end
		return { nama = nil, mirip = nil, kedua = nil, alasan = "kecil", jarak = math.huge }
	end
	p = haluskan(haluskan(Goresan.ratakan(p, 48)))
	local h = nilai(p, 1, boleh)
	if h.nama then
		return h
	end
	-- jari sering tergeser saat menyentuh atau diangkat: coba lagi tanpa ekor di ujungnya
	for _, buang in { { 5, 0 }, { 0, 5 }, { 5, 5 } } do
		local sisa = {}
		table.move(p, 1 + buang[1], #p - buang[2], 1, sisa)
		local lagi = nilai(sisa, 0.72, boleh) -- sudah dipotong, jadi harus lebih mirip
		if lagi.nama and (not h.nama or lagi.jarak < h.jarak) then
			h = lagi
		end
	end
	return h
end

return Goresan

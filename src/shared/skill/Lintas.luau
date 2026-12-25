--!strict
-- Letak skill dari waktu. Server dan HP menghitung dengan rumus yang sama, jadi letaknya tidak perlu dikirim terus.
local Lintas = {}

-- medan: hasil Medan.baru, dipakai tinggi lantai dan batasnya

-- Jalan terjang yang menuju satu titik: u = 0 sampai 1. "busur" memutar lewat samping, "lurus" langsung, "lontar" melambung.
function Lintas.jalan(angka: any, asal: Vector3, ke: Vector3, u: number): Vector3
	u = math.clamp(u, 0, 1)
	local d = ke - asal
	local p = asal + d * u
	if angka.gaya == "busur" then
		local datar = Vector3.new(-d.Z, 0, d.X)
		if datar.Magnitude > 0.1 then
			p += datar.Unit * (math.sin(math.pi * u) * math.min(9, 4 + datar.Magnitude * 0.12))
		end
	elseif angka.gaya == "lontar" then
		p += Vector3.new(0, 4 * angka.lambung * u * (1 - u), 0)
	end
	return p
end

-- Titik jerat ke-i dari jurus yang punya beberapa titik
function Lintas.jerat(j: any, i: number): Vector3
	if j.sebar == 0 then
		return Vector3.zero
	end
	local a = (i - 1) / j.banyak * 6.2832 + 0.5
	return Vector3.new(math.cos(a), 0, math.sin(a)) * j.sebar
end

local TANAH = { slash = true, tornado = true, tembok = true, gelombang = true, awan = true, penjaga = true, tugu = true }

-- Kedua: apakah jurusnya sudah sampai di batas arena.
function Lintas.letak(bentuk: string, angka: any, asal: Vector3, arah: Vector3, umur: number, medan: any): (Vector3, boolean)
	local laju = angka.laju
	if laju == 0 or angka.keliling or bentuk == "terjang" or bentuk == "badan" or bentuk == "jalur" then
		return asal, false
	end
	local jauh = laju * math.max(0, umur)
	if angka.pulang and jauh > angka.jarak then
		jauh = math.max(0, 2 * angka.jarak - jauh) -- sudah berbalik
	elseif bentuk == "kipas" then
		jauh = math.min(jauh, angka.jarak)
	end
	-- jurus tidak pernah menembus batas arena; tornado berhenti sedikit di dalamnya supaya badannya tetap terlihat
	local p, keluar = medan.batasi(asal + arah * jauh, if bentuk == "tornado" then angka.r * 0.5 elseif bentuk == "awan" then 4 else 0)
	if TANAH[bentuk] then
		return Vector3.new(p.X, medan.tinggi(p.X, p.Z), p.Z), keluar
	end
	if angka.guling then
		return Vector3.new(p.X, medan.tinggi(p.X, p.Z) + Lintas.jari(angka, umur), p.Z), keluar
	end
	if angka.berat then
		local t = math.max(0, umur)
		return p - Vector3.new(0, angka.berat * t * t / 2, 0), keluar
	end
	return p, keluar
end

-- Arah lempar supaya yang berat jatuh tepat di "ke". Panjang mendatarnya selalu 1, tingginya menyesuaikan.
function Lintas.lempar(dari: Vector3, ke: Vector3, laju: number, berat: number): Vector3
	local d = Vector3.new(ke.X - dari.X, 0, ke.Z - dari.Z)
	local t = math.max(0.35, d.Magnitude / laju)
	local datar = if d.Magnitude > 0.5 then d.Unit * math.min(1, d.Magnitude / (laju * t)) else Vector3.new(0, 0, -0.1)
	return datar + Vector3.new(0, ((ke.Y - dari.Y) / t + berat * t / 2) / laju, 0)
end

-- Titik ledakan beruntun ke-i: sama di server dan di HP karena dihitung dari nomor jurusnya
function Lintas.sebar(id: number, i: number, sebar: number): Vector3
	local a = id * 1.7 + i * 2.399963
	local d = sebar * math.sqrt((i - 0.5) / 7) * (0.8 + 0.2 * math.sin(id * 3.1 + i * 5.3))
	return Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
end

-- jari-jari area sekarang; yang melebar mulai dari angka.tumbuh
function Lintas.jari(angka: any, umur: number): number
	if angka.tumbuh then
		return angka.tumbuh + (angka.r - angka.tumbuh) * math.clamp(umur / (angka.lama * 0.7), 0, 1)
	end
	return angka.r
end

-- Jari-jari gelang api, es, atau kilat yang sedang menyempit atau melebar; nil kalau belum mulai atau sudah lewat.
-- g = { mulai, dari, ke, detik, luka, tebal, jeda }
function Lintas.gelang(g: any, umur: number): number?
	local u = (umur - g[1]) / g[4]
	return if u < 0 or u > 1 then nil else g[2] + (g[3] - g[2]) * u
end

-- Letak pusaran kecil ke-i dari pusat jurusnya. gaya: "diam", "lingkar" (memutari pusat), "silang" (bolak-balik lewat pusat).
-- Yang "buru" digerakkan server.
function Lintas.pusar(q: any, umur: number, i: number): Vector3
	local w = (i - 1) / q.banyak * 6.2832 + 0.5
	local d = q.sebar
	if q.gaya == "lingkar" then
		w += umur * q.putar
	elseif q.gaya == "silang" then
		d *= math.cos(umur * q.putar + (i - 1) * 0.5)
	end
	return Vector3.new(math.cos(w) * d, 0, math.sin(w) * d)
end

-- Pedang ke-i di gelombang ke-n: tiap gelombang menutup celah gelombang sebelumnya
function Lintas.pedang(q: any, n: number, i: number): Vector3
	local w = (i - 1) * 2.399963 + n * 1.13
	local d = q.sebar * math.sqrt((i - 0.45) / q.isi)
	return Vector3.new(math.cos(w) * d, 0, math.sin(w) * d)
end

-- arah kanan mendatar dari arah hadap (jadi garis lebar slash dan tembok)
function Lintas.kanan(arah: Vector3): Vector3
	local x, z = arah.X, arah.Z
	local p = math.sqrt(x * x + z * z)
	if p < 1e-4 then
		return Vector3.xAxis
	end
	return Vector3.new(-z / p, 0, x / p)
end

-- jarak dua ruas garis mendatar (x, z)
local function jepit(v: number): number
	return if v < 0 then 0 elseif v > 1 then 1 else v
end
local function titikRuas(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local p = dx * dx + dz * dz
	local t = if p < 1e-9 then 0 else jepit(((px - ax) * dx + (pz - az) * dz) / p)
	local x, z = ax + dx * t - px, az + dz * t - pz
	return math.sqrt(x * x + z * z)
end
Lintas.titikRuas = titikRuas

export type Ruas = { number } -- { ax, az, bx, bz, jari }
function Lintas.jarak(p: Ruas, q: Ruas): number
	local ax, az, bx, bz = p[1], p[2], p[3], p[4]
	local cx, cz, dx, dz = q[1], q[2], q[3], q[4]
	local function sisi(x1: number, z1: number, x2: number, z2: number, x: number, z: number): number
		return (x2 - x1) * (z - z1) - (z2 - z1) * (x - x1)
	end
	local s1, s2 = sisi(ax, az, bx, bz, cx, cz), sisi(ax, az, bx, bz, dx, dz)
	local s3, s4 = sisi(cx, cz, dx, dz, ax, az), sisi(cx, cz, dx, dz, bx, bz)
	if s1 * s2 < 0 and s3 * s4 < 0 then
		return 0
	end
	return math.min(
		titikRuas(ax, az, cx, cz, dx, dz),
		titikRuas(bx, bz, cx, cz, dx, dz),
		titikRuas(cx, cz, ax, az, bx, bz),
		titikRuas(dx, dz, ax, az, bx, bz)
	)
end

-- jejak jurus di tanah sebagai ruas berjari-jari
function Lintas.ruas(bentuk: string, angka: any, p: Vector3, arah: Vector3): Ruas
	if angka.keliling then
		return { p.X, p.Z, p.X, p.Z, if angka.jarak > 0 then angka.jarak * 0.7 else angka.r } -- ke segala arah
	end
	if bentuk == "kipas" then
		-- mukanya sedang di p; benda berdiri terkena kalau ada di sekitar muka itu
		return { p.X, p.Z, p.X, p.Z, angka.jarak * 0.24 }
	end
	if angka.persegi then
		local d = Vector3.new(arah.X, 0, arah.Z).Unit * angka.persegi[1]
		return { p.X, p.Z, p.X + d.X, p.Z + d.Z, angka.persegi[2] }
	end
	if bentuk == "slash" or bentuk == "tembok" or bentuk == "gelombang" then
		local k = Lintas.kanan(arah) * (angka.lebar / 2)
		return { p.X - k.X, p.Z - k.Z, p.X + k.X, p.Z + k.Z, 0.9 }
	end
	return { p.X, p.Z, p.X, p.Z, angka.r or 1 }
end

-- Tarikan tornado di q (jari-jari r) pada badan di p: ke dalam sambil ikut berputar, sama dengan tarikan boneka di server
function Lintas.tarik(q: Vector3, r: number, p: Vector3): Vector3?
	local ke = Vector3.new(q.X - p.X, 0, q.Z - p.Z)
	local d = ke.Magnitude
	if d <= 0.5 or d >= r + 2 then
		return nil
	end
	local u = ke / d
	return u * (if d > r * 0.35 then 11 else 0) + Vector3.new(-u.Z, 0, u.X) * 8
end

return Lintas

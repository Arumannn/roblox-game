--!nocheck
-- Lembar contoh: tiap jurus dipasang langsung dan direkam sebentar, jadi semua gambarnya bisa dilihat berjajar.
-- lune run skill-lembar <keluar.json> <malam 0/1> <saring kode atau nama, dipisah koma> [detik,detik,detik]
-- Tanpa detik: tepat sebelum kena, saat kena, dan sesudahnya.
-- Mencetak nomor bingkai yang perlu dilihat.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Kamera = require("./skill-kamera")
local Hitung = require("./skill-hitung")
local V = roblox.Vector3.new

local KELUAR, MALAM, SARING = process.args[1], tonumber(process.args[2]) or 0, string.split(process.args[3] or "", ",")
local SAAT_TETAP
if process.args[4] and process.args[4] ~= "" then
	SAAT_TETAP = {}
	for _, x in string.split(process.args[4], ",") do
		table.insert(SAAT_TETAP, tonumber(x))
	end
end
local TEMPAT = { [-101] = { 0, 3 }, [-102] = { -7, 1 }, [-103] = { 7, 0 }, [-104] = { -18, -6 }, [-105] = { 15, -10 } }
local PANDANG = {
	jauh = { { 14, 6, 27 }, { 0, 3.5, 9 }, 62 }, -- yang melesat
	area = { { 9, 10, 27 }, { 0, 4.5, 2 }, 62 }, -- yang berdiri di tengah
	besar = { { 9, 12, 38 }, { 0, 10, 0 }, 66 },
}
local BESAR = { ["A.ledakan|api+petir"] = true, ["A.ledakan|petir+es"] = true, ["A.ledakan|tanah+api"] = true, ["A.ledakan|petir+api"] = true }
local DIRI = { ["es:kotak"] = true, ["tanah:kotak"] = true, ["petir:mata"] = true, ["es:mata"] = true, ["api:mata"] = true }
local JENIS = { slash = "jauh", bola = "jauh", rantai = "jauh", kipas = "jauh", gelombang = "jauh", tornado = "besar", awan = "besar", jatuh = "besar" }

local perlu, mulai = {}, 0
for _, hasil in Hitung.daftar("..") do
	local cocok = false
	for _, s in SARING do
		cocok = cocok or s ~= "" and (string.find(hasil.kode, s, 1, true) or string.find(hasil.nama, s, 1, true)) ~= nil
	end
	if not cocok then
		continue
	end
	local tunda = hasil.angka.tunda or 0
	local SAAT = SAAT_TETAP or (if tunda > 0 then { tunda * 0.75, tunda + 0.12, tunda + math.min(0.9, hasil.angka.lama * 0.5) } else { 0.1, 0.24, math.clamp(hasil.angka.lama * 0.6, 0.4, 1.2) })
	local P = Kamera.panggung({ { 1, 0, 24, 0 } }, { malam = MALAM })
	for id, q in TEMPAT do
		local s, b, p = P.dunia:cari(id), P.boneka.daftar[id], P.medan.dunia(q[1], q[2])
		s.x, s.z, s.rx, s.rz, s.jalan, s.tembak = p.X, p.Z, p.X, p.Z, nil, math.huge
		b.x, b.z, b.tx, b.tz = p.X, p.Z, p.X, p.Z
	end
	local q = P.pemain[1]
	local diri = DIRI[hasil.kode]
	local gerak = hasil.bentuk == "terjang" or hasil.bentuk == "badan" or hasil.kode == "tanah:gerak"
	local tuju = P.medan.dunia(0, if gerak then -30 else 3) + V(0, 3, 0)
	q.tuju = tuju
	local n = math.ceil((0.4 + SAAT[#SAAT]) * 30) + 1
	for _, s in SAAT do
		table.insert(perlu, mulai + math.floor((0.4 + s) * 30))
	end
	for i = 1, n do
		local t = (i - 1) / 30
		if i == 2 then
			q.jurus = { nama = P.Pose.nama(hasil.kode, hasil.bentuk), t0 = P.tampil + 0.36 }
		end
		if i == 13 then
			if string.sub(hasil.kode, 1, 9) == "A.ledakan" or string.sub(hasil.kode, 1, 9) == "A.pusaran" then
				P.dunia:pasang(hasil, 1, P.medan.dunia(0, 1), V(0, 0, -1), P.t) -- terjadi di tempat benda berdirinya
			else
				P.dunia:lepas(hasil, 1, q.cf.Position, tuju, V(0, 0, -1), P.t)
			end
		end
		if i == 15 and (hasil.kode == "api:mata" or hasil.kode == "petir:mata" or hasil.kode == "es:mata") then
			P:ke(1, if hasil.kode == "api:mata" then 6 else 5, 4, if hasil.kode == "api:mata" then 20 else 7)
		end
		P:maju(1 / 30)
		local kam
		if diri then
			local a, b = P.medan.dunia(13, 37) + V(0, 10, 0), P.medan.dunia(1, 17) + V(0, 2.5, 0)
			kam = { { a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, 60 }
		end
		if diri then
			-- sudah dipilih di atas
		elseif gerak then
			P.pandang = if P.pandang then P.pandang:Lerp(q.cf.Position, 0.3) else q.cf.Position
			local a, b = P.pandang + V(9, 5.5, 13), P.pandang + V(0, 0.6, -4)
			kam = { { a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, 60 }
		else
			local v = PANDANG[if BESAR[hasil.kode] then "besar" else JENIS[hasil.bentuk] or "area"]
			local a, b = P.medan.dunia(v[1][1], v[1][3]) + V(0, v[1][2], 0), P.medan.dunia(v[2][1], v[2][3]) + V(0, v[2][2], 0)
			kam = { { a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, v[3] }
		end
		Kamera.rekam(P, kam, { hasil.nama, `{hasil.kode}  {string.format("%.1f", t - 0.4)} detik`, 1 })
	end
	mulai += n
end
Kamera.simpan(KELUAR)
print(table.concat(perlu, ","))

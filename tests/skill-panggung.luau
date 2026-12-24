--!nocheck
-- Panggung tiruan: server skill yang asli dan gambar HP yang asli, dijalankan bersama dengan pemain buatan.
-- Dipakai tes dan perekam klip. Yang tiruan hanya jaringan, badan pemain, dan alat gambarnya.
local roblox = require("@lune/roblox")
local Muat = require("./skill-muat")
local V, CF = roblox.Vector3.new, roblox.CFrame

local Panggung = {}
Panggung.__index = Panggung

function Panggung.baru(akar, pilihan)
	pilihan = pilihan or {}
	local M = Muat.baru(akar)
	local S = M.RS.Skill
	local P = setmetatable({ M = M, t = 1000, urutan = 0, pemain = {}, semua = {} }, Panggung)
	P.Data, P.Racik, P.Arena, P.Isi = M.butuh(S.Data), M.butuh(S.Racik), M.butuh(S.Arena), M.butuh(S.Isi)
	P.Cast, P.Dunia, P.Periksa = M.butuh(M.server.Cast), M.butuh(M.server.Dunia), M.butuh(M.server.Periksa)
	P.Pose, P.Gaya, P.Partikel = M.butuh(M.client.Pose), M.butuh(M.client.Gaya), M.butuh(M.client.Partikel)
	P.irama = M.butuh(M.client.Irama).baru()
	P.tampil = P.t -- waktu gambar, ikut berhenti sekejap saat hantaman
	P.dunia = P.Dunia.baru(P.Arena.tinggi, P.Arena.penghalang())
	for _, b in P.Arena.BONEKA do
		local p = P.Arena.dunia(b.x, b.z)
		local j
		if b.jalan then
			local a, z = P.Arena.dunia(b.jalan[1], b.jalan[2]), P.Arena.dunia(b.jalan[3], b.jalan[4])
			j = { a.X, a.Z, z.X, z.Z }
		end
		P.dunia:tambahSasaran({ id = b.id, jenis = b.jenis, x = p.X, z = p.Z, r = P.Arena.R_BONEKA * b.skala, tinggi = P.Arena.T_BONEKA * b.skala, darah = b.darah, jalan = j })
	end
	local u = P.Arena.dunia(P.Arena.UNGGUN.x, P.Arena.UNGGUN.z)
	P.dunia:bendaDunia("api", u.X, u.Z, P.Arena.UNGGUN.r)

	-- alat gambar yang mencatat
	local kit = { malam = pilihan.malam or 0, kini = P.t, tinggi = P.Arena.tinggi, gambar = {}, semprot = {}, pancar = {}, lampu = {}, suara = {}, guncang = {} }
	function kit:utuh(mesh, rupa, cf, skala, pudar)
		local i = P.Isi[mesh]
		if not i then
			error("bentuk tidak ada: " .. tostring(mesh))
		end
		if not P.Gaya[rupa] then
			error("rupa tidak ada: " .. tostring(rupa))
		end
		pudar = math.clamp(pudar or 1, 0, 1)
		if pudar < 0.03 then
			return
		end
		local uk = V(i.ukuran[1] * skala.X, i.ukuran[2] * skala.Y, i.ukuran[3] * skala.Z)
		if uk.X < 0.02 or uk.Y < 0.005 or uk.Z < 0.02 then
			return
		end
		table.insert(kit.gambar, { mesh, rupa, cf * CF.new(i.tengah[1] * skala.X, i.tengah[2] * skala.Y, i.tengah[3] * skala.Z), uk, pudar })
	end
	function kit:partikel(nama, p, n, arah, skala)
		assert(P.Partikel[nama], nama)
		table.insert(kit.semprot, { nama, p, n, arah, skala or 1 })
	end
	function kit:sembur(kunci, nama, cf, kotak, laju, skala)
		assert(P.Partikel[nama], nama)
		if laju >= 0.5 then
			kit.pancar[kunci] = { nama, cf, kotak, laju, skala or 1 }
		end
	end
	function kit:jeda(lama)
		P.irama:jeda(lama)
	end
	function kit:cahaya(p, warna, kuat, jauh, lama)
		table.insert(kit.lampu, { p, warna, kuat, jauh, lama })
	end
	function kit:bunyi(nama, p, keras)
		table.insert(kit.suara, { nama, p, keras })
	end
	function kit:dengung(id, p) end
	function kit:getar(k, p)
		table.insert(kit.guncang, { k, p })
	end
	P.kit = kit
	P.efek = M.butuh(M.client.efek).baru(kit, function(id)
		local q = P.pemain[id]
		return q and q.cf
	end)
	P.boneka = M.butuh(M.client.Boneka).baru(kit)
	P.Racikan = M.butuh(M.client.Racikan)
	return P
end

function Panggung.tambahPemain(P, id, x, z, hadap)
	local p = P.Arena.dunia(x, z) + V(0, 3, 0)
	P.pemain[id] = { id = id, cf = CF.new(p) * CF.Angles(0, math.rad(hadap or 0), 0), cast = P.Cast.baru(), tuju = p + V(0, 0, -30), kecepatan = 0, langkah = 0 }
	return P.pemain[id]
end

-- jalan ke titik (koordinat hutan) dengan laju tertentu
function Panggung.ke(P, id, x, z, laju)
	local q = P.pemain[id]
	q.jalan = { P.Arena.dunia(x, z), laju or 16 }
end

function Panggung.tekan(P, id, elemen, peran, tuju)
	local q = P.pemain[id]
	if tuju then
		q.tuju = tuju
	end
	local jadi, alasan = q.cast:tekan(elemen, peran, P.t)
	if jadi then
		local r = q.cast.racik
		P.dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar })
	end
	return jadi, alasan
end

-- pemain memilih elemen berikutnya untuk digambar
function Panggung.tahan(P, id)
	local q = P.pemain[id]
	if q.cast:tahan(P.t) then
		local r = q.cast.racik
		P.dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar, lanjut = true })
	end
end

function Panggung.langkahServer(P, dt)
	P.t += dt
	for id, q in P.pemain do
		P.dunia.pemain[id] = q.cf.Position
		local h = q.cast:maju(P.t)
		if h then
			P.dunia:kirim({ j = "lepas", p = id, k = h.kode })
			local r = q.cast.racik
			if r then
				P.dunia:kirim({ j = "racik", p = id, k = r.skill, t = r.mulai, u = r.keluar })
			end
			P.dunia:lepas(h, id, q.cf.Position, q.tuju, q.cf.LookVector, P.t)
		end
	end
	P.dunia:maju(dt, P.t)
	local kabar = P.dunia:ambilKabar()
	for _, s in P.dunia.sasaran do
		P.boneka:geser(s.id, s.x, s.z)
	end
	return kabar
end

function Panggung.terima(P, kabar)
	P.tampil = P.irama:kini(P.t)
	for _, k in kabar do
		table.insert(P.semua, { P.t, k })
		if k.j == "lahir" then
			local e = P.efek:lahir(k, P.tampil)
			if e and e.bentuk == "terjang" then
				local q = P.pemain[k.p]
				q.terjang = { arah = k.d, laju = e.angka.laju, sampai = P.t + e.angka.lama, bebas = e.angka.bebas, sejak = P.t }
			end
			P.lahirTerakhir = { t = P.t, nama = e and e.hasil.nama, gabung = k.dari ~= nil, e = e }
		elseif k.j == "habis" then
			P.efek:habis(k, P.tampil)
		elseif k.j == "racik" then
			local q = P.pemain[k.p]
			local r = q.racik
			local tambah = if r then r.tambah else {}
			for i = #tambah + 1, #k.k do
				tambah[i] = P.tampil
			end
			q.racik = { k = k.k, t = k.t, u = k.u, tambah = tambah }
		elseif k.j == "lepas" then
			local q = P.pemain[k.p]
			q.racik = nil
			local h = P.Racik.dariKode(k.k)
			q.jurus = { nama = P.Pose.nama(k.k, h.bentuk), t0 = P.tampil }
			P.lepasTerakhir = { t = P.t, nama = h.nama, k = k.k }
		elseif k.s then
			P.boneka:kabar(k, P.tampil)
			if k.j == "kena" and k.l > 0 then
				P.luka = P.luka or {}
				table.insert(P.luka, { P.t, k.s, k.l })
				P.efek:kena(k.e, P.boneka:kepala(P.boneka.daftar[k.s]) - V(0, 3, 0), k.l)
			end
		end
	end
end

-- badan pemain buatan: jalan, terjang, terbang, menghadap bidikan
function Panggung.gerakPemain(P, dt)
	for _, q in P.pemain do
		local p = q.cf.Position
		local tanah = P.Arena.tinggi(p.X, p.Z) + 3
		local arah = q.cf.LookVector
		q.kecepatan = 0
		if q.terjang and P.t < q.terjang.sampai then
			local j = q.terjang
			if j.bebas then
				local u = P.t - j.sejak
				local a = V(q.tuju.X - p.X, 0, q.tuju.Z - p.Z)
				a = if a.Magnitude > 1 then a.Unit else arah
				p += a * (j.laju * 0.55 * dt) + V(0, (if u < 1.2 then 9 elseif u > 3 then -7 else 0) * dt, 0)
				arah = a
			else
				p += j.arah * (j.laju * dt)
				local y = P.Arena.tinggi(p.X, p.Z) + 3
				p = V(p.X, y + (if j.laju > 60 then 1.4 * math.sin(math.clamp((P.t - j.sejak) / (j.sampai - j.sejak), 0, 1) * math.pi) else 0), p.Z)
				arah = j.arah
			end
		else
			q.terjang = nil
			local jatuh = math.max(tanah, p.Y - 26 * dt)
			p = V(p.X, jatuh, p.Z)
			if q.jalan then
				local ke = V(q.jalan[1].X - p.X, 0, q.jalan[1].Z - p.Z)
				local l = q.jalan[2] * dt
				if ke.Magnitude <= l then
					q.jalan = nil
				else
					p += ke.Unit * l
					arah = ke.Unit
					q.kecepatan = q.jalan[2]
				end
				p = V(p.X, math.max(P.Arena.tinggi(p.X, p.Z) + 3, p.Y - 26 * dt), p.Z)
			end
			if q.racik or (q.jurus and P.t - q.jurus.t0 < 0.5) then
				local a = V(q.tuju.X - p.X, 0, q.tuju.Z - p.Z)
				if a.Magnitude > 1 then
					arah = a.Unit
				end
			end
		end
		local lama = q.cf.LookVector
		local d = V(lama.X, 0, lama.Z):Lerp(V(arah.X, 0, arah.Z), 1 - math.exp(-dt * 14))
		if d.Magnitude < 0.05 then
			d = arah
		end
		q.cf = CF.lookAt(p, p + V(d.X, 0, d.Z))
		q.langkah += q.kecepatan * dt
	end
end

-- sudut sendi saat ini (jurus di atas gerak jalan)
function Panggung.pose(P, q)
	local racik = q.racik and { t = P.tampil - q.racik.t, n = #q.racik.k }
	local jurus = q.jurus and { nama = q.jurus.nama, t = P.tampil - q.jurus.t0 }
	-- ancang-ancang dimulai sebelum jurus keluar, karena saat keluarnya sudah diketahui
	if q.jurus and P.tampil - q.jurus.t0 < 0.4 then
		racik = nil
	elseif q.racik then
		local h = P.Racik.campur(q.racik.k)
		jurus = { nama = P.Pose.nama(h.kode, h.bentuk), t = P.tampil - q.racik.u }
	end
	return P.Pose.hitung(racik, jurus)
end

function Panggung.gambar(P, dt)
	local kit = P.kit
	kit.pancar = {}
	kit.kini, kit.gambar, kit.semprot, kit.lampu, kit.suara, kit.guncang = P.tampil, {}, kit.semprotNanti or {}, {}, kit.suaraNanti or {}, kit.guncangNanti or {}
	P.boneka:gambar(P.tampil, dt)
	P.efek:gambar(P.tampil)
	for _, q in P.pemain do
		if q.racik then
			P.Racikan.gambar(kit, q.racik, q.cf, P.tampil, q.id)
		end
	end
end

-- satu gambar klip: server dua langkah 1/60 tidak perlu; pakai langkah server 1/30
function Panggung.maju(P, dt)
	P:gerakPemain(dt)
	local kit = P.kit
	kit.semprot, kit.suara, kit.guncang = {}, {}, {}
	P:terima(P:langkahServer(dt))
	kit.semprotNanti, kit.suaraNanti, kit.guncangNanti = kit.semprot, kit.suara, kit.guncang
	P:gambar(dt)
end

return Panggung

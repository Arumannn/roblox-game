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
	P.Data, P.Racik, P.Medan, P.Isi = M.butuh(S.Data), M.butuh(S.Racik), M.butuh(S.Medan), M.butuh(S.Isi)
	P.Lintas = M.butuh(S.Lintas)
	P.Cast, P.Dunia, P.Periksa = M.butuh(M.server.Cast), M.butuh(M.server.Dunia), M.butuh(M.server.Periksa)
	P.Pose, P.Gaya, P.Partikel = M.butuh(M.client.Pose), M.butuh(M.client.Gaya), M.butuh(M.client.Partikel)
	P.irama = M.butuh(M.client.Irama).baru()
	P.tampil = P.t -- waktu gambar, ikut berhenti sekejap saat hantaman
	P.Bab5 = M.butuh(M.server.Bab5)
	P.ruang = M.butuh(M.server.Ruang).baru(0, pilihan.arena or "hutan", pilihan.latihan ~= false)
	P.dunia, P.medan = P.ruang.dunia, P.ruang.medan

	-- alat gambar yang mencatat
	local kit = { malam = pilihan.malam or 0, kini = P.t, tinggi = P.medan.tinggi, medan = P.medan, gambar = {}, semprot = {}, pancar = {}, lampu = {}, suara = {}, guncang = {} }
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
	P.efek.seteru = function(id)
		return P.saya ~= nil and P.dunia.tim[id] ~= P.dunia.tim[P.saya]
	end
	P.efek.letakSasaran = function(id)
		local b = P.boneka.daftar[id]
		return if b then P.boneka:kepala(b) - V(0, 3, 0) elseif P.pemain[id] then P.pemain[id].cf.Position else nil
	end
	P.boneka = M.butuh(M.client.Boneka).baru(kit, P.medan, pilihan.latihan ~= false)
	P.Racikan, P.Status = M.butuh(M.client.Racikan), M.butuh(M.client.efek.Status)
	P.petarung = {} -- darah dan status petarung seperti yang diketahui HP
	return P
end

function Panggung.tambahPemain(P, id, x, z, hadap, tim)
	local p = P.medan.dunia(x, z) + V(0, 3, 0)
	P.pemain[id] = { id = id, cf = CF.new(p) * CF.Angles(0, math.rad(hadap or 0), 0), cast = P.ruang:masuk(id, tim or "latihan").cast, tuju = p + V(0, 0, -30), kecepatan = 0, langkah = 0 }
	return P.pemain[id]
end

-- bot yang asli; badannya digerakkan di sini, bukan oleh Humanoid
function Panggung.tambahBot(P, id, x, z, hadap, tim, benih)
	local q = P:tambahPemain(id, x, z, hadap, tim)
	q.bot = P.M.butuh(P.M.server.Bot).baru(id, benih or 1)
	P.ruang.anggota[id].bot = q.bot
	P.ruang.anggota[id].bekal = P.M.butuh(P.M.server.Ruang).bekal(q.bot.bawa)
	return q
end

-- jalan ke titik (koordinat arena) dengan laju tertentu
function Panggung.ke(P, id, x, z, laju)
	local q = P.pemain[id]
	q.jalan = { P.medan.dunia(x, z), laju or 16 }
end

function Panggung.tekan(P, id, elemen, peran, tuju)
	local q = P.pemain[id]
	if tuju then
		q.tuju = tuju
	end
	return P.ruang:tekan(id, elemen, peran, q.tuju, P.t)
end

-- pemain memilih elemen berikutnya untuk digambar
function Panggung.tahan(P, id)
	P.ruang:tahan(id, P.t)
end

function Panggung.langkahServer(P, dt)
	P.t += dt
	for id, q in P.pemain do
		local a = P.ruang.anggota[id]
		a.letak, a.hadap = q.cf.Position, q.cf.LookVector
		if not q.bot then
			a.tuju = q.tuju
		end
	end
	P.ruang:langkah(dt, P.t)
	for id, q in P.pemain do
		if q.bot then
			q.tuju = P.ruang.anggota[id].tuju or q.tuju
		end
	end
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
				if e.angka.kedip then
					q.hilang = P.tampil + e.angka.lama
				end
				q.terjang = { arah = k.d, ke = k.ke, dari = q.cf.Position, angka = e.angka, laju = e.angka.laju, sampai = P.t + e.angka.lama, bebas = e.angka.bebas, sejak = P.t }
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
		elseif k.j == "belok" then
			P.efek:belok(k)
		elseif k.j == "bara" or k.j == "cermin" or k.j == "sambar" or k.j == "titik" or k.j == "jalur" or k.j == "mendarat" or k.j == "geser" or k.j == "hirup" or k.j == "jerat" or k.j == "ketuk" or k.j == "lama" then
			P.efek[k.j](P.efek, k, P.tampil)
		elseif k.j == "tahan" then
			P.efek:tahan(k)
		elseif k.j == "sisa" then
			P.efek:tinggal(k)
		elseif k.j == "putus" then
			if P.pemain[k.s] then
				P.efek:putus(P.pemain[k.s].cf.Position, P.tampil)
			end
		elseif k.j == "bersih" then
			local b = P.petarung[k.s] or P.boneka.daftar[k.s]
			for _, nama in if b then k.d else {} do
				b.status[nama] = nil
			end
		elseif k.j == "siap" or k.j == "gratis" then
			-- hanya mengubah hitungan di tombol
		elseif k.j == "hilang" then
			P.pemain[k.s].hilang = k.u
		elseif k.j == "ikat" then
			-- hanya menahan gerak pemainnya
		elseif k.j == "seret" then
			P.pemain[k.s].seret = { k.a, k.l }
		elseif k.j == "tanda" then
			P.Status.tandai(P.petarung[k.s] or P.boneka.daftar[k.s], k)
		elseif k.j == "gema" then
			P.gema = P.gema or {}
			P.gema[k.s] = k.n
		elseif k.j == "perisai" then
			local b = P.petarung[k.s]
			if b then
				b.status.Perisai = if k.n > 0 then k.u else nil
			end
		elseif k.j == "petarung" then
			P.petarung[k.s] = { id = k.s, darah = k.h, status = {} }
		elseif k.s then
			local b = P.petarung[k.s]
			if b and (k.j == "kena" or k.j == "pulih") then
				b.darah = k.h
				P.Status.beri(b, k.st or {}, P.tampil, k.d)
				if k.y then
					P.pemain[k.s].layang = { t = P.t, v = k.y }
				end
			elseif b and (k.j == "jatuh" or k.j == "bangun") then
				b.darah, b.status = if k.j == "jatuh" then 0 else 100, {}
			end
			P.boneka:kabar(k, P.tampil)
			if k.j == "kena" and k.l > 0 then
				local b = P.boneka.daftar[k.s]
				P.luka = P.luka or {}
				table.insert(P.luka, { P.t, k.s, k.l })
				P.efek:kena(k.e, if b then P.boneka:kepala(b) - V(0, 3, 0) else P.pemain[k.s].cf.Position, k.l, k.s)
			end
		end
	end
end

-- lantai di titik ini, termasuk pilar dan panggung batu yang sedang berdiri
function Panggung.lantai(P, x, z)
	local y = P.medan.tinggi(x, z)
	for _, e in P.efek.urut do
		local a = e.angka
		if e.bentuk == "tugu" and a.padat then
			local q = a.padat[1]
			if e.hasil.kode == "es:bintang4" then
				-- tangga: anak tangga tepat di bawah titik ini
				local f = CF.lookAt(e.asal, e.asal + e.arah):Inverse() * V(x, e.asal.Y, z)
				for _, r in a.padat do
					if math.abs(f.X - r[5]) < r[1] / 2 and math.abs(f.Z - r[4]) < r[3] / 2 then
						y = math.max(y, e.asal.Y + r[7] + r[2])
					end
				end
				continue
			elseif q[7] then
				continue -- batu melayang
			end
			local u = math.clamp((P.t - e.mulai - (a.tunda or 0)) / 0.25, 0, 1)
			if not e.tutup and math.abs(x - e.asal.X) < q[1] / 2 and math.abs(z - e.asal.Z) < q[3] / 2 then
				y = math.max(y, P.medan.tinggi(e.asal.X, e.asal.Z) + q[2] * u)
			end
		end
	end
	return y
end

-- badan pemain buatan: jalan, terjang, terbang, menghadap bidikan
function Panggung.gerakPemain(P, dt)
	for _, q in P.pemain do
		local p = q.cf.Position
		local tanah = P:lantai(p.X, p.Z) + 3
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
			elseif j.angka.gaya and j.ke then
				p = P.Lintas.jalan(j.angka, j.dari, j.ke, (P.t - j.sejak) / j.angka.lama)
				arah = V(j.ke.X - p.X, 0, j.ke.Z - p.Z)
				arah = if arah.Magnitude > 0.5 then arah.Unit else j.arah
			else
				p += j.arah * (j.laju * dt)
				local y = P:lantai(p.X, p.Z) + 3
				p = V(p.X, y + (if j.laju > 60 then 1.4 * math.sin(math.clamp((P.t - j.sejak) / (j.sampai - j.sejak), 0, 1) * math.pi) else 0), p.Z)
				arah = j.arah
			end
		else
			q.terjang = nil
			local jatuh = math.max(tanah, p.Y - 26 * dt)
			p = V(p.X, jatuh, p.Z)
			local sasaran = q.bot and P.dunia:cari(q.id)
			local beku = sasaran and (sasaran.jatuh or (sasaran.status.Beku and sasaran.status.Beku.sampai > P.t))
			if q.bot and q.bot.arah.Magnitude > 0 and not beku then
				-- laju dan pelindung seperti di game: 16 stud per detik, batu tidak bisa ditembus
				q.kecepatan = if sasaran.status.Lambat and sasaran.status.Lambat.sampai > P.t then 9.6 else 16
				p += q.bot.arah * (q.kecepatan * dt)
				arah = q.bot.arah
				for _, h in P.medan.penghalang() do
					local d = V(p.X - h[1], 0, p.Z - h[2])
					if d.Magnitude < h[3] + 1 then
						local tepi = d.Unit * (h[3] + 1)
						p = V(h[1] + tepi.X, p.Y, h[2] + tepi.Z)
					end
				end
				p = P.medan.batasi(p, 1)
				if q.bot.lompat and p.Y <= tanah + 0.05 then
					q.naik = P.t
				end
			end
			if q.naik then
				-- lompatan setinggi 7,2 stud selama 0,54 detik
				local u = (P.t - q.naik) / 0.54
				p = V(p.X, math.max(P:lantai(p.X, p.Z) + 3 + 28.8 * u * (1 - u), p.Y - 26 * dt), p.Z)
				q.naik = if u >= 1 then nil else q.naik
			elseif q.bot then
				p = V(p.X, math.max(P:lantai(p.X, p.Z) + 3, p.Y - 26 * dt), p.Z)
			end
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
				p = V(p.X, math.clamp(P:lantai(p.X, p.Z) + 3, p.Y - 26 * dt, p.Y + 16 * dt), p.Z)
			end
			if q.racik or (q.jurus and P.t - q.jurus.t0 < 0.5) then
				local a = V(q.tuju.X - p.X, 0, q.tuju.Z - p.Z)
				if a.Magnitude > 1 then
					arah = a.Unit
				end
			end
		end
		if q.seret then
			local ke = V(q.seret[1].X - p.X, 0, q.seret[1].Z - p.Z)
			local l = q.seret[2] * dt
			if ke.Magnitude <= l then
				q.seret = nil
			else
				p += ke.Unit * l
			end
		end
		if q.layang then
			-- dilempar ke atas: laju awal v, gravitasi Roblox 196,2
			local u = P.t - q.layang.t
			local y = q.layang.v * u - 98.1 * u * u
			p = V(p.X, P:lantai(p.X, p.Z) + 3 + math.max(0, y), p.Z)
			q.layang = if y <= 0 and u > 0.05 then nil else q.layang
		end
		local lama = q.cf.LookVector
		local d = V(lama.X, 0, lama.Z):Lerp(V(arah.X, 0, arah.Z), 1 - math.exp(-dt * 14))
		if d.Magnitude < 0.05 then
			d = arah
		end
		-- duduk di pundak Raksasa Penjaga
		local b = P.petarung[q.id]
		if b and P.Status.punya(b, "Menunggang", P.tampil) then
			q.tunggang = math.min(11, (q.tunggang or 0) + 16 * dt)
			p = V(p.X, P:lantai(p.X, p.Z) + 3 + q.tunggang, p.Z)
		else
			q.tunggang = nil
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
	for id, b in P.petarung do
		local q = P.pemain[id]
		if q and b.darah > 0 then
			local p = q.cf.Position
			P.Status.gambar(kit, b, CF.new(p - V(0, 3, 0)) * (q.cf - p), V(p.X, P.medan.tinggi(p.X, p.Z), p.Z), 0.95, P.tampil)
		end
	end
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
	P.kabarTerakhir = P:langkahServer(dt)
	P:terima(P.kabarTerakhir)
	kit.semprotNanti, kit.suaraNanti, kit.guncangNanti = kit.semprot, kit.suara, kit.guncang
	P:gambar(dt)
end

return Panggung

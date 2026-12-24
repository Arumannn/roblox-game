--!nocheck
-- Merekam satu duel jadi data gambar untuk klip: lune run laga-rekam <keluar.json> [arena] [benih] [cek]
-- Aturan, bot, efek, dan tampilan layarnya kode game yang asli. Kedua tokoh digerakkan pikiran bot; badan dan jaringannya tiruan.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Rekam = require("./skill-kamera")
local U = require("./skill-utuh")
local V, CF = roblox.Vector3.new, roblox.CFrame
local ATAS = 58
local KELUAR, ARENA, BENIH = process.args[1], process.args[2] or "hutan", tonumber(process.args[3] or "1")

local function siapkan()
	local P = Rekam.panggung({}, { arena = ARENA, latihan = false })
	local mulai, sisi = {}, { A = { 101 }, B = { -1001 } }
	for id, tim in { [101] = "A", [-1001] = "B" } do
		local cf = P.medan.mulai(tim, 1)[1]
		mulai[id] = cf
		P:tambahBot(id, cf.X - P.medan.asal.X, cf.Z - P.medan.asal.Z, 0, tim, BENIH * 7 + (if id > 0 then 3 else 0))
	end
	return P, function()
		return P.M.butuh(P.M.server.Laga).baru(P.ruang, sisi, { [101] = "Arman", [-1001] = "Bot" }, function()
			for id, cf in mulai do
				local q = P.pemain[id]
				q.cf, q.naik, q.terjang = cf, nil, nil
			end
			P.pandang = nil
		end, P.t)
	end
end

-- putaran pertama: kapan rondenya berakhir
local P, mulaiLaga = siapkan()
local L = mulaiLaga()
local akhir, n = {}, 0
while L.fase ~= "selesai" and n < 30 * 400 do
	local tadi = L.fase
	P:maju(1 / 30)
	n += 1
	if L.fase == "jeda" and tadi == "main" then
		table.insert(akhir, { n, L.menang })
	end
end
print("menang", L.menang, L.skor.A, L.skor.B)
for _, a in akhir do
	print(string.format("ronde berakhir di %.1f detik, pemenang %s", a[1] / 30, a[2]))
end
if process.args[4] then
	return
end
local potongan = { { 0, 30 * 21 }, { akhir[1][1] - 30 * 5, akhir[1][1] + 30 * 5 }, { akhir[#akhir][1] - 30 * 6, akhir[#akhir][1] + 30 * 6 } }

-- putaran kedua sama persis, dengan HP yang menerima kabarnya
P, mulaiLaga = siapkan()
local a = U.pemain(101, "Arman", P.pemain[101].cf.Position, false)
U.mulaiServer()
U.mulaiHP(a)
U.maju(0.5)
U.tombolKecil(a, "Mantra")
a.PlayerGui.SkillCara:GetChildren()[1].Activated:api()
U.server.rs = { Heartbeat = { api = function() end } } -- kabarnya sekarang dari panggung, bukan dari server tiruan
local ws = U.hp[a].ws
local kotak = U.T.baru("Folder")
kotak.Name = "SkillBot"
kotak.Parent = ws
local bot = U.T.baru("Model")
bot.Name = "-1001"
local akarBot = U.T.baru("Part")
akarBot.Name = "HumanoidRootPart"
akarBot.Parent = bot
U.T.baru("Humanoid").Parent = bot
bot.Parent = kotak
U.T.jam.t = P.t
local Kabar = U.RS.SkillSaluran.Kabar
Kabar:FireClient(a, P.ruang:potret())
L = mulaiLaga()
U.maju(1 / 60)
for i = 1, potongan[#potongan][2] do
	P:maju(1 / 30)
	U.T.jam.t = P.t - 1 / 30
	Kabar:FireClient(a, P.kabarTerakhir)
	local q, w = P.pemain[101], P.pemain[-1001]
	local p = q.cf.Position
	P.pandang = if P.pandang then P.pandang:Lerp(p, 0.2) else p
	local ke = V(w.cf.X - P.pandang.X, 0, w.cf.Z - P.pandang.Z).Unit
	P.arahKamera = if P.arahKamera and L.fase ~= "siap" then P.arahKamera:Lerp(ke, 0.07).Unit else ke
	local d = P.arahKamera
	local mata, lihat = P.pandang - d * 14 + V(0, 6.6, 0), P.pandang + d * 9 + V(0, 2, 0)
	ws.CurrentCamera.CFrame = CF.lookAt(mata, lihat)
	a.Character:FindFirstChild("HumanoidRootPart").CFrame = q.cf
	akarBot.CFrame = w.cf
	U.maju(1 / 60)
	U.maju(1 / 60)
	for nomor, r in potongan do
		if i > r[1] and i <= r[2] then
			local f = Rekam.rekam(P, { { mata.X, mata.Y, mata.Z }, { lihat.X, lihat.Y, lihat.Z }, 56 }, { "", "" })
			local isi = Rekam.layar(a, ATAS)
			for i = #isi, 1, -1 do
				-- angka FPS dan kabar unggahan arena di sini tiruan, jadi tidak ikut diperlihatkan
				if isi[i].t and (string.find(isi[i].t[1], "FPS") or string.find(isi[i].t[1], "arena")) then
					table.remove(isi, i)
				end
			end
			f.ui = { isi = isi, kata = ({ "Duel lawan bot: hitung mundur, lalu bertarung", "Yang tumbang kalah satu ronde", "Dua ronde duluan menang" })[nomor], jalan = if q.kecepatan > 0 then { 0, -1 } else nil }
			if q.kecepatan > 0 then
				local samping = V(-d.Z, 0, d.X)
				f.ui.jalan = { q.bot.arah:Dot(samping), -q.bot.arah:Dot(d) }
			end
		end
	end
end
Rekam.simpan(KELUAR)
print("tanpa galat:", U.T.galat[1] or "ya")

--!strict
-- Siang dan malam untuk bagian menyala. LocalScript di StarterPlayerScripts. BELUM dijalankan di Roblox.
-- Bagian menyala dikenali dari akhiran nama mesh: "<bagian>_Nyala_<jenis>" (lihat PANDUAN-GAYA.md).
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LAMA_HARI = 20 * 60 -- detik nyata untuk satu hari permainan
local JEDA = 0.25 -- hitung ulang empat kali sedetik

type Jenis = { mulai: number, penuh: number, siang: Color3?, bahan: Enum.Material, tembus: number?, bening: boolean?, tetap: boolean? }

local JENIS: { [string]: Jenis } = {
	jamur = { mulai = 17.3, penuh = 18.2, siang = Color3.fromHex("#F6ECD8"), bahan = Enum.Material.SmoothPlastic },
	lampu = { mulai = 17.5, penuh = 18.2, siang = Color3.fromHex("#D9B57C"), bahan = Enum.Material.Glass },
	jendela = { mulai = 17.6, penuh = 18.4, bahan = Enum.Material.Glass },
	bunga = { mulai = 17.8, penuh = 18.6, bahan = Enum.Material.SmoothPlastic },
	kunang = { mulai = 17.9, penuh = 18.8, bahan = Enum.Material.Neon, tembus = 1 },
	bulan = { mulai = 18, penuh = 19, siang = Color3.fromHex("#E9E9DF"), bahan = Enum.Material.Marble },
	kristal = { mulai = 18, penuh = 19, bahan = Enum.Material.Glass, tembus = 0.12, bening = true },
	pasir = { mulai = 18, penuh = 19, siang = Color3.fromHex("#F0C06A"), bahan = Enum.Material.Sand },
	rune = { mulai = 18.1, penuh = 19.1, bahan = Enum.Material.Slate },
	air = { mulai = 18.2, penuh = 19.2, bahan = Enum.Material.Glass, bening = true },
	sihir = { mulai = 18.2, penuh = 19.3, bahan = Enum.Material.Neon, tembus = 0.9, bening = true },
	api = { mulai = 0, penuh = 0, bahan = Enum.Material.Neon, tetap = true },
}
local RUNE = { langit = "#D8CCB2", hutan = "#A9A2B6", es = "#CBD9EC", gurun = "#ECD29C", laut = "#BCDCCF" }
local JENDELA = { langit = "#48647A", hutan = "#3D5A50", es = "#56708E", gurun = "#5E3E34", laut = "#2C5464" }

type Bagian = { mesh: MeshPart, jenis: string, siang: Color3, malam: Color3, redup: number }
local daftar: { [MeshPart]: Bagian } = {}

local function naik(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function seberapaNyala(nama: string, jam: number): number
	local j = JENIS[nama]
	if j.tetap then
		return 1
	elseif jam >= 12 then
		return naik(j.mulai, j.penuh, jam)
	end
	return 1 - naik(24 - j.penuh, 24 - j.mulai, jam)
end

-- Model dunia diberi tag "PunyaNyala" dan atribut Biome; bagian di dalam gua boleh diberi atribut Redup (0..1).
local function catat(model: Instance)
	local biome = model:GetAttribute("Biome")
	local function satu(d: Instance)
		if not d:IsA("MeshPart") or daftar[d] then
			return
		end
		local nama = string.match(d.Name, "_Nyala_(%l+)")
		local j = nama and JENIS[nama]
		if not nama or not j then
			return
		end
		local malam = d.Color
		local siang = j.siang
		if j.bening then
			siang = malam:Lerp(Color3.new(1, 1, 1), 0.62)
		elseif nama == "rune" or nama == "jendela" then
			local tabel = if nama == "rune" then RUNE else JENDELA
			local hex = if type(biome) == "string" then (tabel :: any)[biome] else nil
			siang = Color3.fromHex(hex or "#C8BFA6")
		end
		daftar[d] = { mesh = d, jenis = nama, siang = siang or malam, malam = malam, redup = (d:GetAttribute("Redup") :: number?) or 0 }
	end
	for _, d in model:GetDescendants() do
		satu(d)
	end
	model.DescendantAdded:Connect(satu)
end

local nyalaTerakhir: { [MeshPart]: number } = {}
local function atur(b: Bagian, k: number)
	k = math.max(b.redup, k)
	local lama = nyalaTerakhir[b.mesh]
	if lama and math.abs(lama - k) < 0.02 and (k > 0 and k < 1) or lama == k then
		return
	end
	nyalaTerakhir[b.mesh] = k
	local j = JENIS[b.jenis]
	if k <= 0.02 then
		b.mesh.Material = j.bahan
		b.mesh.Color = b.siang
	else
		-- mulai dari warna siang yang digelapkan supaya pergantian ke Neon tidak meloncat
		b.mesh.Material = Enum.Material.Neon
		b.mesh.Color = b.siang:Lerp(Color3.new(0, 0, 0), 0.6):Lerp(b.malam, k)
	end
	b.mesh.Transparency = (j.tembus or 0) * (1 - k)
	b.mesh.CastShadow = false
end

for _, m in CollectionService:GetTagged("PunyaNyala") do
	catat(m)
end
CollectionService:GetInstanceAddedSignal("PunyaNyala"):Connect(catat)

local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local sinar = Lighting:FindFirstChildOfClass("SunRaysEffect")
local tunggu = JEDA
RunService.Heartbeat:Connect(function(dt: number)
	local jam = (workspace:GetServerTimeNow() / LAMA_HARI * 24) % 24
	Lighting.ClockTime = jam
	tunggu += dt
	if tunggu < JEDA then
		return
	end
	tunggu = 0
	local nilai: { [string]: number } = {}
	for nama in JENIS do
		nilai[nama] = seberapaNyala(nama, jam)
	end
	for mesh, b in daftar do
		if mesh.Parent then
			atur(b, nilai[b.jenis])
		else -- keluar dari jangkauan streaming
			mesh.Color = b.malam
			daftar[mesh] = nil
			nyalaTerakhir[mesh] = nil
		end
	end
	local malam = nilai.rune
	if bloom then
		bloom.Intensity = 0.25 + 0.75 * malam
	end
	if sinar then
		sinar.Enabled = malam < 0.5
	end
end)

--!nocheck
-- Menjalankan skrip layar (src/client/hutan) dengan waktu tiruan: lune run tests/hutan-layar
-- Nama dan jenis semua sifat tampilan diperiksa oleh daftar kelas Roblox di Lune. Rupa akhirnya tetap harus dilihat di HP.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local jam = 0
local BATAS = 400
local function maju(dt)
	jam += dt
	if jam > BATAS then
		error("SELESAI")
	end
	return dt
end

-- pembungkus: sifat diteruskan ke Instance asli, sinyal ditiru
local ASLI, BUNGKUS = setmetatable({}, { __mode = "k" }), {}
local tekan = {}
local function bungkus(asli)
	if typeof(asli) ~= "Instance" then
		return asli
	end
	local b = setmetatable({}, {
		__index = function(diri, k)
			if k == "Activated" then
				return { Connect = function(_, f)
					tekan[asli.Text] = f
				end }
			end
			local ok, v = pcall(function()
				return asli[k]
			end)
			if type(v) == "function" then
				return function(_, ...)
					return bungkus(v(asli, ...))
				end
			end
			return if ok then bungkus(v) else nil
		end,
		__newindex = function(_, k, v)
			asli[k] = if type(v) == "table" and ASLI[v] then ASLI[v] else v
		end,
	})
	ASLI[b] = asli
	return b
end

local gui = roblox.Instance.new("Folder")
local kamera = { CameraType = "Custom", FieldOfView = 70, ViewportSize = roblox.Vector2.new(866, 390) }
local status = "memuat"
local LAYANAN = {
	Players = { LocalPlayer = { WaitForChild = function()
		return bungkus(gui)
	end } },
	RunService = { RenderStepped = { Wait = function()
		return maju(if math.floor(jam * 60) % 97 == 0 then 0.05 else 1 / 60)
	end } },
	Stats = { RenderCPUFrameTime = 0.0062, RenderGPUFrameTime = 9.4, SceneDrawcallCount = 210, ShadowsDrawcallCount = 90, SceneTriangleCount = 190000, GetTotalMemoryUsageMb = function()
		return 812.4
	end },
	ContentProvider = { PreloadAsync = function() end },
	Workspace = { CurrentCamera = kamera },
	Lighting = {},
}
local kamus = { Letak = "src/shared/hutan/Letak.luau" }
LAYANAN.ReplicatedStorage = {
	WaitForChild = function(_, n)
		if n == "Hutan" then
			return { __berkas = "src/shared/hutan/init.luau", WaitForChild = function(_, m)
				return { __berkas = kamus[m] }
			end }
		end
		return { GetDescendants = function()
			return {}
		end, GetAttribute = function()
			return 0
		end }
	end,
	GetAttribute = function()
		return status
	end,
	GetAttributeChangedSignal = function()
		return { Wait = function()
			status = "siap"
		end }
	end,
}
local catatan = {}
local function env(tambah)
	local e = {
		game = { GetService = function(_, n)
			return LAYANAN[n]
		end },
		Instance = { new = function(k)
			return bungkus(roblox.Instance.new(k))
		end },
		CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, Color3 = roblox.Color3, Enum = roblox.Enum, UDim = roblox.UDim, UDim2 = roblox.UDim2,
		task = { wait = maju },
		os = { clock = function()
			return jam
		end },
		warn = function(...)
			table.insert(catatan, table.concat({ ... }, " "))
		end,
	}
	for k, v in tambah or {} do
		e[k] = v
	end
	return setmetatable(e, { __index = _G })
end
local function jalankan(berkas, tambah)
	return luau.load(fs.readFile(berkas), { debugName = berkas, environment = env(tambah), injectGlobals = true })()
end

local dipakai = {}
local Atur = {}
function Atur.baru()
	return { kini = { rumput = "penuh", bayangan = "nyala", pohon = "15" }, pakai = function(diri, j, n)
		diri.kini[j] = n
		table.insert(dipakai, j .. "=" .. n)
	end, ganti = function(diri, j)
		diri.kini[j] = "setengah"
	end }
end
local modul = {
	Atur = Atur,
	Bangun = { mulai = function(_, lapor)
		lapor(0.5)
		return { kelompok = {}, urut = {}, jumlah = 1 }, { "contoh_hilang" }
	end },
	Layar = jalankan("src/client/hutan/Layar.luau"),
	Ukur = jalankan("src/client/hutan/Ukur.luau"),
}
local script = setmetatable({}, { __index = function(_, k)
	return { __modul = modul[k] }
end })
local mulaiTes = 60
local asliMaju = maju
local sudah = false
maju = function(dt)
	if jam > mulaiTes and not sudah then
		sudah = true
		tekan["Rumput"]()
		tekan["Tes otomatis"]()
	end
	return asliMaju(dt)
end
LAYANAN.RunService.RenderStepped.Wait = function()
	return maju(1 / 60)
end
local ok, pesan = pcall(jalankan, "src/client/hutan/init.client.luau", {
	script = script,
	require = function(m)
		if m.__modul then
			return m.__modul
		end
		return luau.load(fs.readFile(m.__berkas), { environment = env(), injectGlobals = true })()
	end,
})
assert(not ok and string.find(pesan, "SELESAI"), pesan)

local layar = gui:FindFirstChild("TesHutan")
local tabel = layar:FindFirstChild("Tabel")
assert(tabel, "tabel hasil tidak muncul: " .. table.concat(catatan, "; "))
local teks = {}
for _, x in tabel:GetChildren() do
	if x.ClassName == "TextLabel" then
		table.insert(teks, x.Text)
	end
end
assert(#teks == 7 * 7 + 1, #teks)
assert(teks[8] == "Penuh" and teks[9] == "60" and teks[11] == "6.2" and teks[12] == "9.4" and teks[13] == "300" and teks[14] == "190 rb", table.concat(teks, " | "))
assert(string.find(teks[#teks], "812 MB") and string.find(teks[#teks], "1 bagian"), teks[#teks])
assert(kamera.CameraType == "Custom" and kamera.FieldOfView == 70, "kamera harus dikembalikan")
assert(dipakai[#dipakai] and string.find(table.concat(dipakai, " "), "pohon=30"), "babak pohon 30")
print("ok layar: tombol, tes otomatis, dan tabel hasil jalan")

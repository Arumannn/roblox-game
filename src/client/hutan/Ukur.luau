--!strict
-- Pengukur kelancaran: FPS dari jarak antar bingkai, sisanya dari layanan Stats.
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Ukur = {}

export type Angka = {
	fps: number,
	terberat: number, -- 1% bingkai paling lama, dalam FPS
	cpu: number?,
	gpu: number?,
	gambar: number?, -- draw call
	segitiga: number?,
	memori: number?,
}

-- beberapa angka Stats bisa tidak ada di perangkat tertentu
local function baca(nama: string): number?
	local ok, nilai = pcall(function()
		return (Stats :: any)[nama]
	end)
	return if ok and type(nilai) == "number" then nilai else nil
end

function Ukur.ringkas(jeda: { number }): (number, number)
	if #jeda == 0 then
		return 0, 0
	end
	local jumlah = 0
	for _, dt in jeda do
		jumlah += dt
	end
	local urut = table.clone(jeda)
	table.sort(urut, function(a, b)
		return a > b
	end)
	local n = math.max(1, #urut // 100)
	local lama = 0
	for i = 1, n do
		lama += urut[i]
	end
	return #jeda / jumlah, n / lama
end

-- Mengukur selama sekian detik (menunggu). Angka Stats dirata-rata.
function Ukur.selama(detik: number): Angka
	local jeda: { number } = {}
	local total: { [string]: number }, banyak: { [string]: number } = {}, {}
	local mulai = os.clock()
	while os.clock() - mulai < detik do
		table.insert(jeda, RunService.RenderStepped:Wait())
		if #jeda % 10 == 0 then
			for _, nama in { "RenderCPUFrameTime", "RenderGPUFrameTime", "SceneDrawcallCount", "ShadowsDrawcallCount", "SceneTriangleCount", "ShadowsTriangleCount" } do
				local nilai = baca(nama)
				if nilai then
					total[nama] = (total[nama] or 0) + nilai
					banyak[nama] = (banyak[nama] or 0) + 1
				end
			end
		end
	end
	local function rata(nama: string): number?
		return if banyak[nama] then total[nama] / banyak[nama] else nil
	end
	-- dokumentasi tidak menyebut satuan waktunya; bingkai di HP selalu lebih dari 0,5 ms, jadi angka kecil berarti detik
	local function milidetik(nama: string): number?
		local nilai = rata(nama)
		return if nilai and nilai < 0.5 then nilai * 1000 else nilai
	end
	local function tambah(a: number?, b: number?): number?
		return if a or b then (a or 0) + (b or 0) else nil
	end
	local fps, terberat = Ukur.ringkas(jeda)
	local ok, memori = pcall(function()
		return Stats:GetTotalMemoryUsageMb()
	end)
	return {
		fps = fps,
		terberat = terberat,
		cpu = milidetik("RenderCPUFrameTime"),
		gpu = milidetik("RenderGPUFrameTime"),
		gambar = tambah(rata("SceneDrawcallCount"), rata("ShadowsDrawcallCount")),
		segitiga = tambah(rata("SceneTriangleCount"), rata("ShadowsTriangleCount")),
		memori = if ok then memori else nil,
	}
end

return Ukur

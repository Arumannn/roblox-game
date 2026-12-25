--!strict
-- Gerak tokoh saat memakai skill: sudut sendi dihitung dari waktu, tanpa animasi yang harus diunggah.
-- Kunci = nama bagian badan R15 yang digerakkan sendinya. Nilai = derajat {x, y, z}; x positif mengangkat lengan ke depan.
local Pose = {}

type Sudut = { [string]: { number } }
type Bingkai = { t: number, s: Sudut }

local BAGIAN = {
	"RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand",
	"UpperTorso", "LowerTorso", "Head", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
}
Pose.BAGIAN = BAGIAN
Pose.KAKI = { RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true }

local KUDA = { RightUpperLeg = { -18, 0, 6 }, RightLowerLeg = { -14, 0, 0 }, RightFoot = { 14, 0, 0 }, LeftUpperLeg = { 26, 0, -6 }, LeftLowerLeg = { -26, 0, 0 }, LeftFoot = { 4, 0, 0 } }
local function gabung(a: Sudut, b: Sudut): Sudut
	local c = table.clone(a)
	for k, v in b do
		c[k] = v
	end
	return c
end

-- t = 0 adalah saat jurusnya keluar. Ancang-ancangnya di t negatif.
Pose.JURUS = {
	-- tebasan menyilang dari kiri atas ke kanan
	slash = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 4, 38, 0 }, LowerTorso = { 0, 10, 0 }, Head = { 0, -30, 0 }, RightUpperArm = { 128, 0, -52 }, RightLowerArm = { 68, 0, 0 }, LeftUpperArm = { -24, 0, -22 }, LeftLowerArm = { 34, 0, 0 } }) },
		{ t = 0.02, s = gabung(KUDA, { UpperTorso = { -10, -14, 0 }, LowerTorso = { 0, -4, 0 }, Head = { 4, 12, 0 }, RightUpperArm = { 96, 0, 18 }, RightLowerArm = { 6, 0, 0 }, LeftUpperArm = { -34, 0, -30 }, LeftLowerArm = { 24, 0, 0 } }) },
		{ t = 0.16, s = gabung(KUDA, { UpperTorso = { -14, -44, 0 }, LowerTorso = { 0, -10, 0 }, Head = { 6, 36, 0 }, RightUpperArm = { 44, 0, 74 }, RightLowerArm = { 10, 0, 0 }, LeftUpperArm = { -20, 0, -40 }, LeftLowerArm = { 30, 0, 0 } }) },
		{ t = 0.42, s = gabung(KUDA, { UpperTorso = { -8, -30, 0 }, Head = { 4, 24, 0 }, RightUpperArm = { 28, 0, 52 }, RightLowerArm = { 16, 0, 0 }, LeftUpperArm = { -8, 0, -20 }, LeftLowerArm = { 20, 0, 0 } }) },
	},
	-- lemparan dorong ke depan
	bola = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 10, -34, 0 }, Head = { -4, 30, 0 }, RightUpperArm = { -22, 0, 26 }, RightLowerArm = { 104, 0, 0 }, LeftUpperArm = { 84, 0, 8 }, LeftLowerArm = { 12, 0, 0 } }) },
		{ t = 0.03, s = gabung(KUDA, { UpperTorso = { -16, 26, 0 }, Head = { 8, -20, 0 }, RightUpperArm = { 92, 0, -6 }, RightLowerArm = { 2, 0, 0 }, RightHand = { 42, 0, 0 }, LeftUpperArm = { -30, 0, -18 }, LeftLowerArm = { 46, 0, 0 } }) },
		{ t = 0.40, s = gabung(KUDA, { UpperTorso = { -10, 18, 0 }, Head = { 6, -14, 0 }, RightUpperArm = { 78, 0, -2 }, RightLowerArm = { 12, 0, 0 }, RightHand = { 20, 0, 0 }, LeftUpperArm = { -16, 0, -14 }, LeftLowerArm = { 34, 0, 0 } }) },
	},
	-- lempar tombak dari atas bahu
	tombak = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 16, -40, 0 }, Head = { -6, 34, 0 }, RightUpperArm = { 172, 0, 28 }, RightLowerArm = { 74, 0, 0 }, LeftUpperArm = { 96, 0, 10 }, LeftLowerArm = { 0, 0, 0 } }) },
		{ t = 0.03, s = gabung(KUDA, { UpperTorso = { -24, 30, 0 }, Head = { 14, -24, 0 }, RightUpperArm = { 104, 0, -8 }, RightLowerArm = { 4, 0, 0 }, LeftUpperArm = { -28, 0, -26 }, LeftLowerArm = { 40, 0, 0 } }) },
		{ t = 0.42, s = gabung(KUDA, { UpperTorso = { -18, 34, 0 }, Head = { 10, -26, 0 }, RightUpperArm = { 48, 0, -20 }, RightLowerArm = { 12, 0, 0 }, LeftUpperArm = { -18, 0, -18 }, LeftLowerArm = { 30, 0, 0 } }) },
	},
	-- dua telapak mengangkat dari bawah
	tembok = {
		{ t = -0.30, s = gabung(KUDA, { UpperTorso = { -30, 0, 0 }, Head = { 20, 0, 0 }, RightUpperArm = { 30, 0, 14 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { 30, 0, -14 }, LeftLowerArm = { 26, 0, 0 } }) },
		{ t = 0.10, s = gabung(KUDA, { UpperTorso = { 8, 0, 0 }, Head = { -4, 0, 0 }, RightUpperArm = { 116, 0, 20 }, RightLowerArm = { 22, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { 116, 0, -20 }, LeftLowerArm = { 22, 0, 0 }, LeftHand = { 50, 0, 0 } }) },
		{ t = 0.50, s = gabung(KUDA, { UpperTorso = { 6, 0, 0 }, RightUpperArm = { 100, 0, 16 }, RightLowerArm = { 18, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { 100, 0, -16 }, LeftLowerArm = { 18, 0, 0 }, LeftHand = { 50, 0, 0 } }) },
	},
	-- tangan di atas kepala lalu ditarik turun ke tanah
	lantai = {
		{ t = -0.30, s = gabung(KUDA, { UpperTorso = { 16, 0, 0 }, Head = { -16, 0, 0 }, RightUpperArm = { 168, 0, 14 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { 168, 0, -14 }, LeftLowerArm = { 14, 0, 0 } }) },
		{ t = 0.12, s = { UpperTorso = { -34, 0, 0 }, LowerTorso = { -6, 0, 0 }, Head = { 22, 0, 0 }, RightUpperArm = { 54, 0, 12 }, RightLowerArm = { 8, 0, 0 }, LeftUpperArm = { 54, 0, -12 }, LeftLowerArm = { 8, 0, 0 }, RightUpperLeg = { 34, 0, 8 }, RightLowerLeg = { -58, 0, 0 }, RightFoot = { 18, 0, 0 }, LeftUpperLeg = { 46, 0, -8 }, LeftLowerLeg = { -62, 0, 0 }, LeftFoot = { 12, 0, 0 } } },
		{ t = 0.50, s = { UpperTorso = { -22, 0, 0 }, Head = { 14, 0, 0 }, RightUpperArm = { 44, 0, 14 }, RightLowerArm = { 12, 0, 0 }, LeftUpperArm = { 44, 0, -14 }, LeftLowerArm = { 12, 0, 0 }, RightUpperLeg = { 22, 0, 6 }, RightLowerLeg = { -38, 0, 0 }, RightFoot = { 12, 0, 0 }, LeftUpperLeg = { 30, 0, -6 }, LeftLowerLeg = { -40, 0, 0 }, LeftFoot = { 8, 0, 0 } } },
	},
	-- memutar kedua tangan seperti mengaduk udara
	tornado = {
		{ t = -0.30, s = gabung(KUDA, { UpperTorso = { 0, 48, 0 }, Head = { 0, -40, 0 }, RightUpperArm = { 96, 0, -34 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { 70, 0, -46 }, LeftLowerArm = { 24, 0, 0 } }) },
		{ t = 0.02, s = gabung(KUDA, { UpperTorso = { -4, -18, 0 }, Head = { 0, 14, 0 }, RightUpperArm = { 128, 0, 20 }, RightLowerArm = { 16, 0, 0 }, LeftUpperArm = { 96, 0, 6 }, LeftLowerArm = { 14, 0, 0 } }) },
		{ t = 0.22, s = gabung(KUDA, { UpperTorso = { 0, -46, 0 }, Head = { 0, 38, 0 }, RightUpperArm = { 150, 0, 44 }, RightLowerArm = { 12, 0, 0 }, LeftUpperArm = { 120, 0, 30 }, LeftLowerArm = { 20, 0, 0 } }) },
		{ t = 0.55, s = gabung(KUDA, { UpperTorso = { 2, -16, 0 }, Head = { 0, 12, 0 }, RightUpperArm = { 146, 0, 20 }, RightLowerArm = { 16, 0, 0 }, LeftUpperArm = { 60, 0, -10 }, LeftLowerArm = { 26, 0, 0 } }) },
	},
	-- badan condong, tangan tertinggal di belakang
	terjang = {
		{ t = -0.22, s = { UpperTorso = { -20, 0, 0 }, Head = { 14, 0, 0 }, RightUpperArm = { 36, 0, 10 }, RightLowerArm = { 70, 0, 0 }, LeftUpperArm = { 36, 0, -10 }, LeftLowerArm = { 70, 0, 0 }, RightUpperLeg = { 40, 0, 0 }, RightLowerLeg = { -72, 0, 0 }, LeftUpperLeg = { 40, 0, 0 }, LeftLowerLeg = { -72, 0, 0 } } },
		{ t = 0.06, s = { UpperTorso = { -38, 0, 0 }, LowerTorso = { -14, 0, 0 }, Head = { 40, 0, 0 }, RightUpperArm = { -58, 0, 22 }, RightLowerArm = { 6, 0, 0 }, LeftUpperArm = { -58, 0, -22 }, LeftLowerArm = { 6, 0, 0 }, RightUpperLeg = { -30, 0, 0 }, RightLowerLeg = { -20, 0, 0 }, RightFoot = { -30, 0, 0 }, LeftUpperLeg = { 34, 0, 0 }, LeftLowerLeg = { -54, 0, 0 } } },
		{ t = 0.50, s = { UpperTorso = { -20, 0, 0 }, Head = { 18, 0, 0 }, RightUpperArm = { -30, 0, 24 }, RightLowerArm = { 16, 0, 0 }, LeftUpperArm = { -30, 0, -24 }, LeftLowerArm = { 16, 0, 0 }, RightUpperLeg = { 10, 0, 0 }, RightLowerLeg = { -30, 0, 0 }, LeftUpperLeg = { 24, 0, 0 }, LeftLowerLeg = { -40, 0, 0 } } },
	},
	-- melayang tegak sedikit condong, kaki tertinggal
	terbang = {
		{ t = -0.22, s = { UpperTorso = { -16, 0, 0 }, Head = { 10, 0, 0 }, RightUpperArm = { 20, 0, 12 }, RightLowerArm = { 40, 0, 0 }, LeftUpperArm = { 20, 0, -12 }, LeftLowerArm = { 40, 0, 0 }, RightUpperLeg = { 44, 0, 0 }, RightLowerLeg = { -80, 0, 0 }, LeftUpperLeg = { 44, 0, 0 }, LeftLowerLeg = { -80, 0, 0 } } },
		{ t = 0.25, s = { UpperTorso = { -12, 0, 0 }, LowerTorso = { -22, 0, 0 }, Head = { 28, 0, 0 }, RightUpperArm = { -10, 0, 62 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { -10, 0, -62 }, LeftLowerArm = { 14, 0, 0 }, RightUpperLeg = { -8, 0, 4 }, RightLowerLeg = { -22, 0, 0 }, RightFoot = { -34, 0, 0 }, LeftUpperLeg = { 14, 0, -4 }, LeftLowerLeg = { -48, 0, 0 }, LeftFoot = { -30, 0, 0 } } },
		{ t = 3.7, s = { UpperTorso = { -12, 0, 0 }, LowerTorso = { -22, 0, 0 }, Head = { 28, 0, 0 }, RightUpperArm = { -10, 0, 58 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { -10, 0, -58 }, LeftLowerArm = { 14, 0, 0 }, RightUpperLeg = { -8, 0, 4 }, RightLowerLeg = { -22, 0, 0 }, RightFoot = { -34, 0, 0 }, LeftUpperLeg = { 14, 0, -4 }, LeftLowerLeg = { -48, 0, 0 }, LeftFoot = { -30, 0, 0 } } },
	},
	-- menyamping seperti berselancar
	seluncur = {
		{ t = -0.22, s = { UpperTorso = { -18, 20, 0 }, Head = { 6, -18, 0 }, RightUpperArm = { 30, 0, 20 }, LeftUpperArm = { 30, 0, -20 }, RightUpperLeg = { 36, 0, 6 }, RightLowerLeg = { -60, 0, 0 }, LeftUpperLeg = { 36, 0, -6 }, LeftLowerLeg = { -60, 0, 0 } } },
		{ t = 0.12, s = { UpperTorso = { -10, 34, 0 }, LowerTorso = { 0, 42, 0 }, Head = { 0, -66, 0 }, RightUpperArm = { 14, 0, 74 }, RightLowerArm = { 18, 0, 0 }, LeftUpperArm = { 26, 0, -78 }, LeftLowerArm = { 12, 0, 0 }, RightUpperLeg = { 12, 0, 30 }, RightLowerLeg = { -44, 0, 0 }, RightFoot = { 26, 0, 0 }, LeftUpperLeg = { 40, 0, -26 }, LeftLowerLeg = { -50, 0, 0 }, LeftFoot = { 12, 0, 0 } } },
		{ t = 1.0, s = { UpperTorso = { -14, 30, 0 }, LowerTorso = { 0, 42, 0 }, Head = { 2, -62, 0 }, RightUpperArm = { 6, 0, 64 }, RightLowerArm = { 24, 0, 0 }, LeftUpperArm = { 34, 0, -70 }, LeftLowerArm = { 16, 0, 0 }, RightUpperLeg = { 14, 0, 30 }, RightLowerLeg = { -50, 0, 0 }, RightFoot = { 28, 0, 0 }, LeftUpperLeg = { 42, 0, -26 }, LeftLowerLeg = { -54, 0, 0 }, LeftFoot = { 12, 0, 0 } } },
	},
	-- tinju menghantam tanah, lalu kedua tangan menarik tiangnya keluar tepat saat meletus
	pilar = {
		{ t = -0.30, s = gabung(KUDA, { UpperTorso = { 18, -20, 0 }, Head = { -12, 14, 0 }, RightUpperArm = { 176, 0, 20 }, RightLowerArm = { 60, 0, 0 }, LeftUpperArm = { 60, 0, -20 }, LeftLowerArm = { 30, 0, 0 } }) },
		{ t = 0.04, s = { UpperTorso = { -52, 18, 0 }, LowerTorso = { -10, 0, 0 }, Head = { 34, -10, 0 }, RightUpperArm = { 58, 0, 2 }, RightLowerArm = { 4, 0, 0 }, LeftUpperArm = { -40, 0, -30 }, LeftLowerArm = { 30, 0, 0 }, RightUpperLeg = { 10, 0, 8 }, RightLowerLeg = { -88, 0, 0 }, RightFoot = { 30, 0, 0 }, LeftUpperLeg = { 78, 0, -8 }, LeftLowerLeg = { -84, 0, 0 }, LeftFoot = { 8, 0, 0 } } },
		{ t = 0.46, s = { UpperTorso = { -44, 12, 0 }, Head = { 30, -8, 0 }, RightUpperArm = { 52, 0, 6 }, RightLowerArm = { 20, 0, 0 }, LeftUpperArm = { 44, 0, -10 }, LeftLowerArm = { 22, 0, 0 }, RightUpperLeg = { 12, 0, 8 }, RightLowerLeg = { -80, 0, 0 }, RightFoot = { 28, 0, 0 }, LeftUpperLeg = { 70, 0, -8 }, LeftLowerLeg = { -78, 0, 0 }, LeftFoot = { 8, 0, 0 } } },
		{ t = 0.66, s = gabung(KUDA, { UpperTorso = { 20, 0, 0 }, Head = { -18, 0, 0 }, RightUpperArm = { 172, 0, 26 }, RightLowerArm = { 10, 0, 0 }, RightHand = { 40, 0, 0 }, LeftUpperArm = { 172, 0, -26 }, LeftLowerArm = { 10, 0, 0 }, LeftHand = { 40, 0, 0 } }) },
		{ t = 1.05, s = gabung(KUDA, { UpperTorso = { 12, 0, 0 }, Head = { -12, 0, 0 }, RightUpperArm = { 150, 0, 24 }, RightLowerArm = { 16, 0, 0 }, LeftUpperArm = { 150, 0, -24 }, LeftLowerArm = { 16, 0, 0 } }) },
	},
	-- lengan ditarik jauh ke belakang bahu lalu dilecutkan; badannya ikut memutar sampai ujung cambuk sampai
	cambuk = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 14, -52, 0 }, LowerTorso = { 0, -14, 0 }, Head = { -4, 48, 0 }, RightUpperArm = { 150, 0, 70 }, RightLowerArm = { 96, 0, 0 }, RightHand = { -30, 0, 0 }, LeftUpperArm = { 70, 0, 20 }, LeftLowerArm = { 20, 0, 0 } }) },
		{ t = 0.06, s = gabung(KUDA, { UpperTorso = { -20, 20, 0 }, Head = { 8, -16, 0 }, RightUpperArm = { 112, 0, 6 }, RightLowerArm = { 10, 0, 0 }, RightHand = { 30, 0, 0 }, LeftUpperArm = { -34, 0, -26 }, LeftLowerArm = { 40, 0, 0 } }) },
		{ t = 0.22, s = gabung(KUDA, { UpperTorso = { -22, 52, 0 }, LowerTorso = { 0, 10, 0 }, Head = { 10, -44, 0 }, RightUpperArm = { 66, 0, -46 }, RightLowerArm = { 6, 0, 0 }, RightHand = { 40, 0, 0 }, LeftUpperArm = { -46, 0, -34 }, LeftLowerArm = { 34, 0, 0 } }) },
		{ t = 0.52, s = gabung(KUDA, { UpperTorso = { -12, 34, 0 }, Head = { 6, -28, 0 }, RightUpperArm = { 40, 0, -28 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { -20, 0, -22 }, LeftLowerArm = { 28, 0, 0 } }) },
	},
	-- menciduk udara dari bawah lalu melemparnya ke langit
	naik = {
		{ t = -0.30, s = { UpperTorso = { -40, 0, 0 }, Head = { 26, 0, 0 }, RightUpperArm = { 10, 0, 40 }, RightLowerArm = { 40, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { 10, 0, -40 }, LeftLowerArm = { 40, 0, 0 }, LeftHand = { 50, 0, 0 }, RightUpperLeg = { 52, 0, 12 }, RightLowerLeg = { -92, 0, 0 }, RightFoot = { 30, 0, 0 }, LeftUpperLeg = { 52, 0, -12 }, LeftLowerLeg = { -92, 0, 0 }, LeftFoot = { 30, 0, 0 } } },
		{ t = 0.14, s = gabung(KUDA, { UpperTorso = { 6, 0, 0 }, Head = { -6, 0, 0 }, RightUpperArm = { 92, 0, 12 }, RightLowerArm = { 34, 0, 0 }, RightHand = { -50, 0, 0 }, LeftUpperArm = { 92, 0, -12 }, LeftLowerArm = { 34, 0, 0 }, LeftHand = { -50, 0, 0 } }) },
		{ t = 0.42, s = { UpperTorso = { 24, 0, 0 }, Head = { -24, 0, 0 }, RightUpperArm = { 178, 0, 30 }, RightLowerArm = { 4, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 178, 0, -30 }, LeftLowerArm = { 4, 0, 0 }, LeftHand = { -40, 0, 0 }, RightUpperLeg = { -8, 0, 4 }, RightFoot = { -24, 0, 0 }, LeftUpperLeg = { 6, 0, -4 }, LeftFoot = { -24, 0, 0 } } },
		{ t = 0.80, s = gabung(KUDA, { UpperTorso = { 10, 0, 0 }, Head = { -10, 0, 0 }, RightUpperArm = { 150, 0, 34 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { 150, 0, -34 }, LeftLowerArm = { 14, 0, 0 } }) },
	},
	-- dua tebasan: kanan ke kiri, lalu punggung tangan kiri memanggilnya pulang
	ganda = {
		{ t = -0.26, s = gabung(KUDA, { UpperTorso = { 4, -46, 0 }, Head = { 0, 38, 0 }, RightUpperArm = { 86, 0, 84 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { 64, 0, 40 }, LeftLowerArm = { 74, 0, 0 } }) },
		{ t = 0.06, s = gabung(KUDA, { UpperTorso = { -10, 40, 0 }, Head = { 4, -32, 0 }, RightUpperArm = { 88, 0, -46 }, RightLowerArm = { 8, 0, 0 }, LeftUpperArm = { 70, 0, 52 }, LeftLowerArm = { 80, 0, 0 } }) },
		{ t = 0.34, s = gabung(KUDA, { UpperTorso = { -6, -38, 0 }, Head = { 4, 30, 0 }, RightUpperArm = { 30, 0, 40 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { 92, 0, -78 }, LeftLowerArm = { 6, 0, 0 }, LeftHand = { 20, 0, 0 } }) },
		{ t = 0.90, s = gabung(KUDA, { UpperTorso = { -4, -20, 0 }, Head = { 2, 16, 0 }, RightUpperArm = { 18, 0, 20 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { 96, 0, -30 }, LeftLowerArm = { 24, 0, 0 }, LeftHand = { 40, 0, 0 } }) },
	},
	-- hentakan kaki lalu pukulan rendah yang mendorong barisan taringnya maju
	taring = {
		{ t = -0.28, s = { UpperTorso = { 14, -30, 0 }, Head = { -6, 24, 0 }, RightUpperArm = { -30, 0, 24 }, RightLowerArm = { 110, 0, 0 }, LeftUpperArm = { 70, 0, -6 }, LeftLowerArm = { 20, 0, 0 }, RightUpperLeg = { -14, 0, 4 }, RightLowerLeg = { -10, 0, 0 }, LeftUpperLeg = { 92, 0, -4 }, LeftLowerLeg = { -84, 0, 0 }, LeftFoot = { -10, 0, 0 } } },
		{ t = 0.04, s = { UpperTorso = { -46, 34, 0 }, LowerTorso = { -8, 0, 0 }, Head = { 34, -24, 0 }, RightUpperArm = { 66, 0, -4 }, RightLowerArm = { 2, 0, 0 }, RightHand = { 30, 0, 0 }, LeftUpperArm = { -44, 0, -24 }, LeftLowerArm = { 40, 0, 0 }, RightUpperLeg = { -26, 0, 6 }, RightLowerLeg = { -30, 0, 0 }, RightFoot = { -10, 0, 0 }, LeftUpperLeg = { 66, 0, -6 }, LeftLowerLeg = { -62, 0, 0 }, LeftFoot = { 6, 0, 0 } } },
		{ t = 0.55, s = { UpperTorso = { -36, 26, 0 }, Head = { 28, -18, 0 }, RightUpperArm = { 74, 0, 0 }, RightLowerArm = { 8, 0, 0 }, RightHand = { 24, 0, 0 }, LeftUpperArm = { -26, 0, -20 }, LeftLowerArm = { 34, 0, 0 }, RightUpperLeg = { -20, 0, 6 }, RightLowerLeg = { -26, 0, 0 }, LeftUpperLeg = { 54, 0, -6 }, LeftLowerLeg = { -52, 0, 0 }, LeftFoot = { 4, 0, 0 } } },
	},
	-- sabetan mendatar serendah lutut dengan putaran pinggul penuh
	sabit = {
		{ t = -0.28, s = { UpperTorso = { -14, -62, 0 }, LowerTorso = { 0, -22, 0 }, Head = { 6, 60, 0 }, RightUpperArm = { 74, 0, 82 }, RightLowerArm = { 20, 0, 0 }, LeftUpperArm = { 82, 0, 58 }, LeftLowerArm = { 40, 0, 0 }, RightUpperLeg = { 34, 0, 16 }, RightLowerLeg = { -66, 0, 0 }, RightFoot = { 22, 0, 0 }, LeftUpperLeg = { 40, 0, -16 }, LeftLowerLeg = { -60, 0, 0 }, LeftFoot = { 14, 0, 0 } } },
		{ t = 0.05, s = { UpperTorso = { -26, 6, 0 }, Head = { 16, -4, 0 }, RightUpperArm = { 82, 0, 6 }, RightLowerArm = { 4, 0, 0 }, LeftUpperArm = { 40, 0, -40 }, LeftLowerArm = { 20, 0, 0 }, RightUpperLeg = { 38, 0, 16 }, RightLowerLeg = { -72, 0, 0 }, RightFoot = { 24, 0, 0 }, LeftUpperLeg = { 44, 0, -16 }, LeftLowerLeg = { -66, 0, 0 }, LeftFoot = { 14, 0, 0 } } },
		{ t = 0.20, s = { UpperTorso = { -20, 66, 0 }, LowerTorso = { 0, 18, 0 }, Head = { 12, -60, 0 }, RightUpperArm = { 80, 0, -64 }, RightLowerArm = { 6, 0, 0 }, LeftUpperArm = { -20, 0, -76 }, LeftLowerArm = { 16, 0, 0 }, RightUpperLeg = { 30, 0, 16 }, RightLowerLeg = { -58, 0, 0 }, RightFoot = { 20, 0, 0 }, LeftUpperLeg = { 38, 0, -16 }, LeftLowerLeg = { -58, 0, 0 }, LeftFoot = { 12, 0, 0 } } },
		{ t = 0.52, s = gabung(KUDA, { UpperTorso = { -10, 44, 0 }, Head = { 6, -38, 0 }, RightUpperArm = { 58, 0, -44 }, RightLowerArm = { 20, 0, 0 }, LeftUpperArm = { -14, 0, -40 }, LeftLowerArm = { 26, 0, 0 } }) },
	},
	-- dua lengan bersilang di dada lalu dibuka lebar
	kipas = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { -14, 0, 0 }, Head = { 10, 0, 0 }, RightUpperArm = { 78, 0, -52 }, RightLowerArm = { 96, 0, 0 }, LeftUpperArm = { 70, 0, 52 }, LeftLowerArm = { 96, 0, 0 } }) },
		{ t = 0.06, s = gabung(KUDA, { UpperTorso = { 6, 0, 0 }, Head = { -2, 0, 0 }, RightUpperArm = { 88, 0, 62 }, RightLowerArm = { 4, 0, 0 }, RightHand = { 30, 0, 0 }, LeftUpperArm = { 88, 0, -62 }, LeftLowerArm = { 4, 0, 0 }, LeftHand = { 30, 0, 0 } }) },
		{ t = 0.48, s = gabung(KUDA, { UpperTorso = { 2, 0, 0 }, RightUpperArm = { 70, 0, 72 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { 70, 0, -72 }, LeftLowerArm = { 14, 0, 0 } }) },
	},
	-- satu lengan menunjuk langit, lalu ditarik turun menyuruh sesuatu jatuh
	panggil = {
		{ t = -0.30, s = gabung(KUDA, { UpperTorso = { 16, -24, 0 }, Head = { -26, 16, 0 }, RightUpperArm = { 178, 0, 10 }, RightLowerArm = { 4, 0, 0 }, RightHand = { -20, 0, 0 }, LeftUpperArm = { 30, 0, -34 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.20, s = gabung(KUDA, { UpperTorso = { 20, -28, 0 }, Head = { -28, 18, 0 }, RightUpperArm = { 184, 0, 14 }, RightLowerArm = { 0, 0, 0 }, LeftUpperArm = { 20, 0, -40 }, LeftLowerArm = { 70, 0, 0 } }) },
		{ t = 0.42, s = gabung(KUDA, { UpperTorso = { -30, 22, 0 }, LowerTorso = { -4, 0, 0 }, Head = { 20, -16, 0 }, RightUpperArm = { 64, 0, -14 }, RightLowerArm = { 4, 0, 0 }, RightHand = { 30, 0, 0 }, LeftUpperArm = { -36, 0, -28 }, LeftLowerArm = { 36, 0, 0 } }) },
		{ t = 0.85, s = gabung(KUDA, { UpperTorso = { -18, 14, 0 }, Head = { 12, -10, 0 }, RightUpperArm = { 52, 0, -6 }, RightLowerArm = { 14, 0, 0 }, LeftUpperArm = { -20, 0, -22 }, LeftLowerArm = { 34, 0, 0 } }) },
	},
	-- satu telunjuk lurus ke depan, badan menahan hentakannya
	bidik = {
		{ t = -0.24, s = gabung(KUDA, { UpperTorso = { 6, 62, 0 }, Head = { 0, -56, 0 }, RightUpperArm = { 84, 0, 66 }, RightLowerArm = { 84, 0, 0 }, LeftUpperArm = { 30, 0, -30 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.02, s = gabung(KUDA, { UpperTorso = { -4, 66, 0 }, Head = { 2, -62, 0 }, RightUpperArm = { 90, 0, 68 }, RightLowerArm = { 0, 0, 0 }, LeftUpperArm = { -20, 0, -46 }, LeftLowerArm = { 70, 0, 0 } }) },
		{ t = 0.12, s = gabung(KUDA, { UpperTorso = { 10, 58, 0 }, Head = { -4, -52, 0 }, RightUpperArm = { 116, 0, 62 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { -14, 0, -44 }, LeftLowerArm = { 66, 0, 0 } }) },
		{ t = 0.40, s = gabung(KUDA, { UpperTorso = { 0, 44, 0 }, Head = { 0, -38, 0 }, RightUpperArm = { 74, 0, 50 }, RightLowerArm = { 22, 0, 0 }, LeftUpperArm = { 0, 0, -26 }, LeftLowerArm = { 44, 0, 0 } }) },
	},
	-- tangan bercakar ditarik dari atas bahu menyilang ke bawah
	cakar = {
		{ t = -0.24, s = gabung(KUDA, { UpperTorso = { 16, -44, 0 }, Head = { -6, 38, 0 }, RightUpperArm = { 164, 0, 52 }, RightLowerArm = { 62, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 60, 0, 10 }, LeftLowerArm = { 40, 0, 0 } }) },
		{ t = 0.05, s = gabung(KUDA, { UpperTorso = { -30, 34, 0 }, LowerTorso = { 0, 8, 0 }, Head = { 18, -28, 0 }, RightUpperArm = { 72, 0, -40 }, RightLowerArm = { 24, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { -40, 0, -34 }, LeftLowerArm = { 30, 0, 0 } }) },
		{ t = 0.20, s = gabung(KUDA, { UpperTorso = { -34, 52, 0 }, Head = { 20, -44, 0 }, RightUpperArm = { 30, 0, -56 }, RightLowerArm = { 30, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { -48, 0, -40 }, LeftLowerArm = { 24, 0, 0 } }) },
		{ t = 0.44, s = gabung(KUDA, { UpperTorso = { -16, 28, 0 }, Head = { 8, -22, 0 }, RightUpperArm = { 30, 0, -26 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { -18, 0, -22 }, LeftLowerArm = { 28, 0, 0 } }) },
	},
	-- pukulan lurus dengan seluruh badan
	tinju = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 12, -58, 0 }, LowerTorso = { 0, -16, 0 }, Head = { -4, 54, 0 }, RightUpperArm = { 10, 0, 40 }, RightLowerArm = { 128, 0, 0 }, LeftUpperArm = { 88, 0, 4 }, LeftLowerArm = { 20, 0, 0 } }) },
		{ t = 0.06, s = { UpperTorso = { -20, 50, 0 }, LowerTorso = { -4, 16, 0 }, Head = { 10, -46, 0 }, RightUpperArm = { 92, 0, -12 }, RightLowerArm = { 0, 0, 0 }, LeftUpperArm = { -36, 0, -20 }, LeftLowerArm = { 104, 0, 0 }, RightUpperLeg = { -34, 0, 6 }, RightLowerLeg = { -8, 0, 0 }, RightFoot = { 6, 0, 0 }, LeftUpperLeg = { 58, 0, -6 }, LeftLowerLeg = { -58, 0, 0 }, LeftFoot = { 2, 0, 0 } } },
		{ t = 0.30, s = { UpperTorso = { -18, 46, 0 }, Head = { 8, -42, 0 }, RightUpperArm = { 88, 0, -8 }, RightLowerArm = { 4, 0, 0 }, LeftUpperArm = { -28, 0, -18 }, LeftLowerArm = { 92, 0, 0 }, RightUpperLeg = { -28, 0, 6 }, RightLowerLeg = { -10, 0, 0 }, LeftUpperLeg = { 50, 0, -6 }, LeftLowerLeg = { -52, 0, 0 }, LeftFoot = { 2, 0, 0 } } },
	},
	-- kepala dan bahu masuk duluan, tangan merapat: badannya jadi kilat
	kedip = {
		{ t = -0.16, s = { UpperTorso = { -34, 0, 0 }, Head = { 26, 0, 0 }, RightUpperArm = { 60, 0, -20 }, RightLowerArm = { 110, 0, 0 }, LeftUpperArm = { 60, 0, 20 }, LeftLowerArm = { 110, 0, 0 }, RightUpperLeg = { 56, 0, 0 }, RightLowerLeg = { -96, 0, 0 }, LeftUpperLeg = { 34, 0, 0 }, LeftLowerLeg = { -80, 0, 0 } } },
		{ t = 0.14, s = { UpperTorso = { -40, 0, 0 }, Head = { 36, 0, 0 }, RightUpperArm = { -50, 0, 18 }, RightLowerArm = { 6, 0, 0 }, LeftUpperArm = { -50, 0, -18 }, LeftLowerArm = { 6, 0, 0 }, RightUpperLeg = { 48, 0, 10 }, RightLowerLeg = { -70, 0, 0 }, LeftUpperLeg = { -30, 0, -6 }, LeftLowerLeg = { -24, 0, 0 } } },
		{ t = 0.34, s = { UpperTorso = { -26, 0, 0 }, Head = { 20, 0, 0 }, RightUpperArm = { 10, 0, 40 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { -20, 0, -40 }, LeftLowerArm = { 30, 0, 0 }, RightUpperLeg = { 56, 0, 14 }, RightLowerLeg = { -80, 0, 0 }, RightFoot = { 20, 0, 0 }, LeftUpperLeg = { 20, 0, -14 }, LeftLowerLeg = { -60, 0, 0 }, LeftFoot = { 24, 0, 0 } } },
	},
	-- lengan bawah bersilang di depan dada, kuda-kuda rendah
	lindung = {
		{ t = -0.26, s = gabung(KUDA, { UpperTorso = { 10, 0, 0 }, Head = { -6, 0, 0 }, RightUpperArm = { 40, 0, 70 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { 40, 0, -70 }, LeftLowerArm = { 30, 0, 0 } }) },
		{ t = 0.10, s = { UpperTorso = { -18, 0, 0 }, LowerTorso = { -4, 0, 0 }, Head = { 14, 0, 0 }, RightUpperArm = { 82, 0, -34 }, RightLowerArm = { 84, 0, 0 }, LeftUpperArm = { 76, 0, 34 }, LeftLowerArm = { 84, 0, 0 }, RightUpperLeg = { 36, 0, 16 }, RightLowerLeg = { -62, 0, 0 }, RightFoot = { 20, 0, 0 }, LeftUpperLeg = { 42, 0, -16 }, LeftLowerLeg = { -62, 0, 0 }, LeftFoot = { 14, 0, 0 } } },
		{ t = 0.55, s = { UpperTorso = { -10, 0, 0 }, Head = { 8, 0, 0 }, RightUpperArm = { 60, 0, -20 }, RightLowerArm = { 70, 0, 0 }, LeftUpperArm = { 56, 0, 20 }, LeftLowerArm = { 70, 0, 0 }, RightUpperLeg = { 24, 0, 12 }, RightLowerLeg = { -42, 0, 0 }, RightFoot = { 14, 0, 0 }, LeftUpperLeg = { 30, 0, -12 }, LeftLowerLeg = { -44, 0, 0 }, LeftFoot = { 10, 0, 0 } } },
	},
	-- dua telapak mendorong ke depan
	dorong = {
		{ t = -0.26, s = gabung(KUDA, { UpperTorso = { 10, 0, 0 }, Head = { -6, 0, 0 }, RightUpperArm = { 30, 0, 24 }, RightLowerArm = { 118, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 30, 0, -24 }, LeftLowerArm = { 118, 0, 0 }, LeftHand = { -40, 0, 0 } }) },
		{ t = 0.06, s = gabung(KUDA, { UpperTorso = { -20, 0, 0 }, LowerTorso = { -4, 0, 0 }, Head = { 14, 0, 0 }, RightUpperArm = { 92, 0, -6 }, RightLowerArm = { 4, 0, 0 }, RightHand = { -70, 0, 0 }, LeftUpperArm = { 92, 0, 6 }, LeftLowerArm = { 4, 0, 0 }, LeftHand = { -70, 0, 0 } }) },
		{ t = 0.42, s = gabung(KUDA, { UpperTorso = { -14, 0, 0 }, Head = { 10, 0, 0 }, RightUpperArm = { 86, 0, 0 }, RightLowerArm = { 12, 0, 0 }, RightHand = { -60, 0, 0 }, LeftUpperArm = { 86, 0, 0 }, LeftLowerArm = { 12, 0, 0 }, LeftHand = { -60, 0, 0 } }) },
	},
	-- satu telapak ditahan di depan selama jurusnya menyembur
	sembur = {
		{ t = -0.24, s = gabung(KUDA, { UpperTorso = { 6, -34, 0 }, Head = { -4, 30, 0 }, RightUpperArm = { 40, 0, 40 }, RightLowerArm = { 110, 0, 0 }, LeftUpperArm = { 50, 0, -20 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.08, s = gabung(KUDA, { UpperTorso = { -12, 26, 0 }, Head = { 8, -22, 0 }, RightUpperArm = { 94, 0, 4 }, RightLowerArm = { 2, 0, 0 }, RightHand = { -64, 0, 0 }, LeftUpperArm = { 60, 0, 34 }, LeftLowerArm = { 70, 0, 0 } }) },
		{ t = 1.40, s = gabung(KUDA, { UpperTorso = { -10, 30, 0 }, Head = { 6, -26, 0 }, RightUpperArm = { 92, 0, 6 }, RightLowerArm = { 6, 0, 0 }, RightHand = { -60, 0, 0 }, LeftUpperArm = { 56, 0, 30 }, LeftLowerArm = { 74, 0, 0 } }) },
	},
	-- melempar lengan ke depan, mencengkeram, lalu menariknya ke pinggang
	tarik = {
		{ t = -0.24, s = gabung(KUDA, { UpperTorso = { 10, -40, 0 }, Head = { -4, 36, 0 }, RightUpperArm = { 130, 0, 46 }, RightLowerArm = { 70, 0, 0 }, LeftUpperArm = { 70, 0, 0 }, LeftLowerArm = { 20, 0, 0 } }) },
		{ t = 0.05, s = gabung(KUDA, { UpperTorso = { -22, 34, 0 }, LowerTorso = { 0, 8, 0 }, Head = { 12, -30, 0 }, RightUpperArm = { 96, 0, -8 }, RightLowerArm = { 0, 0, 0 }, RightHand = { -20, 0, 0 }, LeftUpperArm = { -30, 0, -26 }, LeftLowerArm = { 50, 0, 0 } }) },
		{ t = 0.22, s = gabung(KUDA, { UpperTorso = { -20, 34, 0 }, Head = { 12, -30, 0 }, RightUpperArm = { 92, 0, -6 }, RightLowerArm = { 10, 0, 0 }, RightHand = { 60, 0, 0 }, LeftUpperArm = { -26, 0, -24 }, LeftLowerArm = { 54, 0, 0 } }) },
		{ t = 0.46, s = gabung(KUDA, { UpperTorso = { 16, -36, 0 }, LowerTorso = { 4, -8, 0 }, Head = { -8, 32, 0 }, RightUpperArm = { -10, 0, 30 }, RightLowerArm = { 120, 0, 0 }, RightHand = { 40, 0, 0 }, LeftUpperArm = { 74, 0, 6 }, LeftLowerArm = { 24, 0, 0 } }) },
	},
	-- tiga ayunan: kanan ke kiri, balik, lalu dari atas
	tongkat = {
		{ t = -0.26, s = gabung(KUDA, { UpperTorso = { 6, -58, 0 }, LowerTorso = { 0, -14, 0 }, Head = { -2, 52, 0 }, RightUpperArm = { 82, 0, 78 }, RightLowerArm = { 34, 0, 0 }, LeftUpperArm = { 72, 0, 50 }, LeftLowerArm = { 70, 0, 0 } }) },
		{ t = 0.16, s = gabung(KUDA, { UpperTorso = { -14, 58, 0 }, LowerTorso = { 0, 14, 0 }, Head = { 8, -52, 0 }, RightUpperArm = { 82, 0, -58 }, RightLowerArm = { 10, 0, 0 }, LeftUpperArm = { -24, 0, -40 }, LeftLowerArm = { 40, 0, 0 } }) },
		{ t = 0.46, s = gabung(KUDA, { UpperTorso = { -8, 62, 0 }, Head = { 4, -54, 0 }, RightUpperArm = { 76, 0, -66 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { -28, 0, -42 }, LeftLowerArm = { 34, 0, 0 } }) },
		{ t = 0.58, s = gabung(KUDA, { UpperTorso = { -10, -52, 0 }, LowerTorso = { 0, -12, 0 }, Head = { 6, 46, 0 }, RightUpperArm = { 84, 0, 74 }, RightLowerArm = { 6, 0, 0 }, LeftUpperArm = { 58, 0, 40 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.82, s = gabung(KUDA, { UpperTorso = { 22, -20, 0 }, Head = { -16, 14, 0 }, RightUpperArm = { 172, 0, 16 }, RightLowerArm = { 50, 0, 0 }, LeftUpperArm = { 160, 0, -8 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.98, s = gabung(KUDA, { UpperTorso = { -44, 14, 0 }, LowerTorso = { -8, 0, 0 }, Head = { 28, -10, 0 }, RightUpperArm = { 52, 0, -10 }, RightLowerArm = { 2, 0, 0 }, LeftUpperArm = { 44, 0, 12 }, LeftLowerArm = { 16, 0, 0 } }) },
		{ t = 1.20, s = gabung(KUDA, { UpperTorso = { -34, 10, 0 }, Head = { 22, -8, 0 }, RightUpperArm = { 46, 0, -6 }, RightLowerArm = { 10, 0, 0 }, LeftUpperArm = { 36, 0, 8 }, LeftLowerArm = { 24, 0, 0 } }) },
	},
	-- lengan menutup di dada, lalu membuka tegas saat zirahnya terpasang
	zirah = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { -26, 0, 0 }, Head = { 22, 0, 0 }, RightUpperArm = { 72, 0, -46 }, RightLowerArm = { 108, 0, 0 }, LeftUpperArm = { 66, 0, 46 }, LeftLowerArm = { 108, 0, 0 } }) },
		{ t = 0.10, s = gabung(KUDA, { UpperTorso = { 16, 0, 0 }, Head = { -14, 0, 0 }, RightUpperArm = { -14, 0, 58 }, RightLowerArm = { 42, 0, 0 }, RightHand = { 20, 0, 0 }, LeftUpperArm = { -14, 0, -58 }, LeftLowerArm = { 42, 0, 0 }, LeftHand = { 20, 0, 0 } }) },
		{ t = 0.55, s = gabung(KUDA, { UpperTorso = { 10, 0, 0 }, Head = { -8, 0, 0 }, RightUpperArm = { -6, 0, 42 }, RightLowerArm = { 54, 0, 0 }, LeftUpperArm = { -6, 0, -42 }, LeftLowerArm = { 54, 0, 0 } }) },
	},
	-- satu tangan mengangkat obor tinggi-tinggi lalu menurunkannya ke samping
	obor = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { -14, 20, 0 }, Head = { 10, -14, 0 }, RightUpperArm = { 24, 0, 10 }, RightLowerArm = { 60, 0, 0 }, LeftUpperArm = { 40, 0, 20 }, LeftLowerArm = { 70, 0, 0 } }) },
		{ t = 0.14, s = gabung(KUDA, { UpperTorso = { 16, -16, 0 }, Head = { -18, 12, 0 }, RightUpperArm = { 172, 0, 16 }, RightLowerArm = { 4, 0, 0 }, LeftUpperArm = { -16, 0, -40 }, LeftLowerArm = { 40, 0, 0 } }) },
		{ t = 0.60, s = gabung(KUDA, { UpperTorso = { 4, -8, 0 }, Head = { -4, 6, 0 }, RightUpperArm = { 58, 0, 18 }, RightLowerArm = { 62, 0, 0 }, LeftUpperArm = { 0, 0, -22 }, LeftLowerArm = { 30, 0, 0 } }) },
	},
	-- berlutut, kedua telapak di tanah, diam menyerap tenaganya
	semedi = {
		{ t = -0.26, s = { UpperTorso = { 10, 0, 0 }, Head = { -10, 0, 0 }, RightUpperArm = { 120, 0, 20 }, RightLowerArm = { 30, 0, 0 }, LeftUpperArm = { 120, 0, -20 }, LeftLowerArm = { 30, 0, 0 }, RightUpperLeg = { 20, 0, 6 }, RightLowerLeg = { -36, 0, 0 }, LeftUpperLeg = { 26, 0, -6 }, LeftLowerLeg = { -36, 0, 0 } } },
		{ t = 0.20, s = { UpperTorso = { -44, 0, 0 }, LowerTorso = { -10, 0, 0 }, Head = { 30, 0, 0 }, RightUpperArm = { 58, 0, 16 }, RightLowerArm = { 6, 0, 0 }, RightHand = { -50, 0, 0 }, LeftUpperArm = { 58, 0, -16 }, LeftLowerArm = { 6, 0, 0 }, LeftHand = { -50, 0, 0 }, RightUpperLeg = { 16, 0, 8 }, RightLowerLeg = { -94, 0, 0 }, RightFoot = { 30, 0, 0 }, LeftUpperLeg = { 82, 0, -8 }, LeftLowerLeg = { -90, 0, 0 }, LeftFoot = { 8, 0, 0 } } },
		{ t = 3.90, s = { UpperTorso = { -36, 0, 0 }, LowerTorso = { -8, 0, 0 }, Head = { 24, 0, 0 }, RightUpperArm = { 52, 0, 16 }, RightLowerArm = { 10, 0, 0 }, RightHand = { -50, 0, 0 }, LeftUpperArm = { 52, 0, -16 }, LeftLowerArm = { 10, 0, 0 }, LeftHand = { -50, 0, 0 }, RightUpperLeg = { 16, 0, 8 }, RightLowerLeg = { -92, 0, 0 }, RightFoot = { 30, 0, 0 }, LeftUpperLeg = { 80, 0, -8 }, LeftLowerLeg = { -88, 0, 0 }, LeftFoot = { 8, 0, 0 } } },
	},
	-- dua telapak berhadapan atas dan bawah, lalu dibalik seperti membalik jam pasir
	jam = {
		{ t = -0.28, s = gabung(KUDA, { UpperTorso = { 0, -16, 0 }, Head = { 0, 12, 0 }, RightUpperArm = { 116, 0, -20 }, RightLowerArm = { 74, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 40, 0, 26 }, LeftLowerArm = { 70, 0, 0 }, LeftHand = { 50, 0, 0 } }) },
		{ t = 0.12, s = gabung(KUDA, { UpperTorso = { 0, 16, 0 }, Head = { 0, -12, 0 }, RightUpperArm = { 40, 0, -26 }, RightLowerArm = { 70, 0, 0 }, RightHand = { 50, 0, 0 }, LeftUpperArm = { 116, 0, 20 }, LeftLowerArm = { 74, 0, 0 }, LeftHand = { -40, 0, 0 } }) },
		{ t = 0.40, s = gabung(KUDA, { UpperTorso = { 10, 0, 0 }, Head = { -10, 0, 0 }, RightUpperArm = { 150, 0, 24 }, RightLowerArm = { 20, 0, 0 }, RightHand = { -30, 0, 0 }, LeftUpperArm = { 150, 0, -24 }, LeftLowerArm = { 20, 0, 0 }, LeftHand = { -30, 0, 0 } }) },
		{ t = 0.80, s = gabung(KUDA, { UpperTorso = { 6, 0, 0 }, Head = { -6, 0, 0 }, RightUpperArm = { 120, 0, 28 }, RightLowerArm = { 26, 0, 0 }, LeftUpperArm = { 120, 0, -28 }, LeftLowerArm = { 26, 0, 0 } }) },
	},
	-- lengan kanan terbuka menahan bola yang makin besar, tangan kiri menyuapinya
	tahanBola = {
		{ t = -0.26, s = gabung(KUDA, { UpperTorso = { 4, -20, 0 }, Head = { 0, 14, 0 }, RightUpperArm = { 60, 0, 30 }, RightLowerArm = { 60, 0, 0 }, LeftUpperArm = { 70, 0, 20 }, LeftLowerArm = { 60, 0, 0 } }) },
		{ t = 0.20, s = gabung(KUDA, { UpperTorso = { 8, -30, 0 }, Head = { -4, 22, 0 }, RightUpperArm = { 74, 0, 58 }, RightLowerArm = { 34, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 78, 0, 44 }, LeftLowerArm = { 34, 0, 0 }, LeftHand = { -30, 0, 0 } }) },
		{ t = 2.90, s = gabung(KUDA, { UpperTorso = { 16, -42, 0 }, LowerTorso = { 0, -8, 0 }, Head = { -8, 36, 0 }, RightUpperArm = { 58, 0, 78 }, RightLowerArm = { 26, 0, 0 }, RightHand = { -40, 0, 0 }, LeftUpperArm = { 84, 0, 48 }, LeftLowerArm = { 24, 0, 0 }, LeftHand = { -30, 0, 0 } }) },
	},
	-- menghujam tiga kali dari atas kepala; dipakai palu
	palu = {} :: any,
	-- enam tebasan melintang; dipakai Pedang Fajar
	pedang = {} :: any,
} :: { [string]: { Bingkai } }
do
	local ANGKAT = gabung(KUDA, { UpperTorso = { 26, 0, 0 }, Head = { -20, 0, 0 }, RightUpperArm = { 176, 0, 12 }, RightLowerArm = { 56, 0, 0 }, LeftUpperArm = { 172, 0, -12 }, LeftLowerArm = { 60, 0, 0 } })
	local HUJAM = gabung(KUDA, { UpperTorso = { -50, 0, 0 }, LowerTorso = { -8, 0, 0 }, Head = { 34, 0, 0 }, RightUpperArm = { 48, 0, -8 }, RightLowerArm = { 2, 0, 0 }, LeftUpperArm = { 48, 0, 8 }, LeftLowerArm = { 2, 0, 0 } })
	local function rangkai(nama: string, saat: { number }, a: { Sudut }, b: { Sudut }, ayun: number)
		local isi = {}
		for i, t in saat do
			local k = (i - 1) % #a + 1
			table.insert(isi, { t = if i == 1 then math.min(t - 0.2, -0.26) else t - ayun, s = a[k] })
			table.insert(isi, { t = t + 0.06, s = b[k] })
			table.insert(isi, { t = t + 0.16, s = b[k] })
		end
		Pose.JURUS[nama] = isi
	end
	rangkai("palu", { 0.16, 0.60, 1.04 }, { ANGKAT }, { HUJAM }, 0.10)
	rangkai("tempa", { 0.70, 1.35, 2.0 }, { ANGKAT }, { HUJAM }, 0.16)
	local T = Pose.JURUS.tongkat
	rangkai("pedang", { 0.14, 0.56, 0.98, 1.40, 1.82, 2.24 }, { T[1].s, T[3].s }, { T[2].s, T[4].s }, 0.08)
end

Pose.PULANG = 0.3 -- detik kembali ke gerak biasa
Pose.MASUK = 0.12

-- Racikan ditulis dengan elemen menurut abjad; urutan melukisnya tidak mengubah geraknya.
local KHUSUS = {
	["es:serang"] = "tombak", ["angin:gerak"] = "terbang", ["es:gerak"] = "seluncur",
	["api:puncak"] = "pilar", ["api:silang"] = "cambuk", ["angin:puncak"] = "naik", ["angin:silang"] = "ganda", ["es:puncak"] = "taring", ["es:silang"] = "sabit",
	["petir:serang"] = "bidik", ["petir:area"] = "panggil", ["petir:gerak"] = "kedip", ["petir:puncak"] = "pilar", ["petir:silang"] = "cakar",
	["tanah:gerak"] = "naik", ["tanah:puncak"] = "tembok", ["tanah:silang"] = "tinju",
	["gerak|angin+api"] = "terbang", ["gerak|angin+es"] = "seluncur", ["gerak|es+petir"] = "kedip", ["gerak|angin+petir"] = "kedip",
	["gerak|api+tanah"] = "seluncur", ["gerak|es+tanah"] = "seluncur", ["gerak|angin+tanah"] = "seluncur", ["gerak|petir+tanah"] = "seluncur",
	["serang|es+petir"] = "bidik", ["serang|petir+tanah"] = "bidik", ["serang|es+tanah"] = "tombak", ["serang|angin+tanah"] = "ganda",
	["tahan|es+tanah"] = "lindung", ["tahan|angin+tanah"] = "lindung", ["tahan|angin+petir"] = "kipas", ["tahan|petir+tanah"] = "panggil", ["tahan|api+petir"] = "pilar",
	["area|angin+petir"] = "panggil", ["area|angin+tanah"] = "panggil",
	-- simbol bertumpuk
	["api:plus"] = "sembur", ["angin:plus"] = "dorong", ["es:plus"] = "dorong", ["petir:plus"] = "dorong", ["tanah:plus"] = "tinju",
	["api:sabit"] = "tarik", ["angin:sabit"] = "sembur", ["es:sabit"] = "tarik", ["petir:sabit"] = "tarik", ["tanah:sabit"] = "panggil",
	["api:ketupat"] = "panggil", ["angin:ketupat"] = "panggil", ["es:ketupat"] = "panggil", ["petir:ketupat"] = "panggil", ["tanah:ketupat"] = "panggil",
	["es:kotak"] = "lindung", ["angin:kotak"] = "kipas", ["petir:kotak"] = "tembok", ["tanah:kotak"] = "tembok",
	["api:mata"] = "kipas", ["angin:mata"] = "ganda", ["es:mata"] = "lindung", ["petir:mata"] = "lantai", ["tanah:mata"] = "kedip",
	["api:bidik"] = "bidik", ["angin:bidik"] = "bidik", ["es:bidik"] = "bidik", ["petir:bidik"] = "bidik", ["tanah:bidik"] = "bidik",
	["api:segilima"] = "zirah", ["angin:segilima"] = "kipas", ["es:segilima"] = "zirah", ["petir:segilima"] = "lindung", ["tanah:segilima"] = "zirah",
	["api:matahari"] = "obor", ["angin:matahari"] = "dorong", ["es:matahari"] = "naik", ["petir:matahari"] = "zirah", ["tanah:matahari"] = "semedi",
	["api:spiral"] = "tornado", ["angin:spiral"] = "tornado", ["es:spiral"] = "kipas", ["petir:spiral"] = "tahanBola", ["tanah:spiral"] = "lantai",
	["api:salju"] = "ganda", ["angin:salju"] = "ganda", ["es:salju"] = "tembok", ["petir:salju"] = "cakar", ["tanah:salju"] = "naik",
	["api:segitiga2"] = "pilar", ["angin:segitiga2"] = "dorong", ["es:segitiga2"] = "tembok", ["petir:segitiga2"] = "panggil", ["tanah:segitiga2"] = "pilar",
	["api:jampasir"] = "bola", ["angin:jampasir"] = "kedip", ["es:jampasir"] = "jam", ["petir:jampasir"] = "cakar", ["tanah:jampasir"] = "jam",
	["api:semanggi"] = "lantai", ["angin:semanggi"] = "naik", ["es:semanggi"] = "panggil", ["petir:semanggi"] = "dorong", ["tanah:semanggi"] = "tembok",
	["api:bintang4"] = "kedip", ["angin:bintang4"] = "naik", ["es:bintang4"] = "naik", ["petir:bintang4"] = "kedip", ["tanah:bintang4"] = "kedip",
	["api:sabit2"] = "lantai", ["angin:sabit2"] = "tarik", ["es:sabit2"] = "lantai", ["petir:sabit2"] = "bidik", ["tanah:sabit2"] = "tinju",
	["api:lingkaran2"] = "tornado", ["angin:lingkaran2"] = "tornado", ["es:lingkaran2"] = "jam", ["petir:lingkaran2"] = "semedi", ["tanah:lingkaran2"] = "tembok",
	["api:permata"] = "pilar", ["angin:permata"] = "tongkat", ["es:permata"] = "panggil", ["petir:permata"] = "tombak", ["tanah:permata"] = "palu",
	["api:gerbang"] = "dorong", ["angin:gerbang"] = "naik", ["es:gerbang"] = "pilar", ["petir:gerbang"] = "tahanBola", ["tanah:gerbang"] = "pilar",
	["api:salib"] = "lantai", ["angin:salib"] = "lantai", ["es:salib"] = "lantai", ["petir:salib"] = "panggil", ["tanah:salib"] = "tembok",
	["api:segienam"] = "lindung", ["angin:segienam"] = "kipas", ["es:segienam"] = "lindung", ["petir:segienam"] = "panggil", ["tanah:segienam"] = "semedi",
	["api:pusar3"] = "tornado", ["angin:pusar3"] = "tornado", ["es:pusar3"] = "tornado", ["petir:pusar3"] = "tahanBola", ["tanah:pusar3"] = "lantai",
	["api:cincin"] = "obor", ["angin:cincin"] = "kipas", ["es:cincin"] = "lindung", ["petir:cincin"] = "zirah", ["tanah:cincin"] = "zirah",
	["api:sinar8"] = "zirah", ["angin:sinar8"] = "kipas", ["es:sinar8"] = "lantai", ["petir:sinar8"] = "zirah", ["tanah:sinar8"] = "lantai",
	["api:bintang"] = "sembur", ["angin:bintang"] = "tornado", ["es:bintang"] = "lantai", ["petir:bintang"] = "panggil", ["tanah:bintang"] = "palu",
	-- campuran 4 dan 5 elemen
	["angin+api+es+tanah"] = "panggil", ["angin+api+petir+tanah"] = "panggil", ["angin+api+es+petir"] = "bidik", ["angin+es+petir+tanah"] = "panggil", ["api+es+petir+tanah"] = "zirah", ["angin+api+es+petir+tanah"] = "obor",
	["bantu|es+tanah"] = "palu", ["bantu|petir+tanah"] = "palu", ["bantu|angin+es"] = "sembur",
	["bantu|angin+api"] = "tongkat", ["bantu|api+es"] = "tongkat", ["bantu|api+petir"] = "tongkat", ["bantu|api+tanah"] = "tongkat", ["bantu|es+petir"] = "tongkat", ["bantu|angin+petir"] = "tongkat", ["bantu|angin+tanah"] = "tongkat",
	["angin+api+petir"] = "pedang", ["api+petir+tanah"] = "tempa", ["api+es+petir"] = "bidik", ["angin+es+tanah"] = "tombak", ["api+es+tanah"] = "lantai", ["angin+es+petir"] = "panggil", ["angin+petir+tanah"] = "lindung", ["es+petir+tanah"] = "pilar",
} :: { [string]: string }
local UMUM = { slash = "slash", bola = "bola", tembok = "tembok", lantai = "lantai", tornado = "tornado", terjang = "terjang", kipas = "kipas", rantai = "bidik", jatuh = "panggil", awan = "panggil", kubah = "lindung", badan = "lindung", tugu = "pilar" } :: { [string]: string }
local jadi: { [string]: string } = {}
function Pose.nama(kode: string, bentuk: string): string
	local n = jadi[kode]
	if not n then
		local cara, isi = string.match(kode, "^R%.(%a+)|(.+)$")
		local kunci = kode
		if cara and isi then
			local urut = string.split(isi, "+")
			table.sort(urut)
			kunci = if #urut > 2 then table.concat(urut, "+") else cara .. "|" .. table.concat(urut, "+")
		end
		n = KHUSUS[kunci] or UMUM[bentuk] or "lantai"
		jadi[kode] = n
	end
	return n
end

local function lunak(t: number): number
	return t * t * (3 - 2 * t)
end

local function campur(a: Sudut, b: Sudut, u: number, hasil: Sudut)
	for _, k in BAGIAN do
		local p, q = a[k], b[k]
		if p or q then
			local x, y = p or { 0, 0, 0 }, q or { 0, 0, 0 }
			hasil[k] = { x[1] + (y[1] - x[1]) * u, x[2] + (y[2] - x[2]) * u, x[3] + (y[3] - x[3]) * u }
		end
	end
end

-- Meracik: tangan kanan mengangkat batu elemen, makin banyak elemen makin tinggi dan makin tegang
local function meracik(t: number, n: number): Sudut
	local g = math.sin(t * 3.4)
	local b = 0.5 + 0.25 * n
	return {
		UpperTorso = { 4 + 3 * b, -14, 0 }, Head = { -4, 10, 0 },
		RightUpperArm = { 86 + 26 * b + 5 * g, 0, 10 }, RightLowerArm = { 44 - 10 * b + 6 * math.sin(t * 3.4 + 1), 0, 0 }, RightHand = { 24, 0, 0 },
		LeftUpperArm = { 34 + 16 * b - 4 * g, 0, -20 - 10 * b }, LeftLowerArm = { 52 + 6 * g, 0, 0 }, LeftHand = { 20, 0, 0 },
	}
end

-- Lama satu jurus dari ancang-ancang sampai selesai
function Pose.lama(nama: string): (number, number)
	local b = Pose.JURUS[nama]
	return b[1].t, b[#b].t + Pose.PULANG
end

-- Sudut dan bobot untuk satu saat. "jurus" = { nama, t }: t dihitung dari saat jurus keluar. "racik" = { t, n }.
function Pose.hitung(racik: { t: number, n: number }?, jurus: { nama: string, t: number }?): (Sudut, number)
	local hasil: Sudut = {}
	local bobot = 0
	if racik then
		hasil = meracik(racik.t, racik.n)
		bobot = lunak(math.clamp(racik.t / 0.18, 0, 1))
	end
	if jurus then
		local b = Pose.JURUS[jurus.nama]
		local t = jurus.t
		local awal, akhir = b[1].t, b[#b].t
		if t >= awal - Pose.MASUK and t < akhir + Pose.PULANG then
			local s: Sudut = {}
			if t <= awal then
				campur(b[1].s, b[1].s, 0, s)
			elseif t >= akhir then
				campur(b[#b].s, b[#b].s, 0, s)
			else
				for i = 1, #b - 1 do
					if t < b[i + 1].t then
						local u = (t - b[i].t) / (b[i + 1].t - b[i].t)
						-- ayunan utama dipercepat, sisanya lembut
						campur(b[i].s, b[i + 1].s, if i == 1 then u * u * u else lunak(u), s)
						break
					end
				end
			end
			local masuk = lunak(math.clamp((t - awal + Pose.MASUK) / Pose.MASUK, 0, 1))
			local keluar = 1 - lunak(math.clamp((t - akhir) / Pose.PULANG, 0, 1))
			if racik and masuk < 1 then
				local c: Sudut = {}
				campur(hasil, s, masuk, c)
				hasil, bobot = c, 1
			else
				hasil, bobot = s, math.min(masuk, keluar)
				if racik then
					bobot = 1
				end
			end
		end
	end
	return hasil, bobot
end

function Pose.cframe(s: { number }): CFrame
	return CFrame.Angles(math.rad(s[1]), math.rad(s[2]), math.rad(s[3]))
end

return Pose

--!strict
-- Dibuat oleh ekspor-roblox.mjs. Tiap mesh: nama, bahan, titik tengah dan ukuran (stud) di dalam modelnya, warna campuran.
export type Mesh = { nama: string, bahan: string, tengah: { number }, ukuran: { number }, warna: number? }
local isi: { [string]: { Mesh } } = {
	["altar"] = {
		{ nama = "altar_batu", bahan = "batu", tengah = {0.0207,1.0113,0.0046}, ukuran = {16.8155,3.4677,16.826} },
		{ nama = "altar_lumut", bahan = "lumut", tengah = {-0.0572,1.6742,0.0385}, ukuran = {16.2569,2.3801,16.4069} },
		{ nama = "altar_kaca", bahan = "kaca", tengah = {0,13.55,0}, ukuran = {3.5507,10.1,4.1} },
		{ nama = "altar_emas", bahan = "emas", tengah = {0,13.5,-0.0021}, ukuran = {12.6996,14.8459,13.1843} },
	},
	["batu-1"] = {
		{ nama = "batu-1_batu", bahan = "batu", tengah = {-0.0423,5.7703,-0.4752}, ukuran = {5.7635,14.2396,4.8458} },
		{ nama = "batu-1_lumut", bahan = "lumut", tengah = {-0.1563,5.9765,-0.5003}, ukuran = {5.4296,14.0913,5.0381} },
		{ nama = "batu-1_pahat", bahan = "pahat", tengah = {0.2265,6.968,1.4413}, ukuran = {3.9043,8.4755,0.7983} },
	},
	["batu-2"] = {
		{ nama = "batu-2_batu", bahan = "batu", tengah = {-0.0031,4.9062,-0.442}, ukuran = {5.7065,12.5148,4.3387} },
		{ nama = "batu-2_lumut", bahan = "lumut", tengah = {0.0241,5.092,-0.3658}, ukuran = {5.7535,12.4253,4.2973} },
		{ nama = "batu-2_pahat", bahan = "pahat", tengah = {-0.208,5.72,1.1256}, ukuran = {3.613,6.9575,1.1228} },
	},
	["batu-3"] = {
		{ nama = "batu-3_batu", bahan = "batu", tengah = {-0.0916,6.5793,-0.5445}, ukuran = {6.3243,15.8633,5.3453} },
		{ nama = "batu-3_lumut", bahan = "lumut", tengah = {-0.0142,6.6607,-0.3912}, ukuran = {6.4831,16.0133,5.297} },
		{ nama = "batu-3_pahat", bahan = "pahat", tengah = {-0.309,7.8,1.1278}, ukuran = {4.2735,9.4875,1.825} },
	},
	["batu-4"] = {
		{ nama = "batu-4_batu", bahan = "batu", tengah = {0.0669,3.3125,-0.4185}, ukuran = {4.9219,9.3283,4.3827} },
		{ nama = "batu-4_lumut", bahan = "lumut", tengah = {0.1061,3.4645,-0.4057}, ukuran = {5.0129,9.2859,4.4481} },
	},
	["bongkah-1"] = {
		{ nama = "bongkah-1_batu", bahan = "batu", tengah = {0.2287,0.3258,-0.2928}, ukuran = {4.7798,2.5348,3.924} },
		{ nama = "bongkah-1_lumut", bahan = "lumut", tengah = {0.2142,0.9487,-0.2395}, ukuran = {4.1321,1.5653,3.7313} },
	},
	["bongkah-2"] = {
		{ nama = "bongkah-2_batu", bahan = "batu", tengah = {-0.059,0.0736,-0.2235}, ukuran = {2.9574,1.9508,2.7075} },
		{ nama = "bongkah-2_lumut", bahan = "lumut", tengah = {-0.1597,0.7808,-0.0026}, ukuran = {2.5541,0.8203,2.0974} },
	},
	["bunga"] = {
		{ nama = "bunga_daun", bahan = "daun", tengah = {0.0801,0.7748,-0.0057}, ukuran = {2.4214,1.7495,2.2622}, warna = 0xffffff },
	},
	["jamur-besar"] = {
		{ nama = "jamur-besar_tudung", bahan = "tudung", tengah = {0.4591,22.607,0.293}, ukuran = {17.7053,21.586,18.7557} },
		{ nama = "jamur-besar_insang", bahan = "insang", tengah = {0.465,19.2464,0.2794}, ukuran = {16.3953,14.5218,17.2981}, warna = 0xe7e7e7 },
		{ nama = "jamur-besar_batang", bahan = "batang", tengah = {0.0696,12.3,0.0784}, ukuran = {6.1191,29.4,6.2733} },
	},
	["jamur-kecil"] = {
		{ nama = "jamur-kecil_tudung", bahan = "tudung", tengah = {0.3329,4.4388,0.0047}, ukuran = {5.6184,3.5223,5.3112} },
		{ nama = "jamur-kecil_insang", bahan = "insang", tengah = {0.328,2.8958,0.004}, ukuran = {5.1801,0.6775,4.9179}, warna = 0xe7e7e7 },
		{ nama = "jamur-kecil_batang", bahan = "batang", tengah = {0,1.3,0.0051}, ukuran = {2.08,4.4,2.1376} },
	},
	["jamur-mini"] = {
		{ nama = "jamur-mini_tudung", bahan = "tudung", tengah = {-0.0042,2.1239,-0.0043}, ukuran = {2.537,1.7523,2.4762} },
		{ nama = "jamur-mini_insang", bahan = "insang", tengah = {-0.0036,1.3474,-0.0037}, ukuran = {2.339,0.3375,2.2916}, warna = 0xe7e7e7 },
		{ nama = "jamur-mini_batang", bahan = "batang", tengah = {0,0.725,0.002}, ukuran = {0.832,1.85,0.855} },
	},
	["jamur-ungu"] = {
		{ nama = "jamur-ungu_tudung", bahan = "tudung", tengah = {-0.343,13.0389,0.067}, ukuran = {12.2614,11.1222,12.0464} },
		{ nama = "jamur-ungu_insang", bahan = "insang", tengah = {-0.3514,10.3277,0.0572}, ukuran = {11.3195,5.5487,11.1396}, warna = 0xe7e7e7 },
		{ nama = "jamur-ungu_batang", bahan = "batang", tengah = {-0.1976,5.7,0.0108}, ukuran = {4.8151,15.4,4.5424} },
	},
	["lantai"] = {
		{ nama = "lantai_batu", bahan = "batu", tengah = {-0.0168,0.1327,-0.0154}, ukuran = {31.6464,1.5094,31.6146} },
		{ nama = "lantai_lumut", bahan = "lumut", tengah = {0,0.3,0}, ukuran = {33.2,0.05,33.2} },
	},
	["lentera-a"] = {
		{ nama = "lentera-a_polos", bahan = "polos", tengah = {0,-3.3985,0}, ukuran = {1.1413,8.003,1.2} },
		{ nama = "lentera-a_daun", bahan = "daun", tengah = {-0.0354,-2.7076,-0.0081}, ukuran = {1.3934,5.332,1.7534}, warna = 0xf9f9f9 },
		{ nama = "lentera-a_emas", bahan = "emas", tengah = {0,-5.635,0}, ukuran = {1.0652,0.67,1.12} },
	},
	["lentera-b"] = {
		{ nama = "lentera-b_polos", bahan = "polos", tengah = {0,-4.999,0}, ukuran = {1.1413,11.2021,1.2} },
		{ nama = "lentera-b_daun", bahan = "daun", tengah = {-0.0274,-4.2369,-0.0098}, ukuran = {1.7351,8.0718,1.7556}, warna = 0xf9f9f9 },
		{ nama = "lentera-b_emas", bahan = "emas", tengah = {0,-8.835,0}, ukuran = {1.0652,0.67,1.12} },
	},
	["pakis"] = {
		{ nama = "pakis_daun", bahan = "daun", tengah = {0.0834,1.045,-0.1472}, ukuran = {7.2171,2.6099,7.4521}, warna = 0xe4e4e4 },
	},
	["pohon-induk"] = {
		{ nama = "pohon-induk_kulit", bahan = "kulit", tengah = {0.0955,29.637,0.0721}, ukuran = {62.6367,61.4229,32.8171} },
		{ nama = "pohon-induk_lumut", bahan = "lumut", tengah = {0.0787,26.4582,0.0226}, ukuran = {62.7514,54.9532,33.0726} },
		{ nama = "pohon-induk_rune", bahan = "rune", tengah = {-0.1495,24.7154,3.6415}, ukuran = {24.68,37.7307,3.5931} },
		{ nama = "pohon-induk_daun", bahan = "daun", tengah = {-0.2693,52.1812,-0.7614}, ukuran = {59.8793,24.5616,42.1791}, warna = 0xecece7 },
		{ nama = "pohon-induk_daungelap", bahan = "daun", tengah = {-0.6271,52.642,-0.4301}, ukuran = {58.3591,26.1952,39.7043}, warna = 0xafafac },
		{ nama = "pohon-induk_dalam", bahan = "dalam", tengah = {-0.099,53.6763,-0.6481}, ukuran = {52.6391,18.9506,35.6695} },
	},
	["raksasa-a"] = {
		{ nama = "raksasa-a_kulit", bahan = "kulit", tengah = {0.4807,38.5369,0.4782}, ukuran = {33.7269,78.9411,29.6704} },
		{ nama = "raksasa-a_lumut", bahan = "lumut", tengah = {-0.1565,38.6663,0.101}, ukuran = {24.1834,79.197,23.1744} },
		{ nama = "raksasa-a_daun", bahan = "daun", tengah = {0.4988,67.5097,-0.1308}, ukuran = {59.408,41.7719,54.2446}, warna = 0xe1e7eb },
		{ nama = "raksasa-a_daungelap", bahan = "daun", tengah = {0.0989,66.5737,-0.2216}, ukuran = {55.6285,39.67,52.3528}, warna = 0xa8acaf },
		{ nama = "raksasa-a_dalam", bahan = "dalam", tengah = {-0.17,69.105,0.5}, ukuran = {48.02,35.15,45.32} },
	},
	["raksasa-b"] = {
		{ nama = "raksasa-b_kulit", bahan = "kulit", tengah = {0.4807,38.5596,0.4782}, ukuran = {33.7269,78.9036,29.6704} },
		{ nama = "raksasa-b_lumut", bahan = "lumut", tengah = {0.2393,38.6994,-0.4978}, ukuran = {22.457,79.2012,23.8568} },
		{ nama = "raksasa-b_daun", bahan = "daun", tengah = {-0.3191,67.8328,0.0639}, ukuran = {59.345,41.0977,53.055}, warna = 0xe5e6e5 },
		{ nama = "raksasa-b_daungelap", bahan = "daun", tengah = {-0.096,66.608,0.987}, ukuran = {56.5295,39.3146,51.0134}, warna = 0xacacab },
		{ nama = "raksasa-b_dalam", bahan = "dalam", tengah = {-0.17,69.105,0.5}, ukuran = {48.02,35.15,45.32} },
	},
	["rumput-kecil"] = {
		{ nama = "rumput-kecil_daun", bahan = "daun", tengah = {-0.5706,0.8423,0.1099}, ukuran = {3.3098,1.9247,3.691}, warna = 0xfbfbfb },
	},
	["rumput-petak"] = {
		{ nama = "rumput-petak_daun", bahan = "daun", tengah = {-0.2017,0.8764,-0.1657}, ukuran = {8.6097,1.9929,8.4518}, warna = 0xfefefe },
	},
}
return isi

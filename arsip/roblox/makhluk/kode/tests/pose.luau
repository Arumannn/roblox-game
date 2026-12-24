-- Deretan pose tiap makhluk untuk pemeriksaan tembus, dan pasangan sendi yang memang menyatu.
-- "A+B" = semua A dan B boleh bersentuhan; "A=B" = hanya yang nomornya sama.
local Pose = {}

local function list(build)
	local poses = {}
	build(function(label, values)
		poses[label] = values
	end)
	return poses
end

Pose.TunasKecil = {
	poses = list(function(add)
		for t = 0, 6 do
			add("diam " .. t, { time = t * 1.1 })
			add("ngumpet " .. t, { tuck = 1, time = t * 1.1 })
			add("kaget " .. t, { startle = 1, time = t })
			add("setengah " .. t, { tuck = t / 6, time = t })
		end
		for d = 0, 9 do
			add("jalan " .. d, { walk = 1, distance = d * 0.15, time = d * 0.37 })
			add("lari " .. d, { walk = 1, run = 1, distance = d * 0.27, time = d * 0.21 })
		end
	end),
	joined = {
		"Badan+Bawah",
		"Badan+Atas",
		"Badan+Paha",
		"Badan+Kepala",
		"Paha+Paha",
		"Paha=Betis",
		"Betis=Telapak",
		"Tangkai+Tangkai",
		"Tangkai+Kepala",
		"Tangkai+Pucuk",
	},
}

Pose.KumbangEmas = {
	poses = list(function(add)
		for v = 0, 1, 0.125 do
			add("tutup " .. v, { cover = v })
			add("sayap naik " .. v, { cover = 1, wing = v, beat = 0.55, wingClock = 0.25 })
			add("sayap turun " .. v, { cover = 1, wing = v, beat = 0.55, wingClock = 0.75 })
			for _, legs in { 0, 0.5, 1 } do
				add(`kepak {v} {legs}`, { cover = 1, wing = 1, beat = 1, legs = legs, wingClock = v })
			end
			add("jalan " .. v, { walk = 1, distance = v * 1.33 })
		end
	end),
	joined = {
		"Badan+Perut",
		"Perut+Paha",
		"Badan+Paha",
		"Badan+Kepala",
		"Paha=Betis",
		"Kepala+SungutKanan",
		"Kepala+SungutKiri",
		"SayapKanan+SayapKanan",
		"SayapKiri+SayapKiri",
	},
}

Pose.BurungHantu = {
	poses = list(function(add)
		for v = 0, 1, 0.125 do
			add("tengger " .. v, { time = v * 9 })
			add("menoleh " .. v, { gaze = v * 2 - 1, watch = 1, time = v * 9 })
			for _, fly in { 0.15, 0.35, 0.6, 0.85, 1 } do
				add(`kepak {fly} {v}`, { fly = fly, effort = 1, wingClock = v, time = v * 5 })
			end
			add("melayang " .. v, { fly = 1, effort = 0.35, wingClock = v })
		end
	end),
	joined = {
		"Badan+Kepala",
		"Badan+Ekor",
		"Badan+KakiKanan",
		"Badan+KakiKiri",
		"KananLengan+KananTangan",
		"KiriLengan+KiriTangan",
		"KananTangan+KananBulu",
		"KiriTangan+KiriBulu",
		"KananBulu+KananBulu",
		"KiriBulu+KiriBulu",
	},
}

Pose.KatakJamur = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("lompat " .. v, { walk = 1, phase = v, stride = 3.4, time = v * 6 })
			add("setengah " .. v, { walk = 0.5, phase = v, stride = 3.4, time = v * 6 })
			add("diam " .. v, { time = v * 9 })
			add("lihat " .. v, { look = 1, watch = 1, gaze = v * 2 - 1, time = v * 9 })
		end
	end),
	joined = { "Badan+Tenggorokan", "Badan+Jamur", "Badan+Paha", "Paha=Betis", "Betis=Telapak" },
}

Pose.NgengatRaksasa = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("kepak " .. v, { wingClock = v, time = v * 20 })
		end
	end),
	joined = {
		"Badan+Kepala",
		"Badan+Perut",
		"Perut+Perut",
		"Kepala+SungutKanan",
		"Kepala+SungutKiri",
		"Badan+SayapDepanKanan",
		"Badan+SayapDepanKiri",
		"Badan+SayapBelakangKanan",
		"Badan+SayapBelakangKiri",
	},
}

local WING_JOINTS = {}
for _, side in { "Kanan", "Kiri" } do
	for _, pair in { `{side}Lengan+{side}Tangan`, `{side}Tangan+{side}Bulu`, `{side}Bulu+{side}Bulu` } do
		table.insert(WING_JOINTS, pair)
	end
end
local function with(joined, more)
	local all = table.clone(joined)
	for _, pair in more do
		table.insert(all, pair)
	end
	return all
end

Pose.BurungLayang = {
	poses = list(function(add)
		for v = 0, 1, 0.1 do
			for _, turning in { -1, 0, 1 } do
				add(
					`kepak {v} {turning}`,
					{ effort = 1, wingClock = v, time = v * 11, turning = turning, gaze = turning }
				)
			end
			add("meluncur " .. v, { effort = 0.12, wingClock = v, time = v * 9 })
		end
	end),
	joined = with(WING_JOINTS, {
		"Badan+Kepala",
		"Badan+Ekor",
		"Badan+PitaKanan",
		"Badan+PitaKiri",
		"PitaKanan+PitaKanan",
		"PitaKiri+PitaKiri",
	}),
}

Pose.DandelionRaksasa = {
	poses = list(function(add)
		for v = 0, 1, 0.1 do
			add("diam " .. v, { time = v * 9 })
			add("lepas " .. v, { lepas = 0.3 + v * 10, sway = 1, time = v * 9 })
			add("mulai " .. v, { lepas = v * 4, sway = v, time = v * 5 })
		end
	end),
	joined = { "Badan+Tangkai", "Tangkai+Tangkai", "Tangkai+Bunga" },
}

Pose.KelinciBersayap = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 13 })
			add("lihat " .. v, { gaze = v * 2 - 1, time = v * 6 })
			add("lompat " .. v, { walk = 1, phase = v, stride = 3, time = v * 5 })
			add("kabur " .. v, { walk = 1, run = 1, open = 1, phase = v, stride = 6, wingClock = v * 2, time = v * 3 })
			add("buka " .. v, { walk = 1, run = v, open = v, phase = v, stride = 6, wingClock = v * 3, time = v * 3 })
		end
	end),
	joined = with(WING_JOINTS, {
		"Badan+Kepala",
		"Badan+Ekor",
		"Badan+Paha",
		"Paha=Betis",
		"Betis=Telapak",
		"Kepala+TelingaKanan",
		"Kepala+TelingaKiri",
	}),
}

Pose.NagaAwan = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			for _, curve in { -0.9, 0, 0.9 } do
				add(`terbang {v} {curve}`, { time = v * 21, curve = curve, gaze = curve })
			end
		end
	end),
	joined = {
		"Badan+Ruas",
		"Ruas+Ruas",
		"Ruas+Kepala",
		"Kepala+Rahang",
		"Kepala+KumisKanan",
		"Kepala+KumisKiri",
		"KumisKanan+KumisKanan",
		"KumisKiri+KumisKiri",
		"Badan+LenganKanan",
		"Badan+LenganKiri",
		"Ruas+LenganKanan",
		"Ruas+LenganKiri",
		"LenganKanan=CakarKanan",
		"LenganKiri=CakarKiri",
	},
}

local function legJoints(more)
	return with({ "Badan+Paha", "Paha=Betis", "Betis=Telapak" }, more)
end
local function walks(add, cycle, more)
	for v = 0, 1, 0.05 do
		local values = { walk = 1, distance = v * cycle, time = v * 7 }
		for key, value in more or {} do
			values[key] = value
		end
		add("jalan " .. v, values)
		add("mulai " .. v, { walk = 0.5, distance = v * cycle, time = v * 5 })
	end
end

Pose.BeruangKutub = {
	poses = list(function(add)
		walks(add, 2.5)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 13 })
			add("menoleh " .. v, { gaze = v * 2 - 1, watch = 1, time = v * 13 })
		end
	end),
	-- betis belakang tersembunyi di balik bulu perut saat kaki terangkat
	joined = legJoints({ "Badan+Kepala", "Badan+Betis" }),
}

Pose.BungaEs = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("mekar " .. v, { open = v, time = v * 9 })
		end
	end),
	joined = { "Badan+Tangkai", "Tangkai+Tangkai", "Tangkai+Bunga", "Bunga+Kelopak" },
}

Pose.Mamut = {
	poses = list(function(add)
		walks(add, 3.2 * 1.2)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 17 })
			add("menoleh " .. v, { gaze = v * 2 - 1, watch = 1, time = v * 17 })
		end
	end),
	joined = legJoints({
		"Badan+Kepala",
		"Badan+Ekor",
		"Kepala+Belalai",
		"Belalai+Belalai",
		"Kepala+TelingaKanan",
		"Kepala+TelingaKiri",
	}),
}

Pose.Penguin = {
	poses = list(function(add)
		walks(add, 1.3 * 1.15)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 11 })
			add("lihat " .. v, { look = 1, gaze = v * 2 - 1, watch = 1, time = v * 11 })
		end
	end),
	joined = { "Badan+Kepala", "Badan+Paha", "Paha=Telapak", "Badan+SiripKanan", "Badan+SiripKiri" },
}

Pose.KadalPasir = {
	poses = list(function(add)
		for _, turning in { -1.5, 0, 1.5 } do
			walks(function(label, values)
				values.turning = turning
				add(`{label} {turning}`, values)
			end, 2.4 * 1.1)
		end
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 9 })
			add("push " .. v, { time = v * 2.6 - 4.6 + 9, gaze = v * 2 - 1, watch = 1 })
		end
	end),
	joined = legJoints({ "Badan+Pinggul", "Badan+Kepala", "Pinggul+Ekor", "Ekor+Ekor", "Pinggul+Paha" }),
}

Pose.KaktusKecil = {
	poses = list(function(add)
		walks(add, 1.2 * 1.3)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 9 })
			add("duduk " .. v, { still = v, time = v * 9 })
		end
	end),
	joined = { "Badan+Bunga", "Badan+Mata", "Badan+Paha", "Badan+LenganKanan", "Badan+LenganKiri", "Paha+Paha" },
}

Pose.RubahTelinga = {
	poses = list(function(add)
		walks(add, 2.4)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { time = v * 12 })
			add("lihat " .. v, { paw = v, look = v, gaze = v * 2 - 1, watch = 1, time = v * 12 })
			add("miring " .. v, { paw = 1, look = 1, gaze = 1 - v * 2, watch = 1, time = v * 6 })
		end
	end),
	joined = legJoints({ "Badan+Kepala", "Badan+Ekor", "Ekor+Ekor", "Kepala+TelingaKanan", "Kepala+TelingaKiri" }),
}

Pose.Anemon = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("buka " .. v, { time = v * 9 })
			add("tutup " .. v, { shut = v, time = v * 7 })
		end
	end),
	joined = { "Badan+Tentakel", "Tentakel+Tentakel" },
	-- tentakel yang berbeda tidak boleh saling tembus; ruas satu tentakel memang bersambung
	chain = { Tentakel = 3 },
}

Pose.Gurita = {
	poses = list(function(add)
		for v = 0, 1, 0.05 do
			add("diam " .. v, { pulse = v, time = v * 11, gaze = v * 2 - 1 })
			add("renang " .. v, { walk = 1, pulse = v, time = v * 9 })
			add("melesat " .. v, { walk = 1, run = 1, pulse = v, time = v * 5 })
			add("mulai " .. v, { walk = v, run = v, pulse = v * 2, time = v * 5 })
		end
	end),
	joined = { "Badan+Lengan", "Lengan+Lengan" },
	chain = { Lengan = 5 },
}

Pose.IkanLentera = {
	poses = list(function(add)
		for _, turning in { -1.5, 0, 1.5 } do
			for v = 0, 1, 0.05 do
				add(`renang {v} {turning}`, { walk = 1, swim = v, time = v * 13, turning = turning })
				add(`diam {v} {turning}`, { look = 1, swim = v, time = v * 9, turning = turning * 0.3 })
			end
		end
	end),
	joined = {
		"Badan+Belakang",
		"Belakang+Ekor",
		"Badan+SiripKanan",
		"Badan+SiripKiri",
		"Badan+Tangkai",
		"Tangkai+Tangkai",
		"Tangkai+Lentera",
	},
}

Pose.PariManta = {
	poses = list(function(add)
		for _, turning in { -1, 0, 1 } do
			for v = 0, 1, 0.05 do
				add(`alun {v} {turning}`, { wingClock = v, time = v * 14, turning = turning })
			end
		end
	end),
	joined = {
		"Badan+SayapKanan",
		"Badan+SayapKiri",
		"SayapKanan+SayapKanan",
		"SayapKiri+SayapKiri",
		"Badan+TandukKanan",
		"Badan+TandukKiri",
		"Badan+Ekor",
		"Ekor+Ekor",
	},
}

-- Keadaan yang harus pernah muncul selama tes server.
Pose.modes = {
	TunasKecil = { "diam", "jalan", "kabur", "ngumpet" },
	KumbangEmas = { "diam", "jalan", "terbang" },
	BurungHantu = { "diam", "terbang" },
	KatakJamur = { "diam", "jalan", "dekati", "lihat" },
	NgengatRaksasa = { "terbang" },
	BurungLayang = { "terbang" },
	DandelionRaksasa = { "diam", "lepas" },
	KelinciBersayap = { "diam", "jalan", "kabur" },
	NagaAwan = { "terbang" },
	BeruangKutub = { "diam", "jalan" },
	KadalPasir = { "diam", "jalan", "kabur" },
	KaktusKecil = { "tidur", "diam", "jalan", "membeku" },
	RubahTelinga = { "diam", "jalan", "dekati", "lihat" },
	Anemon = { "diam", "kuncup" },
	Gurita = { "diam", "jalan", "kabur" },
	IkanLentera = { "diam", "jalan", "dekati", "lihat" },
	PariManta = { "terbang" },
	BungaEs = { "kuncup", "mekar" },
	Mamut = { "diam", "jalan" },
	Penguin = { "diam", "jalan", "dekati", "lihat" },
}

return Pose

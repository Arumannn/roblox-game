--!strict
-- Gurita: pemalu. Melesat menjauh dengan lengan rapat kalau pemain mendekat.
return require(script.Parent.Darat)({
	radius = 4,
	sikap = "pemalu",
	melayang = 2.9,
	walkSpeed = 2.2,
	runSpeed = 12,
	notice = 11,
	pause = { 2, 5 },
})

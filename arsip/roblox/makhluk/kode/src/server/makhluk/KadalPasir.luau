--!strict
-- Kadal pasir: pemalu. Lari meliuk menjauh kalau pemain mendekat.
return require(script.Parent.Darat)({
	radius = 3.2,
	sikap = "pemalu",
	walkSpeed = 3,
	runSpeed = 12,
	notice = 11,
	pause = { 3, 7 },
})

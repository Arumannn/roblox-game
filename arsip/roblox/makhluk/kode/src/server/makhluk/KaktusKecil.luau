--!strict
-- Kaktus kecil: hanya berjalan waktu malam, dan membeku selama ada pemain dekat.
return require(script.Parent.Darat)({
	radius = 1.8,
	sikap = "membeku",
	malam = true,
	walkSpeed = 1.7,
	notice = 11,
	pause = { 1.5, 4 },
})

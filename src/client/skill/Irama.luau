--!strict
-- Waktu gambar: berhenti sekejap saat hantaman besar, lalu mengejar lagi waktu yang sebenarnya. Permainannya sendiri tidak ikut berhenti.
local Irama = {}
Irama.__index = Irama

function Irama.baru(): any
	return setmetatable({ lalu = 0, tinggal = 0, sampai = 0 }, Irama)
end

function Irama.jeda(self: any, lama: number)
	-- hantaman beruntun tidak boleh menumpuk jadi macet
	if self.tinggal < 0.04 then
		self.sampai = math.max(self.sampai, self.lalu + lama)
	end
end

function Irama.kini(self: any, waktu: number): number
	local dt = math.clamp(waktu - self.lalu, 0, 0.1)
	self.lalu = waktu
	if waktu <= self.sampai then
		self.tinggal += dt
	else
		self.tinggal *= math.exp(-dt * 12)
	end
	return waktu - self.tinggal
end

return Irama

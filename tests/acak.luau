--!nocheck
-- Pengganti Random milik Roblox untuk Lune: urutannya tetap per benih, angkanya tidak sama dengan di Roblox.
local roblox = require("@lune/roblox")
local Acak = {}
Acak.__index = Acak
function Acak.new(benih)
	return setmetatable({ s = (math.abs(math.floor(benih or os.clock() * 1e6)) * 48271 + 11) % 2147483647 }, Acak)
end
function Acak:NextNumber(a, b)
	self.s = (self.s * 48271) % 2147483647
	local u = self.s / 2147483647
	return if a then a + (b - a) * u else u
end
function Acak:NextInteger(a, b)
	return math.min(b, math.floor(self:NextNumber(a, b + 1)))
end
function Acak:NextUnitVector()
	local z, t = self:NextNumber(-1, 1), self:NextNumber(0, 2 * math.pi)
	local r = math.sqrt(1 - z * z)
	return roblox.Vector3.new(r * math.cos(t), z, r * math.sin(t))
end
return Acak

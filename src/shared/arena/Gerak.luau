--!strict
-- Gerak hiasan arena (lentera berayun, kristal berputar, kunang-kunang). Posisi dihitung dari waktu saja, jadi tidak perlu dikirim server.
-- Rumusnya sama dengan gerak.js pembuat model: putar, ayun, geser, denyut, riak, jalur.
local Gerak = {}

local TAU = math.pi * 2
local SUMBU: { [string]: Vector3 } = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis }

local function titik(p: { { number } }, u: number, tutup: any): Vector3
	local n = #p
	local k = if tutup then n else n - 1
	local w = math.min(k - 1e-6, math.max(0, u * k))
	local i = math.floor(w)
	local f = w - i
	local function g(j: number): Vector3
		local q = p[(if tutup then j % n else math.clamp(j, 0, n - 1)) + 1]
		return Vector3.new(q[1], q[2], q[3])
	end
	local a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
	return (b * 2 + (c - a) * f + (a * 2 - b * 5 + c * 4 - d) * (f * f) + (b * 3 - a - c * 3 + d) * (f * f * f)) * 0.5
end

local function arahKe(d: Vector3): CFrame
	-- putaran terpendek dari arah bawah ke d
	local bawah = -Vector3.yAxis
	local sumbu, kos = bawah:Cross(d), math.clamp(bawah:Dot(d), -1, 1)
	if sumbu.Magnitude < 1e-5 then
		return if kos > 0 then CFrame.identity else CFrame.fromAxisAngle(Vector3.xAxis, math.pi)
	end
	return CFrame.fromAxisAngle(sumbu.Unit, math.acos(kos))
end

-- Hasil: geseran posisi, putaran, dan skala per sumbu
function Gerak.pose(putaran: CFrame, gerak: { any }, t: number): (Vector3, CFrame, Vector3)
	local p, q, s = Vector3.zero, putaran, Vector3.one
	for _, g in gerak do
		local putar = t / g.d + (g.f or 0)
		local w = TAU * putar
		if g.j == "putar" then
			q *= CFrame.fromAxisAngle(SUMBU[g.s], w)
		elseif g.j == "ayun" then
			q *= CFrame.fromAxisAngle(SUMBU[g.s], math.rad(g.a) * math.sin(w))
		elseif g.j == "geser" then
			p += Vector3.new(g.v[1], g.v[2], g.v[3]) * math.sin(w)
		elseif g.j == "denyut" then
			local k, v = g.a * math.sin(w), g.v or { 1, 1, 1 }
			s *= Vector3.new(1 + k * v[1], 1 + k * v[2], 1 + k * v[3])
		elseif g.j == "riak" then
			local u = putar % 1
			local k = g.a + (g.b - g.a) * u
			s *= Vector3.new(k, math.max(0.02, math.sin(math.pi * u)), k)
		elseif g.j == "jalur" then
			local u = putar % 1
			p += titik(g.p, u, g.tutup)
			if g.h then
				local d = (titik(g.p, math.min(0.9999, u + 0.004), g.tutup) - titik(g.p, math.max(0, u - 0.004), g.tutup)).Unit
				if g.h == 2 then
					q = arahKe(d) * q
				else
					q *= CFrame.fromOrientation(-math.asin(math.clamp(d.Y, -1, 1)), math.atan2(d.X, d.Z), 0)
				end
			end
			if g.m then
				s *= math.max(0.02, math.min(1, u / g.m, (1 - u) / g.m))
			end
		end
	end
	return p, q, s
end

return Gerak

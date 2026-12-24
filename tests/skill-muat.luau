--!nocheck
-- Memuat modul game di Lune: "script", "game", dan "require" tiruan yang mengikuti susunan default.project.json.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Muat = {}

local function simpul(nama, induk, berkas)
	local s = { Name = nama, Parent = induk, __anak = {}, __berkas = berkas }
	return setmetatable(s, {
		__index = function(diri, k)
			if k == "WaitForChild" or k == "FindFirstChild" then
				return function(_, n)
					local a = diri.__anak[n]
					if not a and k == "WaitForChild" then
						error(`tidak ada {n} di {nama}`)
					end
					return a
				end
			end
			return rawget(diri, "__anak")[k]
		end,
	})
end

local function isi(s, folder)
	for _, f in fs.readDir(folder) do
		local jalur = folder .. "/" .. f
		if fs.isDir(jalur) then
			local a = simpul(f, s)
			for _, i in { "init.luau", "init.client.luau", "init.server.luau" } do
				if fs.isFile(jalur .. "/" .. i) then
					a.__berkas = jalur .. "/" .. i
				end
			end
			s.__anak[f] = a
			isi(a, jalur)
		elseif string.match(f, "%.luau$") and not string.match(f, "^init%.") then
			local n = string.match(f, "^([^%.]+)")
			s.__anak[n] = simpul(n, s, jalur)
		end
	end
	return s
end

function Muat.baru(akar, tambahan)
	local RS = simpul("ReplicatedStorage")
	for nama, folder in { Arena = "src/shared/arena", Hutan = "src/shared/hutan", Skill = "src/shared/skill" } do
		local a = simpul(nama, RS, `{akar}/{folder}/init.luau`)
		RS.__anak[nama] = a
		isi(a, `{akar}/{folder}`)
	end
	local server = isi(simpul("Skill", nil, akar .. "/src/server/skill/init.server.luau"), akar .. "/src/server/skill")
	local client = isi(simpul("Skill", nil, akar .. "/src/client/skill/init.client.luau"), akar .. "/src/client/skill")
	local layanan = { ReplicatedStorage = RS }
	for k, v in tambahan and tambahan.layanan or {} do
		layanan[k] = v
	end
	local sudah = {}
	local M = { RS = RS, server = server, client = client, layanan = layanan }
	function M.butuh(s)
		if sudah[s] == nil then
			assert(s.__berkas, "bukan modul: " .. tostring(s.Name))
			local env = {
				script = s,
				require = M.butuh,
				game = { GetService = function(_, n)
					return layanan[n] or error("layanan tidak ditiru: " .. n)
				end },
			}
			for _, k in { "Vector3", "Vector2", "CFrame", "Color3", "Enum", "UDim", "UDim2", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence", "ColorSequenceKeypoint", "NumberRange", "Instance" } do
				env[k] = roblox[k]
			end
			env.Random = require("./acak")
			env.typeof = roblox.typeof or typeof
			for k, v in tambahan and tambahan.env or {} do
				env[k] = v
			end
			local hasil = luau.load(fs.readFile(s.__berkas), { debugName = s.__berkas, environment = setmetatable(env, { __index = _G }), injectGlobals = true })()
			sudah[s] = if hasil == nil then true else hasil
		end
		return sudah[s]
	end
	return M
end

return Muat

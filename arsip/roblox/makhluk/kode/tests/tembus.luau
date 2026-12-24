-- Mencari sendi yang saling menembus dalam sederet pose. `joined` = pasangan yang memang menyatu di pangkalnya.
local CFrame = require("@lune/roblox").CFrame
local Clip = require("./clip")

-- `chain` = anggota tubuh beruas: { nama = jumlah ruas }; ruas dari anggota yang berbeda tetap diperiksa.
return function(kind, rig, poses, joined, chain)
	local links = {}
	for _, part in rig.model:GetChildren() do
		local weld = part:FindFirstChildOfClass("Weld")
		links[part] = { root = if weld then weld.Part0 else part, offset = if weld then weld.C0 else CFrame.new() }
	end
	local worst = {}
	local allowed = {}
	for _, pair in joined do
		allowed[pair] = true
	end
	for label, values in poses do
		local state = { seed = 1, distance = 0, turning = 0, wingClock = 0 }
		setmetatable(state, {
			__index = function()
				return 0
			end,
		})
		for key, value in values do
			state[key] = value
		end
		rig:pose(CFrame.new(), kind.pose(rig, state, values.time or 1))
		local bones, names = {}, {}
		for part, link in links do
			if link.root ~= part then
				part.CFrame = link.root.CFrame * link.offset
			end
			if not bones[part.Name] then
				bones[part.Name] = {}
				table.insert(names, part.Name)
			end
			table.insert(bones[part.Name], Clip.solid(part))
		end
		for i, first in names do
			for j = i + 1, #names do
				local second = names[j]
				local a, b = first:gsub("%d+$", ""), names[j]:gsub("%d+$", "")
				local parts = chain and a == b and chain[a]
				if parts then
					local one, two = tonumber(first:match("%d+$")), tonumber(second:match("%d+$"))
					if (one - 1) // parts == (two - 1) // parts then
						continue
					end
				end
				local same = first:match("%d+$") == second:match("%d+$")
				if not parts and (allowed[a .. "+" .. b] or allowed[b .. "+" .. a]) then
					continue
				end
				if same and (allowed[a .. "=" .. b] or allowed[b .. "=" .. a]) then
					continue
				end
				for _, one in bones[first] do
					for _, two in bones[second] do
						local depth = Clip.depth(one, two)
						local key = if a < b then a .. " dan " .. b else b .. " dan " .. a
						if depth > 0.01 and depth > (worst[key] or { 0 })[1] then
							worst[key] = { depth, `{first}, {second}, pose {label}` }
						end
					end
				end
			end
		end
	end
	return worst
end

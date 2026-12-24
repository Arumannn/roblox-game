-- Menjalankan skrip asli dari file game hasil Rojo di luar Roblox, dengan jam, pemain, dan sinyal tiruan.
-- Bukan pengganti Roblox: fisika, tampilan, dan jaringan tidak ada di sini.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Harness = {}

local function newSignal()
	local handlers = {}
	return {
		Connect = function(_, handler)
			table.insert(handlers, handler)
			return { Disconnect = function() end }
		end,
		fire = function(...)
			for _, handler in handlers do
				handler(...)
			end
		end,
	}
end

-- Lune hanya mengizinkan ini didaftarkan sekali, jadi isinya menunjuk ke sesi yang sedang jalan
local current
roblox.implementMethod("Instance", "WaitForChild", function(instance, name)
	return instance:FindFirstChild(name) or error(`{name} tidak ada di {instance.Name}`)
end)
roblox.implementMethod("Instance", "GetAttributeChangedSignal", function(instance, name)
	local signal = newSignal()
	table.insert(current.signals, { instance = instance, name = name, signal = signal })
	return signal
end)
roblox.implementProperty("Instance", "ChildAdded", newSignal)
roblox.implementProperty("Instance", "ChildRemoved", newSignal)

roblox.implementMethod("Workspace", "GetServerTimeNow", function()
	return current.clock
end)

-- Pengganti Random milik Roblox, supaya hasil tes selalu sama
local RandomStub = {}
function RandomStub.new(seed)
	local state = (seed * 7919 + 12345) % 2147483647
	return {
		NextNumber = function(_, low, high)
			state = (state * 48271) % 2147483647
			local value = state / 2147483647
			return (low or 0) + value * ((high or 1) - (low or 0))
		end,
	}
end

function Harness.new(placePath: string, seed: number?)
	local game = roblox.deserializePlace(fs.readFile(placePath))
	local self = { game = game, workspace = game:GetService("Workspace"), clock = 1000, players = {} }
	local heartbeat, preRender = newSignal(), newSignal()
	local attributeSignals = {}

	current = self
	self.signals = attributeSignals
	-- game dibungkus karena RunService dan Players-nya tiruan
	local services = {
		RunService = { Heartbeat = heartbeat, PreRender = preRender },
		Players = {
			LocalPlayer = setmetatable({}, {
				-- pemain pertama dianggap pemilik HP ini
				__index = function(_, key)
					local position = self.players[1]
					return if key == "Character" and position
						then {
							FindFirstChild = function()
								return { Position = position }
							end,
						}
						else nil
				end,
			}),
			GetPlayers = function()
				local list = {}
				for _, position in self.players do
					table.insert(list, {
						Character = {
							FindFirstChild = function()
								return {
									Position = position,
									IsA = function()
										return true
									end,
								}
							end,
						},
					})
				end
				return list
			end,
		},
	}
	local gameProxy = {
		GetService = function(_, name)
			return services[name] or game:GetService(name)
		end,
	}

	local loaded = {}
	local run
	local function requireModule(module)
		local key = module:GetFullName()
		if loaded[key] == nil then
			loaded[key] = run(module)
		end
		return loaded[key]
	end
	function run(script)
		return luau.load(script.Source, {
			debugName = script:GetFullName(),
			environment = {
				game = gameProxy,
				workspace = self.workspace,
				script = script,
				require = requireModule,
				Instance = roblox.Instance,
				Vector3 = roblox.Vector3,
				CFrame = roblox.CFrame,
				Color3 = roblox.Color3,
				Enum = roblox.Enum,
				Random = {
					new = function(value)
						return RandomStub.new(value + (seed or 0) * 1000)
					end,
				},
			},
			injectGlobals = true,
		})()
	end

	self.run = run
	self.require = requireModule
	function self.look(cframe)
		self.workspace.CurrentCamera.CFrame = cframe
	end
	function self.stepServer(deltaTime)
		self.clock += deltaTime
		local before = {}
		for _, entry in attributeSignals do
			before[entry] = entry.instance:GetAttribute(entry.name)
		end
		heartbeat.fire(deltaTime)
		for entry, old in before do
			if entry.instance:GetAttribute(entry.name) ~= old then
				entry.signal.fire()
			end
		end
	end
	function self.stepClient(deltaTime)
		preRender.fire(deltaTime)
	end
	return self
end

return Harness

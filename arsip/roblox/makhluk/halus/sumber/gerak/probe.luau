local H = require("../roblox-game/tests/harness")
local r=require("@lune/roblox")
local h = H.new("/tmp/game.rbxl")
h.camera={CFrame=r.CFrame.new(0,10,20)}
h.run(h.game:GetService("ServerScriptService").Makhluk)
h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
for i=1,10 do h.stepServer(1/60) h.stepClient(1/60) end
print(#h.workspace:GetDescendants())

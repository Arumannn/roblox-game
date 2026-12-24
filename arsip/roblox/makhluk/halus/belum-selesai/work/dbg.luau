local Harness=require("../roblox-game/tests/harness"); local rb=require("@lune/roblox"); local V,CF=rb.Vector3,rb.CFrame
local function start(seed,client) local h=Harness.new("/tmp/game.rbxl",seed) h.camera={CFrame=CF.new(0,12,14)} h.run(h.game:GetService("ServerScriptService").Makhluk) if client then h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk) end
 h.Plan=h.require(h.game:GetService("ReplicatedStorage").Makhluk.Plan) h.records=h.game:GetService("ReplicatedStorage").MakhlukHidup:GetChildren()
 function h.sample(r) local p=h.Plan.decode(r:GetAttribute("Rencana")) return h.Plan.sample(p,h.clock),p end return h end
for seed=10,16 do local s=start(seed) for _=1,40 do s.stepServer(.1) end local a=s.sample(s.records[1]) local t=V.new(-a.x,0,-a.z).Unit s.players={V.new(a.x,3,a.z)+t*14}
 local log={} local last for i=1,60 do s.stepServer(.1) local x,p=s.sample(s.records[1]) if p.mode~=last then last=p.mode table.insert(log,i..":"..p.mode..string.format("(%.1f %.1f)",x.x,x.z)) end end print(seed, a.x,a.z, table.concat(log," ")) end
local h=start(3,true) h.stepClient(1/60) print(#h.workspace.MakhlukTampil:GetChildren()) h.camera={CFrame=CF.new(0,10,900)} print(h.workspace.CurrentCamera.CFrame) h.stepClient(1/60) print(#h.workspace.MakhlukTampil:GetChildren())

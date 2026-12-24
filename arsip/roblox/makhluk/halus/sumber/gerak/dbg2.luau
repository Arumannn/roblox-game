local Harness=require("../roblox-game/tests/harness"); local rb=require("@lune/roblox"); local V=rb.Vector3
local h=Harness.new("/tmp/game.rbxl",3) h.run(h.game:GetService("ServerScriptService").Makhluk)
local Plan=h.require(h.game:GetService("ReplicatedStorage").Makhluk.Plan) local recs=h.game:GetService("ReplicatedStorage").MakhlukHidup:GetChildren()
local r=recs[2] local px,pz,pt
for step=1,900 do local sec=step/60
 if sec>6 then local x=Plan.sample(Plan.decode(recs[if sec<13 then 1 else 4]:GetAttribute("Rencana")),h.clock) local eye=h.players[1] or V.new(0,3,0) local away=V.new(x.x,3,x.z)-eye h.players={if away.Magnitude>4 then eye+away.Unit*(16/60) else eye} end
 h.stepServer(1/60) local t=r:GetAttribute("Rencana") local s=Plan.sample(Plan.decode(t),h.clock)
 if t~=pt then print(string.format("%.2f",sec),t) pt=t end
 if px and math.sqrt((s.x-px)^2+(s.z-pz)^2)>.4 then print("LONCAT",sec,px,pz,s.x,s.z) end px,pz=s.x,s.z end

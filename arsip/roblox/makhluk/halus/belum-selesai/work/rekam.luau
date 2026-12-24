-- rekam gerak beruang dari simulasi server dan pemain: tulang bernama per 1/30 detik
local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local CF=require("@lune/roblox").CFrame local V=require("@lune/roblox").Vector3
local seed=tonumber(require("@lune/process").args[1])
local h=H.new("/tmp/game.rbxl",seed) h.look(CF.new(-62,14,58))
h.run(h.game:GetService("ServerScriptService").Makhluk) h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
local RS=h.game:GetService("ReplicatedStorage") local Plan=h.require(RS.Makhluk.Plan) local rec=RS.MakhlukHidup.BeruangKutub1
local K=h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk.BeruangKutub) local off={} for n,b in K.build().bones do off[n]=b.offset:Inverse() end
h.players={V.new(-200,3,0)}
for i=1,60 do h.stepServer(.1) end h.stepClient(1/60) for i=1,90 do h.stepClient(1/60) end
local m=h.workspace.MakhlukTampil.BeruangKutub1 local roots={} for n in off do for _,p in m:GetChildren() do if p.Name==n and not p:FindFirstChildOfClass("Weld") then roots[n]=p end end end
local out={mode={},frames={}} local last
for i=1,60*70 do h.stepServer(1/60) h.stepClient(1/60) if i%2==0 then local f={} for n,p in roots do f[n]=D.cf(p.CFrame*off[n]) end table.insert(out.frames,f)
 local p=Plan.decode(rec:GetAttribute("Rencana")) if p.mode~=last then last=p.mode table.insert(out.mode,{#out.frames,last}) end end end
D.write("out/rekam-"..seed..".json",out)

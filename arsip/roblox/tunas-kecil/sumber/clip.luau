local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local V,CF=rb.Vector3,rb.CFrame
local which=require("@lune/process").args[1]
local seed=tonumber(require("@lune/process").args[2]) or 3
local h=H.new("/tmp/game.rbxl",seed) h.look(CF.new(0,12,-12))
h.run(h.game:GetService("ServerScriptService").Makhluk) h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
local RS=h.game:GetService("ReplicatedStorage") local Plan=h.require(RS.Makhluk.Plan)
local rec=RS.MakhlukHidup
local function S(n) local p=Plan.decode(rec[n]:GetAttribute("Rencana")) return Plan.sample(p,h.clock),p end
h.stepClient(1/60)
local names= if which=="tunas" then {"TunasKecil1","TunasKecil2","TunasKecil3"} else {"KumbangEmas1","KumbangEmas2"}
local out={static=D.static(h.workspace.HabitatUji),creatures={},frames={},cams={},player={}} local models={}
local CC=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
for i,n in names do models[i]=D.model(h.workspace.MakhlukTampil[n]) out.creatures[i]={parts=D.model(h.require(CC[(n:gsub("%d","")) ]).build().model).parts} end
local target= if which=="tunas" then "TunasKecil1" else "KumbangEmas1"
local me=V.new(0,0,0) local yaw=0 local focus local log="" local last
local T= if which=="tunas" then 17 else 21
local spot
for step=1,T*60 do local t=step/60
  local s,p=S(target)
  if which=="tunas" then
    if t<3 then me=V.new(20,0,-8) elseif t<7.5 then local d=V.new(s.x,0,s.z)-me if d.Magnitude>11 and p.mode~="kabur" then me+=d.Unit*(14/60) yaw=math.atan2(-d.X,-d.Z) end
    else local d=V.new(8,0,6)-me if d.Magnitude>1 then me+=d.Unit*(15/60) yaw=math.atan2(-d.X,-d.Z) end end
  else
    if t<2 then me=V.new(-14,0,-8) elseif t<12 and p.mode~="terbang" then local d=V.new(s.x,0,s.z)-me if d.Magnitude>8 then me+=d.Unit*(9/60) yaw=math.atan2(-d.X,-d.Z) end elseif t>5 then local d=V.new(-10,0,4)-me if d.Magnitude>1 then me+=d.Unit*(9/60) yaw=math.atan2(-d.X,-d.Z) end end
  end
  h.players={me+V.new(0,3,0)}
  h.stepServer(1/60) h.stepClient(1/60)
  if p.mode~=last then last=p.mode log..=string.format(" %.1f:%s(%.0f,%.0f)",t,p.mode,s.x,s.z) end
  if step%2==0 then local fr={} for i,m in models do fr[i]=D.frame(m) end table.insert(out.frames,fr)
    local g=V.new(s.x,s.height+(if which=="tunas" then 2 else 1.6),s.z) focus=if focus then focus:Lerp(g,.09) else g
    local off= if which=="tunas" then V.new(9,6.5,1) else V.new(7.5,4.2,8.6)
    local c=focus+off table.insert(out.cams,{c.X,c.Y,c.Z,focus.X,focus.Y,focus.Z}) table.insert(out.player,{me.X,me.Z,yaw}) end
end
print(which,seed,log) D.write("out/clip-"..which..".json",out)

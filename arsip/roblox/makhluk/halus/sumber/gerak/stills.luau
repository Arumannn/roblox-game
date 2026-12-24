-- deretan pose dari modul asli
local H = require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox")
local CFrame=rb.CFrame
local h=H.new("/tmp/game.rbxl")
local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
local out={static={},creatures={},frames={{}}}
local function put(kind,x,z,yaw,o,time)
  local K=h.require(C[kind]); local rig=K.build()
  -- bobot part sebelum dipose: simpan rel dulu
  local m=D.model(rig.model)
  local st={seed=1,distance=0,turning=0,walk=0,run=0,tuck=0,startle=0,cover=0,wing=0,beat=0,legs=0,wingClock=0}
  for k,v in o do st[k]=v end
  rig:pose(CFrame.new(x,o.y or 0,z)*CFrame.Angles(0,yaw,0), K.pose(rig,st,time or 1))
  table.insert(out.creatures,{parts=m.parts}); table.insert(out.frames[1], D.frame(m))
end
local yaw=math.pi-0.5
put("TunasKecil",-9,0,yaw,{},1)
put("TunasKecil",-6,0,yaw,{walk=1,distance=0.9},1.3)
put("TunasKecil",-2.6,0,math.pi/2+0.35,{walk=1,run=1,distance=1.2},1.6)
put("TunasKecil",1,0,yaw,{startle=1},2)
put("TunasKecil",4,0,yaw,{tuck=1},0.3)
put("TunasKecil",6.6,0,yaw,{tuck=0.5},0.3)
D.write("out/tunas.json",out)
out={static={},creatures={},frames={{}}}
put("KumbangEmas",-12,0,yaw+0.0,{},1)
put("KumbangEmas",-4.5,0,yaw,{cover=1,wing=0},1)
put("KumbangEmas",3.5,0,yaw,{cover=1,wing=0.55},1)
put("KumbangEmas",12,0,yaw,{cover=1,wing=1},1)
put("KumbangEmas",-9,-9,yaw,{cover=1,wing=1,beat=1,legs=1,wingClock=0.25,y=3},1)
put("KumbangEmas",1,-9,yaw,{cover=1,wing=1,beat=1,legs=1,wingClock=0.0,y=3},1)
put("KumbangEmas",11,-9,yaw,{cover=1,wing=1,beat=1,legs=1,wingClock=0.75,y=3},1)
D.write("out/kumbang.json",out)

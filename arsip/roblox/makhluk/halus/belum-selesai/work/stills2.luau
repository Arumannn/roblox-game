local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local CF=rb.CFrame
local h=H.new("/tmp/game.rbxl"); local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
local out={static={},creatures={},frames={{}}}
local function put(kind,x,z,yaw,o,time) local K=h.require(C[kind]) local rig=K.build() local m=D.model(rig.model)
 local st={seed=1,distance=0,turning=0,walk=0,run=0,tuck=0,startle=0,cover=0,wing=0,beat=0,legs=0,wingClock=0} for k,v in o do st[k]=v end
 rig:pose(CF.new(x,o.y or 0,z)*CF.Angles(0,yaw,0),K.pose(rig,st,time or 1)) table.insert(out.creatures,{parts=m.parts}) table.insert(out.frames[1],D.frame(m)) end
local y=math.pi-.5
put("TunasKecil",-7.5,0,y,{walk=1,distance=.9},1.3) put("TunasKecil",-2.5,0,y,{startle=1},2) put("TunasKecil",2.7,0,y+.75+.5,{walk=1,run=1,distance=1.2},1.6) put("TunasKecil",7.5,0,y,{tuck=1},.3)
D.write("out/r1.json",out) out={static={},creatures={},frames={{}}}
y=.55
put("KumbangEmas",-12.6,0,y,{},1) put("KumbangEmas",-4.2,0,y,{cover=1,wing=.12},1) put("KumbangEmas",4.4,0,y,{cover=1,wing=1,beat=1,wingClock=.25,legs=1,y=.9},1) put("KumbangEmas",13,0,y,{cover=1,wing=1,beat=1,wingClock=.72,legs=1,y=.9},1)
D.write("out/r2.json",out)

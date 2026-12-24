-- satu makhluk per berkas, banyak pose: lune run close <rbxl> <awalan> [jenis...]
local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local CF=rb.CFrame
local Pose=require("./poses")
local a=require("@lune/process").args
local h=H.new(a[1]); local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
for n=3,#a do local kind=a[n] local K=h.require(C[kind]) local rig=K.build() local m=D.model(rig.model)
 local out={static={},creatures={{parts=m.parts}},frames={}}
 for i,o in Pose[kind] do local st=setmetatable({seed=1},{__index=function() return 0 end}) for k,v in o do st[k]=v end
  rig:pose(CF.new(0,o.y or 0,0),K.pose(rig,st,o.t or 1)) out.frames[i]={D.frame(m)} end
 D.write("out/"..a[2]..kind..".json",out) print(kind,#m.parts,#m.bones) end

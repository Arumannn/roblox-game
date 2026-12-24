local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local serde=require("@lune/serde"); local fs=require("@lune/fs")
local h=H.new("/tmp/game.rbxl"); local K=h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk.BeruangKutub); local rig=K.build()
local m=D.model(rig.model) local out={} local old={static={},creatures={{parts=m.parts}},frames={},nama={}}
for name,o in {rest={},jalan={walk=1,distance=.55},jalan2={walk=1,distance=1.8},toleh={gaze=1,watch=1}} do local st=setmetatable({seed=1},{__index=function() return 0 end}) for k,v in o do st[k]=v end
 local pose=K.pose(rig,st,1) local P={} for b,c in pose do P[b]={c:GetComponents()} end out[name]=P
 rig:pose(rb.CFrame.new(),pose) table.insert(old.frames,{D.frame(m)}) table.insert(old.nama,name) end
fs.writeFile("out/rest.json",serde.encode("json",out)) D.write("out/lama.json",old) print("ok")

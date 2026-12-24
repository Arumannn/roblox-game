-- pose diam tiap makhluk, dipakai sebagai pose acuan tulang
local H=require("../roblox-game/tests/harness"); local serde=require("@lune/serde"); local fs=require("@lune/fs")
local h=H.new("/tmp/game.rbxl"); local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
local REST=require("./restpose")
if not fs.isDir("../halus/out/rest") then fs.writeDir("../halus/out/rest") end
for kind,list in REST do local K=h.require(C[kind]) for name,o in list do
 local rig=K.build(o.size) local st=setmetatable({},{__index=function() return 0 end}) for k,v in o do st[k]=v end
 local P={} for b,c in K.pose(rig,st,o.t or 0) do P[b]={c:GetComponents()} end
 fs.writeFile("../halus/out/rest/"..name..".json",serde.encode("json",{scale=K.scale,bones=P})) end end print("ok")

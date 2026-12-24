local H=require("../roblox-game/tests/harness"); local T=require("../roblox-game/tests/tembus")
local h=H.new("/tmp/game.rbxl"); local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
local which=require("@lune/process").args[1]
local K=h.require(C[which]); local P={}
if which=="TunasKecil" then
 for t=0,6,1 do P["diam "..t]={time=t*1.1} P["ngumpet "..t]={tuck=1,time=t*1.1} P["kaget "..t]={startle=1,time=t} P["setengah "..t]={tuck=t/6,time=t} P["kagetlari "..t]={startle=.5,run=.6,walk=1,distance=t*.3,time=t} end
 for d=0,9 do P["jalan "..d]={walk=1,distance=d*.15,time=d*.37} P["lari "..d]={walk=1,run=1,distance=d*.32,time=d*.21} end
else
 for v=0,1,.125 do P["tutup "..v]={cover=v} P["sn "..v]={cover=1,wing=v,beat=.55,wingClock=.25} P["st "..v]={cover=1,wing=v,beat=.55,wingClock=.75} for _,l in {0,.5,1} do P["kepak "..v.." "..l]={cover=1,wing=1,beat=1,legs=l,wingClock=v} end P["jalan "..v]={walk=1,distance=v*1.33} end
end
local J={["Badan+Bawah"]=1,["Badan+Atas"]=1,["Badan+Paha"]=1,["Paha+Paha"]=1,["Paha=Betis"]=1,["Betis=Telapak"]=1,["Tangkai+Tangkai"]=1,["Tangkai+Kepala"]=1,["Tangkai+Pucuk"]=1,["Badan+Kepala"]=1,
["Badan+Perut"]=1,["Perut+Paha"]=1,["SayapKanan+SayapKanan"]=1,["SayapKiri+SayapKiri"]=1,["Kepala+SungutKanan"]=1,["Kepala+SungutKiri"]=1}
for k,v in T(K,K.build(),P,J) do print(string.format("%.3f  %s   [%s]",v[1],k,v[2])) end

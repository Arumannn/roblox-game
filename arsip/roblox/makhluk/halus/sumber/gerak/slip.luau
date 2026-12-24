local Harness=require("../roblox-game/tests/harness"); local rb=require("@lune/roblox"); local V,CF=rb.Vector3,rb.CFrame
local h=Harness.new("/tmp/game.rbxl",3) local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
for _,k in {"TunasKecil","KumbangEmas"} do local K=h.require(C[k]) local rig=K.build() local sp= if k=="TunasKecil" then 3.2 else 1.8 local prev={} local len=if k=="TunasKecil" then .53*2.2 else 1.4
 local st={seed=1,distance=0,turning=0,walk=1,run=0,tuck=0,startle=0,cover=0,wing=0,beat=0,legs=0,wingClock=0}
 for i=1,40 do st.distance+=sp/60 rig:pose(CF.new(0,0,-st.distance),K.pose(rig,st,i/60)) local b=rig.bones.Betis1 local t=b.root.CFrame*b.offset:Inverse()*V.new(0,len,0) print(k,i,string.format("y %.3f  geser %.4f", t.Y, prev.Z and (t-prev).Z or 0)) prev=t end end

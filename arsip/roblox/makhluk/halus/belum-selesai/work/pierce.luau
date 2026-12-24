-- lune run pierce <rbxl> Jenis...
local H=require("../roblox-game/tests/harness"); local Pose=require("../roblox-game/tests/pose"); local tembus=require("../roblox-game/tests/tembus")
local a=require("@lune/process").args local h=H.new(a[1])
for i=2,#a do local K=h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk[a[i]]) local e=Pose[a[i]]
 local l={} for p,f in tembus(K,K.build(),e.poses,e.joined,e.chain) do table.insert(l,{p,f[1],f[2]}) end table.sort(l,function(x,y) return x[2]>y[2] end)
 print("== "..a[i]) for j=1,math.min(9,#l) do print(string.format("%.3f %s | %s",l[j][2],l[j][1],l[j][3])) end end

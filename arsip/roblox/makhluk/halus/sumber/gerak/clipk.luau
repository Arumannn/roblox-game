local H=require("../roblox-game/tests/harness"); local Clip=require("../roblox-game/tests/clip"); local rb=require("@lune/roblox")
local process=require("@lune/process")
local h=H.new("/tmp/game.rbxl"); local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
local K=h.require(C.KumbangEmas); local rig=K.build()
local rel={} for _,p in rig.model:GetChildren() do local w=p:FindFirstChildOfClass("WeldConstraint"); rel[p]={root=w and w.Part0 or p, off=w and w.Part0.CFrame:Inverse()*p.CFrame or rb.CFrame.new()} end
local function group(n) return (n:gsub("%d+$","")) end
local worst={}
local function test(label,o)
  local st={seed=1,distance=0,turning=0,walk=0,run=0,tuck=0,startle=0,cover=0,wing=0,beat=0,legs=0,wingClock=0} for k,v in o do st[k]=v end
  rig:pose(rb.CFrame.new(0,0,0),K.pose(rig,st,1))
  local gs={} for p,r in rel do if r.root~=p then p.CFrame=r.root.CFrame*r.off end local g=group(p.Name) gs[g]=gs[g] or {} table.insert(gs[g],Clip.solid(p)) end
  local pairsList={{"SayapKanan","TutupKanan"},{"SayapKanan","TutupKiri"},{"SayapKanan","Perut"},{"SayapKanan","Badan"},{"SayapKanan","SayapKiri"},{"TutupKanan","TutupKiri"},{"TutupKanan","Perut"},{"TutupKanan","Badan"},{"SayapKanan","Betis"},{"SayapKanan","Paha"},{"TutupKanan","Paha"},{"TutupKanan","Betis"},{"Betis","Perut"},{"Betis","Badan"},{"Kepala","TutupKanan"}}
  for _,pr in pairsList do local m=0 for _,a in gs[pr[1]] do for _,b in gs[pr[2]] do m=math.max(m,Clip.depth(a,b)) end end
    if m>0.01 and pr[1]=='SayapKanan' and pr[2]=='TutupKanan' then print(label,m) end local k=pr[1].." x "..pr[2]; if m>0.005 and (not worst[k] or m>worst[k][1]) then worst[k]={m,label} end end
end
for c=0,1,0.1 do test("tutup "..c,{cover=c}) end
for w=0,1,0.1 do test("sayap "..w,{cover=1,wing=w}) test("sayap naik "..w,{cover=1,wing=w,beat=.55,wingClock=.25}) test("sayap turun "..w,{cover=1,wing=w,beat=.55,wingClock=.75}) end
for f=0,1,0.1 do for _,l in {0,.5,1} do test("kepak "..f.." kaki "..l,{cover=1,wing=1,beat=1,legs=l,wingClock=f}) end end
for d=0,1.4,0.1 do test("jalan "..d,{walk=1,distance=d}) end
for k,v in worst do print(string.format("%-28s %.3f stud  (%s)",k,v[1],v[2])) end

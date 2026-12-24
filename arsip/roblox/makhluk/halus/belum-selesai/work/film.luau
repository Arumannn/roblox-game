-- lune run film <rbxl> <adegan> : adegan = nama berkas di film/<nama>.luau
local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local V,CF=rb.Vector3,rb.CFrame
local a=require("@lune/process").args; local film=require("./film/"..a[2])
local out={creatures={},frames={},cams={},player={},labels={},night={}}
local function setup(seed)
  local h=H.new(a[1],seed) h.look(CF.new(film.look.X,film.look.Y,film.look.Z))
  h.run(h.game:GetService("ServerScriptService").Makhluk) h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
  local RS=h.game:GetService("ReplicatedStorage") h.Plan=h.require(RS.Makhluk.Plan) h.rec=RS.MakhlukHidup
  function h.s(n) local p=h.Plan.decode(h.rec[n]:GetAttribute("Rencana")) return h.Plan.sample(p,h.clock),p end
  return h end
local function step(h,shot,me,t,dt)
  local s,p=h.s(shot.target) local yaw
  local goal = shot.player and shot.player(t,s,p,me)
  if goal then local d=V.new(goal.X,0,goal.Z)-me if d.Magnitude>.3 then me+=d.Unit*math.min(d.Magnitude,(shot.pace or 9)*dt) yaw=math.atan2(-d.X,-d.Z) end end
  h.players={me+V.new(0,3,0)} h.stepServer(dt) return me,yaw,s,p end
if a[3] then local one=film.shots[tonumber(a[3])] one.seed=tonumber(a[4]) film.shots={one} end
for si,shot in film.shots do
  local hit=shot.warm or 4
  if shot.mode then local h=setup(shot.seed or 1) local me=shot.from hit=nil local seen
    for i=1,1500 do local t=i*.1 local s,p me,_,s,p=step(h,shot,me,0,.1) if p.mode==shot.mode and seen and t>6 then hit=t break end seen=p.mode~=shot.mode end
    if not hit then print("tidak ketemu",si,shot.mode) hit=8 end hit-=shot.lead or 1 end
  local h=setup(shot.seed or 1) local me=shot.from local yaw=shot.yaw or 0
  for i=1,math.floor(hit*10) do me=step(h,shot,me,0,.1) end
  h.look(CF.new(film.look.X,film.look.Y,film.look.Z)) h.stepClient(1/60)
  for i=1,90 do h.stepClient(1/60) end
  if not out.static then out.static=D.static(h.workspace.HabitatUji)
    for i,n in film.names do out.creatures[i]={parts=D.model(h.require(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk[(n:gsub("%d","")) ]).build(h.rec[n]:GetAttribute("Ukuran")).model).parts} end end
  local models={} for i,n in film.names do models[i]=D.model(assert(h.workspace.MakhlukTampil:FindFirstChild(n),n.." tidak tampil")) end
  local off0=h.require(h.game:GetService('StarterPlayer').StarterPlayerScripts.Makhluk[(shot.target:gsub('%d',''))]).build().bones.Badan.offset:Inverse() local focus,face local log="" local last table.insert(out.labels,{#out.frames,shot.label})
  for i=1,shot.seconds*60 do local t=i/60 h.game:GetService('Lighting').ClockTime=if t>shot.seconds*(shot.dusk or .6)+.8 then 22 else 14 local u0=t local y,s,p me,y,s,p=step(h,shot,me,t,1/60) yaw=y or yaw h.stepClient(1/60)
    if p.mode~=last then last=p.mode log..=string.format(" %.1f:%s",t,p.mode) end
    if i%2==0 then local v=math.clamp((u0-shot.seconds*(shot.dusk or .6))/1.6,0,1) table.insert(out.night,v*v*(3-2*v)) local fr={} for k,m in models do fr[k]=D.frame(m) end table.insert(out.frames,fr)
      local body=h.workspace.MakhlukTampil[shot.target].Badan.CFrame.Position
      local g=V.new(s.x,s.height+(shot.up or 2),s.z) if shot.body then g=body end
      focus=if focus then focus:Lerp(g,shot.follow or .1) else g
      local u=t/shot.seconds local o=shot.off:Lerp(shot.off2 or shot.off,u*u*(3-2*u))
      if shot.rel then local k=(h.workspace.MakhlukTampil[shot.target].Badan.CFrame*off0).LookVector k=V.new(k.X,0,k.Z).Unit face=if face then face:Lerp(k,shot.turn or .02).Unit else k o=V.new(-face.Z,0,face.X)*o.X+V.new(0,o.Y,0)-face*o.Z end
      local c=shot.at or focus+o
      table.insert(out.cams,{c.X,c.Y,c.Z,focus.X,focus.Y,focus.Z}) table.insert(out.player,{me.X,me.Z,yaw}) end end
  print(si,shot.label,#out.frames,string.format("mulai %.1f",hit),log)
end
D.write("out/film-"..a[2]..(if a[3] then "-"..a[3]..a[4] else "")..".json",out)

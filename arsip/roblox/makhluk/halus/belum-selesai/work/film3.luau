-- lune run film3 <rbxl> <adegan> : rekam tulang bernama 24 gambar per detik untuk makhluk halus
local H=require("../roblox-game/tests/harness"); local D=require("./dump"); local rb=require("@lune/roblox"); local V,CF=rb.Vector3,rb.CFrame
local a=require("@lune/process").args; local film=require("./film/"..a[2]) local FPS=24
local out={creatures={},frames={},cams={},labels={},night={},path={}}
local function setup(seed)
  local h=H.new(a[1],seed) h.look(CF.new(film.look.X,film.look.Y,film.look.Z))
  h.run(h.game:GetService("ServerScriptService").Makhluk) h.run(h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk)
  local RS=h.game:GetService("ReplicatedStorage") h.Plan=h.require(RS.Makhluk.Plan) h.rec=RS.MakhlukHidup
  function h.s(n) local p=h.Plan.decode(h.rec[n]:GetAttribute("Rencana")) return h.Plan.sample(p,h.clock),p end
  return h end
local function step(h,shot,me,t,dt)
  local s,p=h.s(shot.target) local goal = shot.player and shot.player(t,s,p,me)
  if goal then local d=V.new(goal.X,0,goal.Z)-me if d.Magnitude>.3 then me+=d.Unit*math.min(d.Magnitude,(shot.pace or 9)*dt) end end
  h.players={me+V.new(0,3,0)} h.stepServer(dt) return me,s,p end
if a[3] then film.shots={film.shots[tonumber(a[3])]} if a[4] then film.shots[1].seed=tonumber(a[4]) end end
for si,shot in film.shots do
  local hit=shot.warm or 4
  if shot.mode then local h=setup(shot.seed or 1) local me=shot.from hit=nil local seen
    for i=1,1500 do local t=i*.1 local s,p me,s,p=step(h,shot,me,0,.1) if p.mode==shot.mode and seen and t>6 then hit=t break end seen=p.mode~=shot.mode end
    if not hit then print("tidak ketemu",si,shot.mode) hit=8 end hit-=shot.lead or 1 end
  local h=setup(shot.seed or 1) local me=shot.from
  local C=h.game:GetService("StarterPlayer").StarterPlayerScripts.Makhluk
  for i=1,math.floor(hit*10) do me=step(h,shot,me,0,.1) end
  h.look(CF.new(film.look.X,film.look.Y,film.look.Z)) for i=1,90 do h.stepClient(1/60) end
  if not out.static then out.static=D.static(h.workspace.HabitatUji) end
  local rigs={} for i,n in film.names do local kind=(n:gsub("%d","")) local size=h.rec[n]:GetAttribute("Ukuran") local K=h.require(C[kind])
    local rec={off={},root={}} for b,o in K.build(size).bones do rec.off[b]=o.offset:Inverse() end
    local m=h.workspace.MakhlukTampil:FindFirstChild(n)
    if m then for _,p in m:GetChildren() do if rec.off[p.Name] and not p:FindFirstChildOfClass("Weld") then rec.root[p.Name]=p end end end rigs[i]=rec
    out.creatures[i]={name=n,kind=kind,scale=K.scale*size,size=size,ground=h.rec[n]:GetAttribute("Tanah")} end
  local focus,face local log="" local last table.insert(out.labels,{#out.frames,shot.label})
  for i=1,shot.seconds*FPS*2 do local t=i/(FPS*2) local dusk=shot.seconds*(shot.dusk or .5) h.game:GetService('Lighting').ClockTime=if t>dusk+.8 then 22 else 14 local s,p me,s,p=step(h,shot,me,t,1/(FPS*2)) h.stepClient(1/(FPS*2))
    if p.mode~=last then last=p.mode log..=string.format(" %.1f:%s",t,p.mode) end
    if i%2==0 then local v=math.clamp((t-dusk)/1.5,0,1) table.insert(out.night,v*v*(3-2*v)) local fr={} for k,r in rigs do local f={} for b,p in r.root do f[b]=D.cf(p.CFrame*r.off[b]) end fr[k]=f end table.insert(out.frames,fr)
      local bd=fr[table.find(film.names,shot.target)].Badan local pos=V.new(bd[1],bd[2],bd[3]) local g=V.new(s.x,s.height+(shot.up or 2),s.z) if shot.body then g=pos+V.new(0,shot.up or 0,0) end
      focus=if focus then focus:Lerp(g,shot.follow or .12) else g
      local u=t/shot.seconds local o=shot.off:Lerp(shot.off2 or shot.off,u*u*(3-2*u))
      if shot.rel then local k=V.new(-bd[6],0,-bd[12]).Unit face=if face then face:Lerp(k,shot.turn or .025).Unit else k o=V.new(-face.Z,0,face.X)*o.X+V.new(0,o.Y,0)-face*o.Z end
      local c=shot.at or focus+o table.insert(out.cams,{c.X,c.Y,c.Z,focus.X,focus.Y,focus.Z,shot.fov or 40}) end end
  print(si,shot.label,#out.frames,string.format("mulai %.1f",hit),log)
end
D.write("../halus/out/film-"..a[2]..(if a[3] then "-"..a[3] else "")..".json",out)

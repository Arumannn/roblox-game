local serde = require("@lune/serde"); local fs = require("@lune/fs")
local D = {}
local function r(n) return math.floor(n*1000+0.5)/1000 end
local function cf(c) local t={c:GetComponents()} for i,v in t do t[i]= if i<=3 then r(v) else math.floor(v*10000+0.5)/10000 end return t end
D.cf=cf
function D.part(p, rel)
  local kind = p.ClassName
  if p:FindFirstChildOfClass("SpecialMesh") then kind="Ellipsoid" elseif kind=="Part" and p.Shape.Name~="Block" then kind=p.Shape.Name end
  return {k=kind, s={r(p.Size.X),r(p.Size.Y),r(p.Size.Z)}, c=cf(rel or p.CFrame), col={r(p.Color.R),r(p.Color.G),r(p.Color.B)}, m=p.Material.Name, t=r(p.Transparency), sh=p.CastShadow, n=p.Name, d=(function() local c=p:GetAttribute('Siang') return c and {r(c.R),r(c.G),r(c.B)} end)()}
end
function D.static(folder) local o={} for _,p in folder:GetDescendants() do if p:IsA("BasePart") then table.insert(o,D.part(p)) end end return o end
-- rig: bagian + indeks tulang
function D.model(m)
  local bones, idx, parts = {}, {}, {}
  for _,p in m:GetChildren() do local w=p:FindFirstChildOfClass("Weld") if not w then table.insert(bones,p) idx[p]=#bones-1 local d=D.part(p, p.CFrame:Inverse()*p.CFrame) d.b=#bones-1 table.insert(parts,d) end end
  for _,p in m:GetChildren() do local w=p:FindFirstChildOfClass("Weld") if w then local d=D.part(p, w.Part0.CFrame:Inverse()*p.CFrame) d.b=idx[w.Part0] table.insert(parts,d) end end
  return {bones=bones, parts=parts}
end
function D.frame(model) local o={} for i,b in model.bones do o[i]=cf(b.CFrame) end return o end
function D.write(path, data) fs.writeFile(path, serde.encode("json", data)) end
return D

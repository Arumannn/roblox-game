local V=require("@lune/roblox").Vector3.new
return { look=V(-56,14,-21), names={"KumbangEmas1","KumbangEmas2","KadalPasir1","KadalPasir2","KaktusKecil1","KaktusKecil2","KaktusKecil3","RubahTelinga1"},
 shots={
  {label="Kadal pasir",target="KadalPasir1",mode="jalan",lead=.6,seconds=11,seed=1,from=V(-20,0,10),player=function(t,s,p,me) if t<2.5 or p.mode=="kabur" or t>6 then return end return V(s.x,0,s.z) end,pace=15,up=1.2,rel=true,off=V(5,3,-7),off2=V(7,3.4,-5),dusk=.68},
  {label="Rubah telinga besar",target="RubahTelinga1",mode="jalan",lead=.6,seconds=12,seed=3,from=V(-20,0,10),player=function(t,s,p,me) if t<2.5 then return end return V(s.x+9,0,s.z+4) end,pace=13,up=2.8,off=V(4,1.6,9),off2=V(6,1.2,8),dusk=.7},
  {label="Kaktus kecil",target="KaktusKecil1",seconds=15,warm=8,seed=2,from=V(-20,0,10),player=function(t,s,p,me) if t<9 then return end return V(s.x+5,0,s.z+5) end,pace=11,up=2.6,rel=true,off=V(3,2,-10.5),off2=V(4,2,-10),dusk=.16},
 }}

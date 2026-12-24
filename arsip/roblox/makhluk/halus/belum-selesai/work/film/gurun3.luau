local V=require("@lune/roblox").Vector3.new
return { look=V(-56,14,-21), names={"KumbangEmas1","KumbangEmas2","KadalPasir1","KadalPasir2","KaktusKecil1","KaktusKecil2","KaktusKecil3","RubahTelinga1"},
 shots={
  {label="Kadal pasir",target="KadalPasir1",mode="jalan",lead=.4,seconds=6,seed=1,from=V(-20,0,10),up=1.2,rel=true,off=V(5,2.6,-7),off2=V(7,2.6,-5)},
  {label="Rubah telinga besar",target="RubahTelinga1",mode="jalan",lead=.4,seconds=7.5,seed=3,from=V(-34,0,0),player=function(t,s,p,me) if t<1.6 then return end return V(s.x+8,0,s.z+4) end,pace=16,up=2.6,off=V(5,1.4,8.5),off2=V(6.5,1,7.5),dusk=.55},
  {label="Kumbang emas",target="KumbangEmas1",mode="terbang",lead=1.4,seconds=7,seed=2,from=V(-20,0,14),up=1.6,off=V(-5,2.2,-7),off2=V(-7,1.4,-6),follow=.1},
  {label="Kaktus kecil berjalan malam hari",target="KaktusKecil1",seconds=8,warm=8,seed=2,from=V(-20,0,10),player=function(t,s,p,me) if t<5 then return end return V(s.x+5,0,s.z+5) end,pace=16,up=2.6,rel=true,off=V(3,1.6,-10.5),off2=V(4,1.6,-10),dusk=.12},
 }}

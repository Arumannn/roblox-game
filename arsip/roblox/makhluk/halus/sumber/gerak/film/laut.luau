local V=require("@lune/roblox").Vector3.new
return { look=V(0,14,86), names={"Anemon1","Anemon2","Anemon3","Gurita1","IkanLentera1","IkanLentera2","PariManta1","PariManta2"},
 shots={
  {label="Pari manta dan anaknya",target="PariManta1",seconds=11,warm=6,seed=1,from=V(0,0,20),up=0,body=true,rel=true,off=V(11,5,-10),off2=V(13,3,-8),follow=.08},
  {label="Gurita",target="Gurita1",mode="jalan",lead=.6,seconds=12,seed=5,from=V(0,0,40),player=function(t,s,p,me) if t<4 or p.mode=="kabur" or t>8 then return end return V(s.x,0,s.z) end,pace=15,up=1.2,rel=true,turn=.045,off=V(5,1.5,-10),off2=V(6,2,-10),dusk=.66},
  {label="Ikan lentera",target="IkanLentera1",mode="jalan",lead=.6,seconds=12,seed=2,from=V(0,0,40),player=function(t,s,p,me) if t<2.5 then return end return V(s.x+9,0,s.z-6) end,pace=14,up=.2,rel=true,off=V(8,1,-6),off2=V(8,1,-7),dusk=.55},
  {label="Anemon",target="Anemon1",seconds=12,warm=5,seed=2,from=V(4,0,56),player=function(t,s,p,me) if t<1 then return end if t<6 then return V(s.x+5,0,s.z-4) end return V(10,0,50) end,pace=9,up=2.2,off=V(-5,3.6,-9.5),off2=V(-4,4,-10),dusk=.62},
 }}

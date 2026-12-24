local V=require("@lune/roblox").Vector3.new
return { look=V(60,14,30), names={"DandelionRaksasa1","DandelionRaksasa2","KelinciBersayap1","KelinciBersayap2","BurungLayang1","BurungLayang2","BurungLayang3","NagaAwan1"},
 shots={
  {label="Burung layang ekor pita",target="BurungLayang1",seconds=9,warm=6,seed=1,from=V(20,0,10),up=0.5,off=V(-3,4,-16),off2=V(15,2,-11),follow=.09},
  {label="Dandelion raksasa",target="DandelionRaksasa1",seconds=12,warm=5,seed=2,from=V(34,0,32),player=function(t,s,p,me) if t<1.2 then return end return V(46,0,42) end,pace=8,up=7.4,off=V(5,2,-18),off2=V(8,3,-19)},
  {label="Kelinci bersayap",target="KelinciBersayap1",seconds=11,warm=7,seed=3,from=V(40,0,26),player=function(t,s,p,me) if t<3 or p.mode=="kabur" or t>8 then return end return V(s.x,0,s.z) end,pace=10,up=1.8,off=V(-6,2.4,-6.5),off2=V(-9,3.4,-5),follow=.12},
  {label="Naga awan kecil",target="NagaAwan1",seconds=12,warm=8,seed=2,from=V(20,0,10),up=0,body=true,off=V(-14,4,-10),off2=V(-6,1.5,-15),follow=.08},
 }}

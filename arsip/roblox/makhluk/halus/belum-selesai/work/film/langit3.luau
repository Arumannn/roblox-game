local V=require("@lune/roblox").Vector3.new
return { look=V(60,14,30), names={"DandelionRaksasa1","DandelionRaksasa2","KelinciBersayap1","KelinciBersayap2","BurungLayang1","BurungLayang2","BurungLayang3","NagaAwan1"},
 shots={
  {label="Kawanan burung layang",target="BurungLayang1",seconds=7,warm=6,seed=1,from=V(20,0,10),up=0.3,off=V(-6,4,-13),off2=V(9,2.4,-12),follow=.09},
  {label="Dandelion raksasa",target="DandelionRaksasa1",seconds=7,warm=5,seed=2,from=V(34,0,32),player=function(t,s,p,me) if t<.4 then return end return V(46,0,42) end,pace=14,up=7.2,off=V(5,1,-17),off2=V(8,2,-18),dusk=.55},
  {label="Kelinci bersayap",target="KelinciBersayap1",seconds=7,warm=7,seed=3,from=V(44,0,30),player=function(t,s,p,me) if t<1.6 or p.mode=="kabur" or t>5 then return end return V(s.x,0,s.z) end,pace=15,up=1.9,off=V(-6,2.2,-6.5),off2=V(-9,3.2,-5),follow=.12},
  {label="Naga awan",target="NagaAwan1",seconds=8,warm=8,seed=2,from=V(20,0,10),up=0,body=true,off=V(-12,2.5,-11),off2=V(-5,.5,-15),follow=.08},
 }}

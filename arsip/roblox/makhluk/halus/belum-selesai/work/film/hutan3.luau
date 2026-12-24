local V=require("@lune/roblox").Vector3.new
return { look=V(50,14,4), names={"TunasKecil1","TunasKecil2","TunasKecil3","KatakJamur1","KatakJamur2","BurungHantu1","NgengatRaksasa1"},
 shots={
  {label="Burung hantu",target="BurungHantu1",mode="terbang",lead=2,seconds=7.5,seed=6,from=V(20,0,0),up=2.2,off=V(-6,1.6,7.5),off2=V(-8,2.6,8),follow=.12},
  {label="Katak jamur",target="KatakJamur1",mode="jalan",lead=.6,seconds=6,seed=2,from=V(20,0,2),up=1.7,off=V(6,2.6,-7),off2=V(7,2.4,-5.5),follow=.09},
  {label="Tunas kecil",target="TunasKecil1",seconds=6.5,warm=4,seed=2,from=V(24,0,2),player=function(t,s,p,me) if t<2.2 then return end return V(s.x-9,0,s.z+3) end,pace=14,up=2.3,off=V(-6,2.4,-8),off2=V(-5,2.2,-9),follow=.09},
  {label="Ngengat raksasa",target="NgengatRaksasa1",seconds=7,warm=6,seed=3,from=V(30,0,4),up=0,body=true,off=V(-9,4,13),off2=V(6,1,15),follow=.08,dusk=.35},
 }}

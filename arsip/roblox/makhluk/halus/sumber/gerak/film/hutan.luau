local V=require("@lune/roblox").Vector3.new
return { look=V(50,14,4), names={"TunasKecil1","TunasKecil2","TunasKecil3","KatakJamur1","KatakJamur2","BurungHantu1","NgengatRaksasa1"},
 shots={
  {label="Burung hantu",target="BurungHantu1",mode="terbang",lead=2.5,seconds=10,seed=6,from=V(20,0,0),up=2.2,off=V(-7,2.6,8.5),off2=V(-8,3,8),follow=.12},
  {label="Katak jamur",target="KatakJamur1",mode="jalan",lead=.6,seconds=11,seed=2,from=V(24,0,2),player=function(t,s,p,me) if t<3.5 then return end return V(s.x-9,0,s.z+3) end,pace=11,up=1.6,off=V(6,3.2,-7.5),off2=V(7,2.8,-6),follow=.09},
  {label="Ngengat raksasa",target="NgengatRaksasa1",seconds=10,warm=6,seed=3,from=V(30,0,4),up=0,body=true,off=V(-12,7,14),off2=V(12,-1,15),follow=.08},
 }}

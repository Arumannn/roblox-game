local V=require("@lune/roblox").Vector3.new
return { look=V(-62,14,58), names={"BungaEs1","BungaEs2","BungaEs3","BeruangKutub1","Mamut1","Mamut2","Penguin1","Penguin2","Penguin3"},
 shots={
  {label="Beruang kutub",target="BeruangKutub1",mode="jalan",lead=1,seconds=10,seed=4,from=V(-20,0,10),up=2.6,rel=true,off=V(8,2.6,-10),off2=V(10,2.4,-9)},
  {label="Bunga es",target="BungaEs1",mode="mekar",lead=1.5,seconds=9,seed=2,from=V(-20,0,10),up=3.6,off=V(6,3,-13),off2=V(2,4.5,-13),dusk=.45},
  {label="Mamut",target="Mamut1",mode="jalan",lead=1,seconds=11,seed=2,from=V(-20,0,10),up=4,rel=true,off=V(13,2.5,-12),off2=V(17,2.5,-4)},
  {label="Penguin dan anaknya",target="Penguin1",seconds=11,warm=8,seed=2,from=V(-40,0,24),player=function(t,s,p,me) if t<1 then return end return V(s.x+7,0,s.z-5) end,pace=7,up=1.9,off=V(2,2.6,-13),off2=V(-4,2.2,-13)},
 }}

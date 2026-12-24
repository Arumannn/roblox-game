local V=require("@lune/roblox").Vector3.new
return { look=V(-62,14,58), names={"BungaEs1","BungaEs2","BungaEs3","BeruangKutub1","Mamut1","Mamut2","Penguin1","Penguin2","Penguin3"},
 shots={
  {label="Mamut berkawanan",target="Mamut1",mode="jalan",lead=1,seconds=8,seed=2,from=V(-20,0,10),up=3.8,rel=true,off=V(15,3.2,-19),off2=V(22,3,-9)},
  {label="Penguin dan anaknya",target="Penguin1",seconds=8,warm=8,seed=2,from=V(-40,0,24),player=function(t,s,p,me) if t<1 then return end return V(s.x+7,0,s.z-5) end,pace=7,up=1.9,off=V(2.5,2.4,-14),off2=V(-4,2.1,-13)},
  {label="Bunga es",target="BungaEs1",mode="mekar",lead=1,seconds=7,seed=2,from=V(-20,0,10),up=3.6,off=V(7,2.2,-13),off2=V(3,3.6,-13),dusk=.3},
 }}

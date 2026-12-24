from PIL import Image; import glob
f=sorted(glob.glob('/root/work/cp/*.jpg')); w,h=640,360
S=Image.new('RGB',(w*3,h*((len(f)+2)//3)))
for i,p in enumerate(f): S.paste(Image.open(p).resize((w,h)),((i%3)*w,(i//3)*h))
S.save('/root/work/cp.jpg',quality=90)

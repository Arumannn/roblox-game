import sys,glob; from PIL import Image
f=sorted(glob.glob('/root/work/gk-'+sys.argv[1]+'*.jpg')); f=f[int(sys.argv[2]):int(sys.argv[2])+4]
S=Image.new('RGB',(2000,1734))
for i,p in enumerate(f):
    m=Image.open(p); m=m.resize((1000,int(m.height*1000/m.width))); S.paste(m,((i%2)*1000,(i//2)*867))
S.save('/root/work/m4.jpg',quality=88); print(f)

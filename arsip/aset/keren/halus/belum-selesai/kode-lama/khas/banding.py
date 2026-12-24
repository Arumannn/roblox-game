import sys,glob
from PIL import Image
f=sorted(glob.glob('/root/work/cb/*.jpg')); g=10; W,H=960,540
o=Image.new('RGB',(W*2+g*3,(H+g)*(len(f)//2)+g),'#0b1a1e')
for i,p in enumerate(f): o.paste(Image.open(p),(g+(i%2)*(W+g),g+(i//2)*(H+g)))
o.save(sys.argv[1],quality=92)

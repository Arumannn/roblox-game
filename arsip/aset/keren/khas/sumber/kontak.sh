#!/bin/bash
# kontak.sh <modul> <regex> : bangun, gambar 4 sisi, satukan
cd /root/work; node src/khas/bangun.mjs kk "$1" "$2" | tail -${3:-12}; rm -rf gk; node src/khas/lihat.mjs kk "$2" gk ${4:+"$4"}; python3 - <<'P'
from PIL import Image; import glob,os
os.chdir('/root/work/gk')
for i in sorted({f.rsplit('_',1)[0] for f in glob.glob('*_0.jpg')}):
    n=len(glob.glob(f'{i}_*.jpg')); ims=[Image.open(f'{i}_{k}.jpg') for k in range(n)]; w,h=ims[0].size; S=Image.new('RGB',(w*2,h*((n+1)//2))); [S.paste(m,((k%2)*w,(k//2)*h)) for k,m in enumerate(ims)]; S.save(f'../gk-{i}.jpg',quality=88)
P

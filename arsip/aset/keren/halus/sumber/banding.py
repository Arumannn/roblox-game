from PIL import Image, ImageDraw, ImageFont; import glob, subprocess, os
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
ft=ImageFont.truetype(F,44); a=sorted(glob.glob('/root/work/fo/*.jpg'))
for i,(k,n) in enumerate([('utama','banding-hutan-halus'),('akar','banding-hutan-halus-dekat-jamur'),('rune','banding-hutan-halus-dekat-batu')]):
    o=Image.new('RGB',(2572,1000),'white'); o.paste(Image.open(a[i]),(0,0)); o.paste(Image.open(f'/root/work/fh/{k}.jpg'),(1292,0)); d=ImageDraw.Draw(o,'RGBA')
    for x,t in ((28,'Sekarang'),(1320,'Versi halus')):
        w=d.textlength(t,font=ft); d.rounded_rectangle((x,28,x+w+44,100),20,fill=(12,20,28,190)); d.text((x+22,36),t,font=ft,fill='white')
    o.save(f'/root/work/cb/{n}.jpg',quality=91); o.resize((1286,500),3).save(f'/root/work/cb/_k{i}.png')
o=Image.new('RGB',(1286,1500))
for i in range(3): o.paste(Image.open(f'/root/work/cb/_k{i}.png'),(0,i*500)); os.remove(f'/root/work/cb/_k{i}.png')
o.save('/root/work/m4.jpg',quality=90)

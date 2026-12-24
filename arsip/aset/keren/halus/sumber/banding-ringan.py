from PIL import Image, ImageDraw, ImageFont
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; f=ImageFont.truetype(F,44); g=ImageFont.truetype(F,34)
ANG={'utama':[('Halus','1,9 juta segitiga terlihat, 25 tekstur ukuran 1024'),('Halus tapi ringan','172 ribu segitiga terlihat, 18 tekstur ukuran 256 sampai 1024')]}
for k,n in (('utama','banding-halus-ringan'),('akar','banding-halus-ringan-dekat')):
    b=90 if k in ANG else 0; o=Image.new('RGB',(2572,1000+b),(12,20,28)); d0=ImageDraw.Draw(o); d0.rectangle((1280,0,1292,1000),fill='white')
    for j,q in enumerate(('fh','fr')):
        x=j*1292; o.paste(Image.open(f'/root/work/{q}/{k}.jpg'),(x,0)); d=ImageDraw.Draw(o,'RGBA'); t=('Halus','Halus tapi ringan')[j]; w=d.textlength(t,font=f); d.rounded_rectangle((x+28,28,x+72+w,100),20,fill=(12,20,28,190)); d.text((x+50,36),t,font=f,fill='white')
        if b: d.text((x+28,1022),ANG[k][j][1],font=g,fill='white')
    o.save(f'/root/work/cb/{n}.jpg',quality=91); assert d.textlength(ANG['utama'][1][1],font=g)<1250

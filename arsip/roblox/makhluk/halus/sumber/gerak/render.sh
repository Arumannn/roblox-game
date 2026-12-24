#!/bin/bash
# render.sh biome [nama-keluaran] : gambar semua frame (4 pekerja), beri nama makhluk, jadikan mp4
cd /home/user/work; b=$1; o=/mnt/project-files/roblox/makhluk/gerak-$b.mp4; mkdir -p /mnt/project-files/roblox/makhluk rec/$b; rm -f rec/$b/*.jpg
n=$(python3 -c "import json;print(len(json.load(open('out/film-$b.json'))['frames']))"); q=$(( (n+3)/4 ))
for i in 0 1 2 3; do e=$(( (i+1)*q )); [ $e -gt $n ] && e=$n; TH=$b node rec.mjs out/film-$b.json rec/$b/f $((i*q)) $e 42 & done; wait
vf=$(python3 - <<P
import json
d=json.load(open('out/film-$b.json')); L=d['labels']; n=len(d['frames'])
f='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
print(','.join(f"drawtext=fontfile={f}:text='{t}':x=36:y=h-60:fontsize=26:fontcolor=white:shadowcolor=black@0.6:shadowx=2:shadowy=2:enable='between(n,{s},{(L[i+1][0] if i+1<len(L) else n)-1})'" for i,(s,t) in enumerate(L)))
P
)
ffmpeg -v error -y -framerate 30 -pattern_type glob -i "rec/$b/f-*.jpg" -vf "$vf" -c:v libx264 -pix_fmt yuv420p -crf 20 -movflags +faststart $o && ls -la $o; ls rec/$b | wc -l

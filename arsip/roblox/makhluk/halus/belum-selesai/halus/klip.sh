#!/bin/bash
# klip.sh film alam keluaran [lebar tinggi] : gambar semua frame dan jadikan mp4 berlabel
cd /home/user/halus; f=$1;a=$2;o=/mnt/project-files/roblox/makhluk/halus/gerak-$3.mp4;W=${4:-1120};H=${5:-630};mkdir -p rec/$f;rm -f rec/$f/*
n=$(python3 -c "import json;print(len(json.load(open('out/film-$f.json'))['frames']))")
for w in 0 1 2 3;do HAL="panggung.html?f=$f&a=$a&aa=${AA:-4}" node frame.mjs $W $H rec/$f/f $w $n 4 & done;wait
vf=$(python3 - <<P
import json
L=json.load(open('out/film-$f.json'))['labels'];n=$n;F='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
print(','.join(f"drawtext=fontfile={F}:text='{t}':x=30:y=h-50:fontsize=23:fontcolor=white:shadowcolor=black@0.6:shadowx=2:shadowy=2:enable='between(n,{s},{(L[i+1][0] if i+1<len(L) else n)-1})'" for i,(s,t) in enumerate(L)))
P
)
ls rec/$f | wc -l;ffmpeg -v error -y -framerate 24 -pattern_type glob -i "rec/$f/f-*.jpg" -vf "$vf" -c:v libx264 -preset fast -pix_fmt yuv420p -crf 20 -movflags +faststart $o && ls -la $o

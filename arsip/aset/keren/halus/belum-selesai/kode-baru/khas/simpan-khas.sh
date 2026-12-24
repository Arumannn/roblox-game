#!/bin/bash
# simpan.sh <biome> : salin model, lembar, video, daftar, dan pembuatnya ke aset/keren/khas
cd /root/work; D=/mnt/project-files/aset/keren/khas; mkdir -p $D/model $D/gambar $D/video $D/sumber; cp kk/model/$1-khas-*.glb $D/model/; cp lk/khas-$1.jpg $D/gambar/; [ -f kk/$1.mp4 ] && cp kk/$1.mp4 $D/video/khas-$1.mp4
node -e "const f=require('fs'),D='$D';const l=JSON.parse(f.readFileSync('kk/daftar-khas.json')).filter(a=>f.existsSync(D+'/model/'+a.id+'.glb'));f.writeFileSync(D+'/daftar-khas.json',JSON.stringify(l,null,1));"
cp src/khas/* $D/sumber/; cp src/k/kr.mjs src/umumfn.mjs src/lib.mjs $D/sumber/; sleep 6; for f in kk/model/$1-khas-*.glb; do cmp $f $D/model/$(basename $f) || echo BEDA $f; done; ls $D/model | wc -l; ls -la $D/video $D/gambar | tail -n +2

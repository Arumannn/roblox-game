#!/bin/bash
# look.sh biome frame... : lembar contoh
cd /home/user/work; b=$1; shift; TH=$b node sheet.mjs out/film-$b.json out/s "$@" && ffmpeg -v error -y -pattern_type glob -i 'out/s-*.png' -vf "scale=480:-1,tile=4x$(( ($#+3)/4 ))" -frames:v 1 out/sheet.png; rm out/s-*.png

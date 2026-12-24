#!/bin/bash
# seeds.sh biome adegan : coba 8 benih untuk satu adegan
cd /home/user/work; for s in 1 2 3 4 5 6 7 8; do (lune run film /tmp/game.rbxl $1 $2 $s | sed "s/^/$s: /") & done; wait

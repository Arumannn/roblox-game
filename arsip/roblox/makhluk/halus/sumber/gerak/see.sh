#!/bin/bash
# see.sh Jenis W H fov ty dist el azimuths [frames]
cd /home/user/work; lune run close /tmp/game.rbxl c- $1 && node grid.mjs out/c-$1.json out/$1.png ${@:2}

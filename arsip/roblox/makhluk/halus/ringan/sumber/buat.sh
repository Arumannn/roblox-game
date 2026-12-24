# buat.sh Jenis... : bangun beberapa makhluk, dua sekaligus
cd /home/user/halus; printf '%s\n' "$@" | xargs -P 2 -I{} sh -c 'python3 kit.py {} 2>&1 | grep "total\|Error\|PERI\|line" | tail -4'

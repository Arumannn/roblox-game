# lihat4.sh Jenis jarak tinggi-bidik [tinggi mata] [jarak dekat] : 6 sudut standar
cd /home/user/halus; k=$1;d=$2;y=$3;e=${4:-$3};c=${5:-$(python3 -c "print($2*.45)")}
node lihat.mjs $k out/$k.png 600 520 3 "[[-40,8,$d,$y],[-90,5,$d,$y],[-28,5,$c,$e],[155,16,$d,$y],[-40,8,$d,$y,30,{\"n\":1}],[-12,30,$d,$y]]" $6 $7

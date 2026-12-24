# Berat hutan contoh: halus dan halus tapi ringan

Kamera dan cahaya sama, siang. Dihitung di simulasi (three.js), belum di Roblox atau HP.

| | Halus | Ringan |
|---|---|---|
| Segitiga yang terlihat dari kamera utama | 1.898.712 | 172.153 |
| Segitiga seluruh adegan | 3.330.153 | 220.544 |
| Bagian yang terlihat (tiap salinan dihitung) | 8.558 | 831 |
| Pasangan mesh dan bahan yang berbeda (perkiraan draw call) | 55 | 55 |
| Bahan | 15 | 14 |
| Tekstur | 25 gambar 1024 | 18 gambar: 10 ukuran 512, 6 ukuran 256, 2 ukuran 1024 |
| Memori tekstur tanpa kompresi, dengan mipmap | sekitar 140 MB | sekitar 27 MB |

Angka memori itu hitungan piksel x 4 byte x 1,33. Roblox bisa memampatkannya, jadi pakai perbandingannya (kira-kira seperlima), bukan angkanya.
Perkiraan draw call memakai aturan Roblox: mesh sama + tampilan sama digambar sekali. Bayangan menambah lagi dan tidak dihitung.

| Model | Halus | Ringan | Mesh terbesar (ringan) |
|---|---|---|---|
| Pohon induk | 43.748 | 13.086 | 7.599 |
| Pohon raksasa latar | 17.388 | 5.353 | 2.260 |
| Jamur besar | 19.808 | 5.076 | 3.764 |
| Jamur ungu | 12.896 | 3.092 | 2.152 |
| Jamur kecil | 6.048 | 1.252 | 828 |
| Jamur mini | 4.696 | 784 | 420 |
| Batu rune | 11.007 | 2.068 | 1.299 |
| Lantai batu | 15.037 | 4.196 | 4.164 |
| Altar dan kristal | 16.266 | 3.967 | 1.596 |
| Bongkah batu | 2.998 | 720 | 420 |
| Bunga | 3.350 | 20 | 20 |
| Pakis | 180 | 144 | 144 |
| Rumput | 156 per rumpun kecil | 60 per petak 7x7 stud | 60 |

Pohon induk butuh 13 ribu, bukan 12 ribu: di bawah itu tepi batangnya mulai kelihatan bersudut.
Yang berubah: jalinan batang pohon induk lebih rata, tepi lumut lebih sederhana, bunga jadi gambar datar. Batas batang masih sedikit menekuk kalau dilihat sangat dekat.

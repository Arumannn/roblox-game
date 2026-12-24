# Belum selesai: ubah semua model ke gaya halus dan ringan

Disimpan 25 Des 2026, 02.20 WIB. Pekerjaan berhenti karena Arman minta stop dan mau menyimpan game ini. Semua berkas di sini masih setengah jalan dan belum pernah dicoba di Roblox.

## Sudah jadi
- `tekstur-netral/`: 16 bahan bersama (warna dan normal, 256 atau 512) dan 2 atlas tumbuhan 1024: `daun` (rumpun, pakis, bilah rumput, bunga) dan `daun2` (jarum, palem, kelp, kipas karang). Hampir putih, supaya warnanya datang dari cat model dan satu tekstur bisa dipakai semua biome. Semua dibuat dari rumus.
- `kode-baru/halus/tekstur-netral.py` dan `atlas-netral.py`: pembuat tekstur itu. `dasar_tekstur.py` berisi fungsi dasarnya.

## Setengah jadi
- `kode-baru/`: salinan kode model lama yang diubah supaya hasilnya halus. Intinya `halus/bentuk.mjs`, `lib.mjs`, `umumfn.mjs`, dan `k/kr.mjs`.
  - Bentuk bulat dan akar jadi mulus, batu membulat, atap licin bertekstur sirap, tajuk dan rumput jadi kartu daun.
  - Tiap bentuk punya kelas bahan (batu, bata, sirap, kayu, kulit, emas, kain, kristal, tudung, dedaun, daun, dan lainnya).
- Yang sudah dicoba hanya hutan: 84 bagian terbentuk tanpa galat dalam 16 detik. Hasilnya BELUM pernah dilihat sebagai gambar.
- Bagian terberat: lorong terowongan 15.636 segitiga, sungai 11.094, pohon induk 10.754, batang raksasa 7.646. Lorong dan sungai masih perlu dihemat.
- Biome langit, es, gurun, laut, dan benda umum belum dijalankan dengan kode ini.

## Belum dibuat
- Penulis `.glb` (`khas/bangun.mjs`, `build.mjs`) belum memisah model per kelas bahan dan belum menulis kartu daun.
- Panggung film (`khas/film.html`) belum memakai tekstur baru, tanah halus, dan air.
- Lumut di batu hutan dan salju di atap es: tempatnya sudah ada (`SET.lapis` di `lib.mjs`), isinya belum.
- Warna tema hutan masih warna gelap lama. Hutan yang Arman setujui lebih alami.
- Gambar, klip siang ke malam, dan tabel berat per biome.

## Cara melanjutkan
1. Buat folder kerja `/root/work`. Salin `kode-baru/` ke `sh/`, `kode-lama/` ke `src/`, `tekstur-netral/` ke `txn/`, lalu `package.json`, `package-lock.json`, dan `coba.mjs` ke folder itu. Jalankan `npm install`.
2. Untuk membuat ulang tekstur, salin juga `../tekstur/` ke `tx/` dan `../ringan/tekstur/` ke `txr/`. Beberapa skrip menulis alamat `/root/work` langsung.
3. Periksa bentuk dan beratnya: `node coba.mjs khas/hutan`.
4. Kerjakan bagian "Belum dibuat", lihat hasil hutan dulu, baru biome lain. Urutannya hutan, langit, es, gurun, laut. Isi khas dulu, lalu rumah, toko, dan benda kecil.
- Pohon induk, batu rune, jamur, altar, dan pohon raksasa versi ringan yang sudah disetujui ada di `../ringan/`. Pakai itu, jangan diganti hasil pengubah.

## Hasil tes di Poco X5 (25 Des, 02.06)
Memori 761 MB. Arman bilang warna dan teksturnya sudah muncul saat tes, dan tampilannya cocok.

| Keadaan | FPS | Terberat | CPU ms | GPU ms | Gambar | Segitiga |
|---|---|---|---|---|---|---|
| Penuh | 60 | 43 | 15,7 | 14,1 | 145 | 279 rb |
| Rumput setengah | 58 | 12 | 15,9 | 14,2 | 142 | 246 rb |
| Tanpa rumput | 57 | 7 | 15,1 | 14,4 | 142 | 214 rb |
| Tanpa bayangan | 60 | 45 | 15,3 | 15,0 | 151 | 279 rb |
| Pohon 30 | 56 | 27 | 16,3 | 17,5 | 155 | 342 rb |
| Paling ringan | 58 | 15 | 18,0 | 17,1 | 136 | 161 rb |

### Soal angka terberat yang rendah
- "Terberat" adalah rata-rata 1% bingkai paling lama, jadi hanya sekitar 3 bingkai dari 6 detik. Angka 7 berarti sekitar 3 bingkai yang masing-masing kira-kira 140 ms, bukan game yang terus tersendat.
- Pengukur sudah menunggu 3 detik setelah keadaan diganti. Jadi sendatan itu terjadi setelah jeda, atau penyebabnya lain.
- Sendatan muncul di babak yang mencabut rumput atau pohon dan di babak yang menambah pohon. Tidak muncul di "Tanpa bayangan", padahal babak itu memasang lagi semua rumput. Jadi penyebab pastinya BELUM diketahui.
- Usul untuk pengukur, belum dibuat: tunggu sampai 2 detik berturut-turut tanpa bingkai di atas 33 ms, catat jumlah dan waktu sendatan, lalu ulangi "Penuh" di akhir sebagai pembanding.

### Bacaan lain
- Jumlah segitiga dengan dan tanpa bayangan sama. Kemungkinan bayangannya memang tidak digambar di HP itu, karena Roblox mematikan bayangan di kualitas grafis rendah.
- Waktu GPU tetap tinggi walau pemandangannya hampir kosong (12,8 ms di 20 rb segitiga). Jangan dibaca sebagai sisa tenaga.
- Tes hanya sekitar satu menit, jadi pengaruh HP yang panas belum diketahui.

## Batas berat per pemandangan (patokan Claude, belum diuji)
- Dunia: paling banyak 150 ribu segitiga dan 100 gambar per pemandangan. Sisanya untuk makhluk, pemain lain, dan skill.
- Hutan tes sekarang sekitar 220 ribu segitiga menurut hitungan kasar, jadi rumput dan pohon jauhnya masih perlu dikurangi.

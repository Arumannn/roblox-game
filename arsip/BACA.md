# Arsip: peta isi

Semua hasil kerja yang belum masuk ke game: model, tekstur, pembuatnya, gambar, video, dan rancangan skill. Folder ini tidak ikut dikirim ke Roblox.

**Alamat di catatan lama:** beberapa catatan menulis `/mnt/project-files/aset/...`. Itu folder kerja tempat arsip ini berasal. Ganti `/mnt/project-files/` dengan `arsip/`.

## Mulai lihat dari sini

| Mau lihat | Buka |
|---|---|
| Suasana lima biome | `referensi/gaya-keren/satuan/` |
| 20 makhluk | `referensi/makhluk-keren/`, lima lembar berlabel |
| Tampilan yang disetujui, halus dan ringan | `aset/keren/halus/gambar/banding-halus-ringan.jpg` |
| Hutan dari siang sampai malam | `aset/keren/khas/video/khas-hutan-siang-malam.mp4` |
| Makhluk halus bergerak | `roblox/makhluk/halus/gerak-es-halus.mp4` |
| Semua skill dan combo | `desain/skill/RANCANGAN-SKILL.md` |
| Aturan gaya dan warna | `referensi/gaya-keren/PANDUAN-GAYA.md` |

## Isi lengkap

### `aset/`: model 3D

| Folder | Isi | Status |
|---|---|---|
| `aset/keren/halus/ringan/` | Hutan contoh halus dan ringan, tabel beratnya di `BERAT.md` | **Gaya yang dipakai.** Versi Roblox-nya sudah di `assets/hutan/` |
| `aset/keren/halus/` | Hutan halus yang belum diringankan, tekstur, dan pembuatnya | Bahan untuk versi ringan |
| `aset/keren/halus/belum-selesai/` | 16 bahan bersama, 2 lembar gambar tumbuhan, dan pengubah model lama ke gaya halus | **Setengah jadi.** Baca `BACA.md` di dalamnya |
| `aset/keren/model/`, `bagian/` | 353 model dan 134 bagian. Daftar di `DAFTAR-ASET.md`, gambar di `gambar/` | Gaya bersegi lama, harus dihaluskan |
| `aset/keren/khas/` | 16 model isi khas langit dan hutan, video, pembuatnya | Gaya bersegi lama, harus dihaluskan |
| `aset/keren/khas/ditahan-gaya-lama/` | 25 model isi khas es, gurun, dan laut | Gaya bersegi lama, ditahan sebelum dikirim ke Arman |
| `aset/keren/BATAS-ROBLOX.md` | Batas model dari dokumentasi Roblox | Dibaca 24 Desember 2026 |
| `aset/dasar/` | 327 model versi lucu | Tidak dipakai lagi, disimpan saja |

### `roblox/`: makhluk dan percobaan

| Folder | Isi |
|---|---|
| `roblox/makhluk/` | Klip gerak versi bersegi dan `catatan-perubahan.md` |
| `roblox/makhluk/kode/` | Kode gerak 20 makhluk, belum masuk ke game. Baca `BACA.md` di dalamnya |
| `roblox/makhluk/halus/ringan/` | Makhluk es halus dan ringan, sudah jadi |
| `roblox/makhluk/halus/belum-selesai/` | Makhluk hutan, langit, dan gurun halus. Klipnya belum selesai, laut belum dibuat. Baca `BACA.md` di dalamnya |
| `roblox/tunas-kecil/` | Percobaan gerak pertama |
| `roblox/hutan-tes/sumber/` | Pengubah hutan ke format Roblox |
| `roblox/gunung/` | Sketsa gunung |
| `roblox/studio-cloud/` | Percobaan menjalankan Studio di cloud. Berhenti di login, jangan diulang |

### `referensi/`: gambar acuan

| Folder | Isi |
|---|---|
| `referensi/gaya-keren/` | **Gaya yang dipilih:** lima biome, perbandingan dengan versi lucu, panduan gaya |
| `referensi/makhluk-keren/` | **Gaya yang dipilih:** 20 makhluk |
| `referensi/biome/`, `isi-biome/`, `makhluk-biome/` | Versi lucu yang pertama. Daftar isinya tetap berlaku, gayanya tidak |
| `referensi/dunia-fantasy/` | Karakter dari ide game sebelumnya, belum diputuskan dipakai |

### `desain/skill/`: elemen dan combo

- `RANCANGAN-SKILL.md`: penjelasan lengkap, enak dibaca.
- `combo-elemen.json`: data 28 skill dan 112 combo untuk dibaca kode.
- `sumber/`: pembuat datanya. Kalau data diubah, dokumennya diubah juga.

## Yang perlu diketahui

- Folder `sumber/` bisa dijalankan sendiri-sendiri, jadi beberapa berkas kecil memang ada di lebih dari satu tempat. `node_modules` tidak disimpan, jalankan `npm install`.
- Beberapa skrip menulis alamat folder kerja langsung, misalnya `/root/work` atau `/home/user/halus`. `BACA.md` di folder itu menjelaskan cara menyiapkannya.
- Tekstur dan model dibuat dari kode sendiri. Pustaka yang dipakai pembuatnya: three.js, meshoptimizer, dan alat umum lain.
- Yang sengaja tidak disimpan: tangkapan layar pribadi, dan patch atau cadangan git yang isinya sudah ada di repo ini. Catatan lama yang menyebut `makhluk.patch` maksudnya kode di `roblox/makhluk/kode/`.

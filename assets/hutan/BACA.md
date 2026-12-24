# Aset hutan ringan

Semua bentuk dan gambar dibuat sendiri dari kode, tanpa bahan dari luar.

- `hutan.glb`: 59 mesh unik (52.789 segitiga, terbesar 7.599) dan tiga kotak patokan untuk membaca skala serta arah hasil impor.
- `*.png`: 17 gambar. Warna dan normal untuk kulit kayu, lumut, batu, jamur, daun, rune, plus satu gambar kekasaran.
- `daftar.json`: yang diunggah. `id.json` dibuat otomatis oleh alur "Kirim ke Roblox" setelah unggahan pertama; berkas yang sama tidak diunggah lagi.
- `scripts/susun-aset.py` mengubah `id.json` jadi bahan untuk Rojo. Jalankan sebelum `rojo build`: `python3 scripts/susun-aset.py assets/hutan susunan`.
- Isi `src/shared/hutan` (Isi, Letak, Tanah) dibuat oleh `ekspor-roblox.mjs`, jangan diedit tangan.

Tes di luar Roblox, perlu Lune: `lune run tests/hutan` dan `lune run tests/hutan-layar`. Rupa dan kelancaran hanya bisa dites di Roblox.

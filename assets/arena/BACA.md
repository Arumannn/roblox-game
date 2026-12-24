# Aset arena fighting

Semua bentuk dan gambar dibuat sendiri dari kode, tanpa bahan dari luar.

- `arena-<nama>.glb`: mesh unik satu arena, plus tiga kotak patokan untuk membaca skala dan arah hasil impor.
- `*.png`: tekstur netral yang dipakai bersama semua arena; warnanya dari warna titik mesh. `kasar.png` dan `licin.png` untuk kekasaran.
- `daftar.json`: yang diunggah. `id.json` dibuat otomatis oleh alur "Kirim ke Roblox".
- `python3 scripts/susun-arena.py assets/arena susunan` dijalankan setelah `susun-aset.py`, sebelum `rojo build`.
- `src/shared/arena/<nama>` (Isi, Letak, Tanda) dibuat oleh `ekspor-arena.mjs`, jangan diedit tangan.
- Cara pakai ada di atas `src/shared/arena/init.luau`. Tes: `lune run tests/arena`.

# Aset skill

Semua bentuk, gambar, dan suara dibuat sendiri dari kode, tanpa bahan dari luar.

- `skill.glb`: 16 bentuk (11.552 segitiga): lidah api, bola, tebasan, corong tornado, kristal, tombak, boneka, dan lainnya, plus tiga kotak patokan seperti di hutan.
- `t_*.png`: 12 gambar permukaan yang dipasang di bentuknya, tepinya halus dan bisa menyala. `putih.png` dan `licin.png` mengatur nyala dan kilapnya.
- `buku_*.png`: api, ledakan, dan asap, masing-masing 16 gambar bergerak.
- `ikon_*.png`: lambang tombol HP. Sisanya gambar percikan.
- `*.ogg`: 9 suara buatan `sumber/suara.py` (gelombang dan desis yang dihitung sendiri).
- `daftar.json`: yang diunggah. `id.json` dibuat otomatis oleh alur "Kirim ke Roblox".
- Suara boleh gagal: Roblox membatasi 10 unggahan suara per bulan untuk akun yang belum verifikasi identitas. Game tetap jalan, hanya diam.

Membuat ulang: `python3 assets/skill/sumber/mesh.py .`, lalu `gambar.py`, `buku.py`, `tekstur.py` (sekitar 2 menit), dan `suara.py` (perlu numpy, Pillow, dan ffmpeg). `mesh.py` juga menulis `src/shared/skill/Isi.luau`.
Tes: `lune run tests/skill`.

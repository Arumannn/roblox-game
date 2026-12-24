# Aset skill

Semua bentuk, gambar, dan suara dibuat sendiri dari kode, tanpa bahan dari luar.

- `skill.glb`: 18 bentuk (10.858 segitiga): lidah api, bola, sabit, corong tornado, kristal, tombak, boneka, dan lainnya, plus tiga kotak patokan seperti di hutan.
- `*.png`: 6 gambar kecil untuk percikan dan ikon tombol.
- `*.ogg`: 9 suara buatan `sumber/suara.py` (gelombang dan desis yang dihitung sendiri).
- `daftar.json`: yang diunggah. `id.json` dibuat otomatis oleh alur "Kirim ke Roblox".
- Suara boleh gagal: Roblox membatasi 10 unggahan suara per bulan untuk akun yang belum verifikasi identitas. Game tetap jalan, hanya diam.

Membuat ulang: `python3 assets/skill/sumber/mesh.py .`, `gambar.py`, dan `suara.py` (perlu numpy, Pillow, dan ffmpeg). `mesh.py` juga menulis `src/shared/skill/Isi.luau`.
Tes: `lune run tests/skill`.

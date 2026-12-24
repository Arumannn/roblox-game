# Kode gerak 20 makhluk

**Belum pernah dijalankan di Roblox, jadi belum masuk ke game.** Sudah digabung dengan hutan tes (dasar: commit `ffa7d48`) dan diuji di luar Roblox: 96 dari 97 pemeriksaan lulus. Yang gagal: satu biji dandelion masuk ke bunganya 0,093 stud.

Cara memasangnya, setelah Arman setuju. Dari folder utama repo:

1. Salin `src/` dan `tests/` di folder ini ke `src/` dan `tests/` di folder utama.
2. Tambahkan tiga baris `Makhluk` di `default.project.json` seperti contoh di folder ini. Kalau berkas di folder utama sudah berubah, tambahkan barisnya saja, jangan timpa.
3. Susun dan uji: `python3 scripts/susun-aset.py assets/hutan susunan && rojo build -o game.rbxl && lune run tests/run game.rbxl`.

Tempat ujinya masih di sekitar spawn lama, sedangkan spawn sekarang ada di hutan tes.

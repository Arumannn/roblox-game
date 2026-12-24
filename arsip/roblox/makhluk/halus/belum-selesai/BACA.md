# Makhluk halus dan ringan: disimpan 25 Des 2026, 02:25 WIB

Arman minta berhenti dan menyimpan game ini. Tidak ada yang dikirim ke GitHub, diunggah, atau di-publish. Lanjut hanya kalau Arman yang minta.

## Sudah selesai
- **Kode gerak 20 makhluk:** `../../makhluk.patch`, dari main 7e5088b (commit lokal 1c54381). Belum pernah dijalankan di Roblox.
- **Es:** beruang kutub, mamut, penguin dan anaknya, bunga es. Klipnya `../gerak-es-halus.mp4`, sudah dikirim ke Arman.

## Setengah jadi

| Dunia | Model | Latar klip | Klip |
|---|---|---|---|
| Hutan: burung hantu, katak jamur, ngengat, tunas kecil | jadi | jadi | 267 dari 648 gambar, `klip/hutan-sebagian.mp4` (11 detik, tanpa tulisan nama) |
| Langit: burung layang, dandelion, kelinci bersayap, naga awan | jadi | jadi | belum digambar, hanya contoh di `gambar/langit-coba-*` |
| Gurun: kadal pasir, rubah telinga besar, kumbang emas, kaktus kecil | jadi | ditulis, belum pernah dilihat | belum |
| Laut: anemon, gurita, ikan lentera, pari manta | belum dibuat | belum | belum |

Yang laut baru punya versi lama yang bersegi (di dalam patch).

## Berat model (segitiga dekat / jauh, ukuran gambar, tulang)

| Makhluk | Dekat | Jauh | Gambar | Tulang |
|---|---|---|---|---|
| Burung hantu | 5.986 | 1.397 | 1024 | 21 |
| Katak jamur | 6.092 | 1.569 | 1024 | 18 |
| Ngengat raksasa | 4.944 | 1.380 | 1024 | 11 |
| Tunas kecil | 3.736 | 1.154 | 512 | 38 |
| Burung layang | 4.492 | 1.180 | 1024 | 33 |
| Dandelion raksasa | 5.820 | 1.260 | 512 | 12 |
| Kelinci bersayap | 6.086 | 1.452 | 1024 | 33 |
| Naga awan | 6.730 | 1.466 | 1024 | 36 |
| Rubah telinga besar | 4.934 | 1.074 | 1024 | 20 |
| Kadal pasir | 6.530 | 1.597 | 1024 | 21 |
| Kaktus kecil | 5.196 | 1.159 | 1024 | 8 |
| Kumbang emas | 5.120 | 1.364 | 1024 | 29 |

## Isi folder
- `halus/c/`: satu file pembuat untuk tiap makhluk. `halus/kit.py` alat bersama, `halus/shared.py` gambar bersama.
- `halus/out/m/`: model jadi (`.json`) dan tiga gambarnya (warna, permukaan, kasar serta nyala). `halus/out/rest/`: pose diam.
- `halus/alam_*.js`: latar klip. `halus/panggung.html`, `klip.sh`, `frame.mjs`: pembuat klip.
- `work/`: perekam gerak dari kode game (`film3.luau`) dan adegannya (`film/*3.luau`; `laut3` belum ada, contoh lamanya `film/laut.luau`).
- `gambar/`: gambar tiap model dari enam sudut.

File `build*.py`, `film.py`, `film.html`, `view.html`, `mesh.py`, `half.npz` itu dari contoh beruang yang pertama, tidak dipakai lagi.

## Cara lanjut
1. Salin `halus/` ke `/home/user/halus` dan `work/` ke `/home/user/work`. Alamatnya tertulis di dalam skrip.
2. Taruh repo di `/home/user/roblox-game` dan pasang patch. Buat tempatnya: `rojo build -o /tmp/game.rbxl`.
3. Alat: lune 0.11.2, rojo, Blender untuk Python (bpy 5.3.1), numpy, scipy, scikit-image, Pillow, ffmpeg, lalu `npm install` di `work/`. `frame.mjs` memakai Chromium yang sudah diekstrak di `/tmp/chromium`.
4. Salin `aset/keren/halus/ringan/model` dan `tekstur` ke `halus/pinjam/`. Itu isi hutan untuk latar klip.
5. Rekam ulang gerak dari dalam `work/`: `lune run film3 /tmp/game.rbxl hutan3` (juga `langit3`, `gurun3`). Jangan disambung ke `head`, filenya jadi terpotong.
6. Buat klip: `AA=2 ./klip.sh hutan3 hutan hutan-halus 960 540`. Pelan, sekitar 1,4 detik per gambar. `antre.sh` menjalankan hutan lalu langit.
7. Gurun: lihat dulu latarnya. Kelopak kaktus yang diterangkan juga belum dilihat ulang.
8. Laut: buat empat modelnya di `halus/c/`, lalu `alam_laut.js` dan `film/laut3.luau`. Gambar acuannya `referensi/makhluk-keren/satuan/5-laut-*.jpg`.

## Yang perlu diketahui
- **Main sudah maju** (hutan ringan, ffa7d48). Patch hanya bentrok di `default.project.json`: simpan kedua baris, `Hutan` dan `Makhluk`, di tiga tempat.
- **Tes di simulasi:** server, es, hutan, dan langit lulus. Gurun lulus sebelum langkah rubah dan kadal diubah, belum diulang sesudahnya. Laut belum diulang sejak perubahan cara melangkah.
- **Model halus belum tersambung ke kode game** dan belum dicoba di Roblox atau HP. Masih perlu dijadikan `.glb`, diunggah (kunci API butuh izin aset), lalu dipasang ke tulang yang sama.

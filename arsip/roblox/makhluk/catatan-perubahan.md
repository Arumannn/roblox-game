# Catatan perubahan: makhluk hidup (untuk memory.md)

Belum dikirim ke GitHub. Menunggu izin Arman. Patch: `makhluk.patch` di folder ini, dari main 7e5088b.

## 24 Des 2026: tunas kecil dan kumbang emas
- **Apa:** dua makhluk pertama yang bergerak lewat kode, tanpa unggah model.
- **Kenapa:** menguji apakah semua makhluk bisa digerakkan dari kode.
- **File:** `src/server/makhluk/`, `src/client/makhluk/`, `src/shared/makhluk/`, `tests/`, `default.project.json`.
- **Perbaikan:** daun, kaki, dan sayap yang nusuk dirapikan; ada tes khusus untuk bagian yang saling tembus.

## 25 Des 2026: 18 makhluk lainnya, lima dunia
- **Apa:** hutan (burung hantu, katak jamur, ngengat raksasa), langit (burung layang, dandelion, kelinci bersayap, naga awan), es (beruang kutub, bunga es, mamut, penguin dan anaknya), gurun (kadal pasir, kaktus kecil, rubah telinga besar), laut (anemon, gurita, ikan lentera, pari manta).
- **Kelakuan:** pemalu, penasaran, cuek atau berkawanan, dan menurut waktu. Tidak ada yang menyerang.
- **Tempat uji:** lima lingkaran di sekeliling spawn (`Habitat.luau`). Gunung tidak diubah.
- **Ringan di HP:** paling banyak 12 tubuh terdekat yang dibuat, yang jauh tidak digambar.
- **Tambah makhluk baru:** satu file sifat di server, satu file tubuh di client, satu baris di `Daftar.luau`, satu rumah di `Habitat.luau`, satu daftar pose di `tests/pose.luau`.

## 25 Des 2026: siang dan malam
- **Apa:** bagian yang menyala jadi warna biasa saat siang, menyala pelan saat senja, penuh saat malam (`Cahaya.luau`).
- **Kenapa:** masukan Arman, neon tidak boleh menyala di siang hari.
- **Perlu:** jam game (`Lighting.ClockTime`) yang berjalan. Sekarang masih tetap jam 14, jadi selalu siang dan kaktus kecil tidak akan berjalan. Jam itu harus berjalan di server juga, bukan hanya di perangkat pemain, karena server yang memutuskan kaktus boleh berjalan.

## Sudah dan belum diuji
- **Sudah, di simulasi:** tidak saling tabrak, tidak menembus pohon atau batu, tidak ada bagian yang nusuk, gerak tidak meloncat, siang tidak menyala.
- **Belum:** dijalankan di Roblox, kelancaran di HP, tampilan cahaya Roblox yang sebenarnya.

## Selanjutnya
1. Arman mengizinkan kirim ke main, lalu Arman menekan Run di "Kirim ke Roblox".
2. Coba di laptop dan HP: lihat kelancaran di dekat tiap lingkaran.
3. Buat jam siang malam di game.
4. Pindahkan makhluk ke dunia yang sebenarnya setelah petanya ada.

## Makhluk versi halus (contoh, belum masuk kode game)

- Arman, 25 Des 00:50 dan 00:51 WIB: monster, hewan, dan aset jangan low poly. 00:52: mau lihat bandingannya dulu.
- Contoh pertama beruang kutub: satu badan menyambung, bulu dari gambar permukaan dan helai bulu, 14 tulang. 19.734 segitiga dalam tiga bagian (badan 9.238, bulu 7.408, mata, cakar, dan kristal 3.088). Batas Roblox 20.000 segitiga per bagian dan 4 tulang per titik.
- Tulangnya digerakkan kode gerak yang sama. Tiga pose diperiksa: tidak ada permukaan yang terbalik di sendi.
- Bedanya dengan versi sekarang: model ini harus diunggah ke Roblox dulu, jadi kunci API perlu izin aset, atau diimpor lewat Studio. Belum dicoba di Roblox.
- Gambar dan sumbernya di `/mnt/project-files/roblox/makhluk/halus/`.
- Wajahnya dibuat lebih gagah: moncong lebih panjang, mata lebih kecil di bawah alis, garis mulut tidak lagi tersenyum, dan telinga tanpa helai bulu yang robek.
- Tulangnya sekarang satu acuan (pose diam) untuk badan, bulu, dan kristal, jadi kode gerak yang sama menggerakkan versi bersegi dan versi halus.

## Gerak beruang (sudah masuk kode game, belum di-push)

- `src/client/makhluk/Gerak.luau`: cara melangkah baru `Gerak.feet`. Telapak menempel di satu titik tanah selama menapak, juga saat badan berbelok atau berhenti. Sebelumnya telapak ikut berputar dengan badan.
- `src/client/makhluk/init.client.luau`: makhluk boleh punya batas kecepatan belok (`turnMost`).
- `src/client/makhluk/BeruangKutub.luau`: memakai cara melangkah baru, belok lebih pelan, dan tidak mengibaskan bulu saat sedang berbelok.
- `src/server/makhluk/Darat.luau` dan `BeruangKutub.luau`: makhluk berat bisa berputar dulu di tempat sebelum berjalan (`belok`), dan lebih suka maju daripada berbalik arah.
- Mamut, rubah, kadal, penguin, tunas kecil, kaktus, dan kumbang emas juga sudah memakai cara melangkah itu (`Gerak.plant` dan `Gerak.feet`). Telapak bergeser paling banyak 1,5% di es, 0,4% untuk tunas, 2,8% untuk kadal, dan 4,7% untuk rubah.
- Langkah rubah dan kadal dipendekkan, sayap kelinci saat dilipat lebih rapat, dan jarak lewat di dekat burung hantu yang bertengger dilebarkan.
- Yang dulu bersentuhan sudah dibetulkan: dua penguin, tunas dengan burung hantu, dan lompatan katak yang terlalu jauh. Tes server, es, dan hutan lulus semua di simulasi.

## Versi halus dan ringan (belum masuk kode game, belum di-push)

- Cara meringankan: detail bulu dan kulit di gambar permukaan, segitiga lebih sedikit, helai bulu lebih besar dan sedikit, separuh badan memakai gambar yang sama dengan separuh lainnya, dan satu gambar bersama untuk bulu, mata, cakar, serta kristal semua makhluk.
- Tiap makhluk punya versi jauh yang dibuat dari badan yang sama.

| Makhluk | Segitiga dekat | Segitiga jauh | Gambar | Tulang |
|---|---|---|---|---|
| Beruang kutub | 8.526 | 1.454 | 1024 | 14 |
| Mamut | 7.608 | 1.568 | 1024 | 23 |
| Penguin | 2.642 | 658 | 512 | 8 |
| Anak penguin | 2.128 | 490 | 256 | 8 |
| Bunga es | 2.396 | 754 | 512 | 21 |

- Tiap ukuran gambar di atas berarti tiga gambar: warna, permukaan, dan kasar serta nyala.
- Belum dicoba di Roblox atau di HP.

## 25 Des 2026, 02:15 WIB: berhenti dan disimpan

- Arman: "Stop dulu", lalu "Simpan game ini".
- Model halus dan ringan untuk hutan, langit, dan gurun (12 makhluk) sudah jadi. Klipnya belum. Laut (4 makhluk) belum dibuat versi halusnya.
- Semua kerjaan itu, berat modelnya, dan cara melanjutkan ada di `halus/belum-selesai/BACA.md`.
- `makhluk.patch` sudah berisi kode terbaru. Main sudah maju karena tes hutan, jadi `default.project.json` perlu digabung dengan tangan: simpan `Hutan` dan `Makhluk`.
- Tes gurun dan laut perlu diulang sebelum kode ini dikirim.

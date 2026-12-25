# Catatan kerja

Ingatan proyek: apa yang sudah berubah, kenapa, dan apa langkah berikutnya. Penjelasan game ada di [README.md](README.md), peta berkas ada di [arsip/BACA.md](arsip/BACA.md).

**Arah sekarang, 25 Desember 2026, 02.54 WIB:** game bertarung dulu dengan beberapa arena, 1 lawan 1 dan 2 lawan 2. Bukan RPG dulu.

**Status: dikerjakan lagi sejak 25 Desember 2026, 02.34 WIB.** Arman sempat menghentikannya pukul 02.15, lalu: "mulai lanjutkan aja semuanya tuntaskan aset asetnya skill skillnya animasi skill sampai ada boneka dummy". Tempatnya tetap repo ini ("lanjutin aja dari repo tadi").

## Lanjut dari sini

1. **Tes semua skill di HP Arman.** Isi `main`: 150 skill, 194 combo, mantra gambar, tiga arena, boneka latihan, dan duel bot. Belum pernah jalan di Roblox. Urutan tesnya: label versi, gambar dan suara muncul, FPS saat diam, satu skill tiap elemen, satu combo, ganti simbol di Menu > Pilih simbol, mantra Bintang (Naga Api dan Topan mengangkat tokoh), lalu duel bot sambil melihat FPS.
2. **Unggah dan lihat tiga arena di HP.** Yang harus dilihat: gambar arena muncul, FPS di tiap arena, rasa licin dan pasir, dan kilau batas.
3. **Pemain lawan pemain.** Duel bot 1 lawan 1 dan 2 lawan 2 sudah jalan di simulasi; tinggal mencari lawan dan mengisi tempat bot dengan pemain.
4. **Belum ada kodenya:** pembukaan skill bertahap, dan menyimpan enam simbol pilihan antar permainan.

Di bawah ini ditunda sampai game bertarungnya jadi:

5. **Aset dunia, mulai dari hutan.** Buka `arsip/aset/keren/halus/belum-selesai/BACA.md`. Lihat dulu hasil pengubah hutan sebagai gambar, karena belum pernah dilihat. Setelah cocok, urutannya langit, es, gurun, laut. Isi khas dulu, baru rumah, toko, dan benda kecil.
6. **Makhluk halus.** Buka `arsip/roblox/makhluk/halus/belum-selesai/BACA.md`. Selesaikan klip hutan, langit, dan gurun, lalu buat empat makhluk laut.
7. **Coba makhluk di Roblox.** Pasang kode di `arsip/roblox/makhluk/kode/` setelah Arman setuju. Pindahkan dulu tempat ujinya: spawn sekarang ada di hutan tes, sedangkan makhluknya masih di sekitar spawn lama.
8. **Buat jam siang dan malam.** Jam game masih diam di pukul 14.00, jadi di game selalu siang: tidak ada yang menyala dan kaktus tidak akan berjalan. Jamnya harus berjalan di server juga.
9. **Dunia.** Sistem petak dan satu biome dulu, baru empat lainnya.
10. **Monster.**

## Menunggu Arman

- Angka skill (luka, isi ulang, jeda 1,2 detik) semuanya angka awal yang belum pernah dirasakan di HP.
- Kode gerak makhluk: boleh masuk ke `main`?
- Isi bertanda **[USULAN]** di README, terutama sarang monster, penjaga biome, dan waktu yang berjalan.
- Nama game.
- Dua contoh video yang pernah ditawarkan dan belum dijawab: terbang dan black hole, serta tiga combo buatan Arman.

## Kelompok pembuatan skill (25 Desember 2026)

Arman: "Lanjutkan ke semua skillnya" (11.03) dan "Bereskan skill dan semua kombinasinya ya" (11.13). Enam kelompok, berurutan, tiap kelompok satu laporan dan satu klip. Hitungan yang jadi selalu di [SKILL.md](SKILL.md).

| Kelompok | Isi | Keadaan |
|---|---|---|
| 1 | 6 simbol di api, angin, es | Di `main` sejak 25 Des 11.09, menunggu Arman menekan Run |
| 2 | 6 simbol di listrik dan tanah, semua combo arena, semua racikan dua elemen, Meteor | Di `main` sejak 25 Des 16.01, menunggu Arman menekan Run |
| 3 | Bab 2: 30 skill, 6 simbol bertumpuk, racikan bantu, racikan tiga elemen sisanya | Di `main` sejak 25 Des 16.01, menunggu Arman menekan Run |
| 4 | Bab 3: 30 skill | Di `main` sejak 25 Des 16.01, menunggu Arman menekan Run |
| 5 | Bab 4: 30 skill | Di `main` sejak 25 Des 16.01, menunggu Arman menekan Run |
| 6 | Bab 5 dengan mantra Bintang dan racikan 4 dan 5 elemen | Di `main` sejak 25 Des 16.01, menunggu Arman menekan Run |

Kelompok 2:

- Berubah: 12 skill listrik dan tanah, 14 pasangan combo arena baru, 28 racikan dua elemen baru, Meteor. Tiap jurus punya gambar sendiri di `efek/KhasListrik` dan `efek/KhasTanah`.
- Berubah: Slash Serpihan dikuatkan jadi ombak kristal, karena sebelumnya kelihatan lemah.
- Berubah: sifat jurus (meloncat, menarik, mengurung, menelan peluru, dan lainnya) dinyalakan satu angka di `Data` atau `Racik`, kodenya di `server/skill/Sifat`. Skill baru tinggal memakainya.
- Berubah: bot menilai skill dari angkanya, jadi skill baru langsung dipakainya.
- Berubah: SKILL.md dibuat dari kode, menggantikan tabel panjang di README.
- Tes: simulasi saja, belum pernah jalan di Roblox.

Kelompok 3:

- Berubah: 30 skill dari enam simbol bertumpuk, 10 racikan tongkat, 8 jurus tiga elemen (tiap jurus lima sifat). Angkanya di `shared/skill/Kitab`, sifatnya di `server/skill/Ilmu`, gambarnya di `efek/KhasBab2` dan `efek/KhasTongkat`.
- Berubah: pengenal gambar (`Goresan`) ditulis ulang. Sekarang mengenali 11 goresan dasar dan tumpukannya, dan hanya mencari yang berguna untuk simbol yang dibawa.
- Berubah: pemain dan bot membawa enam simbol. Layarnya `client/skill/Bekal`, server memeriksanya di `Periksa.bekal`.
- Berubah: Cakar Kilat dan Pagar Petir dibesarkan karena sulit dibaca dari kamera pemain. Tanda di badan lawan juga dibesarkan.
- Berubah: racikan yang menembus tembok (Jarum Kilat, Bor Gletser) melewati tembok lawan, tidak bergabung dengannya.
- Berubah: potongan dan pemancar yang 20 detik tidak dipakai dibuang, supaya memori HP tidak terus naik.
- Tes: `tests/skill-bab2` 63, `tests/goresan` 31, `tests/skill` 58, dan yang lain, semuanya lulus di simulasi. Belum pernah jalan di Roblox.

Kelompok 4:

- Berubah: 30 skill Bab 3. Angkanya di `shared/skill/Kitab`, sifatnya di `server/skill/Bab3`, gambarnya di `efek/KhasBab3` dan `efek/KhasBab3b`.
- Berubah: skill dua babak. Server memberi izin sementara (`beriGratis`), tombolnya jadi "Lagi".
- Berubah: semua skill angin dipertegas karena hampir tidak terlihat di lantai terang siang hari. Penyebabnya gambar anginnya terlalu bening. Ada gambar baru `t_angin.png`, jadi satu aset lagi akan diunggah.
- Tes: `tests/skill-bab3` 49 dan semua tes lama lulus di simulasi. Belum pernah jalan di Roblox.
- Selanjutnya: Bab 4, lalu Bab 5 dengan mantra Bintang dan racikan 4 dan 5 elemen. Mengirim ke main menunggu izin Arman.

Kelompok 5:

- Berubah: 30 skill Bab 4. Angkanya di `shared/skill/Kitab`, sifatnya di `server/skill/Bab4`, gambarnya di `efek/KhasBab4` dan `efek/KhasBab4b`.
- Berubah: bentuk skill baru "penjaga", yang digerakkan server dan arahnya dikirim ke HP beberapa kali per detik. Golem memakai `tugu` yang boleh berjalan.
- Berubah: tujuh bentuk makhluk baru di `skill.glb` (serigala dan kakinya, elang dan sayapnya, golem dan lengannya, kesatria), sekitar 15 ribu segitiga. Semuanya halus, dibuat di `assets/skill/sumber/mesh.py`.
- Tes: `tests/skill-bab4` 57 dan semua tes lama lulus di simulasi. Belum pernah jalan di Roblox.
- Selanjutnya: Bab 5 dengan mantra Bintang dan racikan 4 dan 5 elemen, lalu pemain lawan pemain.

Kelompok 6 (terakhir, 150 skill, 64 combo arena, 130 racikan; namanya dicocokkan satu per satu dengan `mantra-elemen.json`, tidak ada yang beda):

- Berubah: 30 skill Bab 5. Sifatnya di `server/skill/Bab5`, gambarnya di `efek/KhasBab5`, `efek/KhasBab5b`, dan `efek/KhasBesar`.
- Berubah: Gema sekarang bisa dipakai. Bintang selalu dibawa sebagai simbol ketujuh. Racikan menunggu sampai lima elemen.
- Berubah: jurus yang keluar dari dalam kubah sendiri tidak lagi ditelan kubah itu. Pancaran ke segala arah tidak bergabung dengan obor arena.
- Berubah: bot dengan Gema cukup kadang memakai Bintang atau campuran 4 elemen.
- Berubah: Golem diberi lengan lebar dan kepala yang jelas, Serigala Bara diperbesar dan larinya lebih lama terlihat.
- Berat: empat jurus terbesar bersamaan memuncak di 220 ribu segitiga (`tests/skill-ramai`). Ditambah arena 125 ribu jadi sekitar 345 ribu, di atas hutan tes yang jalan 60 FPS di Poco X5 (279 ribu). Empat combo biasa plus arena sekitar 186 ribu. Lapisan bening yang bertumpuk tidak bisa diukur di sini.
- Aset: Run pertama mengunggah 87 berkas (4 model, 72 gambar, 11 suara). Dibanding kelompok 1 ada 14 berkas baru dan `skill.glb` berubah. Panduan Open Cloud Roblox menulis batas suara 10 per bulan untuk akun yang belum verifikasi ID dan 100 kalau sudah; halaman audionya menulis 100 dan 2.000. Kalau suara ke-11 ditolak, pengirimnya hanya memberi peringatan dan suara itu diam.
- Tes: `tests/skill-bab5` 65, `tests/goresan` 32, dan semua tes lama lulus di simulasi. Belum pernah jalan di Roblox.
- Harus dilihat di Roblox: tokoh yang menunggang naga atau topan setinggi 11 stud, penjaga dan jurus Bintang di HP, FPS saat ramai.
- Arman 25 Des 15.59: "Kirim ke main". Dikirim sekaligus dengan kelompok 2 sampai 5. Aset baru terunggah saat ia menekan Run.
- Selanjutnya: tes di HP. Pemain lawan pemain menunggu hasil tes itu.

## Arena fighting (25 Desember 2026)

- Berubah: arah game jadi fighting dulu, 1 lawan 1 dan 2 lawan 2 (Arman, 02.54). Tiga arena jadi: hutan, es, gurun.
- Berubah: arena diperluas dari radius 46 jadi 80 stud (Arman, 03.18), sekitar 10 detik jalan dari ujung ke ujung. Tiap arena punya dua panggung dengan landaian, dua undakan yang bisa dilompati, dan 8 tempat berlindung, semuanya setangkup untuk kedua tim. Lebarnya satu angka, `RADIUS` di `susun-arena.mjs`; ubah lalu bangun dan ekspor ulang.
- Berubah: batas arena tertutup rapat, lantai sampai atap di 60 stud (Arman, 03.19). Dindingnya berkilau tipis hanya di dekat pemain.
- Hutan: lantai batu berlumut, pohon induk dan gerbang di tepi. Es: danau beku licin di tengah, kastil, naga tidur, aurora saat malam. Gurun: lambang matahari, dua bidang pasir, piramida, kuil terkubur, ngarai.
- Berkas: `assets/arena/`, `src/shared/arena/`, `scripts/susun-arena.py`, `tests/arena.luau`, dan sambungan di `default.project.json` serta alur "Kirim ke Roblox".
- Kode lain cukup memakai `src/shared/arena/init.luau`: `muat`, `gambar`, `fisik`, `titikMulai`, `bidang`, `didalam`, `titikAman`, `kilauBatas`, `aturJam`, `gerakkan`.
- Berat dari mata pemain, rata-rata dan terberat: hutan 104 dan 125 ribu segitiga, es 55 dan 77 ribu, gurun 55 dan 74 ribu. Belum dites di Roblox atau HP.
- Lanjut: sambungkan ke sistem pertandingan (termasuk mengembalikan pemain yang keluar, di server), lalu unggah dan tes di HP setelah Arman setuju.

## Keadaan sekarang

| Bagian | Keadaan | Sudah dites di Roblox? |
|---|---|---|
| Alur kirim ke Roblox | Jalan, ditekan sendiri oleh Arman | Ya |
| Gunung | Di `main` | Ya |
| Hutan halus dan ringan | Di `main`, sudah di Roblox | Ya, Poco X5, rata-rata 56 sampai 60 FPS |
| Kode gerak 20 makhluk | Di `arsip/roblox/makhluk/kode/`, belum masuk ke game | Belum |
| Makhluk es halus | Model dan klip jadi, belum disambung ke kode | Belum |
| Makhluk hutan, langit, gurun halus | Model jadi, klip belum | Belum |
| Makhluk laut halus | Belum dibuat | Belum |
| Bahan dan tekstur bersama | 16 bahan dan 2 lembar gambar tumbuhan jadi | Belum |
| Pengubah model ke gaya halus | Setengah jadi, baru dicoba di hutan | Belum |
| 353 model dasar, 41 isi khas | Jadi dalam gaya bersegi lama, harus dihaluskan | Belum |
| 18 skill api, angin, es, combonya, dan arena boneka | Kode, aset, dan video simulasi jadi | Belum |
| Duel lawan bot, 1 lawan 1 dan 2 lawan 2 | Kode dan video simulasi jadi | Belum |
| Skill di arena hutan, es, gurun | Kode, model, dan gambar simulasi jadi | Belum |
| Mantra digambar dengan jari | Kode dan video simulasi jadi | Belum |
| Skill listrik dan tanah | Kode, aset, dan video simulasi jadi, belum di `main` | Belum |
| 24 simbol lain, mantra Bintang, racikan 4 dan 5 elemen | Dikerjakan per kelompok | Belum |
| Dunia tanpa ujung, monster, PvP, alat, simpan data | Belum dimulai | Belum |

### Hasil tes terakhir

Dijalankan ulang 25 Desember 2026 di komputer cloud, **di luar Roblox**, dengan Rojo 7.8.1 dan Lune 0.11.2.

| Tes | Hasil |
|---|---|
| `tests/skill` | 59 lulus |
| `tests/skill-aturan` | 34 lulus: Gema, segel, batas 3 benda, sifat 6 skill baru dan racikan |
| `tests/skill-arena` | 30 lulus |
| `tests/skill-laga` | 32 lulus: duel, bot, 2 lawan 2 |
| `tests/goresan` | 26 lulus. Jempolnya buatan komputer, bukan tangan orang. Simbol goyang dikenali 99,7 sampai 100%, yang digambar asal 94 sampai 98%. Coretan acak masih jadi mantra 29%, siku L terbaca Lembah atau Puncak 78% |
| `tests/arena` | 43 lulus |
| Susun file game, dengan dan tanpa kode makhluk | Dua-duanya jadi. Bentrokan di `default.project.json` sudah dibereskan |
| `tests/hutan-layar` | Lulus |
| `tests/hutan` | Berhenti di satu pemeriksaan, karena tesnya ditulis sebelum aset punya nomor. Kalau `id.json` disingkirkan dulu, 24 dari 24 lulus. Yang perlu diperbarui tesnya, bukan hutannya |
| `tests/run`, dengan kode makhluk | 96 dari 97 lulus, termasuk gurun dan laut yang sebelumnya belum diulang |

Satu yang gagal: pada dandelion raksasa versi bersegi, satu biji masuk ke bunganya 0,093 stud saat biji terlepas (batasnya 0,035). Ini belum diperbaiki.

## Putusan Arman

Kata-katanya ditulis seperti di chat. Jam dalam WIB.

| Kapan | Kata Arman | Artinya untuk game |
|---|---|---|
| 24 Des 00.26 | "kelola github commit perubahan aset code dsb itu duet sesi laptop urusnnya cuman untuk pengujian" | Semua kerja di Duet, laptop hanya untuk tes |
| 24 Des 01.22 | "unlimited mirip kek minecraft" | Dunia terasa tanpa ujung, lima biome dulu |
| 24 Des 02.25 | "Penghuni dunia" | 20 makhluk hidup sendiri, tidak menyerang |
| 24 Des 10.26 | "Rework jadi keren indah" | Gaya pindah dari lucu ke keren indah |
| 24 Des 23.29 | "ga semua nya rumah toko aja dong, beda beda per biome sesuai dengan biomenya masing masing" | Isi khas tiap biome |
| 24 Des 23.51 | "aset nya benerin aja jangan terlalu berantakan kek tunas itu ada yang nusuk" | Bagian model tidak boleh saling menembus |
| 25 Des 00.05 | "iyaa boleh bikin alat juga, jangan kotak kotak tapi aku pengen ada sistem gacha juga" | Dunia mulus, ada pembuatan alat |
| 25 Des 00.07 | "jangan dulu ke gacha kita fokus gameplay dulu" | Gacha ditunda sampai Arman membahasnya lagi |
| 25 Des 00.13 | "bisa aja sih tapi aku pengen gameplay santai" | Santai, bukan penjelajahan penuh bahaya |
| 25 Des 00.14 | "aku pengen orang orang mainnya serasa di frieren" | Rasanya saja, tidak ada yang ditiru |
| 25 Des 00.16 | "kalo ada skill tapi ga bertarung percuma ga sih?" | Pertarungan masuk |
| 25 Des 00.22 | "IYA IYA ITU BAGUS catat dulu" | Combo elemen jadi inti game |
| 25 Des 00.23 | "combo elemental bisa sendiri misal waktu ngeluarin skill itu butuh beberapa detik ketika langsung di kombinasikan bakal berubah, tapi kalo dibiarkan hanya skill itu saja" | Ada jeda untuk menggabungkan |
| 25 Des 00.23 | "bisa sampai 1-5 kombinasi" | Satu sampai lima elemen |
| 25 Des 00.25 | "setiap aset lainnya ada neon neon itu harus pikirkan lightiningnya ketika siang" | Nyala punya wujud siang, disetujui 00.27 |
| 25 Des 00.30 | "mending angin, alam, es, air, api, tanah, petir (gravitasi jangan dulu)" | Tujuh elemen final |
| 25 Des 00.33 | "4 aja dulu untuk testing soalnya" | Empat skill per elemen untuk tes |
| 25 Des 00.33 | "Setuju" | Tes pertama api, angin, es |
| 25 Des 00.35 | "catat setiap apa yang kamu ubah harus catat di readme dan selanjutnya harus ngapain biar ada record" | README dan memory.md |
| 25 Des 00.50 | "Monsternya jangan low poly", lalu "Hewan hewan juga jangan low poly asetnya jangan low poly" | Tidak ada low poly |
| 25 Des 01.19 | "Pengen halus tapi ringan gimana caranya" | Halus, tapi hemat segitiga |
| 25 Des 01.26 | "Lanjut versi ringan" | Makhluk juga versi ringan |
| 25 Des 02.07 | "Cocok, lanjut semua" | Tampilan hutan di HP disetujui untuk semua aset |
| 25 Des 02.34 | "mulai lanjutkan aja semuanya tuntaskan aset asetnya skill skillnya animasi skill sampai ada boneka dummy" | Aset, makhluk, dan arena skill dikerjakan lagi |
| 25 Des 02.54 | "untuk pengujian awal dulu, kenapa ga kita buat game fighting aja dulu dengan beberapa arena. Jadi bukan rpg dulu", lalu "Dua-duanya" untuk 1v1 atau 2v2 | Game bertarung dulu, dunia RPG menyusul |
| 25 Des 03.18 | "mending lebih puasin lagi arena nya biar enak kesana sini", lalu "Terus kasih batas biar ga keluar map" | Arena diperluas dan diberi batas |
| 25 Des 03.27 | "Bagusin efeknya dulu", lalu "Bagusin dulu si elementalnya buat jadi keren dan indah" | Efek skill dirombak sebelum dikirim |
| 25 Des 02.35 | "lanjutin aja dari repo tadi", lalu "Kirim ke main" | Tidak ada repo baru, arsip dan catatan masuk ke `main` |
| 25 Des 04.14 | "harus pilih dulu element nya apa, jadi ketika gambar bintang di api dan di es itu hasilnya beda", lalu 04.16 "Oke, buat" | Mantra digambar di lingkaran kanan; dibuat versi cobanya di arena boneka |
| 25 Des 05.02 | "harusnya Slash api itu muncul ketika ada dinding api ditembak oleh Slash angin" | Combo dengan skill yang berdiri hanya terjadi di arena, tidak di tangan |

| 25 Des 05.27 | "Mantap cmn simbolnya ubah aja kek kristal matahari itu ribet begitupun tiga pusat, dan yang bervolume kek sabit ribet. Tapi udah aku approve lanjutkan aja sekalian revisi" | Rancangan sihir lukis disetujui, simbolnya jadi garis sederhana |
| 25 Des 05.28 | "Buatkan skillnya super keren yaaa" | Rupa skill jadi ukuran utama |

## Yang perlu diingat

- Mengirim ke Roblox mengganti seluruh isi game tujuan. Jangan simpan hasil kerja hanya di Studio.
- Gunung dan hutan disusun saat game mulai, jadi tidak terlihat di mode edit Studio.
- Gambar yang baru diunggah ditinjau Roblox dulu. Selama itu modelnya bisa tampak polos.
- Rumah dan toko baru bagian luarnya. Pintunya belum bisa dibuka.
- Combo elemen sudah ada di game lain, dan yang paling mirip "Combo to Cast Spells". Pembeda kita ada di combo yang terjadi langsung saat bertarung dan di dunia jelajahnya. Perbandingannya di akhir rancangan skill.
- Studio di komputer cloud berhenti di layar login Roblox. Jangan dicoba lagi atau diakali.

## Cara pakai catatan ini

1. Baca berkas ini sebelum mulai kerja.
2. Tambah satu catatan di **Riwayat** untuk setiap perubahan, yang terbaru di atas. Masukkan ke commit yang sama.
3. Perbarui **Lanjut dari sini**, **Menunggu Arman**, dan **Keadaan sekarang**.
4. Tulis jujur sudah dites di mana. Simulasi bukan tes Roblox.
5. Jangan tulis kunci, kata sandi, atau data akun.

```
### 26 Des 2026: judul singkat
- Berubah: apa yang berubah
- Alasan: kenapa
- Berkas: berkas atau folder
- Tes: di mana, hasilnya apa, apa yang belum
- Lanjut: langkah setelah ini
```

## Riwayat

### 25 Des 2026: kelompok 1 sihir lukis, 6 skill dan combo baru
- Berubah: 6 skill baru (Pilar Api, Cambuk Bara, Angin Naik, Tebas Ganda, Taring Es, Sabit Beku), 6 combo arena dengan wujud menurut pemicunya, 12 racikan dua elemen yang wujudnya ditentukan simbol terakhir, dua kerangka efek baru (gelombang dan tugu), Gema, segel 0,7 detik, dan batas 3 benda berdiri.
- Berubah: simbol dibaca dari data rancangan. Puncak (^) dan Lembah (V) dibedakan dari arah sudutnya, contohnya garis tipis tanpa isian.
- Berubah: tiap skill dan combo baru punya gambar geraknya sendiri di `efek/Khas`, dengan bentuk baru: tiang api, ruas cambuk, taring, sabit, ombak, roda, heliks, dan gambar air serta uap. Yang kalah bagus dari efek lama dikerjakan ulang: Tebas Ganda, Air Bah (tiga kali), Kabut Panas, Roda Api, Slash Serpihan, Gapura Kobar, Sayap Bara, Cermin Suhu, Tirai Salju, Langkah Kontras, Luncur Angin.
- Berubah: bot memakai skill dan combo baru, dan melompati ombak.
- Alasan: rancangan sihir lukis disetujui Arman, dan "Buatkan skillnya super keren yaaa".
- Berkas: `src/shared/skill/`, `src/server/skill/`, `src/client/skill/efek/Khas.luau`, `assets/skill/`, `scripts/buat-simbol.py`, `tests/skill-aturan.luau`.
- Tes: di luar Roblox saja, lihat tabel di atas. Terlempar ke atas, gesit, dan pandangan kabur belum pernah dirasakan di badan Roblox yang asli.
- Lanjut: lihat di HP, lalu listrik dan tanah.

### 25 Des 2026: duel lawan bot, 1 lawan 1 dan 2 lawan 2
- Berubah: Menu punya Duel lawan bot dan 2 lawan 2. Hitung mundur, ronde 90 detik, dua ronde duluan menang, layar hasil, main lagi, kembali latihan. Tempat kosong diisi bot.
- Berubah: pemain sekarang punya darah. Di latihan pulih sendiri, di duel tidak.
- Alasan: "Dua-duanya" untuk 1v1 dan 2v2, dan arah game bertarung dulu.
- Berkas: `src/server/skill/{Laga,Bot,BotBadan,Ruang}.luau`, `src/client/skill/LagaPapan.luau`, `tests/skill-laga.luau`.
- Tes: di luar Roblox, dengan badan bot tiruan. Badan bot yang asli, jalannya, dan animasinya belum pernah terlihat di Roblox.
- Lanjut: pemain lawan pemain.

### 25 Des 2026: skill disambungkan ke tiga arena luas
- Berubah: latihan pindah dari lapangan hutan tes ke arena hutan, es, dan gurun berjari-jari 80 stud. Jangkauan, laju, dan luas skill dibesarkan; angka lukanya tetap. Danau es licin, pasir gurun berat, jurus dan terjangan berhenti di batas, dan server mengembalikan pemain yang keluar. Pemain sekarang punya darah 100 dan bisa kena luka, beku, lambat, terpental, dan tertarik tornado. Lawan di luar pandangan ditunjuk panah di tepi layar (dipakai saat duel). Tombol tes masuk satu Menu kecil.
- Alasan: Arman minta arenanya diluaskan dan diberi batas supaya tidak keluar map.
- Susunan baru: tiap arena yang dipakai punya `Ruang` sendiri di tempat yang jauh (z 3000, jarak 600 stud) dengan `Dunia` dan kabarnya sendiri, jadi beberapa pertandingan bisa berjalan bersamaan di satu server.
- **Hutan tes FPS tidak dijalankan lagi**: skripnya dilepas dari `default.project.json`, kodenya tetap ada. Penunjuk FPS kecil ada di sebelah Menu.
- Berkas: `src/shared/skill/Medan.luau`, `src/server/skill/Ruang.luau`, `init.server.luau`, `Dunia`, `src/client/skill/` (`Pentas`, `Laju`, `Petarung`, `Penanda`, `Papan`), `src/shared/arena/`, `assets/arena/`, `tests/skill-arena.luau`
- Tes: 57 tes skill, 30 tes skill di arena, 26 tes gambar, dan 43 tes arena lulus di Lune. Gambar simulasi di ketiga arena sudah dilihat, siang dan malam. **Belum pernah jalan di Roblox**, termasuk unggahan arenanya.
- Batasan: gerak badan (licin, lambat, beku) dijalankan HP masing-masing, jadi pemain curang bisa mengabaikannya; luka dan skill tetap diputuskan server.
- Lanjut: duel 1 lawan 1 melawan bot.

### 25 Des 2026: Slash Api hanya lahir di arena
- Berubah: skill yang berdiri di arena (tembok, lantai, tornado) tidak bisa lagi dicampur di tangan. Kalau digambar beruntun, yang pertama keluar secepatnya lalu yang kedua menyusul sendiri. Bentuk slash gabungan juga tidak pernah keluar dari tangan: Slash Angin + Bola Api di tangan jadi Bola Kobar. Yang tetap bisa di tangan: Bola Kobar, Bola Beku, Retak Suhu, tiga Terjang, dan Tornado Aurora dari tiga skill yang melesat.
- Alasan: Arman melihat video mantra gambar, dan Slash Api keluar langsung dari tangan.
- Berkas: `Racik.campur`, `src/server/skill/Cast.luau`, `Lukis`, `Kendali`, `Tokoh`, tes
- Tes: 58 tes skill dan 26 tes gambar lulus di Lune. Belum pernah jalan di Roblox.
- Lanjut: gabungkan ke arena luas.

### 25 Des 2026: mantra digambar dengan jari (versi coba)
- Berubah: skill bisa dikeluarkan dengan memilih elemen lalu menggambar bentuk di lingkaran kanan: garis, segitiga, lingkaran, zigzag. Satu bentuk berarti peran yang sama di semua elemen. Combo dalam satu racikan dibuat dengan mengganti elemen lalu menggambar lagi. Bentuknya ikut muncul di lingkaran sihir di depan tokoh, jadi pemain lain melihatnya. Cara lama tetap ada lewat tombol kecil "Mantra".
- Alasan: ide Arman, "gambar bintang di api dan di es itu hasilnya beda", supaya slot sihirnya bisa banyak.
- Cara kerja: HP mengenali bentuknya (`Goresan`, cara Protractor dengan gambar yang diregangkan dulu, sekitar 1 milidetik di komputer), lalu mengirim elemen dan peran seperti tombol biasa. Server tetap yang memutuskan. Memilih elemen baru saat meracik menahan racikan 1,7 detik, paling banyak sekali per elemen (`Cast.tahan`), karena 1,2 detik terlalu sempit untuk mengganti elemen dan menggambar.
- Juga berubah: nama combo punya alas gelap supaya terbaca di atas cahaya terang.
- Berkas: `src/shared/skill/Goresan.luau`, `src/client/skill/Lukis.luau`, `Kendali`, `Racikan`, `Papan`, `src/server/skill/Cast.luau`, `tests/goresan*.luau`, `tests/lukis-rekam.luau`
- Tes: 51 tes skill dan 24 tes gambar lulus di Lune. Pengenalnya diukur dengan 2.000 gambar per bentuk dari **jempol buatan komputer**: goyang 99,6 sampai 100%, sangat asal 94 sampai 100%. Coretan acak 24% masih jadi mantra. **Belum pernah digambar jempol sungguhan dan belum pernah jalan di Roblox.**
- Lanjut: coba di HP. Yang harus dilihat: kamera tidak ikut berputar saat menggambar, garisnya mengikuti jari tanpa tertinggal, ukuran lingkaran pas di jempol, dan 1,7 detik cukup untuk combo. Setelah itu tentukan cara mana yang dipakai. Bintang sudah dikenali untuk mantra besar nanti.

### 25 Des 2026: efek skill dirombak supaya keren dan indah
- Berubah: semua skill dan combo memakai gambar permukaan yang menyala sendiri, partikel 16 gambar, lingkaran sihir, bekas di tanah, kilat, gelombang, dan jeda hantaman. Bentuk lama yang polos dibuang. Angka luka, isi ulang, dan aturan combo tidak berubah.
- Alasan: Arman melihat video pertama dan minta efeknya dibagusin dulu.
- Berkas: `src/client/skill/`, `src/shared/skill/Isi.luau`, `assets/skill/`, `scripts/susun-skill.py`, `default.project.json`, `tests/skill*.luau`
- Tes: 49 tes di Lune lulus, termasuk batas beban tiap skill. Video simulasi siang dan malam memakai kode gambar yang sama, tapi cara menggambarnya tiruan. **Belum pernah jalan di Roblox.**
- Diperbaiki: arah permukaan lembar dua muka (corong, tebasan, lidah api) ternyata nol semua, jadi cahayanya akan salah di Roblox juga. Sekarang tiap muka punya arah sendiri.
- Catatan: peta `SurfaceAppearance` tidak bisa diisi saat main, jadi disiapkan oleh `scripts/susun-skill.py` di `susunan/TampilanSkill.model.json` lalu disalin oleh `Kit`. Kalau gambarnya belum diunggah, skill tampil polos.
- Lanjut: tes di HP, lalu arena luas dengan batas.

### 25 Des 2026: arena boneka latihan dengan skill api, angin, dan es
- Berubah: 12 skill dengan bentuk, gerak, suara, dan reaksi kena sendiri. Combo jalan dalam satu racikan atau saat skill bertemu di dunia, sendiri, berdua, dan dengan api unggun. Ada 7 boneka latihan, tombol HP dan komputer, serta tombol siang malam. Alur "Kirim ke Roblox" sekarang juga mengunggah `assets/skill`.
- Alasan: Arman minta skill, animasinya, sampai ada boneka latihan. Ini dasar untuk pertandingan 1 lawan 1 dan 2 lawan 2.
- Berkas: `src/shared/skill/`, `src/server/skill/`, `src/client/skill/`, `assets/skill/`, `scripts/`, `tests/skill*.luau`, `tests/roblox-tiruan.luau`, `default.project.json`
- Tes: 45 tes di Lune lulus, termasuk server dan dua HP asli yang jalan bersama di atas Roblox tiruan, pesan rusak, dan 300 pesan sekaligus. Video simulasi siang dan malam. **Belum pernah jalan di Roblox.** Pose tokoh, fisika terbang dan meluncur, suara, serta kelancaran baru bisa dinilai di HP.
- Beda dari rancangan: laju beberapa skill diperlambat supaya bentuknya terlihat, dan jurus gabungan berkumpul 0,35 detik sebelum melesat.
- Animasi: pose dipasang ke sendi tokoh dari kode, bukan berkas animasi, karena berkas animasi harus dibuat lewat Studio. Jalan untuk sendi lama dan sendi baru yang wajib mulai Februari 2027.
- Catatan: jumlah boneka, letaknya, dan lapangan tanpa rumput ada di `Arena.luau`. Kode hutan tidak diubah; rumput dan tombol tes hutan hanya disembunyikan dari luar.
- Lanjut: tes di HP, lalu pertandingan melawan bot.

### 25 Des 2026: arsip, README, dan memory.md masuk ke repo
- Berubah: semua hasil yang tadinya hanya ada di folder kerja disimpan di `arsip/`: model, tekstur, pembuatnya, gambar, video, rancangan skill, dan kode makhluk. Isi game tidak berubah.
- Alasan: Arman ingin semua hasil tersimpan di GitHub supaya tidak hilang.
- Berkas: `README.md`, `memory.md`, `arsip/`
- Tes: lihat "Hasil tes terakhir" di atas.
- Lanjut: bagian "Lanjut dari sini".

### 25 Des 2026: pengubah ke gaya halus dimulai, lalu dihentikan
- Berubah: 16 bahan bersama dan 2 lembar gambar tumbuhan jadi. Pengubah model lama baru setengah jalan. Model makhluk hutan, langit, dan gurun halus jadi.
- Alasan: Arman menyetujui tampilan hutan di HP untuk semua aset, lalu minta berhenti.
- Berkas: `arsip/aset/keren/halus/belum-selesai/`, `arsip/roblox/makhluk/halus/belum-selesai/`
- Tes: simulasi saja, dan sebagian belum pernah dilihat sebagai gambar.

### 25 Des 2026: hutan ringan dites di Poco X5 (`385e840`, `ffa7d48`)
- Berubah: hutan halus dan ringan di belakang spawn lama, spawn pindah ke sana. Alur "Kirim ke Roblox" mengunggah 18 aset sekali lalu menyimpan nomornya. Ada penunjuk FPS, tombol rumput, bayangan, pohon, dan tes otomatis.
- Alasan: Arman mau melihat kelancarannya di HP sebelum semua aset diubah.
- Berkas: `assets/hutan/`, `src/shared/hutan/`, `src/server/Hutan.server.luau`, `src/client/hutan/`, `scripts/`, `tests/`
- Tes: di Roblox, Poco X5. Tabelnya di README. Sendatan sesaat belum diketahui sebabnya.

### 25 Des 2026: gaya halus dan ringan
- Berubah: contoh hutan dan beruang dibuat halus, lalu diringankan. Satu pemandangan hutan turun dari 1,9 juta ke 172 ribu segitiga, beruang dari 19.734 ke 8.526.
- Alasan: Arman tidak mau low poly, tapi harus tetap ringan.
- Berkas: `arsip/aset/keren/halus/`, `arsip/roblox/makhluk/halus/`
- Tes: hutannya di HP, makhluknya baru simulasi.

### 25 Des 2026: rancangan elemen dan combo
- Berubah: 28 skill dasar, 112 combo, aturan bentuk, tombol di HP, angka awal, dan rencana arena tes.
- Alasan: diminta Arman setelah memilih tujuh elemen.
- Berkas: `arsip/desain/skill/`
- Tes: skrip memeriksa kelengkapan dan hitungannya. Belum ada kode game.
- Lanjut: menunggu Arman mengecek.

### 25 Des 2026: README lengkap dan memory.md
- Berubah: README menjelaskan seluruh game, dan berkas ini dibuat.
- Alasan: Arman minta setiap perubahan dan langkah berikutnya punya catatan.

### 25 Des 2026: keputusan gameplay
- Berubah: combo elemen jadi inti game, dengan 7 elemen, gabungan 1 sampai 5 elemen, dan 4 skill per elemen untuk tes. Gacha dan gravitasi ditunda.
- Alasan: Arman ingin game santai dengan pertarungan yang keren dan punya ciri sendiri.

### 25 Des 2026: aturan nyala siang dan malam
- Berubah: bagian yang menyala jadi bahan biasa waktu siang dan menyala penuh waktu malam.
- Alasan: Arman melihat efek neon di hutan akan aneh kalau siang.
- Berkas: `arsip/referensi/gaya-keren/PANDUAN-GAYA.md`, video `khas-hutan-siang-malam.mp4`

### 24-25 Des 2026: isi khas biome
- Berubah: 41 model khas dengan bagian yang bergerak: 8 langit, 8 hutan, 9 es, 8 gurun, 8 laut.
- Alasan: Arman tidak mau semua biome isinya rumah dan toko.
- Berkas: `arsip/aset/keren/khas/`
- Tes: baru simulasi. Es, gurun, dan laut ditahan karena gayanya berubah jadi halus.

### 24-25 Des 2026: gerak 20 makhluk
- Berubah: semua makhluk bisa bergerak lewat kode, dimulai dari tunas kecil dan kumbang emas. Bagian yang saling menembus dirapikan, dan telapak kaki tidak lagi bergeser waktu berbelok.
- Berkas: `arsip/roblox/makhluk/kode/`, rinciannya di `arsip/roblox/makhluk/catatan-perubahan.md`
- Tes: simulasi. Belum dicoba di Roblox.

### 24 Des 2026: gaya keren indah
- Berubah: gaya game pindah dari lucu ke keren indah. Gambar 5 biome, gambar 20 makhluk, dan 353 model dibuat ulang.
- Alasan: pilihan Arman setelah melihat perbandingannya.
- Berkas: `arsip/referensi/`, `arsip/aset/keren/`. Versi lucu tetap disimpan di `arsip/aset/dasar/`.
- Tes: pemeriksa format 3D lulus. Belum diimpor ke Studio.

### 24 Des 2026: dunia lima biome dan 20 makhluk
- Berubah: arah game jadi RPG yang menyatukan lima biome, dengan 20 makhluk yang tidak menyerang.
- Alasan: Arman ingin game orisinal. Ide awal dari riset (Porter Gunung, Warung Malam, Gelinding) tidak dipilih.

### 24 Des 2026: gunung (`7e5088b`)
- Berubah: gunung rumput, batu, dan salju di depan spawn.
- Tes: dikirim ke Roblox dan dicek Arman, muncul dengan benar.

### 24 Des 2026: proyek awal dan alur kirim (`8695d23`)
- Berubah: susunan Rojo, label versi, dan alur "Kirim ke Roblox" yang dijalankan manual.
- Tes: kiriman pertama berhasil.

### 24 Des 2026: repo dibuat (`8337eba`)

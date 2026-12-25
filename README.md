# RPG elemen untuk Roblox

Game Roblox buatan Arman. **Game ini belum punya nama.** Status: **sedang dikerjakan.**

**Yang dikerjakan sekarang [PUTUSAN]:** game bertarung dulu dengan beberapa arena, bukan RPG dulu, untuk 1 lawan 1 dan 2 lawan 2. Penjelajahan dunianya menyusul.

Kamu menjelajahi dunia fantasi yang luas dan tenang, lalu bertarung dengan sihir elemen yang bisa digabung di tengah pertarungan. Tembok api ditebas angin jadi slash api, tornado kena es jadi tornado beku.

- **Mau lanjut kerja?** Baca [memory.md](memory.md), bagian "Lanjut dari sini".
- **Mau lihat hasilnya?** Buka [arsip/BACA.md](arsip/BACA.md): model, gambar, video, dan rancangan skill.

Tanda yang dipakai di bawah:

- **[PUTUSAN]** dikatakan atau disetujui Arman.
- **[USULAN]** saran Claude yang belum dipastikan Arman. Tanyakan dulu sebelum dibangun.

## Apa yang benar-benar sudah jalan

| Bagian | Di Roblox | Di simulasi | Baru rancangan atau gambar |
|---|---|---|---|
| Alur kirim ke Roblox | Ya | | |
| Gunung di dekat spawn lama | Ya, dicek Arman | | |
| Hutan halus dan ringan, dengan penunjuk FPS | Ya, dites Arman di Poco X5 | | |
| Kode gerak 20 makhluk | | Ya, kodenya di `arsip/roblox/makhluk/kode/` | |
| Makhluk bentuk halus | | Es ada klipnya; hutan, langit, gurun baru modelnya | Laut belum dibuat |
| 353 model dasar dan 41 model isi khas | | Ya, gambar dan sebagian video | |
| Siang dan malam | | Ya, di video hutan dan makhluk | |
| 18 skill api, angin, es dengan combonya, dan 7 boneka latihan | Belum pernah dijalankan | Ya, tes dan video | |
| 12 skill listrik dan tanah dengan semua combonya. Lengkapnya di [SKILL.md](SKILL.md) | Belum pernah dijalankan | Ya, tes dan video | |
| 30 skill Bab 2 (simbol bertumpuk), 10 pukulan tongkat, 8 jurus tiga elemen, layar pilih 6 simbol | Belum pernah dijalankan | Ya, tes dan video | |
| 30 skill Bab 3: zirah, penguat, pusaran, tiga serentak, benteng, waktu | Belum pernah dijalankan | Ya, tes dan video | |
| 30 skill Bab 4: pemulih, lompatan, penyambung, gelang, hantaman dari langit, penjaga | Belum pernah dijalankan | Ya, tes dan video | |
| Duel lawan bot, 1 lawan 1 dan 2 lawan 2 (tempat kosong diisi bot): ronde, skor, main lagi | Belum pernah dijalankan | Ya, 32 tes dan video | |
| Arena hutan, es, dan gurun yang luas, dengan batas, danau licin, dan pasir | Belum pernah dijalankan | Ya, 73 tes, gambar, dan video | |
| Mantra digambar dengan jari: 11 goresan dasar dan tumpukannya | Belum pernah dijalankan | Ya, 31 tes. Jempolnya buatan komputer | |
| 30 skill Bab 5: segel, kubah, pusaran kembar, gelang bara, pancaran delapan arah, dan 5 mantra Bintang; 30 racikan 4 dan 5 elemen | Belum pernah dijalankan | Ya, tes dan video | |
| Dunia tanpa ujung, monster, PvP, alat, simpan data | | | Ya, belum dimulai |

"Simulasi" artinya digambar atau dihitung di komputer dengan three.js atau Lune, **bukan** di Roblox. Warna, cahaya, dan kelancarannya bisa berbeda.

### Hasil tes di HP

Poco X5, 25 Desember 2026, versi `385e840`. Arman bilang warna dan teksturnya sudah muncul, dan tampilannya **"Cocok, lanjut semua"**.

| Keadaan | FPS | Terberat | CPU ms | GPU ms | Gambar | Segitiga |
|---|---|---|---|---|---|---|
| Penuh | 60 | 43 | 15,7 | 14,1 | 145 | 279 rb |
| Rumput setengah | 58 | 12 | 15,9 | 14,2 | 142 | 246 rb |
| Tanpa rumput | 57 | 7 | 15,1 | 14,4 | 142 | 214 rb |
| Tanpa bayangan | 60 | 45 | 15,3 | 15,0 | 151 | 279 rb |
| Pohon 30 | 56 | 27 | 16,3 | 17,5 | 155 | 342 rb |
| Paling ringan | 58 | 15 | 18,0 | 17,1 | 136 | 161 rb |

Memori 761 MB, layar 819x400. "Gambar" adalah jumlah draw call. "Terberat" adalah rata-rata 1% bingkai paling lama.

- Hutannya lancar, tapi monster, skill, dan pemain lain belum ada di tes ini.
- Angka terberat 7 sampai 27 berarti ada beberapa bingkai yang tersendat. **Penyebabnya belum diketahui.** Dugaan dan usul mengeceknya ada di `arsip/aset/keren/halus/belum-selesai/BACA.md`.
- Tesnya hanya sekitar satu menit, jadi pengaruh HP yang panas belum diketahui.

## Rasa yang dicari

- **[PUTUSAN]** Santai, dan pemain merasa "serasa di frieren". Hanya rasanya: dunia, nama, dan tokohnya buatan sendiri.
- **[PUTUSAN]** Pertarungannya tetap keren: ada monster dan arena PvP.
- **[PUTUSAN]** Dunia mulus, bukan kotak-kotak. Pemain menjelajah dan membuat alat.
- **[PUTUSAN]** Game orisinal, dan targetnya menghasilkan uang.
- **[USULAN]** Pemain adalah penyihir pengembara dan bisa berkemah bareng teman.
- **[USULAN]** Waktu di dunia berjalan: bibit yang ditanam jadi pohon, dan orang yang pernah dibantu mengingat pemain.

## Dunia: lima biome

**[PUTUSAN]** Lima biome dulu, dengan dunia yang terasa tanpa ujung seperti Minecraft. Isi tiap biome berbeda sesuai tempatnya, bukan rumah dan toko semua.

| Biome | Suasana | Isi khas |
|---|---|---|
| Pulau langit | Kota di atas awan | Dermaga kapal terbang, jembatan rantai, air terjun, kuil angin, sedikit toko |
| Hutan bercahaya | Alam liar, hampir tanpa rumah | Pohon induk, terowongan akar, kolam bulan, lingkaran batu rune |
| Negeri es | Benteng yang ditinggalkan | Kastil beku, gua kristal, danau beku, naga tidur dalam es |
| Gurun jam pasir | Satu-satunya pasar ramai | Piramida, kuil terkubur, ngarai, oasis, tenda karavan |
| Laut dalam | Reruntuhan tanpa toko | Kota tenggelam, bangkai kapal, gua mutiara, kerangka paus |

- **[USULAN]** Dunia dibuat per petak di sekitar pemain, dan petak yang jauh dihapus supaya ringan di HP.
- **[USULAN]** Tiap biome punya gerbang rune patah yang jadi penghubung antar biome.
- **[USULAN]** Semua biome bebas didatangi sejak awal.

## Penghuni dunia: 20 makhluk

**[PUTUSAN]** Mereka hidup sendiri dan bereaksi ke pemain. Tidak ada yang menyerang.

| Biome | Hewan | Tumbuhan hidup |
|---|---|---|
| Pulau langit | Burung layang ekor pita, kelinci bersayap, naga awan kecil | Dandelion raksasa |
| Hutan bercahaya | Burung hantu bercahaya, katak jamur, ngengat raksasa | Tunas kecil |
| Negeri es | Penguin, beruang kutub, mamut berbulu | Bunga es |
| Gurun jam pasir | Rubah telinga besar, kadal pasir, kumbang emas | Kaktus kecil |
| Laut dalam | Gurita, pari manta, ikan lentera | Anemon |

Ada empat sifat yang dipakai bergantian: pemalu, penasaran, cuek bergerombol, dan ikut waktu (misalnya kaktus yang bangun malam hari). Makhluk yang jauh dari pemain tidak dimunculkan.

## Elemen dan combo: inti game

**Rancangan yang dipakai sekarang** adalah sihir lukis: lima elemen dulu (api, angin, es, listrik, tanah), 30 simbol, 150 skill dasar, 64 combo arena, dan 130 racikan. Arman menyetujuinya 25 Desember 05.27. Yang sudah jadi kode ada di [SKILL.md](SKILL.md), dengan hitungannya. Rancangan tujuh elemen di bawah adalah versi sebelumnya; alam dan air menunggu.

### Elemen

**[PUTUSAN]** Tujuh elemen untuk awal: angin, alam, es, air, api, tanah, petir. Gravitasi ditunda.

**[USULAN]** Rumah tiap elemen: angin dan petir di pulau langit, alam di hutan, es di negeri es, api dan tanah di gurun, air di laut dalam.

### Skill dasar

- **[PUTUSAN]** Empat skill per elemen untuk tahap tes, jadi 28 skill dasar.
- **[PUTUSAN]** Tes pertama hanya api, angin, dan es: 12 skill dasar dan 4 gabungan elemen.
- **[USULAN]** Empat perannya serang, tahan, area, dan gerak. Nama semua skillnya:

| Elemen | Serang | Tahan | Area | Gerak |
|---|---|---|---|---|
| Angin | Slash Angin | Pelindung Angin | Tornado | Terbang |
| Alam | Cambuk Sulur | Pagar Akar | Lingkar Akar | Ayun Sulur |
| Es | Tombak Es | Dinding Es | Duri Es | Seluncur Es |
| Air | Sabit Air | Tirai Air | Genangan | Selancar Ombak |
| Api | Bola Api | Tembok Api | Hujan Api | Lompatan Api |
| Tanah | Bola Batu | Tembok Tanah | Hentakan Tanah | Pilar Naik |
| Petir | Tombak Petir | Pagar Petir | Sambaran | Kedip Kilat |

### Cara combo bekerja

**[PUTUSAN]**

- Skill pertama tinggal di dunia. Skill kedua yang mengenainya mengubah keduanya, langsung di tengah pertarungan.
- Combo bisa dilakukan sendirian. Skill butuh beberapa detik untuk keluar: kalau skill lain ditekan selama jeda itu, keduanya menyatu. Kalau dibiarkan, yang keluar hanya skill pertama.
- Satu kali keluar bisa menggabungkan 1 sampai 5 elemen.
- Combo juga bisa bareng teman, bisa dicuri lawan di PvP, dan bisa memakai benda dunia seperti api unggun atau danau.

Contoh dari Arman:

- Tembok api + slash angin = slash api.
- Tornado + es = tornado beku.
- Gravitasi + bola batu + api = meteor. Karena gravitasi ditunda, gantinya angin + tanah + api **[USULAN]**.

Dari tujuh elemen ada **112 combo**: 21 dari dua elemen, 35 dari tiga, 35 dari empat, dan 21 dari lima. 73 dirancang satu per satu, 39 lewat aturan.

**[USULAN]** Aturan bentuk, jeda 1,2 detik, angka luka, tombol di HP, dan isi arena tes ada di [RANCANGAN-SKILL.md](arsip/desain/skill/RANCANGAN-SKILL.md). Arman sudah minta arena tesnya dibuat, tapi empat pertanyaan di akhir dokumen belum dia jawab, dan semua angkanya belum dites. Datanya siap dibaca kode: `arsip/desain/skill/combo-elemen.json`.

### Arena latihan

Pemain langsung mulai di sini. Ada tiga arena berjari-jari 80 stud, diganti lewat **Menu > Arena**:

| Arena | Yang khas |
|---|---|
| Hutan | Lantai batu biasa |
| Es | Danau beku di tengah: badan lambat menambah laju dan terus meluncur setelah analog dilepas |
| Gurun | Dua bidang pasir yang memperlambat langkah dari 16 jadi 11 stud per detik |

Isinya empat boneka kecil, satu yang berjalan, satu besar, satu penembak, dan api unggun yang ikut jadi bahan combo. Boneka tumbang, lalu berdiri lagi setelah 3 detik. Panah boneka penembak melukai pemain; di latihan darahnya pulih sendiri dan pemain yang tumbang berdiri lagi.

- **Batas:** arenanya tertutup dan dindingnya berkilau saat didekati. Terjangan berhenti sebelum dinding, jurus berakhir di batas, dan server mengembalikan siapa pun yang sampai keluar atau jatuh ke bawah lantai.
- **Jangkauan** disetel untuk arena ini: Bola Api dan Tombak Es sampai dari tempat mulai ke tempat mulai lawan (118 stud), slash dan skill area sampai sekitar setengah arena lebih.
- Kalau gambar arenanya belum diunggah atau gagal dimuat, lantai polosnya ditampakkan supaya tetap bisa dicoba.

Ada dua cara mengeluarkan skill. Tombol **Mantra** di dalam **Menu** menukarnya, jadi keduanya bisa dibandingkan di HP.

**1. Mantra digambar (bawaan, versi coba).** Pilih elemen, lalu gambar bentuknya di lingkaran kanan. Jempol kiri tetap menggerakkan tokoh.

Skill tiap simbol di tiap elemen, semua combo, dan hitungan yang sudah jadi ada di **[SKILL.md](SKILL.md)**. Daftarnya dibuat langsung dari kode.

Yang khas:

- **Pilar Api:** meletus setelah 0,6 detik, melempar, lalu berdiri dan menutup pandangan.
- **Cambuk Bara:** ujungnya dua kali lebih sakit daripada pangkalnya.
- **Angin Naik:** kolom angin yang melempar siapa pun ke atas, kamu dan kawan juga.
- **Tebas Ganda:** pergi, lalu kembali dan melukai lagi.
- **Taring Es:** merambat di lantai ke arah musuh; lompat untuk menghindar.
- **Sabit Beku:** kena tiga kali dalam 8 detik, musuh membeku.
- **Listrik:** hampir seketika, meloncat ke lawan lain, dan memutus mantra yang sedang disusun. Menara Petir mengulang jurus listrik yang jatuh di dekatnya. Badan yang basah lebih sakit terkena listrik.
- **Tanah:** berat dan mengubah medan. Tembok Tanah dan Panggung Batu bisa dipijak, Pilar Naik mengangkatmu, Tinju Batu merobohkan tembok lawan sekali pukul.
- **Bab 2, simbol bertumpuk:** satu simbol dasar ditambah satu goresan jadi simbol baru. Belah ketupat menjatuhkan sesuatu dari langit, Plus mendorong, Sabit menarik, Kotak mengurung, Mata menipu, Bidikan menandai satu lawan.
- **Tanda dari Bidikan:** Cap Api meledak saat kena api lagi, Bisik Angin membocorkan mantra yang sedang disusun lawan, Kunci Es membekukannya begitu ia mencampur elemen, Tanda Petir membuat kilat berikutnya mengejar, Beban Batu membuatnya tidak bisa lompat.
- **Racikan dengan Bidikan sebagai simbol terakhir** jadi senjata di tangan: tiga pukulan beruntun dari dekat, misalnya Palu Guntur atau Kipas Api.

- **Bab 3:** Perisai menempelkan zirah di badan, Panah menguatkan, Spiral menyedot, Trisula melepas tiga sekaligus, Segitiga ganda membuat benteng berlapis, Jam mempermainkan waktu.
- **Bab 4:** Daun memulihkan, Dua puncak melompat tinggi, Simpul menyambungkan dua hal, Lingkaran ganda membuat gelang yang menyempit atau melebar, Gada menghantam dari langit, Gerbang memanggil penjaga (serigala bara, elang angin, kesatria es, bola petir, golem) yang bertarung sendiri.
- **Bab 5:** Kompas menaruh segel di tanah, Jendela membuat kubah untuk satu tim, Pusar Belah melepas tiga pusaran, Cincin Segitiga membuat benda yang mengitarimu, Enam Sinar menyembur ke segala arah.
- **Bintang, jurus terbesar:** Naga Api, Topan Raksasa, Zaman Es, Murka Langit, dan Gempa. Selalu dibawa sebagai simbol ketujuh (tombol T di komputer) dan dibayar 60 Gema.
- **Campuran 4 elemen:** Bulan Pecah, Hujan Meteor, Tombak Langit, Seribu Pedang, Raksasa Penjaga. Lima elemen: Hujan Bintang. Empat elemen dibayar 60 Gema, lima elemen 100.
- **Skill dua babak:** Kumparan, Batu Pijak, Tiga Bilah, Lompat Awan, dan Palu Matahari punya babak kedua. Tombolnya bertuliskan "Lagi", dan mengetuknya tidak memakai isi ulang.

**Enam simbol dibawa.** Menu > Pilih simbol. Satu simbol berlaku untuk kelima elemen, jadi enam simbol berarti 30 skill. Di latihan bebas diganti kapan saja, di pertandingan tidak. Bot juga membawa enam.

- Simbol yang bisa ditumpuk di atas yang baru digambar berbingkai kuning. Kalau induknya tidak dibawa, goresan pertamanya hanya menunggu goresan kedua.
- Bentuk simbol dibaca dari data rancangan (`Simbol.luau`), contohnya tampil sebagai garis tipis persis seperti digambar.
- Arah goresan, ukuran, dan titik mulai menggambar bebas. Hanya Puncak dan Lembah yang harus tegak, karena bedanya cuma terbalik. Yang dikenali hanya simbol yang dibawa, jadi jarang tertukar.
- **Combo di tangan:** pilih elemen lain lalu gambar lagi sebelum titik putih di pinggir lingkaran habis. Memilih elemen baru menahan racikan 1,7 detik supaya sempat menggambar.
- Gambar yang tidak jelas tidak mengeluarkan apa pun dan tidak kena isi ulang. Alasannya ditulis, dan bentuk terdekatnya muncul samar.
- Lupa bentuknya: ketuk gambar kecil di atas lingkaran untuk memunculkan contohnya.
- Di komputer: 1 sampai 5 memilih elemen, lalu gambar dengan tetikus.

**2. Tombol tahan-geser.**

| Mau apa | Di HP | Di komputer |
|---|---|---|
| Menyerang | Ketuk elemennya | 1 sampai 5 |
| Lima skill lainnya | Tahan tombolnya, geser ke pilihan, lepas | Tahan angkanya, lalu Q, E, R, F, atau G |
| Combo di tangan | Ketuk elemen lain sebelum 1,2 detik habis | Sama |
| Keluar lebih cepat | Ketuk lagi elemen terakhir | Sama |
| Combo di arena | Pasang tembok atau tornado, lalu kenai dengan elemen lain. Punya teman juga bisa | Sama |

**[PUTUSAN]** Dua jenis combo, tidak saling menggantikan:

- **Di tangan (racikan):** skill yang akan berdiri hanya boleh jadi simbol terakhir. **Simbol terakhir menentukan wujudnya:**

  Garis menembakkannya, Segitiga membuatnya berdiri, Lingkaran menjatuhkannya di satu area, Zigzag menaruhnya di badanmu, Bidikan menjadikannya senjata di tangan. Api lalu Tanah, misalnya, jadi Bom Lava, Tungku Lava, Kolam Lava, atau Selancar Lava. Tiga elemen punya satu jurus besar sendiri, dan simbol terakhir memberi sifat: Tajam, Terjaga, Luas, Lincah, atau Berbagi.

- **Di arena:** tembok, lantai, tornado, dan pilar harus berdiri dulu, lalu dikenai skill elemen lain, punya sendiri, teman, atau lawan. Kalau keduanya digambar beruntun, yang pertama berdiri dulu lalu yang kedua menyusul.

  Contohnya Tembok Api ditebas Slash Angin jadi Slash Api, Dinding Es ditembak api jadi Air Bah, Tornado kena petir jadi Badai Petir. Simbol pemicunya mengubah wujudnya: tebasan, ledakan, terjangan, atau pusaran. Seluruhnya 64 jurus, daftarnya di [SKILL.md](SKILL.md).

Aturan lain dari rancangan **[PUTUSAN]** (disetujui Arman 25 Desember, 05.27):

- **Gema:** tenaga yang terisi tiap combo (arena 15, racikan dua elemen 10, tiga elemen 20, penuh di 100). Combo berdua mengisi dua-duanya. Dipakai membayar mantra Bintang dan campuran 4 dan 5 elemen. Di latihan bebas terisi sendiri.
- **Segel:** benda lawan yang baru berdiri belum bisa dicuri selama 0,7 detik.
- **Paling banyak 3 benda berdiri** per pemain. Yang keempat memadamkan yang paling lama.

### Duel lawan bot

**Menu > Duel lawan bot** atau **2 lawan 2**. Pemain dipindah ke ruang sendiri, hitung mundur 3 detik, ronde 90 detik, dua ronde duluan menang. Di 2 lawan 2, tiga bot mengisi tempat kosong. Bot memakai skill dan combo yang sama dengan pemain. Pemain lawan pemain belum ada.

Arah bidikan mengikuti kamera dan membantu ke boneka terdekat. Server yang memutuskan skill, isi ulang, luka, dan combo. HP hanya mengirim pilihan elemen, bentuk, dan arah bidikan.

### Tampilan skill

- **Api:** gumpalan api bergerak 16 gambar, inti kuning putih dan pinggir merah, bara, asap, tanah gosong yang masih membara, dan cahaya oranye di sekitarnya.
- **Angin:** kulit berlapis yang berputar dengan laju berbeda, goresan cepat, debu, dan daun yang ikut tersedot.
- **Es:** kristal dengan pecahan di dalamnya, embun beku yang menjalar di tanah, kabut, dan keping saat pecah.
- **Listrik:** batang kilat patah-patah yang bentuknya berganti 20 kali per detik, selubung kuning, dan bekas sambaran di tanah.
- **Tanah:** bongkah, lempeng, dan pilar batu bertekstur, debu, kerikil, dan retakan yang menyala sebentar. Bersama api jadi lava.
- **Tahapnya sama untuk semua:** lingkaran sihir dan tenaga terkumpul, kilat saat lepas, hantaman (jeda sekejap, getar, gelombang, tanda di tanah), lalu memudar. Combo lebih besar dan punya cincin tenaga yang naik.
- Tombol **Getar** di Menu mematikan getar kamera dan jeda hantaman sekaligus.

Beban tiap jurus dalam satu bingkai ada di [SKILL.md](SKILL.md). Batas untuk satu jurus: 160 potongan, 90.000 segitiga, 420 partikel per detik. Arenanya sendiri 55 sampai 125 ribu segitiga.

Empat jurus terbesar yang dilepas hampir bersamaan memuncak di 402 potongan dan 220 ribu segitiga, rata-rata 123 ribu selama 8 detik. Pertarungan biasa jauh di bawahnya: empat combo 61 ribu. Angkanya dari `tests/skill-ramai`, hanya hitungan, bukan FPS.

Semua pemancar bersama dibatasi 420 partikel per detik, lampu paling banyak 3. Berapa FPS-nya di HP **belum diketahui**.

## Lawan: monster dan PvP

**[PUTUSAN]** Pemain melawan monster, dan ada arena PvP.

**[USULAN]** Detailnya, belum ada yang dipastikan:

- Jalan-jalan di biome aman. Monster ada di sarang yang terlihat dari jauh, dan pemain memilih kapan masuk.
- Tiap biome punya satu penjaga sebesar gunung yang dilawan sendiri atau bareng teman.
- Hadiahnya skill baru.
- Kekuatan pemain di arena PvP disamakan supaya adil.

## Aturan gaya

- **[PUTUSAN]** "Keren indah": megah, tajam, dan anggun, tapi tidak menyeramkan. Satu warna menyala per biome.
- **[PUTUSAN]** Tidak ada yang low poly: monster, hewan, dan aset. Bentuknya "halus tapi ringan": detail ada di tekstur, segitiganya sedikit.
- **[PUTUSAN]** Model harus rapi. Tidak boleh ada bagian yang menembus bagian lain.
- **[PUTUSAN]** Bagian yang menyala punya dua wujud, untuk semua biome dan makhluk:
  - **Siang:** nyalanya mati dan jadi bahan biasa. Garis rune jadi ukiran batu, kristal jadi bening.
  - **Senja:** nyalanya muncul pelan-pelan.
  - **Malam:** menyala penuh.
  - **Gua dan terowongan:** tetap berpendar tipis walau siang.
- **[USULAN]** Batas berat per pemandangan: dunia paling banyak 150 ribu segitiga dan 100 draw call. Makhluk sekitar 8 ribu segitiga per ekor.

Panduan lengkap, palet warna, dan jadwal nyala: [PANDUAN-GAYA.md](arsip/referensi/gaya-keren/PANDUAN-GAYA.md).

**Hati-hati:** 353 model di `arsip/aset/keren/` dan sebagian besar isi khasnya masih gaya bersegi yang lama. Ide, ukuran, dan geraknya tetap dipakai, tapi permukaannya harus dibuat ulang jadi halus.

## Yang ditunda

- **Gacha:** Arman ingin ada, tapi gameplay dulu. Jangan dibahas lagi sampai Arman memulainya.
- **Elemen gravitasi.**

## Isi repo

| Tempat | Isi |
|---|---|
| `src/server/`, `src/client/`, `src/shared/` | Kode game: gunung, hutan tes, penunjuk FPS, label versi |
| `src/shared/skill/` | Angka skill, resep, aturan combo, pengenal bentuk gambar (`Goresan`), dan simbolnya (`Simbol`). `Resep` dan `Simbol` dibuat dari data rancangan oleh `scripts/buat-resep-skill.py` dan `scripts/buat-simbol.py` |
| `src/server/skill/` | `Ruang` (satu arena dan isinya), `Dunia` (jurus, luka, combo), `Cast` (racikan dan isi ulang), `Periksa` (pesan dari HP), `Laga` (ronde dan skor), `Bot` dan `BotBadan` |
| `src/shared/arena/`, `assets/arena/` | Tiga arena: susunan, lantai, batas, titik mulai, model, dan gambarnya |
| `src/client/skill/` | Lingkaran gambar (`Lukis`), layar pilih simbol (`Bekal`), tombol, pose tokoh, efek, boneka, tulisan. Warna dan nyala ada di `Gaya`, resep partikel di `Partikel`. Rupa khusus tiap skill dan combo ada di `efek/Khas` |
| `assets/skill/` | 1 model berisi semua bentuk skill, gambar, dan 9 suara, semua dibuat dari kode di `sumber/` |
| `assets/hutan/` | Hutan ringan yang dipakai game: 1 model dan 17 gambar, beserta nomor asetnya di Roblox (`id.json`) |
| `default.project.json` | Susunan game untuk [Rojo](https://rojo.space). Kode baru harus didaftarkan di sini |
| `scripts/` | Pengunggah aset, penyusun bahan, dan pengirim ke Roblox |
| `tests/` | Tes di luar Roblox |
| `.github/workflows/publish.yml` | Alur "Kirim ke Roblox", hanya jalan kalau ditekan |
| `SKILL.md` | Daftar semua skill dan combo yang sudah jadi, dibuat `tests/skill-daftar.luau` |
| `arsip/` | Model, tekstur, generator, gambar, video, panduan gaya, rancangan skill. Tidak ikut dikirim ke Roblox |
| `memory.md` | Riwayat, putusan, dan langkah berikutnya |

Kode gerak 20 makhluk ada di `arsip/roblox/makhluk/kode/` dan **belum masuk ke game**, karena belum pernah dijalankan di Roblox. Tubuh hewannya masih versi bersegi yang disusun dari kode. Bentuk halusnya ada di `arsip/roblox/makhluk/halus/` dan belum disambungkan ke kode.

## Menyusun dan mengirim ke Roblox

### Di komputer, untuk memeriksa

Perlu Rojo 7.8.1, Python 3, dan [Lune](https://lune-org.github.io/docs).

```
python3 scripts/susun-aset.py assets/hutan susunan
python3 scripts/susun-skill.py assets/skill susunan
python3 scripts/susun-arena.py assets/arena susunan
rojo build -o game.rbxl
lune run tests/skill
lune run tests/skill-aturan
lune run tests/skill-listrik-tanah
lune run tests/skill-bab2
lune run tests/skill-bab3
lune run tests/skill-bab4
lune run tests/skill-bab5
lune run tests/skill-ramai
lune run tests/skill-beban
lune run tests/skill-arena
lune run tests/skill-laga
lune run tests/arena
lune run tests/goresan
lune run tests/hutan
lune run tests/hutan-layar
```

`tests/hutan` sekarang berhenti di satu pemeriksaan karena asetnya sudah punya nomor. Penjelasan dan hasil semua tes ada di memory.md.

### Mengirim ke Roblox

**Pengaturan sekali saja (sudah dilakukan Arman)**, di **Settings → Secrets and variables → Actions**:

- `ROBLOX_API_KEY`: API key dari Creator Dashboard. Izinnya `universe` (publish), `universe-places` (write), dan **Assets** (read dan write).
- `ROBLOX_PLACE_ID` dan `ROBLOX_UNIVERSE_ID`: nomor game tujuan.

Setelah itu:

1. Perubahan masuk ke `main`. Ini **belum** mengubah game.
2. Arman menekan **Actions → Kirim ke Roblox → Run workflow**. Alur ini tidak pernah jalan sendiri.
3. Setelah hijau, buka gamenya di HP. Label di atas layar harus menunjukkan kode commit terbaru.

**Perhatian:**

- Setiap kiriman mengganti **seluruh isi** game Roblox tujuan dengan isi repo ini. Objek yang dibuat langsung di Studio akan hilang.
- Folder `arsip/` tidak pernah ikut ke game. Hanya yang terdaftar di `default.project.json` yang dikirim.
- Hutan memakai aset yang sudah ada di akun Roblox Arman. Nomornya di `assets/hutan/id.json`, jadi tidak diunggah ulang selama berkasnya tidak berubah.

- Bentuk, gambar, dan suara skill diunggah otomatis pada **Run workflow** pertama sesudah kodenya masuk ke `main`. Nomornya disimpan di `assets/skill/id.json`.
- Roblox membatasi 10 unggahan suara per bulan untuk akun yang belum verifikasi identitas. Kalau suaranya ditolak, game tetap terkirim tanpa suara itu.

Nilai kunci jangan pernah ditulis di repo, catatan, atau chat.

## Cara kerja bersama

- **Duet:** semua kode, aset, commit, dan GitHub.
- **Laptop:** hanya untuk tes di Roblox Studio.
- **HP Arman:** cek akhir setelah game dikirim.
- **Izin:** tidak ada push atau kiriman ke Roblox tanpa persetujuan Arman.
- **Catatan:** setiap perubahan ditulis di [memory.md](memory.md). Kalau isi game atau cara kerjanya berubah, README ini ikut diperbarui.

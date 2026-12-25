# Daftar skill

Dibuat oleh `tests/skill-daftar.luau` dari kode yang dipakai game, jadi jangan diubah dengan tangan. Rancangannya ada di `arsip/desain/skill/`.

| Jenis | Sudah jadi | Rancangan |
| --- | --- | --- |
| Skill dasar | 150 | 150 |
| Combo arena | 64 | 64 |
| Racikan 2 sampai 5 elemen | 130 | 130 |

"Jadi" berarti aturan, gambar, dan geraknya ada di kode dan lulus tes simulasi, belum tentu sudah dicoba di Roblox.

## Skill dasar

| Simbol | Api | Angin | Es | Listrik | Tanah |
| --- | --- | --- | --- | --- | --- |
| Garis | Bola Api | Slash Angin | Tombak Es | Tombak Petir | Bola Batu |
| Segitiga | Tembok Api | Pelindung Angin | Dinding Es | Pagar Petir | Tembok Tanah |
| Lingkaran | Hujan Api | Tornado | Duri Es | Sambaran | Hentakan Tanah |
| Zigzag | Lompatan Api | Terbang | Seluncur Es | Kedip Kilat | Pilar Naik |
| Puncak | Pilar Api | Angin Naik | Taring Es | Menara Petir | Panggung Batu |
| Lembah | Cambuk Bara | Tebas Ganda | Sabit Beku | Cakar Kilat | Tinju Batu |
| Plus | Semburan Api | Hembusan | Balok Luncur | Tangkis Kilat | Ombak Tanah |
| Kotak | Tungku | Ruang Hampa | Peti Es | Kurungan Kilat | Benteng Kecil |
| Sabit | Kait Api | Hirup | Rantai Es | Tali Petir | Panggil Batu |
| Mata | Jejak Bara | Putar Angin | Bayangan Es | Pulang Kilat | Gali |
| Belah ketupat | Tetes Lava | Tekanan Langit | Stalaktit | Kilat Pemburu | Batu Runtuh |
| Bidikan | Cap Api | Bisik Angin | Kunci Es | Tanda Petir | Beban Batu |
| Panah | Tongkat Membara | Angin Punggung | Kepala Dingin | Arus Cepat | Tenaga Bumi |
| Perisai | Jubah Api | Kulit Angin | Zirah Es | Perisai Statis | Kulit Batu |
| Spiral | Pusar Bara | Mata Topan | Napas Beku | Kumparan | Pasir Hisap |
| Trisula | Tiga Ranjau | Tiga Bilah | Tiga Cermin | Percik Pantul | Batu Pijak |
| Jam | Bom Waktu | Angin Kemarin | Detik Beku | Gema Kilat | Pasir Waktu |
| Segitiga ganda | Benteng Api | Dinding Badai | Tembok Gletser | Pagar Ganda | Tembok Raksasa |
| Daun | Api Unggun | Napas Segar | Embun | Kejut Jantung | Batu Hangat |
| Dua puncak | Roket Api | Lompat Awan | Tangga Es | Langkah Kilat | Ketapel Batu |
| Simpul | Sumbu Api | Tali Angin | Jembatan Es | Rantai Petir | Retakan |
| Lingkaran ganda | Cincin Kobar | Angin Silang | Cincin Beku | Gelombang Kejut | Cincin Tembok |
| Gada | Palu Matahari | Kapak Langit | Bongkah Langit | Tombak Guntur | Palu Gunung |
| Gerbang | Serigala Bara | Elang Angin | Penjaga Es | Bola Penjaga | Golem |
| Kompas | Segel Pembakar | Segel Sunyi | Segel Beku | Segel Petir | Segel Bumi |
| Jendela | Kubah Bara | Kubah Angin | Kubah Kristal | Sangkar Petir | Kubah Batu |
| Pusar belah | Tiga Pusar Api | Tiga Tornado | Tiga Pusar Salju | Tiga Pusar Plasma | Tiga Pusar Pasir |
| Cincin segitiga | Mahkota Bara | Sayap Bilah | Kristal Mengitar | Cincin Guntur | Sabuk Batu |
| Enam sinar | Ledakan Fajar | Letupan Angin | Bunga Es | Bintang Listrik | Duri Bumi |
| Bintang | Naga Api | Topan Raksasa | Zaman Es | Murka Langit | Gempa |

## Combo di arena

Benda yang berdiri dikenai jurus elemen lain. Simbol yang mengenainya menentukan wujudnya.

| Berdiri + pemicu | Tebasan | Ledakan | Terjangan | Pusaran |
| --- | --- | --- | --- | --- |
| Api + Angin | Slash Api | Ledakan Api | Terjang Api | Tornado Api |
| Api + Es | Slash Uap | Kabut Panas | Terjang Uap | Tornado Api |
| Api + Listrik | Slash Api Biru | Api Biru | Terjang Api Biru | Tornado Api |
| Api + Tanah | Bola Lava | Ledakan Lava | Terjang Lava | Tornado Api |
| Angin + Api | Slash Kobar | Ledakan Kobar | Terjang Kobar | Tornado Api |
| Angin + Es | Slash Beku | Ledakan Beku | Terjang Beku | Tornado Beku |
| Angin + Listrik | Slash Badai | Ledakan Badai | Terjang Badai | Badai Petir |
| Angin + Tanah | Slash Pasir | Ledakan Pasir | Terjang Pasir | Badai Pasir |
| Es + Api | Air Bah | Ledakan Air Bah | Terjang Air Bah | Tornado Beku |
| Es + Angin | Slash Serpihan | Ledakan Serpihan | Terjang Serpihan | Tornado Beku |
| Es + Listrik | Prisma Kilat | Ledakan Prisma | Terjang Prisma | Tornado Beku |
| Es + Tanah | Bongkah Salju | Ledakan Salju | Terjang Salju | Tornado Beku |
| Listrik + Api | Slash Kembang | Kembang Ledak | Terjang Kembang | Badai Petir |
| Listrik + Angin | Jaring Kilat | Ledakan Jaring | Terjang Jaring | Badai Petir |
| Listrik + Es | Slash Ranting | Petir Membeku | Terjang Ranting | Badai Petir |
| Listrik + Tanah | Slash Arus | Arus Tanah | Terjang Arus | Badai Petir |
| Tanah + Api | Slash Letusan | Letusan Batu | Terjang Letusan | Badai Pasir |
| Tanah + Angin | Badai Kerikil | Ledakan Kerikil | Terjang Kerikil | Badai Pasir |
| Tanah + Es | Slash Duri | Tembok Duri | Terjang Duri | Badai Pasir |
| Tanah + Listrik | Slash Magnet | Tembok Magnet | Terjang Magnet | Badai Pasir |

## Racikan dua elemen

Dilukis beruntun di tangan. Simbol terakhir menentukan wujudnya.

| Elemen | Garis, Lembah, dan simbol serang lain | Segitiga dan simbol tahan lain | Lingkaran, Puncak, dan simbol area lain | Zigzag dan simbol gerak lain | Simbol bantu |
| --- | --- | --- | --- | --- | --- |
| Angin + Api | Roda Api | Gapura Kobar | Hujan Percik | Sayap Bara | Kipas Api |
| Angin + Es | Kipas Salju | Tirai Salju | Pusar Salju | Luncur Angin | Napas Salju |
| Angin + Listrik | Slash Kilat | Sangkar Badai | Awan Guntur | Langkah Badai | Tongkat Guntur |
| Angin + Tanah | Ketapel Angin | Batu Melayang | Hujan Kerikil | Kapal Pasir | Sarung Kerikil |
| Api + Es | Retak Suhu | Cermin Suhu | Dua Musim | Langkah Kontras | Tongkat Dua Suhu |
| Api + Listrik | Kilat Surya | Obor Badai | Medan Percikan | Ekor Komet | Tinju Surya |
| Api + Tanah | Bom Lava | Tungku Lava | Kolam Lava | Selancar Lava | Sarung Magma |
| Es + Listrik | Jarum Kilat | Tembok Prisma | Danau Kaca | Kedip Cermin | Tongkat Kristal |
| Es + Tanah | Tombak Gunung | Benteng Es | Ladang Taring | Luncur Gletser | Palu Beku |
| Listrik + Tanah | Meriam Magnet | Paku Bumi | Lantai Magnet | Kereta Magnet | Palu Guntur |

## Racikan tiga elemen atau lebih

Jurusnya sama untuk semua simbol; simbol terakhir menambah satu sifat.

| Elemen | Jurus | Sifat yang bisa dipilih |
| --- | --- | --- |
| Angin + Api + Es | Tornado Aurora | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Listrik | Pedang Fajar | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Tanah | Meteor | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Es + Listrik | Hujan Jarum | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Es + Tanah | Bor Gletser | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Listrik + Tanah | Badai Besi | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Api + Es + Listrik | Garis Putih | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Api + Es + Tanah | Duri Obsidian | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Api + Listrik + Tanah | Palu Tempa | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Es + Listrik + Tanah | Tugu Kutub | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Es + Listrik | Tombak Langit | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Es + Tanah | Bulan Pecah | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Listrik + Tanah | Hujan Meteor | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Es + Listrik + Tanah | Seribu Pedang | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Api + Es + Listrik + Tanah | Raksasa Penjaga | Tajam, Terjaga, Luas, Lincah, Berbagi |
| Angin + Api + Es + Listrik + Tanah | Hujan Bintang | Tajam, Terjaga, Luas, Lincah, Berbagi |

## Beban gambar

Paling banyak dalam satu bingkai, dihitung dari kode. Batasnya 160 potongan, 90.000 segitiga, dan 420 partikel per detik untuk satu jurus.

| Jurus | Kode | Potongan | Segitiga | Partikel per detik | Lampu |
| --- | --- | --- | --- | --- | --- |
| Bola Api | `api:serang` | 10 | 6996 | 83 | 1 |
| Lompatan Api | `api:gerak` | 17 | 8268 | 78 | 1 |
| Semburan Api | `api:plus` | 19 | 13168 | 102 | 2 |
| Jejak Bara | `api:mata` | 6 | 2556 | 45 | 1 |
| Tongkat Membara | `api:matahari` | 20 | 12224 | 56 | 2 |
| Tiga Ranjau | `api:salju` | 48 | 24672 | 145 | 3 |
| Api Unggun | `api:semanggi` | 22 | 14520 | 59 | 1 |
| Cincin Kobar | `api:lingkaran2` | 58 | 38560 | 250 | 3 |
| Segel Pembakar | `api:salib` | 44 | 35732 | 134 | 1 |
| Mahkota Bara | `api:cincin` | 47 | 26628 | 200 | 2 |
| Slash Angin | `angin:serang` | 5 | 2388 | 58 | 1 |
| Terbang | `angin:gerak` | 8 | 4416 | 16 | 1 |
| Hembusan | `angin:plus` | 19 | 4160 | 100 | 1 |
| Putar Angin | `angin:mata` | 12 | 7012 | 73 | 1 |
| Angin Punggung | `angin:matahari` | 25 | 13224 | 58 | 1 |
| Tiga Bilah | `angin:salju` | 11 | 4388 | 16 | 1 |
| Napas Segar | `angin:semanggi` | 26 | 11828 | 79 | 1 |
| Angin Silang | `angin:lingkaran2` | 68 | 22704 | 53 | 1 |
| Segel Sunyi | `angin:salib` | 29 | 24084 | 29 | 1 |
| Sayap Bilah | `angin:cincin` | 27 | 6804 | 21 | 1 |
| Tombak Es | `es:serang` | 15 | 1228 | 71 | 1 |
| Seluncur Es | `es:gerak` | 15 | 1752 | 63 | 1 |
| Balok Luncur | `es:plus` | 21 | 8336 | 137 | 1 |
| Bayangan Es | `es:mata` | 19 | 3284 | 36 | 1 |
| Kepala Dingin | `es:matahari` | 16 | 2792 | 51 | 1 |
| Tiga Cermin | `es:salju` | 36 | 10160 | 37 | 1 |
| Embun | `es:semanggi` | 34 | 10316 | 32 | 1 |
| Cincin Beku | `es:lingkaran2` | 79 | 10922 | 85 | 2 |
| Segel Beku | `es:salib` | 28 | 3488 | 37 | 1 |
| Kristal Mengitar | `es:cincin` | 56 | 5820 | 272 | 3 |
| Tombak Petir | `petir:serang` | 33 | 10116 | 61 | 1 |
| Kedip Kilat | `petir:gerak` | 18 | 4744 | 34 | 1 |
| Tangkis Kilat | `petir:plus` | 18 | 5748 | 29 | 1 |
| Pulang Kilat | `petir:mata` | 9 | 2544 | 12 | 1 |
| Arus Cepat | `petir:matahari` | 27 | 10032 | 22 | 1 |
| Percik Pantul | `petir:salju` | 47 | 13764 | 75 | 3 |
| Kejut Jantung | `petir:semanggi` | 41 | 18932 | 39 | 2 |
| Gelombang Kejut | `petir:lingkaran2` | 76 | 21428 | 98 | 2 |
| Segel Petir | `petir:salib` | 70 | 23148 | 77 | 2 |
| Cincin Guntur | `petir:cincin` | 44 | 22052 | 22 | 1 |
| Bola Batu | `tanah:serang` | 12 | 9808 | 58 | 1 |
| Pilar Naik | `tanah:gerak` | 22 | 20548 | 79 | 2 |
| Ombak Tanah | `tanah:plus` | 34 | 23676 | 196 | 1 |
| Gali | `tanah:mata` | 30 | 18696 | 137 | 2 |
| Tenaga Bumi | `tanah:matahari` | 37 | 31360 | 50 | 1 |
| Batu Pijak | `tanah:salju` | 21 | 18564 | 57 | 2 |
| Batu Hangat | `tanah:semanggi` | 48 | 33720 | 90 | 2 |
| Cincin Tembok | `tanah:lingkaran2` | 59 | 45084 | 123 | 1 |
| Segel Bumi | `tanah:salib` | 37 | 20924 | 56 | 1 |
| Sabuk Batu | `tanah:cincin` | 25 | 17228 | 16 | 1 |
| Slash Kobar | `A.sapuan angin+api` | 36 | 17988 | 231 | 2 |
| Tornado Api | `A.pusaran angin+api` | 42 | 24532 | 328 | 2 |
| Terjang Beku | `A.terjang angin+es` | 31 | 3784 | 150 | 2 |
| Ledakan Badai | `A.ledakan angin+petir` | 62 | 21540 | 87 | 3 |
| Slash Pasir | `A.sapuan angin+tanah` | 12 | 9192 | 143 | 2 |
| Badai Pasir | `A.pusaran angin+tanah` | 24 | 22480 | 206 | 1 |
| Terjang Api | `A.terjang api+angin` | 32 | 15564 | 189 | 2 |
| Terjang Uap | `A.terjang api+es` | 49 | 14868 | 204 | 2 |
| Terjang Api Biru | `A.terjang api+petir` | 54 | 20976 | 214 | 1 |
| Terjang Lava | `A.terjang api+tanah` | 53 | 24604 | 213 | 2 |
| Terjang Serpihan | `A.terjang es+angin` | 32 | 4344 | 150 | 2 |
| Terjang Air Bah | `A.terjang es+api` | 42 | 10176 | 200 | 2 |
| Terjang Prisma | `A.terjang es+petir` | 42 | 7656 | 159 | 2 |
| Terjang Salju | `A.terjang es+tanah` | 41 | 12616 | 174 | 2 |
| Terjang Jaring | `A.terjang petir+angin` | 40 | 12004 | 149 | 2 |
| Terjang Kembang | `A.terjang petir+api` | 42 | 17544 | 193 | 2 |
| Terjang Ranting | `A.terjang petir+es` | 42 | 6324 | 155 | 2 |
| Terjang Arus | `A.terjang petir+tanah` | 35 | 17136 | 183 | 2 |
| Terjang Kerikil | `A.terjang tanah+angin` | 20 | 14048 | 165 | 2 |
| Terjang Letusan | `A.terjang tanah+api` | 41 | 23836 | 213 | 2 |
| Terjang Duri | `A.terjang tanah+es` | 41 | 12616 | 174 | 2 |
| Terjang Magnet | `A.terjang tanah+petir` | 28 | 14908 | 168 | 2 |
| Hujan Percik | `R.area angin+api` | 32 | 16720 | 298 | 3 |
| Kipas Salju | `R.serang angin+es` | 36 | 5840 | 186 | 1 |
| Luncur Angin | `R.gerak angin+es` | 15 | 3784 | 100 | 1 |
| Sangkar Badai | `R.tahan angin+petir` | 30 | 9632 | 128 | 1 |
| Tongkat Guntur | `R.bantu angin+petir` | 15 | 8728 | 61 | 1 |
| Hujan Kerikil | `R.area angin+tanah` | 44 | 21664 | 316 | 1 |
| Retak Suhu | `R.serang api+es` | 28 | 9000 | 138 | 2 |
| Langkah Kontras | `R.gerak api+es` | 61 | 13780 | 202 | 1 |
| Obor Badai | `R.tahan api+petir` | 38 | 22066 | 140 | 2 |
| Tinju Surya | `R.bantu api+petir` | 33 | 22352 | 49 | 2 |
| Kolam Lava | `R.area api+tanah` | 65 | 29608 | 207 | 2 |
| Jarum Kilat | `R.serang es+petir` | 15 | 6076 | 76 | 1 |
| Kedip Cermin | `R.gerak es+petir` | 41 | 9944 | 82 | 3 |
| Benteng Es | `R.tahan es+tanah` | 40 | 12116 | 74 | 2 |
| Palu Beku | `R.bantu es+tanah` | 62 | 28722 | 122 | 3 |
| Lantai Magnet | `R.area petir+tanah` | 34 | 20236 | 146 | 1 |
| Tornado Aurora | `R.serang angin+api+es` | 76 | 28888 | 344 | 2 |
| Hujan Jarum | `R.serang angin+es+petir` | 140 | 18028 | 176 | 1 |
| Garis Putih | `R.serang api+es+petir` | 34 | 13100 | 158 | 2 |
| Tugu Kutub | `R.serang es+petir+tanah` | 78 | 32932 | 145 | 3 |
| Bulan Pecah | `R.serang angin+api+es+tanah` | 90 | 50574 | 397 | 3 |
| Raksasa Penjaga | `R.serang api+es+petir+tanah` | 83 | 50404 | 144 | 3 |
| Tembok Api | `api:tahan` | 14 | 7332 | 81 | 1 |
| Pilar Api | `api:puncak` | 27 | 19256 | 89 | 2 |
| Tungku | `api:kotak` | 26 | 18384 | 101 | 2 |
| Tetes Lava | `api:ketupat` | 43 | 25080 | 98 | 3 |
| Jubah Api | `api:segilima` | 16 | 10152 | 59 | 1 |
| Bom Waktu | `api:jampasir` | 15 | 11196 | 35 | 1 |
| Roket Api | `api:bintang4` | 46 | 34008 | 196 | 3 |
| Palu Matahari | `api:permata` | 68 | 49088 | 230 | 3 |
| Kubah Bara | `api:segienam` | 71 | 35304 | 103 | 1 |
| Ledakan Fajar | `api:sinar8` | 51 | 36108 | 70 | 2 |
| Pelindung Angin | `angin:tahan` | 12 | 5032 | 33 | 1 |
| Angin Naik | `angin:puncak` | 10 | 3964 | 83 | 1 |
| Ruang Hampa | `angin:kotak` | 51 | 17012 | 34 | 1 |
| Tekanan Langit | `angin:ketupat` | 47 | 26360 | 117 | 2 |
| Kulit Angin | `angin:segilima` | 11 | 5652 | 21 | 1 |
| Angin Kemarin | `angin:jampasir` | 15 | 6036 | 28 | 1 |
| Lompat Awan | `angin:bintang4` | 34 | 20352 | 39 | 1 |
| Kapak Langit | `angin:permata` | 32 | 8792 | 187 | 3 |
| Kubah Angin | `angin:segienam` | 32 | 16680 | 71 | 1 |
| Letupan Angin | `angin:sinar8` | 15 | 8440 | 186 | 2 |
| Dinding Es | `es:tahan` | 42 | 1920 | 91 | 1 |
| Taring Es | `es:puncak` | 50 | 7398 | 245 | 1 |
| Peti Es | `es:kotak` | 17 | 2984 | 40 | 2 |
| Stalaktit | `es:ketupat` | 14 | 2676 | 44 | 1 |
| Zirah Es | `es:segilima` | 28 | 9380 | 45 | 1 |
| Detik Beku | `es:jampasir` | 66 | 6876 | 24 | 1 |
| Tangga Es | `es:bintang4` | 56 | 17832 | 67 | 1 |
| Bongkah Langit | `es:permata` | 70 | 9106 | 141 | 2 |
| Kubah Kristal | `es:segienam` | 58 | 5300 | 51 | 1 |
| Bunga Es | `es:sinar8` | 112 | 14636 | 213 | 2 |
| Pagar Petir | `petir:tahan` | 34 | 21534 | 47 | 1 |
| Menara Petir | `petir:puncak` | 26 | 12658 | 50 | 2 |
| Kurungan Kilat | `petir:kotak` | 42 | 18592 | 52 | 1 |
| Kilat Pemburu | `petir:ketupat` | 41 | 12036 | 50 | 3 |
| Perisai Statis | `petir:segilima` | 25 | 7188 | 15 | 1 |
| Gema Kilat | `petir:jampasir` | 21 | 16972 | 11 | 1 |
| Langkah Kilat | `petir:bintang4` | 15 | 6916 | 32 | 2 |
| Tombak Guntur | `petir:permata` | 94 | 38388 | 76 | 2 |
| Sangkar Petir | `petir:segienam` | 95 | 38584 | 24 | 1 |
| Bintang Listrik | `petir:sinar8` | 151 | 55320 | 237 | 3 |
| Tembok Tanah | `tanah:tahan` | 24 | 21176 | 67 | 1 |
| Panggung Batu | `tanah:puncak` | 32 | 29580 | 75 | 2 |
| Benteng Kecil | `tanah:kotak` | 48 | 42432 | 84 | 1 |
| Batu Runtuh | `tanah:ketupat` | 42 | 32328 | 150 | 2 |
| Kulit Batu | `tanah:segilima` | 15 | 12216 | 49 | 1 |
| Pasir Waktu | `tanah:jampasir` | 13 | 8720 | 43 | 1 |
| Ketapel Batu | `tanah:bintang4` | 36 | 28356 | 125 | 2 |
| Palu Gunung | `tanah:permata` | 67 | 44514 | 158 | 2 |
| Kubah Batu | `tanah:segienam` | 33 | 29172 | 78 | 1 |
| Duri Bumi | `tanah:sinar8` | 53 | 28288 | 176 | 2 |
| Ledakan Kobar | `A.ledakan angin+api` | 26 | 15612 | 93 | 3 |
| Slash Beku | `A.sapuan angin+es` | 15 | 2988 | 103 | 2 |
| Tornado Beku | `A.pusaran angin+es` | 75 | 9784 | 191 | 2 |
| Terjang Badai | `A.terjang angin+petir` | 24 | 7792 | 149 | 2 |
| Ledakan Pasir | `A.ledakan angin+tanah` | 55 | 41980 | 87 | 3 |
| Slash Api | `A.sapuan api+angin` | 36 | 17988 | 231 | 2 |
| Slash Uap | `A.sapuan api+es` | 46 | 18588 | 273 | 2 |
| Slash Api Biru | `A.sapuan api+petir` | 76 | 31444 | 275 | 1 |
| Bola Lava | `A.sapuan api+tanah` | 50 | 26260 | 160 | 1 |
| Slash Serpihan | `A.sapuan es+angin` | 89 | 6396 | 190 | 2 |
| Air Bah | `A.sapuan es+api` | 36 | 10092 | 254 | 1 |
| Prisma Kilat | `A.sapuan es+petir` | 59 | 20368 | 218 | 2 |
| Bongkah Salju | `A.sapuan es+tanah` | 63 | 14472 | 183 | 1 |
| Jaring Kilat | `A.sapuan petir+angin` | 74 | 24320 | 50 | 1 |
| Slash Kembang | `A.sapuan petir+api` | 50 | 21992 | 192 | 2 |
| Slash Ranting | `A.sapuan petir+es` | 29 | 6992 | 85 | 2 |
| Slash Arus | `A.sapuan petir+tanah` | 26 | 13196 | 152 | 2 |
| Badai Kerikil | `A.sapuan tanah+angin` | 31 | 24744 | 167 | 2 |
| Slash Letusan | `A.sapuan tanah+api` | 43 | 24792 | 243 | 2 |
| Slash Duri | `A.sapuan tanah+es` | 22 | 9792 | 112 | 2 |
| Slash Magnet | `A.sapuan tanah+petir` | 26 | 13196 | 123 | 2 |
| Roda Api | `R.serang angin+api` | 22 | 12196 | 152 | 1 |
| Sayap Bara | `R.gerak angin+api` | 34 | 20684 | 115 | 1 |
| Tirai Salju | `R.tahan angin+es` | 20 | 6604 | 171 | 1 |
| Napas Salju | `R.bantu angin+es` | 31 | 8732 | 153 | 1 |
| Awan Guntur | `R.area angin+petir` | 26 | 11340 | 115 | 1 |
| Ketapel Angin | `R.serang angin+tanah` | 45 | 34032 | 163 | 2 |
| Kapal Pasir | `R.gerak angin+tanah` | 29 | 13376 | 216 | 1 |
| Cermin Suhu | `R.tahan api+es` | 36 | 16400 | 132 | 1 |
| Tongkat Dua Suhu | `R.bantu api+es` | 13 | 9524 | 82 | 1 |
| Medan Percikan | `R.area api+petir` | 60 | 28068 | 164 | 1 |
| Bom Lava | `R.serang api+tanah` | 47 | 31124 | 170 | 1 |
| Selancar Lava | `R.gerak api+tanah` | 50 | 25780 | 222 | 1 |
| Tembok Prisma | `R.tahan es+petir` | 40 | 6308 | 87 | 1 |
| Tongkat Kristal | `R.bantu es+petir` | 55 | 14060 | 53 | 1 |
| Ladang Taring | `R.area es+tanah` | 54 | 12256 | 152 | 2 |
| Meriam Magnet | `R.serang petir+tanah` | 28 | 14384 | 77 | 1 |
| Kereta Magnet | `R.gerak petir+tanah` | 52 | 19348 | 162 | 1 |
| Pedang Fajar | `R.serang angin+api+petir` | 66 | 28056 | 280 | 2 |
| Bor Gletser | `R.serang angin+es+tanah` | 67 | 26900 | 264 | 1 |
| Duri Obsidian | `R.serang api+es+tanah` | 79 | 52160 | 159 | 3 |
| Tombak Langit | `R.serang angin+api+es+petir` | 82 | 30972 | 164 | 3 |
| Hujan Meteor | `R.serang angin+api+petir+tanah` | 120 | 69628 | 360 | 2 |
| Hujan Api | `api:area` | 21 | 11592 | 256 | 2 |
| Cambuk Bara | `api:silang` | 45 | 20012 | 126 | 2 |
| Kait Api | `api:sabit` | 37 | 19800 | 68 | 2 |
| Cap Api | `api:bidik` | 8 | 3948 | 36 | 1 |
| Pusar Bara | `api:spiral` | 39 | 27644 | 153 | 3 |
| Benteng Api | `api:segitiga2` | 92 | 50112 | 170 | 2 |
| Sumbu Api | `api:sabit2` | 54 | 40044 | 172 | 3 |
| Serigala Bara | `api:gerbang` | 48 | 29596 | 186 | 2 |
| Tiga Pusar Api | `api:pusar3` | 54 | 30528 | 198 | 1 |
| Naga Api | `api:bintang` | 84 | 56790 | 215 | 2 |
| Tornado | `angin:area` | 18 | 6436 | 75 | 1 |
| Tebas Ganda | `angin:silang` | 11 | 4968 | 80 | 1 |
| Hirup | `angin:sabit` | 16 | 6200 | 105 | 1 |
| Bisik Angin | `angin:bidik` | 6 | 2216 | 31 | 1 |
| Mata Topan | `angin:spiral` | 57 | 30212 | 202 | 1 |
| Dinding Badai | `angin:segitiga2` | 19 | 6820 | 120 | 1 |
| Tali Angin | `angin:sabit2` | 23 | 12776 | 30 | 1 |
| Elang Angin | `angin:gerbang` | 15 | 15412 | 68 | 1 |
| Tiga Tornado | `angin:pusar3` | 40 | 14804 | 105 | 1 |
| Topan Raksasa | `angin:bintang` | 75 | 45916 | 247 | 1 |
| Duri Es | `es:area` | 49 | 2532 | 75 | 2 |
| Sabit Beku | `es:silang` | 21 | 3752 | 73 | 1 |
| Rantai Es | `es:sabit` | 32 | 12960 | 37 | 2 |
| Kunci Es | `es:bidik` | 7 | 3056 | 36 | 1 |
| Napas Beku | `es:spiral` | 33 | 4936 | 80 | 1 |
| Tembok Gletser | `es:segitiga2` | 54 | 19914 | 40 | 1 |
| Jembatan Es | `es:sabit2` | 61 | 24564 | 90 | 1 |
| Penjaga Es | `es:gerbang` | 37 | 7500 | 67 | 2 |
| Tiga Pusar Salju | `es:pusar3` | 75 | 15912 | 176 | 1 |
| Zaman Es | `es:bintang` | 140 | 18150 | 284 | 1 |
| Sambaran | `petir:area` | 39 | 12428 | 56 | 2 |
| Cakar Kilat | `petir:silang` | 66 | 19488 | 64 | 2 |
| Tali Petir | `petir:sabit` | 15 | 4604 | 18 | 1 |
| Tanda Petir | `petir:bidik` | 11 | 4724 | 35 | 1 |
| Kumparan | `petir:spiral` | 44 | 15892 | 82 | 2 |
| Pagar Ganda | `petir:segitiga2` | 77 | 35384 | 88 | 1 |
| Rantai Petir | `petir:sabit2` | 79 | 28228 | 101 | 1 |
| Bola Penjaga | `petir:gerbang` | 27 | 6232 | 18 | 1 |
| Tiga Pusar Plasma | `petir:pusar3` | 64 | 18820 | 31 | 1 |
| Murka Langit | `petir:bintang` | 132 | 46608 | 129 | 2 |
| Hentakan Tanah | `tanah:area` | 59 | 52548 | 122 | 2 |
| Tinju Batu | `tanah:silang` | 28 | 21180 | 66 | 2 |
| Panggil Batu | `tanah:sabit` | 20 | 14908 | 83 | 2 |
| Beban Batu | `tanah:bidik` | 9 | 4736 | 41 | 1 |
| Pasir Hisap | `tanah:spiral` | 84 | 39164 | 74 | 1 |
| Tembok Raksasa | `tanah:segitiga2` | 60 | 53040 | 182 | 1 |
| Retakan | `tanah:sabit2` | 97 | 74920 | 222 | 3 |
| Golem | `tanah:gerbang` | 67 | 54904 | 89 | 2 |
| Tiga Pusar Pasir | `tanah:pusar3` | 54 | 23868 | 166 | 1 |
| Gempa | `tanah:bintang` | 151 | 85506 | 315 | 3 |
| Terjang Kobar | `A.terjang angin+api` | 31 | 15004 | 189 | 2 |
| Ledakan Beku | `A.ledakan angin+es` | 31 | 6006 | 87 | 3 |
| Slash Badai | `A.sapuan angin+petir` | 19 | 6392 | 90 | 2 |
| Badai Petir | `A.pusaran angin+petir` | 66 | 28840 | 110 | 1 |
| Terjang Pasir | `A.terjang angin+tanah` | 17 | 12368 | 167 | 2 |
| Ledakan Api | `A.ledakan api+angin` | 27 | 15916 | 93 | 3 |
| Kabut Panas | `A.ledakan api+es` | 10 | 7932 | 142 | 1 |
| Api Biru | `A.ledakan api+petir` | 72 | 30508 | 167 | 2 |
| Ledakan Lava | `A.ledakan api+tanah` | 63 | 49024 | 91 | 3 |
| Ledakan Serpihan | `A.ledakan es+angin` | 32 | 6916 | 87 | 3 |
| Ledakan Air Bah | `A.ledakan es+api` | 39 | 13656 | 91 | 3 |
| Ledakan Prisma | `A.ledakan es+petir` | 75 | 19584 | 85 | 3 |
| Ledakan Salju | `A.ledakan es+tanah` | 68 | 40024 | 85 | 3 |
| Ledakan Jaring | `A.ledakan petir+angin` | 63 | 22100 | 87 | 3 |
| Kembang Ledak | `A.ledakan petir+api` | 75 | 56088 | 183 | 2 |
| Petir Membeku | `A.ledakan petir+es` | 51 | 7772 | 72 | 2 |
| Arus Tanah | `A.ledakan petir+tanah` | 128 | 53100 | 177 | 3 |
| Ledakan Kerikil | `A.ledakan tanah+angin` | 56 | 42540 | 87 | 3 |
| Letusan Batu | `A.ledakan tanah+api` | 65 | 47264 | 267 | 3 |
| Tembok Duri | `A.ledakan tanah+es` | 59 | 11464 | 91 | 2 |
| Tembok Magnet | `A.ledakan tanah+petir` | 50 | 31588 | 50 | 2 |
| Gapura Kobar | `R.tahan angin+api` | 29 | 22652 | 123 | 1 |
| Kipas Api | `R.bantu angin+api` | 30 | 21096 | 74 | 2 |
| Pusar Salju | `R.area angin+es` | 48 | 4548 | 151 | 3 |
| Slash Kilat | `R.serang angin+petir` | 38 | 11132 | 121 | 1 |
| Langkah Badai | `R.gerak angin+petir` | 38 | 12088 | 156 | 1 |
| Batu Melayang | `R.tahan angin+tanah` | 33 | 23724 | 112 | 2 |
| Sarung Kerikil | `R.bantu angin+tanah` | 31 | 29344 | 99 | 1 |
| Dua Musim | `R.area api+es` | 60 | 14636 | 296 | 3 |
| Kilat Surya | `R.serang api+petir` | 25 | 15696 | 140 | 1 |
| Ekor Komet | `R.gerak api+petir` | 43 | 17628 | 154 | 1 |
| Tungku Lava | `R.tahan api+tanah` | 34 | 27328 | 168 | 1 |
| Sarung Magma | `R.bantu api+tanah` | 71 | 49348 | 216 | 3 |
| Danau Kaca | `R.area es+petir` | 50 | 11392 | 136 | 1 |
| Tombak Gunung | `R.serang es+tanah` | 31 | 12844 | 101 | 1 |
| Luncur Gletser | `R.gerak es+tanah` | 64 | 15388 | 232 | 1 |
| Paku Bumi | `R.tahan petir+tanah` | 97 | 37032 | 97 | 2 |
| Palu Guntur | `R.bantu petir+tanah` | 63 | 34192 | 95 | 3 |
| Meteor | `R.serang angin+api+tanah` | 103 | 76588 | 401 | 3 |
| Badai Besi | `R.serang angin+petir+tanah` | 46 | 34796 | 117 | 2 |
| Palu Tempa | `R.serang api+petir+tanah` | 118 | 84384 | 336 | 3 |
| Hujan Bintang | `R.serang angin+api+es+petir+tanah` | 119 | 53680 | 411 | 3 |
| Seribu Pedang | `R.serang angin+es+petir+tanah` | 150 | 63420 | 196 | 2 |

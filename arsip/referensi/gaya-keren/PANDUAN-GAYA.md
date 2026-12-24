# Panduan gaya "keren indah"

Arman memilih gaya ini 24 Desember 2026 ("Rework jadi keren indah"). Panduan ini ditulis Claude dari gambar contoh; angka di sini patokan desain, bukan permintaan Arman dan belum diuji di Roblox.

Contoh: `satuan/` (gambar jadi), `sumber/` (kode three.js). Bagian yang bisa dipakai ulang ada di `sumber/cool.js`: `shardGeo` dan `crag` (batu), `needle` (menara), `bladeGate` (gerbang), `cloth` (kain), `wanderer` (penjelajah).

## Rasa yang dicari

Megah, tajam, anggun. Pemain merasa kecil di tempat kuno yang besar. Tetap indah: langit berwarna, cahaya hangat, detail emas atau perak. Bukan horor, bukan suram, tanpa darah dan tengkorak.

## Lima ciri utama

1. **Siluet runcing ke atas.** Bangunan, batu, telinga, tanduk, dan ujung kain berakhir lancip. Tes: hitamkan bentuknya, harus langsung dikenali.
2. **Bidang datar bersegi.** Batu dan bangunan memakai 5 sampai 8 sisi dengan flat shading, bukan bulat mulus.
3. **Jangkung.** Tinggi menang atas lebar.
4. **Skala raksasa.** Selalu ada benda besar di belakang dan benda kecil sebagai pembanding.
5. **Satu cahaya kuat, satu aksen menyala.** Cahaya utama dari belakang atau samping, lalu satu warna menyala per biome.

## Bangunan (rumah dan toko)

- Denah segi 6 atau 8, atau kotak dengan sudut dipotong. Badan mengecil sekitar 12-15% tiap tingkat.
- Tinggi rumah biasa 1,8-2,5 x lebarnya. Menara 5-8 x lebarnya.
- Atap: kerucut segi delapan atau pelana curam (60 derajat ke atas), ujung diberi jarum logam. Tinggi atap 40-60% badan.
- Sirip penopang tipis di sudut, melebar di bawah dan runcing di atas.
- Jendela: celah tegak sempit yang menyala, tinggi 5-8 x lebar, disusun berselang. Pintu: tinggi, ujung lancip.
- Lis logam tipis di tiap pergantian tingkat, sekitar 3-5% tinggi tingkat.
- Toko tetap terbaca sebagai toko: kanopi kain runcing seperti sayap atau layar, tiang ramping, papan nama logam berbentuk ikon, barang jualan ditata tegak. Tanpa garis merah putih.
- Tiap biome punya siluet atap sendiri, supaya tidak semuanya jadi menara yang sama.

## Batu, tanah, pohon

- Batu: gugusan prisma lancip searah, bukan bola. Kristal: gugusan prisma yang memancar dari satu titik.
- Pohon: batang meliuk dan tertiup angin, tajuk berupa beberapa lempeng tipis bertingkat, bukan bola daun.
- Air terjun: tipis dan sangat panjang.

## Karakter manusia

- Tinggi 7,5-8 kepala, pinggang ramping, bahu lebar oleh pelindung berlapis.
- Satu kain besar yang bergerak (jubah, mantel) sebagai bentuk utama, dengan tepi emas atau perak.
- Satu benda tegak tinggi (tombak, tongkat).
- Wajah: topeng bersegi, tudung, atau menghadap jauh. Tanpa mata besar dan pipi merah.

## Makhluk

- Mulai dari anatomi hewan aslinya, lalu besarkan satu ciri jadi mahkota: tanduk, kristal, sirip, surai.
- Kepala kecil dibanding badan: 1/6 sampai 1/8 panjang badan, bukan 1/3. Moncong lebih panjang, dada dan bahu kuat, kaki jelas sendinya.
- Mata kecil, sipit, di bawah tulang alis yang miring. Warna menyala tanpa pupil besar dan tanpa kilau bulat. Mata sekitar 1/10 lebar kepala.
- Mulut garis tipis atau tertutup. Taring boleh, tapi penghuni dunia tidak menyerang, jadi posenya tenang dan berwibawa, bukan mengamuk.
- Permukaan berlapis: sisik, helai bulu searah, lempeng. Tanda menyala tipis di dahi atau punggung mengikuti warna biome.
- Pose: berjalan, melayang, menoleh. Kamera rendah.
- Makhluk kecil juga bisa keren: ramping, tajam, waspada. Tidak perlu galak.

## Warna per biome

| Biome | Dasar | Bangunan | Logam | Aksen menyala | Cahaya |
|---|---|---|---|---|---|
| Pulau langit | batu ungu cokelat `#5A5560`, rumput `#5F7F33` | putih gading `#E6DCCF`, atap biru `#24557A` | emas `#E0A83E` | kuning `#FFD08A` | fajar oranye dari belakang, langit biru `#143A78` |
| Hutan bercahaya | tanah `#1F4640`, kulit kayu ungu `#5A4F74` | ungu gelap `#4A4668`, atap `#1F6A64` | perunggu hijau `#A8C088` | cyan `#5FF0E0`, sedikit ungu `#C08CFF`, jendela hangat `#FFC070` | bulan dari sela pohon, kabut hijau biru |
| Negeri es | batu `#2C3750`, salju `#DFEAFF` | biru baja `#4D5E84`, atap `#4E6FA0` | perak `#A9C4E6` | biru es `#8FE4FF`, jendela hangat `#FFC27A` | bulan dan aurora hijau ungu |
| Gurun jam pasir | pasir `#C47A48`, tebing `#8F4A34` | batu pasir `#D6A272`, atap merah tua `#70282C` | emas `#D89A3C` | toska `#6FFFE8`, jendela hangat `#FFC070` | matahari rendah besar, langit ungu ke oranye |
| Laut dalam | pasir `#33707E`, batu `#24465E` | batu laut `#7FA8B0`, atap mutiara `#D4E8EA` | tembaga hijau `#6FB8A0` | toska terang `#9FFFF0`, jendela hangat `#FFCF8A`, karang merah `#E0503C` | berkas cahaya dari permukaan |

Aksen menyala cukup 3-5% dari gambar. Satu warna hangat kecil di tengah biome dingin, atau sebaliknya, membuatnya hidup. Warna tabel ini diambil dari kode gambar kelima biome; di gambar tampak bergeser karena cahaya.

### Bentuk khas tiap biome

- **Pulau langit:** menara gading, pulau berujung runcing, tangga batu melayang, pohon merah bertajuk lempeng.
- **Hutan bercahaya:** batang raksasa berusuk, pohon induk yang memeluk gerbang, jamur bertingkat bertudung tipis lancip, rusa bertanduk cahaya.
- **Negeri es:** benteng biru baja, patung penjaga, tugu bercahaya, gugusan kristal es.
- **Gurun jam pasir:** jam pasir segi delapan, tiang beratap kerucut, piramida berujung emas, tebing prisma, bukit pasir berpunggung tajam.
- **Laut dalam:** kota menara mutiara, jembatan patah, ubur-ubur bertudung runcing, karang seperti tanduk, helai rumput laut panjang.

## Siang dan malam

Ditambahkan 25 Desember 2026. Arman suka hutannya, tapi bertanya bagaimana neonnya saat terang: "harus pikirkan lightiningnya ketika siang akan gimana". Aturan ini berlaku untuk semua model yang punya bagian menyala, termasuk makhluk. Angkanya patokan desain dari simulasi, belum diuji di Roblox.

**Aturan dasar:** tiap bagian menyala punya dua wujud. Siang ia bahan biasa yang kena matahari. Saat senja nyalanya naik pelan. Malam ia menyala penuh. Tidak ada yang tampak neon di bawah matahari, kecuali api.

### Jenis bagian menyala

Tiap bagian menyala adalah mesh sendiri, dengan akhiran nama `_Nyala_<jenis>`. Bagian biasa berakhiran `_Badan`. Satu mesh hanya berisi satu jenis.

| Jenis | Isinya | Wujud siang | Warna siang | Bahan siang | Mulai sampai penuh |
|---|---|---|---|---|---|
| `jamur` | bawah tudung jamur | krem pucat | `#F6ECD8` | SmoothPlastic | 17.20 - 18.10 |
| `lampu` | lampion, lentera, ujung sulur | kaca kuning padam | `#D9B57C` | Glass | 17.30 - 18.10 |
| `jendela` | celah jendela, garis pintu | kaca gelap | per biome, lihat bawah | Glass | 17.35 - 18.25 |
| `bunga` | bunga, buah, barang jualan | warnanya sendiri | sama dengan malam | SmoothPlastic | 17.50 - 18.35 |
| `kunang` | kunang-kunang, serbuk cahaya | hilang | tembus penuh | Neon | 17.55 - 18.50 |
| `bulan` | bola bulan, mutiara | batu atau mutiara pucat | `#E9E9DF` | Marble | 18.00 - 19.00 |
| `kristal` | kristal, inti, mahkota | bening, memantulkan matahari | warna malam dicampur 62% putih, tembus 12% | Glass | 18.00 - 19.00 |
| `pasir` | pasir jam raksasa | pasir emas biasa | `#F0C06A` | Sand | 18.00 - 19.00 |
| `rune` | garis rune, garis akar, tugu | ukiran batu | per biome, lihat bawah | Slate | 18.05 - 19.05 |
| `air` | percik, riak, gelembung | air biasa | warna malam dicampur 62% putih | Glass | 18.10 - 19.10 |
| `sihir` | busur cahaya gerbang, aurora | hampir tak terlihat | tembus 90% | Neon | 18.10 - 19.20 |
| `api` | obor, api unggun | tetap menyala | sama dengan malam | Neon | selalu |

Pagi memakai jadwal yang sama dibalik: penuh sampai sekitar 05.00, padam sebelum 06.40.

| Biome | Ukiran rune siang | Kaca jendela siang | Rumput atau tanah siang | Langit siang |
|---|---|---|---|---|
| Pulau langit | `#D8CCB2` | `#48647A` | rumput `#5F7F33` | belum dicoba |
| Hutan bercahaya | `#A9A2B6` | `#3D5A50` | `#3D6C2E` ke `#76A246` | `#2F86CC` ke `#D6EEE6` |
| Negeri es | `#CBD9EC` | `#56708E` | belum dicoba | belum dicoba |
| Gurun jam pasir | `#ECD29C` | `#5E3E34` | belum dicoba | belum dicoba |
| Laut dalam | `#BCDCCF` | `#2C5464` | belum dicoba | belum dicoba |

- Yang pertama menyala jamur dan lampu, lalu jendela, kunang-kunang, kristal, dan terakhir rune.
- Di dalam gua dan terowongan nyala siang tidak padam penuh, sisakan 40-50% pada lampu dan kristalnya, sedangkan garis rune di mulutnya tetap padam.
- Bagian bawah yang gelap saat siang, seperti bawah tudung jamur, perlu warna terang supaya tidak tampak kehijauan oleh pantulan rumput.
- Untuk makhluk: tanda di dahi atau punggung ikut `rune`, mata dan tanduk bercahaya ikut `kristal`, dan makhluk penerang seperti ikan lentera ikut `lampu`.

### Cara di Roblox

- `Material`, `Color`, dan `Transparency` MeshPart bisa diganti skrip. Neon tidak punya angka terang, jadi waktu senja skrip mengganti bahan ke Neon saat warnanya masih gelap, lalu menaikkan warnanya pelan.
- Neon tidak menerangi benda lain. Cahaya di tanah perlu `PointLight` sendiri: tanpa bayangan, hanya yang dekat pemain, dan tidak lebih dari sekitar enam sekaligus di HP.
- Jalankan di tiap perangkat, bukan di server. Jam dihitung dari `workspace:GetServerTimeNow()`, jadi semua pemain melihat jam yang sama tanpa kiriman data.
- Hitung ulang hanya saat senja dan fajar, sekitar empat kali sedetik. Siang dan malam penuh tidak ada kerja.
- Yang ikut berubah: `Lighting.ClockTime`, warna `Atmosphere`, `Bloom.Intensity` (siang kecil, malam lebih besar), dan `SunRaysEffect` (siang saja).
- Pilihan lain: `SurfaceAppearance` sekarang punya `EmissiveStrength` dan `EmissiveTint` yang bisa diubah skrip dan nyalanya naik mulus, tapi perlu gambar topeng untuk tiap mesh dan tidak memakai warna titik seperti model kita. Neon dulu, ini cadangan.
- Contoh skripnya: `aset/keren/sumber/roblox/SiangMalam.client.luau`, belum dijalankan di Roblox.

## Gaya halus dan ringan (draf, 25 Des 2026)

Arman tidak mau low poly untuk aset, monster, dan hewan. Bagian ini menggantikan anjuran flat shading dan bidang besar di bawah. Gambarnya: `aset/keren/halus/gambar/`, angkanya: `aset/keren/halus/ringan/BERAT.md`. Masih menunggu persetujuan Arman, dan belum dites di Roblox atau HP.

**Tampilan**

- Bentuk membulat dan menyatu, tanpa sudut yang kelihatan di siluet. Kristal boleh tetap bersegi.
- Tetap keren indah: megah, anggun, warna dalam. Bukan imut, bukan foto.
- Permukaan punya bahan yang terbaca: kulit kayu, lumut, batu, kulit jamur, bulu.

**Cara menghemat**

1. Buat bentuk halus dulu, lalu sederhanakan. Buang dulu lekuk kecil (alur kulit kayu, gerigi lumut) dari bentuknya, supaya segitiga habis di siluet dan lengkung besar.
2. Titipkan arah permukaan dari bentuk halus ke titik mesh hemat, diratakan 0,3 sampai 0,8 stud. Bayangannya jadi lembut walau segitiganya sedikit.
3. Detail kecil datang dari tekstur warna dan normal yang berulang. Dipasang sebagai `MaterialVariant`, jadi mesh tidak perlu UV sendiri dan satu tekstur dipakai banyak model.
4. Pahatan yang khas (huruf rune) dipanggang jadi tekstur dan ditempel sebagai lembar tipis yang mengikuti batu.
5. Daun, pakis, rumput, dan bunga memakai satu gambar gabungan 1024. Daun: kartu dua segitiga dengan arah permukaan mengikuti tajuk. Rumput: petak 7x7 stud berisi 30 kartu, dimiringkan mengikuti tanah.
6. Satu mesh dipakai ulang dengan ukuran dan arah lain. Jangan unggah salinan.
7. Bayangan dalam (AO) dan variasi warna disimpan di warna titik, bukan tekstur.

**Batas berat per model**

| Jenis | Segitiga |
|---|---|
| Ikon biome (pohon induk) | sampai 13.000 |
| Benda besar (pohon latar, jamur besar, altar) | 3.000 sampai 5.500 |
| Benda sedang (batu berdiri, jamur sedang) | 1.000 sampai 3.000 |
| Benda kecil (batu, jamur mini) | 400 sampai 800 |
| Tumbuhan sebaran (pakis, bunga, petak rumput) | 20 sampai 150 |
| Satu pemandangan | sekitar 200.000 |

Tekstur: 512 untuk kulit kayu, batu, dan tanah; 256 untuk lumut dan kulit jamur; 1024 hanya gambar gabungan. Hewan boleh punya tekstur sendiri karena dilihat dekat.

**Yang dikatakan dokumentasi Roblox (dibaca 25 Des, sebagian salinan 20-21 Des)**

- Satu mesh paling banyak 20.000 segitiga dan satu bahan.
- Mesh yang sama digambar sekaligus kalau `SurfaceAppearance`-nya sama, atau bahannya sama saat tidak memakai `SurfaceAppearance` dan `TextureID`.
- Contoh batas untuk perangkat dasar: di bawah 1.000 draw call dan 1.000.000 segitiga. Itu contoh, bukan jaminan.
- Kebanyakan gambar cukup 512. Ukuran 1024 memakan memori empat kali 512.
- `RenderFidelity = Automatic`: penuh di bawah 250 stud, sedang 250 sampai 500, terendah di atas 500. Jadi yang dekat tetap harus ringan dari modelnya.
- `Model.LevelOfDetail = SLIM` membuat versi jauh yang ringan secara otomatis. Perlu streaming dan tempat yang tersimpan di Roblox, dan tidak untuk model yang bergerak.
- Biaya `SurfaceAppearance` di HP tidak disebut. Bagian tembus pandang yang bertumpuk (rumput, daun) digambar berkali-kali, jadi ini risiko terbesar di HP.
- Matikan `CastShadow` untuk benda kecil dan rumput.

**Yang harus dites:** kepadatan rumput dan daun di HP, warna titik bersama `MaterialVariant`, dan apakah arah permukaan titipan tetap utuh setelah impor. Rumput bawaan Terrain (`Decoration`) bisa jadi pengganti kalau petak rumput terlalu berat.

## Yang ditinggalkan dari versi lucu

- Kepala besar, badan gempal, kaki pendek.
- Mata bulat besar berkilau, pipi merah, senyum.
- Bentuk membulat dan menggembung: awan bola, jamur topi bulat berbintik, pohon bola.
- Rumah pondok kayu berjendela kotak, bendera kecil warna-warni.
- Warna permen yang semuanya sama terang.

Yang tetap: isi tiap biome, gerbang rune patah, dan warna khas tiap makhluk supaya masih dikenali.

## Kalau jadi model Roblox yang ringan (versi low poly lama)

Diganti bagian "Gaya halus dan ringan" di atas. Disimpan untuk aset lama.

Yang membawa gayanya adalah siluet, proporsi, dan warna. Utamakan itu, lalu buang detail.

- Pakai flat shading dan bidang besar. Menara segi delapan cukup beberapa ratus segitiga.
- Warna di titik mesh, seperti aset dasar. Bagian menyala dipisah jadi mesh Neon.
- Lis logam: cincin bersisi 6-8. Lewati lis yang lebih tipis dari 0,1 stud karena berkedip dari jauh.
- Bulu: ganti ribuan helai dengan 20-60 gumpalan runcing di tepi siluet (leher, siku, ekor). Sisik: warna selang-seling dan beberapa baris lempeng di punggung.
- Kain: satu lembar tebal dengan 4-6 lipatan besar.
- Kristal dan batu: prisma 5-6 sisi, ujung lancip, 3-6 batang per gugusan.
- Kabut, berkas cahaya, dan bloom datang dari Lighting Roblox, jangan dimodelkan.
- Batas teknis: `aset/dasar/BATAS-ROBLOX.md`.

## Cek sebelum selesai

1. Siluet hitamnya runcing dan dikenali?
2. Tidak ada bagian menembus bagian lain atau melayang tanpa alasan? Arman minta aset tidak saling tabrakan.
3. Aksen menyala cuma satu keluarga warna?
4. Masih indah, tidak menyeramkan?
5. Desainnya asli, tidak meniru karakter atau game lain?

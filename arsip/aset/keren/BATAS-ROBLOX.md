# Batas model Roblox yang dipakai

Dibaca 24 Desember 2026 dari halaman resmi Roblox. Beberapa halaman terbaca dari salinan Oktober sampai Desember 2026, jadi cek lagi kalau ada yang berubah.

## Batas resmi

| Hal | Batas | Halaman sumber |
|---|---|---|
| Segitiga | Paling banyak 20.000 per mesh | https://create.roblox.com/docs/art/modeling/specifications |
| Bentuk | Harus tertutup rapat, tanpa muka terbalik atau setebal 0 | https://create.roblox.com/docs/art/modeling/specifications |
| Material | Satu material per mesh | https://create.roblox.com/docs/art/modeling/texture-specifications |
| Tekstur | Sampai 4096 x 4096. Aset ini tidak memakai tekstur | https://create.roblox.com/docs/art/modeling/texture-specifications |
| Impor di Studio | .fbx, .obj, .gltf, .glb. Satuan bawaan: stud | https://create.roblox.com/docs/studio/importer |
| Unggah lewat Open Cloud | .fbx, .glb, .gltf, .rbxm, sampai 20 MB sekali kirim. Hanya .fbx yang isinya bisa diperbarui | https://create.roblox.com/docs/cloud/guides/usage-assets |
| Performa | Mesh yang sama digambar sekaligus, jadi unggah tiap mesh sekali lalu duplikat | https://create.roblox.com/docs/performance-optimization/improve |

Roblox tidak menulis angka segitiga khusus untuk HP. Patokan kasar dari staf di forum: sekitar 500 ribu segitiga dan 500 draw call untuk satu pemandangan (https://devforum.roblox.com/t/3127146).

## Aset ini

- Paling berat 10.366 segitiga untuk satu bangunan utuh (Istana mutiara), dan itu terbagi ke beberapa mesh. Setengah dari semua aset di bawah 1.000 segitiga.
- 1 unit = 1 stud. Titik nol di tengah alas. Depan rumah menghadap -Z.
- Warnanya tersimpan di titik mesh (vertex color), tanpa gambar tekstur.
- Bagian yang menyala dipisah: nama mesh berakhiran `_Neon`, atau `Nyala` untuk aset satu bagian.
- `bagian/` berisi bagian yang dipakai bareng. Resep susunannya ada di `daftar-aset.json`, kolom `susunan`.

## Saran saat dipasang di Studio

1. Biarkan "Ignore Vertex Colors" mati, dan "Set Pivot to Scene Origin" menyala.
2. Set Color mesh ke putih, karena warnanya dikalikan dengan warna di titik mesh (https://devforum.roblox.com/t/3050119).
3. Set Material ke Neon untuk mesh yang menyala.
4. Collision pakai Box. Untuk rumput, bunga, dan hiasan kecil, matikan CanCollide, CanTouch, dan CanQuery.

## Yang belum diuji

- Impor ke Roblox Studio. File sudah lolos pemeriksa standar glTF, tapi itu bukan Studio.
- Tampilan warna di dalam Roblox. Dokumen Roblox tidak menjelaskan cara warna di titik mesh dibaca dari .glb, jadi bisa sedikit lebih terang atau gelap.
- Kelancaran di HP.
- Rumah dan toko tertutup baru bagian luarnya. Belum ada isi dan pintunya belum bisa dibuka.

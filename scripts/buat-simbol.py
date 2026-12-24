"""Mengambil bentuk simbol dari rancangan sihir. Bentuknya tidak pernah ditulis tangan di kode game:
kalau rancangannya berubah, jalankan lagi.
    python3 scripts/buat-simbol.py /mnt/project-files/desain/skill/mantra-elemen.json
"""
import json, sys

D = json.load(open(sys.argv[1]))
# simbol yang sudah jadi mantra -> peran di Data.PERAN; bintang disimpan untuk mantra besar
PERAN = [("garis", "serang"), ("segitiga", "tahan"), ("lingkaran", "area"), ("zigzag", "gerak"), ("puncak", "puncak"), ("silang", "silang"), ("bintang", None)]
S = {s["id"]: s for s in D["simbol"]}
L = ["--!strict", "-- Dibuat oleh scripts/buat-simbol.py dari rancangan sihir. Titik di lingkaran berjari-jari 1, y ke bawah, urut seperti digambar jempol.",
     "-- jenis = cara mengenalinya; peran = skill yang dikeluarkannya.", "local V = Vector2.new",
     "return {"]
for id, peran in PERAN:
    s = S[id]
    assert len(s["tampil"]) == 1, id + ": pengenalnya baru bisa satu goresan"
    titik = s["tampil"][0]
    if len(titik) > 40:
        titik = titik[::2] + ([] if len(titik) % 2 else [titik[-1]])
    isi = ", ".join("V(%g, %g)" % tuple(q) for q in titik)
    L.append('\t{ id = "%s", nama = "%s", jenis = "%s",%s titik = { %s } },' % (id, s["nama"].lower(), s["goresan"][0], ' peran = "%s",' % peran if peran else "", isi))
L += ["} :: { { id: string, nama: string, jenis: string, peran: string?, titik: { Vector2 } } }", ""]
open("src/shared/skill/Simbol.luau", "w").write("\n".join(L))
print(len(PERAN), "simbol")

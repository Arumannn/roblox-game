"""Mengambil bentuk dan arti simbol dari rancangan sihir. Bentuknya tidak pernah ditulis tangan di kode game:
kalau rancangannya berubah, jalankan lagi.
    python3 scripts/buat-simbol.py /mnt/project-files/desain/skill/mantra-elemen.json
"""
import json, sys

D = json.load(open(sys.argv[1]))
S = {s["id"]: s for s in D["simbol"]}
# enam simbol pertama sudah punya nama peran sendiri di kode; sisanya memakai nama simbolnya
PERAN = {"garis": "serang", "segitiga": "tahan", "lingkaran": "area", "zigzag": "gerak"}
AWAL = ["garis", "segitiga", "lingkaran", "zigzag", "puncak", "silang"]
urut = AWAL + [s["id"] for s in D["simbol"] if s["id"] not in AWAL]
jenis = lambda g: "sabit" if g == "sabit kanan" else g
L = ["--!strict", "-- Dibuat oleh scripts/buat-simbol.py dari rancangan sihir. Titik di lingkaran berjari-jari 1, y ke bawah, urut seperti digambar jempol.",
     "-- peran = skill yang dikeluarkannya; dari = peran simbol induknya, tambah = goresan yang ditambahkan di atas induk itu.",
     "-- keluarga menentukan cara keluar racikan, pemicu menentukan wujud combo arena. garis = goresannya satu per satu.", "local V = Vector2.new", "return {"]
for id in urut:
    s = S[id]
    garis = []
    for titik in s["tampil"]:
        if len(titik) > 40:
            titik = titik[::2] + ([] if len(titik) % 2 else [titik[-1]])
        garis.append("{ " + ", ".join("V(%g, %g)" % tuple(q) for q in titik) + " }")
    isi = ['id = "%s"' % id, 'nama = "%s"' % s["nama"].lower(), 'peran = "%s"' % PERAN.get(id, id)]
    if s["dari"]:
        isi.append('dari = "%s"' % PERAN.get(s["dari"], s["dari"]))
    isi += ['tambah = "%s"' % jenis(s["goresan_tambahan"]), 'keluarga = "%s"' % s["keluarga"]]
    if s["memicu"]:
        isi.append('pemicu = "%s"' % s["memicu"])
    # goresan induknya diambil dari rancangan juga, jadi simbol tanpa induk selalu satu goresan
    assert s["dari"] or len(s["goresan"]) == 1 or id == "semanggi", id
    L.append("\t{ %s, garis = { %s } }," % (", ".join(isi), ", ".join(garis)))
L += ["} :: { { id: string, nama: string, peran: string, dari: string?, tambah: string, keluarga: string, pemicu: string?, garis: { { Vector2 } } } }", ""]
open("src/shared/skill/Simbol.luau", "w").write("\n".join(L))
print(len(urut), "simbol")

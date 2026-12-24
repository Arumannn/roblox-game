#!/usr/bin/env python3
"""Ubah nomor aset arena (id.json) jadi bahan, tampilan, dan nomor model untuk Rojo.

Dijalankan setelah susun-aset.py, karena bahannya ditambahkan ke susunan/Bahan.model.json yang sama.
Arena yang belum diunggah nomornya 0; game tetap bisa disusun.
"""
import json, sys
from pathlib import Path

# nama: (bahan dasar, stud per ubin, gambar, kekasaran). Sama dengan DASAR di src/shared/arena/init.luau.
BAHAN = {
    "batu": ("Slate", 9, "batu", "kasar"), "bata": ("Brick", 8.5, "bata", "kasar"), "sirap": ("RoofShingles", 6.5, "sirap", "kasar"),
    "kayu": ("WoodPlanks", 6, "kayu", "kasar"), "kulit": ("Wood", 10, "kulit", "kasar"), "kain": ("Fabric", 4, "kain", "kasar"),
    "dedaun": ("LeafyGrass", 4.6, "dedaun", "kasar"), "lumut": ("Grass", 5.5, "lumut", "kasar"), "tanah": ("Ground", 13, "tanah", "kasar"),
    "tudung": ("Plastic", 4.5, "tudung", "kasar"), "es": ("Glacier", 11, "es", "licin"), "kristal": ("Ice", 7, "es", "licin"),
    "salju": ("Snow", 11, "salju", "kasar"), "pasir": ("Sand", 10, "pasir", "kasar"),
}
TAMPILAN = ("daun", "daun2")


def main(sumber, tujuan):
    catatan = sumber / "id.json"
    id_ = {n: v["id"] for n, v in json.loads(catatan.read_text()).items() if v.get("id")} if catatan.exists() else {}
    berkas = json.loads((sumber / "daftar.json").read_text())["berkas"]
    uri = lambda n: f"rbxassetid://{id_[n]}"

    def peta(n, r):
        return {"ColorMap": uri(f"{n}-warna.png"), "NormalMap": uri(f"{n}-normal.png"), "RoughnessMap": uri(f"{r}.png")}

    ada = lambda n, r: all(f in id_ for f in (f"{n}-warna.png", f"{n}-normal.png", f"{r}.png"))
    bahan = [{"Name": f"Arena_{n}", "ClassName": "MaterialVariant", "Properties": {"BaseMaterial": d, "StudsPerTile": s, **peta(g, r)}}
             for n, (d, s, g, r) in BAHAN.items() if ada(g, r)]
    tampilan = [{"Name": n, "ClassName": "SurfaceAppearance", "Properties": {"AlphaMode": "Transparency", **peta(n, "kasar")}}
                for n in TAMPILAN if ada(n, "kasar")]
    induk = tujuan / "Bahan.model.json"
    isi = json.loads(induk.read_text())
    isi["Children"] = [c for c in isi.get("Children", []) if not c["Name"].startswith("Arena_")] + bahan
    induk.write_text(json.dumps(isi, indent=2) + "\n")
    folder = tujuan / "arena"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "Tampilan.model.json").write_text(json.dumps({"ClassName": "Folder", "Children": tampilan}, indent=2) + "\n")
    nomor = {f[6:-4]: id_.get(f, 0) for f in berkas if f.startswith("arena-")}
    baris = ", ".join(f"{n} = {i}" for n, i in sorted(nomor.items()))
    (folder / "Nomor.luau").write_text(f"-- Dibuat oleh scripts/susun-arena.py. 0 berarti arena belum diunggah.\nreturn {{ {baris} }}\n")
    print("Arena:", baris, "| bahan", len(bahan))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))

#!/usr/bin/env python3
"""Ubah nomor aset (id.json) jadi bahan dan tampilan yang dipakai Rojo. Dijalankan sebelum `rojo build`.

Kalau aset belum diunggah, hasilnya kosong dan game tetap bisa disusun; hutannya cuma tidak muncul.
"""
import json, sys
from pathlib import Path

# nama: (bahan dasar, stud per ubin). Dipasang berulang tanpa UV, warna titik mesh tetap dipakai.
BAHAN = {
    "kulit": ("Wood", 10), "lumut": ("Grass", 5.5), "batu": ("Slate", 9),
    "tudung": ("Plastic", 4.5), "batang": ("Sandstone", 6.5),
}
# gambar khusus yang mengikuti UV mesh
TAMPILAN = {"daun": "Transparency", "rune": "Transparency", "insang": "Overlay"}


def main(sumber, tujuan):
    catatan = sumber / "id.json"
    id_ = {n: v["id"] for n, v in json.loads(catatan.read_text()).items() if v.get("id")} if catatan.exists() else {}
    lengkap = all(n in id_ for n in json.loads((sumber / "daftar.json").read_text())["berkas"])
    uri = lambda n: f"rbxassetid://{id_[n]}"
    peta = lambda n: {"ColorMap": uri(f"{n}-warna.png"), "NormalMap": uri(f"{n}-normal.png"), "RoughnessMap": uri("kasar.png")}
    bahan, tampilan = [], []
    if lengkap:
        for n, (dasar, stud) in BAHAN.items():
            bahan.append({"Name": f"Hutan_{n}", "ClassName": "MaterialVariant", "Properties": {"BaseMaterial": dasar, "StudsPerTile": stud, **peta(n)}})
        for n, alfa in TAMPILAN.items():
            tampilan.append({"Name": n, "ClassName": "SurfaceAppearance", "Properties": {"AlphaMode": alfa, **peta(n)}})
    tujuan.mkdir(parents=True, exist_ok=True)
    (tujuan / "Bahan.model.json").write_text(json.dumps({"ClassName": "MaterialService", "Children": bahan}, indent=2) + "\n")
    (tujuan / "Tampilan.model.json").write_text(json.dumps({"ClassName": "Folder", "Children": tampilan}, indent=2) + "\n")
    (tujuan / "Nomor.luau").write_text(f"-- Dibuat oleh scripts/susun-aset.py. 0 berarti aset belum diunggah.\nreturn {{ model = {id_['hutan.glb'] if lengkap else 0} }}\n")
    print("Hutan:", "lengkap" if lengkap else "aset belum diunggah, dilewati")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))

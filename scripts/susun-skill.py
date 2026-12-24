#!/usr/bin/env python3
"""Ubah nomor aset skill (id.json) jadi modul NomorSkill untuk Rojo. Dijalankan sebelum `rojo build`.

Yang belum diunggah dilewati: bentuk memakai pengganti, gambar memakai bawaan Roblox, suara diam.
"""
import json, sys
from pathlib import Path


def main(sumber, tujuan):
    catatan = sumber / "id.json"
    id_ = json.loads(catatan.read_text()) if catatan.exists() else {}
    id_ = {n: v["id"] for n, v in id_.items() if v.get("id") and "reject" not in v.get("moderasi", "").lower()}
    berkas = json.loads((sumber / "daftar.json").read_text())["berkas"]
    kurang = [n for n in berkas if n not in id_]
    isi = lambda akhiran: "".join(f"\t\t{Path(n).stem} = {id_[n]},\n" for n in berkas if n.endswith(akhiran) and n in id_)
    tujuan.mkdir(parents=True, exist_ok=True)
    (tujuan / "NomorSkill.luau").write_text(
        "-- Dibuat oleh scripts/susun-skill.py. model 0 berarti bentuknya belum diunggah.\n"
        f"return {{\n\tmodel = {id_.get('skill.glb', 0)},\n"
        f"\tgambar = {{\n{isi('.png')}\t}} :: {{ [string]: number }},\n\tsuara = {{\n{isi('.ogg')}\t}} :: {{ [string]: number }},\n}}\n"
    )
    print("Skill:", "lengkap" if not kurang else "belum ada nomor: " + ", ".join(kurang))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))

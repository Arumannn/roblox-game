#!/usr/bin/env python3
"""Ambil resep combo dari rancangan (combo-elemen.json) jadi src/shared/skill/Resep.luau.

Pakai: python3 scripts/buat-resep-skill.py arsip/desain/skill/combo-elemen.json api angin es
"""
import json, sys
from pathlib import Path

sumber, elemen = Path(sys.argv[1]), sys.argv[2:]
data = json.loads(sumber.read_text())
q = lambda s: json.dumps(s, ensure_ascii=False)
baris = []
for r in data["resep"]:
    if r["jumlah"] > 3 or not set(r["elemen"]) <= set(elemen):
        continue
    kunci = "+".join(sorted(r["elemen"]))
    isi = [f"nama = {q(r['nama'])}", f"jumlah = {r['jumlah']}", "status = { " + ", ".join(map(q, r["status"])) + " }"]
    if r["jumlah"] == 2:
        isi.append(f"utama = {q(r['bentuk_utama'])}")
        isi.append("versi = { " + ", ".join(f"{v['bentuk']} = {q(v['nama'])}" for v in r["varian"]) + " }")
    baris.append(f"\t[{q(kunci)}] = {{ {', '.join(isi)} }},")
Path("src/shared/skill/Resep.luau").write_text(
    "--!strict\n-- Dibuat oleh scripts/buat-resep-skill.py dari rancangan combo. Kunci: nama elemen menurut abjad.\n"
    "export type Resep = { nama: string, jumlah: number, status: { string }, utama: string?, versi: { [string]: string }? }\n"
    "local resep: { [string]: Resep } = {\n" + "\n".join(sorted(baris, key=lambda b: (b.count("+"), b))) + "\n}\nreturn resep\n")
print(len(baris), "resep")

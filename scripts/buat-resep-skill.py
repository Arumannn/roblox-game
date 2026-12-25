#!/usr/bin/env python3
"""Ambil resep combo dari rancangan sihir (mantra-elemen.json) jadi src/shared/skill/Resep.luau.

Pakai: python3 scripts/buat-resep-skill.py <mantra-elemen.json> api angin es
Hanya elemen yang disebut yang diambil. Kunci arena: berdiri+pemicu. Kunci racik: elemen menurut abjad.
"""
import json, sys
from pathlib import Path

d = json.loads(Path(sys.argv[1]).read_text())
elemen = set(sys.argv[2:])
q = json.dumps
CARA = ("serang", "tahan", "area", "gerak", "bantu")
WUJUD = ("sapuan", "ledakan", "terjang", "pusaran")
senarai = lambda a: "{ " + ", ".join(q(x, ensure_ascii=False) for x in a) + " }" if a else "{}"
peta = lambda a, urut: "{ " + ", ".join(f"{k} = {q(a[k], ensure_ascii=False)}" for k in urut if k in a) + " }"

arena = [f'\t["{c["berdiri"]}+{c["pemicu"]}"] = {{ nama = {q(c["nama"])}, status = {senarai(c["status"])}, wujud = {peta(c["bentuk"], WUJUD)} }},'
         for c in d["combo_arena"] if {c["berdiri"], c["pemicu"]} <= elemen]
status = {"+".join(sorted(c["elemen"])): c for c in d["combo_racik"] if set(c["elemen"]) <= elemen}
dua = [f'\t["{k}"] = {{ status = {senarai(status[k]["status"])}, cara = {peta({x: c["cara"][x]["nama"] for x in CARA}, CARA)} }},'
       for c in d["racik_dua"] if set(c["elemen"]) <= elemen for k in ["+".join(sorted(c["elemen"]))]]
tiga = [f'\t["{k}"] = {{ nama = {q(c["nama"])}, status = {senarai(c["status"])} }},' for k, c in status.items() if len(c["elemen"]) == 3]
besar = [f'\t["{k}"] = {{ nama = {q(c["nama"])}, status = {senarai(c["status"])} }},' for k, c in status.items() if len(c["elemen"]) > 3]
cara = {k: v[0] for k, v in d["aturan_racik"]["cara_tiga_ke_atas"].items()}
Path("src/shared/skill/Resep.luau").write_text(
    "--!strict\n-- Dibuat oleh scripts/buat-resep-skill.py dari rancangan sihir. ARENA: berdiri+pemicu. DUA, TIGA, dan BESAR (empat dan lima): elemen menurut abjad.\nlocal Resep = {}\n\n"
    "Resep.ARENA = {\n" + "\n".join(arena) + "\n} :: { [string]: { nama: string, status: { string }, wujud: { [string]: string } } }\n\n"
    "Resep.DUA = {\n" + "\n".join(dua) + "\n} :: { [string]: { status: { string }, cara: { [string]: string } } }\n\n"
    "Resep.TIGA = {\n" + "\n".join(tiga) + "\n} :: { [string]: { nama: string, status: { string } } }\n"
    "Resep.BESAR = {\n" + "\n".join(besar) + "\n} :: { [string]: { nama: string, status: { string } } }\n"
    f"Resep.CARA_TIGA = {peta(cara, CARA)} :: {{ [string]: string }}\n\nreturn Resep\n")
print(len(arena), "combo arena,", len(dua), "racikan dua,", len(tiga), "racikan tiga,", len(besar), "racikan besar")

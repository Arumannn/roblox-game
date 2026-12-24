#!/usr/bin/env python3
"""Gambar kecil untuk partikel skill: putih dengan tepi tembus, warnanya diberi dari skrip. Pakai: python3 gambar.py <folder repo>"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

N = 128
y, x = np.mgrid[0:N, 0:N]; x = (x + 0.5) / N * 2 - 1; y = 1 - (y + 0.5) / N * 2
r, a = np.hypot(x, y), np.arctan2(y, x)


def halus(v, lo, hi):
    t = np.clip((v - lo) / (hi - lo), 0, 1); return t * t * (3 - 2 * t)


def simpan(tujuan, nama, alfa, terang=None):
    t = np.ones((N, N)) if terang is None else np.clip(terang, 0, 1)
    g = np.dstack([t, t, t, np.clip(alfa, 0, 1)]); Image.fromarray((g * 255).round().astype(np.uint8), "RGBA").save(tujuan / f"{nama}.png", optimize=True)


def main(repo):
    t = repo / "assets/skill"
    simpan(t, "percik", 1 - halus(r, 0.12, 0.85) ** 0.45)
    # daun lancip dengan tulang tengah
    w = 0.40 * np.clip(1 - y ** 2, 0, 1) ** 0.9 * (1 + 0.25 * y); d = w - np.abs(x); simpan(t, "daun", halus(d, 0, 0.05), 1 - 0.28 * (np.abs(x) < 0.035) - 0.12 * (x > 0))
    # kepingan es: bintang enam ujung tipis
    c = np.abs(((a / (np.pi / 3) + 0.5) % 1) - 0.5) * (np.pi / 3) * r; simpan(t, "keping", halus(0.075 * (1 - r) + 0.012 - c, 0, 0.02) * (r < 0.93) + (1 - halus(r, 0.10, 0.22)))
    print("gambar:", ", ".join(sorted(p.name for p in t.glob("*.png"))))


main(Path(sys.argv[1]))

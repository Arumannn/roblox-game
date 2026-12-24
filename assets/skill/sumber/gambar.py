#!/usr/bin/env python3
"""Gambar kecil untuk partikel skill: putih dengan tepi tembus, warnanya diberi dari skrip. Pakai: python3 gambar.py <folder repo>"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

N = 128
y, x = np.mgrid[0:N, 0:N]; x = (x + 0.5) / N * 2 - 1; y = 1 - (y + 0.5) / N * 2
r, a = np.hypot(x, y), np.arctan2(y, x)
rng = np.random.default_rng(3)


def halus(v, lo, hi):
    t = np.clip((v - lo) / (hi - lo), 0, 1); return t * t * (3 - 2 * t)


def derau(k):
    s = np.zeros((N, N)); b = 1
    for o in range(4):
        n = k * 2 ** o; g = rng.random((n + 1, n + 1)); u = (x + 1) / 2 * n; v = (y + 1) / 2 * n
        i, j = np.clip(u.astype(int), 0, n - 1), np.clip(v.astype(int), 0, n - 1); fu, fv = halus(u - i, 0, 1), halus(v - j, 0, 1)
        s += b * ((g[j, i] * (1 - fu) + g[j, i + 1] * fu) * (1 - fv) + (g[j + 1, i] * (1 - fu) + g[j + 1, i + 1] * fu) * fv); b /= 2
    return s / 1.875


def simpan(tujuan, nama, alfa, terang=None):
    t = np.ones((N, N)) if terang is None else np.clip(terang, 0, 1)
    g = np.dstack([t, t, t, np.clip(alfa, 0, 1)]); Image.fromarray((g * 255).round().astype(np.uint8), "RGBA").save(tujuan / f"{nama}.png", optimize=True)


def main(repo):
    t = repo / "assets/skill"
    q = derau(4); simpan(t, "asap", (1 - halus(r + (q - 0.5) * 0.9, 0.35, 0.92)) * 0.95, 0.72 + 0.28 * halus(y + (q - 0.5) * 1.2, -0.7, 0.7))
    simpan(t, "percik", 1 - halus(r, 0.12, 0.85) ** 0.45)
    # lidah api kecil: tetes runcing ke atas
    w = 0.62 * np.sqrt(np.clip(1 - ((y + 0.35) / 0.55) ** 2, 0, 1)); w = np.where(y > -0.35, 0.62 * np.clip(1 - (y + 0.35) / 1.25, 0, 1) ** 1.35, w)
    s = 0.16 * np.sin((y + 0.35) * 3.2) * (y > -0.35); d = w - np.abs(x - s); simpan(t, "nyala", halus(d, 0.0, 0.10), 0.80 + 0.20 * halus(d, 0.05, 0.4))
    # daun lancip dengan tulang tengah
    w = 0.40 * np.clip(1 - y ** 2, 0, 1) ** 0.9 * (1 + 0.25 * y); d = w - np.abs(x); simpan(t, "daun", halus(d, 0, 0.05), 1 - 0.28 * (np.abs(x) < 0.035) - 0.12 * (x > 0))
    # kepingan es: bintang enam ujung tipis
    c = np.abs(((a / (np.pi / 3) + 0.5) % 1) - 0.5) * (np.pi / 3) * r; simpan(t, "keping", halus(0.075 * (1 - r) + 0.012 - c, 0, 0.02) * (r < 0.93) + (1 - halus(r, 0.10, 0.22)))
    # goresan angin memanjang
    simpan(t, "gores", (1 - halus(np.abs(y) / (0.10 * np.clip(1 - x ** 2, 1e-4, 1)), 0.3, 1.0)) * (1 - x ** 2))
    print("gambar:", ", ".join(sorted(p.name for p in t.glob("*.png"))))


main(Path(sys.argv[1]))

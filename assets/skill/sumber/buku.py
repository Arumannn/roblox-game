#!/usr/bin/env python3
"""Buku gambar (flipbook) api, ledakan, dan asap. Pakai: python3 buku.py <folder repo> [api|ledak|asap]

Tiap buku 1024 x 1024 berisi 4 x 4 gambar 256 px, dipakai ParticleEmitter dengan FlipbookMode OneShot.
Bentuknya derau yang mengalir dan terkikis perlahan, dihitung sendiri tanpa bahan luar.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

S = 2  # dihitung dua kali lebih besar lalu diperkecil, supaya tepinya halus
N = 256 * S
y, x = np.mgrid[0:N, 0:N].astype(np.float32); x = (x + .5) / N * 2 - 1; y = 1 - (y + .5) / N * 2


def halus(v, a, b):
    t = np.clip((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


class Derau:
    """Derau gradien tiga dimensi yang bisa digeser terus."""
    def __init__(self, benih):
        r = np.random.default_rng(benih); self.g = r.normal(size=(32, 32, 32, 3)).astype(np.float32); self.g /= np.linalg.norm(self.g, axis=-1, keepdims=True)

    def satu(self, a, b, c):
        i, j, k = (np.floor(q).astype(int) for q in (a, b, c)); u, v, w = a - i, b - j, c - k; h = 0
        f = lambda t: t * t * t * (t * (t * 6 - 15) + 10)
        for di in (0, 1):
            for dj in (0, 1):
                for dk in (0, 1):
                    g = self.g[(i + di) % 32, (j + dj) % 32, (k + dk) % 32]
                    h = h + (g[..., 0] * (u - di) + g[..., 1] * (v - dj) + g[..., 2] * (w - dk)) * np.abs(1 - di - f(u)) * np.abs(1 - dj - f(v)) * np.abs(1 - dk - f(w))
        return h

    def __call__(self, a, b, c, okt=4, turun=0.52):
        a, b = np.asarray(a, np.float32), np.asarray(b, np.float32); c = np.broadcast_to(np.float32(c), a.shape); s, k = 0, 1.0
        for o in range(okt): s = s + self.satu(a * 2 ** o + 7.3 * o, b * 2 ** o, c * 1.5 ** o) * k; k *= turun
        return s * 1.15  # kira-kira -0,6..0,6


def lereng(v, titik):
    X = [t[0] for t in titik]; c = np.array([t[1] for t in titik], float) / 255
    return np.stack([np.interp(v, X, c[:, k]) for k in range(3)], -1)


API = [(0, (96, 10, 6)), (0.10, (168, 22, 6)), (0.26, (236, 64, 10)), (0.44, (255, 122, 20)), (0.62, (255, 184, 52)), (0.80, (255, 234, 150)), (1.0, (255, 252, 230))]


def api():
    """Satu kobaran: menjilat naik, meruncing jadi beberapa lidah, lalu terkikis dari bawah."""
    d1, d2, hasil = Derau(5), Derau(8), []
    for k in range(16):
        t = (k + 0.5) / 16
        naik = t * 2.6
        g = d2(x * 1.5, y * 1.1 - naik * 0.8, t * 1.2, 2)
        X, Y = x + g * 0.46 * halus(y, -0.9, 0.5), y + d2(x * 1.5 + 9, y * 1.1 - naik * 0.8, t * 1.2, 2) * 0.12
        tinggi = 0.30 + 1.35 * halus(np.float32(t), -0.25, 0.42)
        nilai = np.full_like(x, -9)
        for cx, l, h, m in ((0.0, 0.44, 1.0, 0.0), (-0.27, 0.27, 0.66, 0.06), (0.29, 0.25, 0.74, 0.03)):
            u = np.clip((Y + 0.86) / (tinggi * h), 0, 1.3)
            lebar = l * (np.sqrt(np.clip(u * 5, 0, 1))) * np.clip(1 - u, 0, 1) ** 0.62 + 1e-3
            q = 1 - np.abs(X - cx * (1 - 0.35 * u) - 0.05 * np.sin(u * 5 + t * 6 + cx * 9)) / lebar
            nilai = np.maximum(nilai, np.where(u < 1, np.clip(q, -2, 1) - m, -2))
        n = d1(x * 2.6, y * 1.5 - naik * 1.7, t * 1.6, 4)
        u = np.clip((y + 0.86) / tinggi, 0, 1.2)
        kikis = 0.02 + 0.42 * u + 1.25 * halus(np.float32(t), 0.42, 1.05) + 0.7 * halus(np.float32(t), 0.55, 1) * halus(-y, -0.2, 0.9)
        v = nilai * 1.05 + n * (0.85 + 0.75 * u) - kikis - 1.1 * (1 - halus(y + 0.12 * n, -0.98, -0.60))
        panas = np.clip(v * 1.05 + 0.10 - 0.28 * t, 0, 1)
        hasil.append((lereng(panas, API), halus(v, 0.0, 0.11)))
    return hasil


def bola_awan(benih, n, t, buka, d, sebar=0.44):
    """Tumpukan gumpalan bulat: (tinggi permukaan, normal x, normal y)."""
    r = np.random.default_rng(benih); H = np.zeros_like(x)
    X = x + d(x * 2.2, y * 2.2, 3 + t * 0.9, 3) * 0.16; Y = y + d(x * 2.2 + 5, y * 2.2, 8 + t * 0.9, 3) * 0.16
    for i in range(n):
        a = i * 2.39996 + r.random(); p = sebar * np.sqrt((i + .3) / n) * buka; j = (0.24 + 0.17 * r.random()) * (0.55 + 0.45 * buka)
        q = 1 - ((X - np.cos(a) * p) ** 2 + (Y - np.sin(a) * p) ** 2) / j ** 2
        b = np.sqrt(np.clip(q, 0, 1)) * j * (0.75 + 0.5 * r.random()); s = np.clip(0.5 + (b - H) / 0.10, 0, 1)
        H = H * (1 - s) + b * s + 0.05 * s * (1 - s) * ((b > 0) & (H > 0))  # sambungan antar gumpalan dibuat lunak
    H = H + np.where(H > 0, d(x * 3.2, y * 3.2, t * 1.4, 2) * 0.05, 0)
    gx, gy = np.gradient(H, axis=1) * N / 2, -np.gradient(H, axis=0) * N / 2
    l = np.sqrt(gx * gx + gy * gy + 1.4); return H, -gx / l, -gy / l


def ledak():
    d, d2, hasil = Derau(11), Derau(14), []
    for k in range(16):
        t = k / 15; buka = 0.32 + 0.95 * (1 - (1 - t) ** 3.2)
        H, nx, ny = bola_awan(4, 17, t, buka, d, 0.50)
        n = d2(x * 3 / buka, y * 3 / buka, t * 1.3, 4)
        ada = halus(H, 0.015, 0.075)
        # panas: penuh di awal, lalu tinggal di sela gumpalan
        panas = 1.42 - 1.72 * t ** 0.85 + n * 1.0 + (0.18 - H) * 1.6 * halus(np.float32(t), 0.1, 0.4) + 0.4 * (1 - t) * (1 - np.hypot(x, y))
        p = halus(panas, 0.0, 0.34)[..., None]
        gelap = lereng(np.clip(0.40 + 0.42 * ny + 0.12 * nx + n * 0.18, 0, 1), [(0, (38, 26, 28)), (0.5, (84, 66, 62)), (1, (158, 136, 126))])
        rgb = gelap * (1 - p) + lereng(np.clip(panas * 0.85, 0, 1), API) * p
        kikis = halus(np.float32(t), 0.42, 1.0) * 1.2
        hasil.append((rgb, ada * halus(0.62 + n * 0.9 + H * 0.9 - kikis, 0.0, 0.42)))
    return hasil


def asap():
    """Gumpalan lembut yang mengembang lalu terurai jadi serat. Dipakai untuk asap, debu, dan kabut es."""
    d, d2, hasil = Derau(31), Derau(37), []
    for k in range(16):
        t = k / 15; buka = 0.50 + 0.42 * (1 - (1 - t) ** 1.9)
        gx, gy = d(x * 1.6, y * 1.6 - t * 0.5, t * 0.7, 3), d2(x * 1.6 + 5, y * 1.6 - t * 0.5, t * 0.7, 3)
        px, py = x + 0.20 * gx, y + 0.20 * gy
        n = d2(px * 2.0, py * 2.0 - t * 0.4, 3 + t * 0.9, 4); isi = 1 - np.hypot(px, py) / buka + n * 0.50
        c = np.clip(0.90 + 0.10 * py + n * 0.16, 0.66, 1)
        a = halus(isi - 0.55 * halus(np.float32(t), 0.35, 1.0) * (0.5 - n), 0.02, 0.85) * (1 - 0.75 * halus(np.float32(t), 0.55, 1.0))
        hasil.append((np.repeat(c[..., None], 3, -1), a))
    return hasil


def simpan(hasil, nama, tujuan):
    pinggir = halus(1 - np.maximum(np.abs(x), np.abs(y)), 0.02, 0.10)
    lembar = np.zeros((1024, 1024, 4), np.float32)
    for k, (rgb, a) in enumerate(hasil):
        a = np.clip(a * pinggir, 0, 1); g = np.dstack([np.clip(rgb, 0, 1) * a[..., None], a]).reshape(256, S, 256, S, 4).mean((1, 3))
        g[..., :3] /= np.maximum(g[..., 3:], 1e-4); lembar[k // 4 * 256:k // 4 * 256 + 256, k % 4 * 256:k % 4 * 256 + 256] = g
    # warna di bagian tembus diisi dari tetangganya supaya tepinya tidak menghitam waktu diperkecil
    kosong = lembar[..., 3] < 0.004; rata = (lembar[..., :3] * ~kosong[..., None]).sum((0, 1)) / max(1, (~kosong).sum()); lembar[kosong, :3] = rata
    Image.fromarray((np.clip(lembar, 0, 1) * 255).round().astype(np.uint8), "RGBA").save(tujuan / f"{nama}.png", optimize=True)
    print(nama, (tujuan / f"{nama}.png").stat().st_size // 1024, "KB")


if __name__ == "__main__":
    t = Path(sys.argv[1]) / "assets/skill"
    for nama, fn in (("api", api), ("ledak", ledak), ("asap", asap)):
        if len(sys.argv) < 3 or sys.argv[2] == nama: simpan(fn(), "buku_" + nama, t)

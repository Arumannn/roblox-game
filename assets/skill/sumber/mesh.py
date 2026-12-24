#!/usr/bin/env python3
"""Membuat bentuk dasar skill dan boneka latihan jadi satu skill.glb, plus src/shared/skill/Isi.luau.

Pakai: python3 mesh.py <folder repo>. Hanya butuh numpy. Semua bentuk dibuat sendiri dari rumus.
Tiap mesh dipusatkan di tengah kotaknya; skrip game mengatur ukuran, jadi satu mesh dipakai banyak skill.
"""
import json, struct, sys
from pathlib import Path
import numpy as np

TAU = 2 * np.pi
rng = np.random.default_rng(7)
V = lambda *a: np.array(a, float)


def halus(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Mesh:
    """Titik, segitiga, warna titik (sRGB 0..1). Normal dihitung halus kecuali diminta bersegi."""

    def __init__(self, p, f, c=None, bersegi=False):
        self.p, self.f = np.asarray(p, float), np.asarray(f, int)
        self.c = np.ones((len(self.p), 3)) if c is None else np.asarray(c, float)
        self.bersegi = bersegi

    def siap(self):
        p, f, c = self.p, self.f, self.c
        fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
        f = f[np.linalg.norm(fn, axis=1) > 1e-10]
        fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
        if self.bersegi:
            n = np.repeat(fn / np.linalg.norm(fn, axis=1, keepdims=True), 3, 0)
            return p[f].reshape(-1, 3), n, c[f].reshape(-1, 3), np.arange(len(f) * 3).reshape(-1, 3)
        n = np.zeros_like(p)
        # titik yang berimpit (jahitan) berbagi arah permukaan
        _, sama = np.unique(np.round(p, 5), axis=0, return_inverse=True)
        sama = sama.reshape(-1)
        s = np.zeros((sama.max() + 1, 3))
        for k in range(3):
            np.add.at(s, sama[f[:, k]], fn)
        n = s[sama]
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        return p, n, c, f


def gabung(*m):
    p, f, c, o = [], [], [], 0
    for q in m:
        p.append(q.p); f.append(q.f + o); c.append(q.c); o += len(q.p)
    return Mesh(np.concatenate(p), np.concatenate(f), np.concatenate(c), m[0].bersegi)


def geser(m, t=(0, 0, 0), R=np.eye(3), s=1):
    q = Mesh((m.p * s) @ np.asarray(R).T + np.asarray(t), m.f, m.c, m.bersegi)
    return q


def putar(sumbu, a):
    c, s = np.cos(a), np.sin(a)
    return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[sumbu], float)


def kisi(nu, nv, fn, tutup_u=False, warna=None):
    """Permukaan dari fungsi (u, v) 0..1 -> xyz; v naik, u melingkar."""
    p, c, f = [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u, v = i / nu, j / nv
            p.append(fn(u % 1 if tutup_u and i == nu else u, v)); c.append(warna(u, v) if warna else (1, 1, 1))
    W = nu + 1
    for j in range(nv):
        for i in range(nu):
            a, b = j * W + i, j * W + i + 1
            f += [(a, a + W, b), (b, a + W, b + W)]
    return Mesh(p, f, c)


def pipa(garis, jari, sisi=8, gepeng=None, warna=None):
    """Tabung sepanjang garis. gepeng = (arah lebar, perbandingan tebal) supaya jadi pita."""
    g = np.asarray(garis, float); n = len(g)
    t = np.gradient(g, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True)
    p, c, f = [], [], []
    a = V(0, 1, 0) if abs(t[0][1]) < 0.9 else V(1, 0, 0)
    for k in range(n):
        if gepeng is not None:
            a = np.asarray(gepeng[0](k / (n - 1)) if callable(gepeng[0]) else gepeng[0], float)
        x = a - t[k] * (a @ t[k]); x /= np.linalg.norm(x); y = np.cross(t[k], x); a = x
        r = jari(k / (n - 1)) if callable(jari) else jari
        q = gepeng[1] if gepeng is not None else 1
        for i in range(sisi + 1):
            w = TAU * i / sisi
            p.append(g[k] + r * (np.cos(w) * x + np.sin(w) * y * q)); c.append(warna(k / (n - 1)) if warna else (1, 1, 1))
    W = sisi + 1
    for k in range(n - 1):
        for i in range(sisi):
            a1, b1 = k * W + i, k * W + i + 1
            f += [(a1, b1, a1 + W), (b1, b1 + W, a1 + W)]
    for ujung, balik in ((0, True), (n - 1, False)):
        p.append(g[ujung]); c.append(warna(ujung / (n - 1)) if warna else (1, 1, 1)); m = len(p) - 1
        for i in range(sisi):
            a1, b1 = ujung * W + i, ujung * W + i + 1
            f.append((m, b1, a1) if balik else (m, a1, b1))
    return Mesh(p, f, c)


# ---------- api ----------
def lidah():
    """Lidah api: tetes yang meliuk ke satu ujung runcing, dasarnya kuning, ujungnya tua."""
    n = 15
    t = np.linspace(0, 1, n)
    g = np.stack([0.20 * np.sin(t * 4.2) * t, t * 2.35, 0.13 * np.sin(t * 5 + 1) * t], 1)
    r = lambda v: 0.42 * (np.sin(np.pi * min(1, v * 1.55 + 0.17)) ** 0.8 if v < 0.31 else 1) * (1 - halus(v, 0.18, 1.02)) ** 0.95 + 0.004
    w = lambda v: tuple(np.array([1, 1, 0.80]) * (1 - halus(v, 0.05, 0.9)) + np.array([1, 0.62, 0.42]) * halus(v, 0.05, 0.9))
    return pipa(g, r, 10, warna=w)


def bola():
    """Bola pijar dengan alur berpusar lembut."""
    def f(u, v):
        a, b = u * TAU, (v - 0.5) * np.pi
        r = 1 + 0.07 * np.sin(3 * a + 5 * b) * np.cos(b) ** 2 + 0.04 * np.sin(5 * a - 7 * b) * np.cos(b) ** 2
        return V(np.cos(a) * np.cos(b), np.sin(b), -np.sin(a) * np.cos(b)) * r
    def w(u, v):
        s = 0.5 + 0.5 * np.sin(3 * u * TAU + 5 * (v - 0.5) * np.pi)
        return (1, 0.72 + 0.28 * s, 0.55 + 0.35 * s)
    m = kisi(24, 14, f, True, w); m.f = m.f[:, ::-1]
    return m


def paruh():
    """Separuh bola dengan tepi retak, dipakai berpasangan bara dan es."""
    n, k = 24, 8
    def f(u, v):
        a, b = u * TAU, v * np.pi / 2
        tepi = 0.10 * (abs(((u * 9) % 1) - 0.5) * 2 - 0.5) * (1 - v) ** 3
        return V(np.cos(a) * np.cos(b), max(0, np.sin(b)) + tepi, -np.sin(a) * np.cos(b))
    m = kisi(n, k, f, True); m.f = m.f[:, ::-1]
    p = list(m.p) + [V(0, 0.02, 0)]; c = len(p) - 1
    tutup = [(c, i + 1, i) for i in range(n)]
    dasar = Mesh([m.p[i] for i in range(n + 1)] + [V(0, 0.02, 0)], [(n + 1, i + 1, i) for i in range(n)])
    return gabung(m, dasar)


# ---------- angin ----------
def sabit():
    """Bilah sabit mendatar: muka depan melengkung ke -Z, kedua ujungnya habis meruncing, tepinya tajam."""
    n, k = 34, 8
    A = np.radians(76)
    p, f = [], []
    for i in range(n + 1):
        a = -A + 2 * A * i / n
        lebar = 0.34 * np.cos(a / A * np.pi / 2) ** 0.75 + 0.001
        tebal = 0.055 * np.cos(a / A * np.pi / 2) ** 0.6 + 0.0005
        luar = V(np.sin(a), 0, -np.cos(a))
        for j in range(k):
            w = TAU * j / k
            # penampang daun: depan tajam, belakang tebal
            r = np.cos(w) * 0.5
            y = np.sin(w) * tebal * (1 - 0.55 * np.cos(w))
            p.append(luar * (1 + lebar * r - lebar * 0.5) + V(0, y, 0))
    for i in range(n):
        for j in range(k):
            a1, b1 = i * k + j, i * k + (j + 1) % k
            f += [(a1, a1 + k, b1), (b1, a1 + k, b1 + k)]
    m = Mesh(p, f)
    return m


def pita():
    """Goresan angin: pita tipis melingkar 210 derajat yang naik sedikit dan habis di dua ujungnya."""
    n = 34
    t = np.linspace(0, 1, n); a = t * np.radians(210)
    g = np.stack([np.cos(a), 0.30 * t, -np.sin(a)], 1)
    return pipa(g, lambda v: 0.105 * np.sin(np.pi * np.clip(v, 0.004, 0.996)) ** 0.8 + 0.001, 6, gepeng=(lambda v: V(0.25 * np.cos(v * 3.66), 1, -0.25 * np.sin(v * 3.66)), 0.22))


def corong():
    """Badan tornado: corong halus dengan ulir, sempit di bawah dan mekar di atas."""
    def r(v): return 0.24 + 0.10 * v + 0.66 * v ** 2.3
    def f(u, v):
        a = u * TAU
        q = r(v) * (1 + 0.055 * np.sin(3 * a - v * 15))
        return V(np.cos(a) * q + 0.07 * np.sin(v * 5) * (1 - v), v * 3, -np.sin(a) * q + 0.07 * np.cos(v * 4) * (1 - v))
    m = kisi(30, 18, f, True, lambda u, v: (0.82 + 0.18 * np.sin(3 * u * TAU - v * 15),) * 3)
    luar = Mesh(m.p, m.f[:, ::-1], m.c)
    return luar


# ---------- es ----------
def _prisma(sisi, lapis, acak=0.0, seed=0):
    r = np.random.default_rng(seed); p, f = [], []
    sudut = [TAU * i / sisi + r.uniform(-acak, acak) for i in range(sisi)]
    for y, q, dx, dz in lapis:
        p += [V(np.cos(a) * q + dx, y, np.sin(a) * q + dz) for a in sudut]
    for k in range(len(lapis) - 1):
        for i in range(sisi):
            a1, b1 = k * sisi + i, k * sisi + (i + 1) % sisi
            f += [(a1, a1 + sisi, b1), (b1, a1 + sisi, b1 + sisi)]
    b, t = len(p), len(p) + 1
    p += [V(lapis[0][2], lapis[0][0], lapis[0][3]), V(lapis[-1][2], lapis[-1][0], lapis[-1][3])]
    L = (len(lapis) - 1) * sisi
    for i in range(sisi):
        j = (i + 1) % sisi
        f += [(b, i, j), (t, L + j, L + i)]
    y = np.array([q[1] for q in p]); y = (y - y.min()) / np.ptp(y)
    c = np.stack([0.70 + 0.30 * y, 0.84 + 0.16 * y, 0.93 + 0.07 * y], 1)
    return Mesh(p, f, c, True)


def kristal():
    return _prisma(6, [(0, 0.40, 0, 0), (0.25, 0.46, 0, 0), (2.0, 0.36, 0.05, 0.02), (2.95, 0.03, 0.13, 0.05)], 0.16, 3)


def gugus():
    """Gugusan duri es: satu besar, empat kecil condong ke luar, tidak saling menembus di atas dasar."""
    m = [geser(kristal(), s=0.92)]
    for i, (a, s, c) in enumerate([(0.3, 0.50, 0.46), (1.9, 0.62, 0.40), (3.4, 0.46, 0.50), (4.9, 0.56, 0.44)]):
        R = putar("y", -a) @ putar("z", -c)
        m.append(geser(_prisma(5, [(0, 0.36, 0, 0), (1.5, 0.28, 0.02, 0), (2.4, 0.02, 0.05, 0.03)], 0.2, 10 + i), V(np.cos(a) * 0.52, -0.1, np.sin(a) * 0.52), R, s))
    return gabung(*m)


def tombak():
    """Tombak es menghadap -Z: bilah panjang bersegi dengan dua sirip belakang."""
    b = _prisma(6, [(-1.0, 0.03, 0, 0), (-0.45, 0.20, 0, 0), (0.35, 0.26, 0, 0), (2.1, 0.01, 0, 0)], 0.0, 1)
    m = [b]
    for i in range(3):
        a = TAU * i / 3 + 0.5
        R = putar("y", -a) @ putar("z", -0.20)
        m.append(geser(_prisma(4, [(0, 0.10, 0, 0), (0.55, 0.08, 0, 0), (1.05, 0.005, 0, 0)], 0, 2), V(np.cos(a) * 0.24, -0.75, np.sin(a) * 0.24), R))
    return geser(gabung(*m), R=putar("x", -np.pi / 2))


def serpih():
    return _prisma(4, [(-0.5, 0.02, 0, 0), (-0.05, 0.26, 0.03, 0), (0.6, 0.01, 0, 0.05)], 0.3, 5)


def lempeng():
    """Pijakan es: lempeng bersegi delapan yang tipis, tepinya miring."""
    return _prisma(9, [(-0.10, 0.80, 0, 0), (0.05, 1.0, 0, 0), (0.10, 0.93, 0, 0)], 0.17, 8)


def retak():
    """Garis retak mendatar yang menjalar dari tengah, bercabang."""
    r = np.random.default_rng(4); m = []
    for i in range(7):
        a = TAU * i / 7 + r.uniform(-0.2, 0.2); q = V(np.cos(a), 0, np.sin(a)) * 0.05; g = [q]
        for k in range(5):
            a += r.uniform(-0.45, 0.45); q = q + V(np.cos(a), 0, np.sin(a)) * (0.19 - 0.012 * k); g.append(q)
        m.append(pipa(g, lambda v: 0.030 * (1 - v) + 0.002, 4, gepeng=(V(0, 1, 0), 1.0)))
        b = a + (0.8 if i % 2 else -0.8); q = g[2]; g2 = [q + V(np.cos(b), 0, np.sin(b)) * 0.02 * k * 5 for k in range(4)]
        m.append(pipa(g2, lambda v: 0.018 * (1 - v) + 0.002, 4, gepeng=(V(0, 1, 0), 1.0)))
    return gabung(*m)


# ---------- umum ----------
def cincin():
    n = 56; a = np.linspace(0, TAU, n + 1)
    p, f = [], []
    for w in a[:-1]:
        for r, y in ((0.955, 0), (0.965, 0.012), (0.99, 0.012), (1.0, 0)):
            p.append(V(np.cos(w) * r, y, np.sin(w) * r))
    for i in range(n):
        for j in range(4):
            A, B = i * 4 + j, i * 4 + (j + 1) % 4; C, D = ((i + 1) % n) * 4 + j, ((i + 1) % n) * 4 + (j + 1) % 4
            f += [(A, B, C), (B, D, C)]
    return Mesh(p, f)


def permata():
    """Batu elemen yang mengitari tokoh saat meracik."""
    return _prisma(7, [(-0.75, 0.05, 0, 0), (-0.1, 0.50, 0, 0), (0.22, 0.42, 0, 0), (0.62, 0.06, 0, 0)], 0.0, 1)


def tirai():
    """Aurora: lembar bergelombang yang melingkar, atasnya menipis."""
    def f(u, v):
        a = u * np.radians(170); r = 1 + 0.09 * np.sin(a * 6) + 0.05 * v
        return V(np.cos(a) * r, v * 0.9 * (0.75 + 0.25 * np.sin(a * 3 + 1)) + 0.06 * np.sin(a * 5), -np.sin(a) * r)
    m = kisi(40, 5, f, False, lambda u, v: (1, 1, 1))
    b = Mesh(m.p.copy(), m.f[:, ::-1].copy(), m.c.copy())
    b.p[:, [0, 2]] *= 0.992
    return gabung(m, b)


def bara():
    """Bongkah bara jatuh dengan ekor pendek ke atas."""
    n = 13; t = np.linspace(0, 1, n)
    g = np.stack([0.06 * np.sin(t * 6), t * 2.0, 0.05 * np.cos(t * 5)], 1)
    r = lambda v: 0.40 * np.sqrt(max(0, 1 - ((v - 0.17) / 0.17) ** 2)) if v < 0.17 else 0.40 * (1 - halus(v, 0.10, 1.0)) ** 1.1 + 0.003
    return pipa(g, lambda v: max(0.01, r(v)), 10, warna=lambda v: (1, 1 - 0.35 * v, 0.85 - 0.45 * v))


# ---------- boneka latihan dan api unggun ----------
def rgb(h): return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


def lathe(profil, sisi=20, warna=None, gelombang=None):
    q = np.asarray(profil, float); n = len(q) - 1
    def f(u, v):
        k = min(int(v * n + 1e-9), n); r, y = q[k]
        if gelombang: r *= gelombang(u, y)
        return V(np.cos(u * TAU) * r, y, -np.sin(u * TAU) * r)
    m = kisi(sisi, n, f, True, (lambda u, v: warna(u, q[min(int(v * n + 1e-9), n)][1])) if warna else None)
    m.f = m.f[:, ::-1]
    return m


def lengkung(titik, n):
    """Kurva halus (Catmull-Rom) lewat titik profil."""
    t = np.asarray(titik, float); t = np.vstack([2 * t[0] - t[1], t, 2 * t[-1] - t[-2]]); out = []
    m = len(t) - 3
    for i in range(n + 1):
        s = i / n * m; k = min(int(s), m - 1); s -= k; a, b, c, d = t[k:k + 4]
        out.append(0.5 * (2 * b + (c - a) * s + (2 * a - 5 * b + 4 * c - d) * s * s + (3 * b - a - 3 * c + d) * s ** 3))
    return np.array(out)


def boneka():
    """Boneka latihan kayu bubut: tiang, badan berbalut kain, kepala bundar, lengan melengkung. Kaki di y = 0."""
    kayu, tua, kain, kain2, emas = rgb("#b98a5c"), rgb("#7a5538"), rgb("#e6dcc4"), rgb("#7c4a52"), rgb("#c9a45a")
    serat = lambda dasar: (lambda u, y: tuple(np.array(dasar) * (0.90 + 0.10 * np.sin(u * TAU * 5 + y * 2.3))))
    kaki = lathe(lengkung([(0.02, 0), (1.10, 0.0), (1.16, 0.14), (0.62, 0.34), (0.25, 0.62), (0.22, 1.2), (0.26, 1.72)], 14), 16, serat(tua))
    badan = lathe(lengkung([(0.05, 1.62), (0.44, 1.68), (0.66, 2.1), (0.74, 2.7), (0.80, 3.25), (0.62, 3.72), (0.30, 3.92), (0.22, 4.02)], 16), 18, serat(kayu))
    # balutan kain: tiga lilitan yang menempel di luar badan
    r_badan = lambda y: np.interp(y, [1.68, 2.1, 2.7, 3.25, 3.72], [0.44, 0.66, 0.74, 0.80, 0.62])
    balut = []
    for y0, miring, w in ((2.18, 0.10, kain), (2.62, -0.13, kain2), (3.12, 0.12, kain)):
        a = np.linspace(0, TAU, 25); g = [V(np.cos(q) * (r_badan(y0 + miring * np.sin(q)) + 0.035), y0 + miring * np.sin(q), -np.sin(q) * (r_badan(y0 + miring * np.sin(q)) + 0.035)) for q in a]
        balut.append(pipa(g, 0.17, 5, gepeng=(V(0, 1, 0), 0.30), warna=lambda v, w=w: w))
    leher = lathe(lengkung([(0.21, 3.98), (0.30, 4.04), (0.30, 4.12), (0.21, 4.18)], 4), 14, lambda u, y: emas)
    kepala = lathe(lengkung([(0.04, 4.12), (0.40, 4.24), (0.60, 4.62), (0.56, 5.02), (0.32, 5.32), (0.10, 5.44), (0.03, 5.62)], 14), 18, serat(kayu))
    pita_kepala = [V(np.cos(q) * 0.615, 4.72, -np.sin(q) * 0.615) for q in np.linspace(0, TAU, 25)]
    ikat = pipa(pita_kepala, 0.11, 5, gepeng=(V(0, 1, 0), 0.30), warna=lambda v: kain2)
    lengan = []
    for s in (-1, 1):
        g = lengkung([(s * 0.70, 3.30), (s * 1.15, 3.36), (s * 1.62, 3.20), (s * 1.98, 3.42)], 9)
        g = np.column_stack([g[:, 0], g[:, 1], np.zeros(len(g))])
        lengan.append(pipa(g, lambda v: 0.17 - 0.05 * v + 0.05 * np.exp(-((v - 0.94) / 0.05) ** 2), 10, warna=lambda v: tuple(np.array(kayu) * (0.85 + 0.12 * np.sin(v * 9)))))
    return gabung(kaki, badan, *balut, leher, kepala, ikat, *lengan)


def kayubakar():
    """Api unggun: batu bulat melingkar dan empat kayu yang bersandar jadi kerucut tanpa saling menembus."""
    batu, kayu, arang = rgb("#8f8b93"), rgb("#7a5538"), rgb("#3a2c2a"); m = []
    for i in range(9):
        a = TAU * i / 9; s = 0.52 + 0.06 * np.sin(i * 2.4)
        b = kisi(12, 7, lambda u, v: V(np.cos(u * TAU) * np.cos((v - 0.5) * np.pi), 0.72 * np.sin((v - 0.5) * np.pi), -np.sin(u * TAU) * np.cos((v - 0.5) * np.pi)) * (1 + 0.06 * np.sin(u * TAU * 2 + v * 5 + i)), True, lambda u, v, i=i: tuple(np.array(batu) * (0.80 + 0.03 * (i % 4) + 0.12 * v)))
        b.f = b.f[:, ::-1]; m.append(geser(b, V(np.cos(a) * 1.75, 0.22, np.sin(a) * 1.75), putar("y", -a), s))
    for i in range(4):
        a = TAU * i / 4 + 0.4
        bawah, atas = V(np.cos(a) * 1.02, 0.12, np.sin(a) * 1.02), V(np.cos(a + 0.25) * 0.27, 1.35, np.sin(a + 0.25) * 0.27)
        m.append(pipa([bawah + (atas - bawah) * t for t in np.linspace(0, 1, 6)], lambda v: 0.17 - 0.02 * v, 9, warna=lambda v: tuple(np.array(kayu) * (1 - v) + np.array(arang) * v)))
    return gabung(*m)


DAFTAR = dict(lidah=lidah, bola=bola, paruh=paruh, bara=bara, sabit=sabit, pita=pita, corong=corong, kristal=kristal, gugus=gugus, tombak=tombak,
              serpih=serpih, lempeng=lempeng, retak=retak, cincin=cincin, permata=permata, tirai=tirai, boneka=boneka, kayubakar=kayubakar)
BATAS = 3200  # segitiga per mesh


def kotak(s):
    p = [V(x, y, z) * s / 2 for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    f = [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)]
    return Mesh(p, f, None, True)


class Glb:
    def __init__(self):
        self.b, self.v, self.a, self.m, self.n = bytearray(), [], [], [], []

    def acc(self, arr, tipe, jenis, sasaran, batas=False):
        while len(self.b) % 4: self.b += b"\0"
        d = arr.tobytes(); self.v.append(dict(buffer=0, byteOffset=len(self.b), byteLength=len(d), target=sasaran)); self.b += d
        q = dict(bufferView=len(self.v) - 1, componentType=jenis, count=len(arr), type=tipe)
        if batas: q |= dict(min=[float(x) for x in arr.min(0)], max=[float(x) for x in arr.max(0)])
        self.a.append(q); return len(self.a) - 1

    def tambah(self, nama, m, letak):
        p, n, c, f = m.siap(); f = f.reshape(-1)
        lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
        q = dict(POSITION=self.acc(p.astype("<f4"), "VEC3", 5126, 34962, True), NORMAL=self.acc(n.astype("<f4"), "VEC3", 5126, 34962),
                 TEXCOORD_0=self.acc(p[:, :2].astype("<f4"), "VEC2", 5126, 34962), COLOR_0=self.acc(np.column_stack([lin, np.ones(len(lin))]).astype("<f4"), "VEC4", 5126, 34962))
        self.m.append(dict(name=nama, primitives=[dict(attributes=q, indices=self.acc(f.astype("<u2"), "SCALAR", 5123, 34963), material=0, mode=4)]))
        self.n.append(dict(name="N_" + nama, mesh=len(self.m) - 1, translation=[float(x) for x in letak])); return len(f) // 3

    def tulis(self, jalur):
        while len(self.b) % 4: self.b += b"\0"
        j = dict(asset=dict(version="2.0", generator="mesh.py"), scene=0, scenes=[dict(name="skill", nodes=list(range(len(self.n))))], nodes=self.n, meshes=self.m,
                 materials=[dict(name="polos", pbrMetallicRoughness=dict(roughnessFactor=0.9, metallicFactor=0))], accessors=self.a, bufferViews=self.v, buffers=[dict(byteLength=len(self.b))])
        t = json.dumps(j, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
        Path(jalur).write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(self.b)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(self.b), b"BIN\0") + self.b)


def main(repo):
    g = Glb()
    for nama, t in (("patok_0", (0, 0, 0)), ("patok_x", (40, 0, 0)), ("patok_z", (0, 0, 80))): g.tambah(nama, kotak(1), t)
    baris, total, x = [], 0, 0
    for nama, fn in DAFTAR.items():
        m = fn(); lo, hi = m.p.min(0), m.p.max(0); m.p = m.p - (lo + hi) / 2
        n = g.tambah("s_" + nama, m, (x, 0, -60)); x += 10; total += n
        if n > BATAS: raise SystemExit(f"{nama} terlalu berat: {n}")
        u = [round(float(v), 4) for v in hi - lo]; c = [round(float(v), 4) for v in (lo + hi) / 2]
        baris.append(f'\t{nama} = {{ ukuran = {{ {u[0]}, {u[1]}, {u[2]} }}, tengah = {{ {c[0]}, {c[1]}, {c[2]} }}, segitiga = {n} }},'); print(f"{nama:10} {n:5} segitiga  {u}")
    g.tulis(repo / "assets/skill/skill.glb")
    t = repo / "src/shared/skill/Isi.luau"; t.parent.mkdir(parents=True, exist_ok=True)
    t.write_text("--!strict\n-- Dibuat oleh assets/skill/sumber/mesh.py: ukuran asli (stud), titik tengah kotaknya, dan jumlah segitiga tiap bentuk.\n"
                 "export type Mesh = { ukuran: { number }, tengah: { number }, segitiga: number }\nlocal isi: { [string]: Mesh } = {\n" + "\n".join(baris) + "\n}\nreturn isi\n")
    print(total, "segitiga,", (repo / "assets/skill/skill.glb").stat().st_size // 1024, "KB")


if __name__ == "__main__":
    main(Path(sys.argv[1]))

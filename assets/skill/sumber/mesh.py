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

    def __init__(self, p, f, c=None, bersegi=False, t=None):
        self.t = np.asarray(p, float)[:, :2] if t is None else np.asarray(t, float)  # UV: v naik dari 0 di bawah
        self.p, self.f = np.asarray(p, float), np.asarray(f, int)
        self.c = np.ones((len(self.p), 3)) if c is None else np.asarray(c, float)
        self.bersegi = bersegi
        self.muka = np.zeros(len(self.p))  # muka belakang lembar bernomor lain, supaya arah permukaannya tidak saling hapus

    def siap(self):
        p, f, c = self.p, self.f, self.c
        fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
        f = f[np.linalg.norm(fn, axis=1) > 1e-10]
        fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
        if self.bersegi:
            n = np.repeat(fn / np.linalg.norm(fn, axis=1, keepdims=True), 3, 0)
            return p[f].reshape(-1, 3), n, c[f].reshape(-1, 3), np.arange(len(f) * 3).reshape(-1, 3), self.t[f].reshape(-1, 2)
        n = np.zeros_like(p)
        # titik yang berimpit (jahitan) berbagi arah permukaan
        _, sama = np.unique(np.round(np.column_stack([p, self.muka]), 5), axis=0, return_inverse=True)
        sama = sama.reshape(-1)
        s = np.zeros((sama.max() + 1, 3))
        for k in range(3):
            np.add.at(s, sama[f[:, k]], fn)
        n = s[sama]
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        return p, n, c, f, self.t


def gabung(*m):
    p, f, c, t, o = [], [], [], [], 0
    for q in m:
        p.append(q.p); f.append(q.f + o); c.append(q.c); t.append(q.t); o += len(q.p)
    h = Mesh(np.concatenate(p), np.concatenate(f), np.concatenate(c), m[0].bersegi, np.concatenate(t))
    h.muka = np.concatenate([q.muka for q in m])
    return h


def geser(m, t=(0, 0, 0), R=np.eye(3), s=1):
    q = Mesh((m.p * s) @ np.asarray(R).T + np.asarray(t), m.f, m.c, m.bersegi, m.t)
    q.muka = m.muka
    return q


def putar(sumbu, a):
    c, s = np.cos(a), np.sin(a)
    return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[sumbu], float)


def kisi(nu, nv, fn, tutup_u=False, warna=None):
    """Permukaan dari fungsi (u, v) 0..1 -> xyz; v naik, u melingkar."""
    p, c, f, uv = [], [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u, v = i / nu, j / nv; uv.append((u, v))
            p.append(fn(u % 1 if tutup_u and i == nu else u, v)); c.append(warna(u, v) if warna else (1, 1, 1))
    W = nu + 1
    for j in range(nv):
        for i in range(nu):
            a, b = j * W + i, j * W + i + 1
            f += [(a, a + W, b), (b, a + W, b + W)]
    return Mesh(p, f, c, t=uv)


def dua_muka(m, balik=False):
    """Lembar yang kelihatan dari kedua sisi: MeshPart tidak bisa dibuat dua muka dari skrip."""
    b = Mesh(m.p.copy(), m.f[:, ::-1].copy(), m.c.copy(), m.bersegi, m.t.copy()); b.muka = m.muka + 1
    # sisi dalam digambar lebih dulu daripada sisi luar, jadi lembar bening yang melingkar selalu bertumpuk benar dari arah mana pun
    a, q, c = (m.p[m.f[:, i]] for i in range(3)); n = np.cross(q - a, c - a); t = (a + q + c) / 3 - np.array([1, 0, 1]) * m.p.mean(0); t[:, 1] = 0
    return gabung(m, b) if (n * t).sum() < 0 else gabung(b, m)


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
    """Lidah api yang meliuk, ujungnya habis dikikis gambar. u keliling, v dari pangkal ke ujung."""
    def f(u, v):
        a = u * TAU; r = 0.46 * (0.55 + 0.45 * halus(v, 0, 0.18)) * (1 - 0.90 * halus(v, 0.15, 1.05)) * (1 + 0.10 * np.sin(3 * a + v * 7))
        return V(np.cos(a) * r + 0.26 * np.sin(v * 4.6) * v, v * 2.4, -np.sin(a) * r + 0.18 * np.sin(v * 5.4 + 1) * v)
    m = kisi(16, 12, f, True); m.f = m.f[:, ::-1]
    return dua_muka(m)


def bola():
    m = kisi(24, 14, lambda u, v: V(np.cos(u * TAU) * np.cos((v - 0.5) * np.pi), np.sin((v - 0.5) * np.pi), -np.sin(u * TAU) * np.cos((v - 0.5) * np.pi)), True)
    m.f = m.f[:, ::-1]
    return m


# ---------- angin ----------
def tebas():
    """Lembar tebasan mendatar menghadap -Z. u sepanjang busur, v dari ekor ke mata pisau."""
    A = np.radians(84)
    def f(u, v):
        a = -A + 2 * A * u; l = 0.62 * np.cos(a / A * np.pi / 2) ** 0.7 + 0.002; r = 1 - l * (1 - v)
        return V(np.sin(a) * r, 0.10 * (1 - v) ** 2 * np.cos(a), -np.cos(a) * r)
    return dua_muka(kisi(36, 4, f))


def r_corong(v): return 0.24 + 0.10 * v + 0.66 * v ** 2.3


def corong():
    """Kulit tornado, dipasang berlapis dan diputar. Tinggi 3, jari-jari 1 di atas."""
    return dua_muka(kisi(30, 14, lambda u, v: V(np.cos(u * TAU) * r_corong(v), v * 3, -np.sin(u * TAU) * r_corong(v)), True))


def rok():
    """Cincin angin rendah yang mekar ke luar: kaki tornado, gelombang hantaman, dan putaran di tanah."""
    return dua_muka(kisi(32, 4, lambda u, v: V(np.cos(u * TAU) * (0.62 + 0.38 * v ** 1.6), 0.42 * v ** 1.4, -np.sin(u * TAU) * (0.62 + 0.38 * v ** 1.6)), True))


def _cakram(n, k, cekung):
    p, t, f = [], [], []
    for j in range(k + 1):
        for i in range(n + 1):
            a, r = i / n * TAU, j / k; q = V(np.cos(a) * r, cekung * (1 - r * r), -np.sin(a) * r); p.append(q); t.append((0.5 + q[0] / 2, 0.5 - q[2] / 2))
    W = n + 1
    for j in range(k):
        for i in range(n):
            a, b = j * W + i, j * W + i + 1; f += [(a, a + W, b), (b, a + W, b + W)]
    return Mesh(p, f, None, False, t)


def piring():
    """Cakram pusaran yang sedikit cembung."""
    return dua_muka(_cakram(32, 4, 0.16))


def alas():
    """Cakram datar untuk gambar di tanah: beku, gosong, lingkaran sihir, cahaya."""
    return _cakram(28, 2, 0.02)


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
    # tiap sisi memakai satu lajur gambar, jadi titik tidak dipakai bersama antar sisi
    p = np.array(p); y = (p[:, 1] - p[:, 1].min()) / np.ptp(p[:, 1]); q, t, g = [], [], []
    for n, (a1, b1, c1) in enumerate(f):
        sisi_ke = (n // 2) % sisi if n < 2 * L else (n - 2 * L) // 2
        for w in (a1, b1, c1):
            kiri = w % sisi == sisi_ke; u = (sisi_ke + (0.5 if w >= b else 0.0 if kiri else 1.0)) / sisi; q.append(p[w]); t.append((u, y[w])); g.append(len(g))
    return Mesh(q, np.array(g).reshape(-1, 3), None, True, t)


def kristal():
    return _prisma(6, [(0, 0.36, 0, 0), (0.35, 0.45, 0.01, 0), (1.35, 0.41, 0.03, 0.01), (2.15, 0.31, 0.06, 0.02), (2.95, 0.012, 0.15, 0.05)], 0.22, 3)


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


# ---------- bentuk khas tiap skill ----------
def tiang():
    """Tiang api: lidah besar yang terpilin naik, kakinya melebar, pucuknya terbelah. Tinggi 6."""
    def f(u, v):
        a = u * TAU; r = (0.78 + 0.34 * (1 - halus(v, 0, 0.16)) + 0.10 * np.sin(v * 9)) * (1 - 0.62 * halus(v, 0.45, 1.0)) * (1 + 0.17 * np.sin(3 * a + v * 10))
        w = a + v * 1.5
        return V(np.cos(w) * r + 0.20 * np.sin(v * 5.2) * v, v * 6 + 0.55 * np.sin(2 * a) * halus(v, 0.6, 1), -np.sin(w) * r + 0.16 * np.sin(v * 6.1 + 1) * v)
    return dua_muka(kisi(24, 16, f, True))


def taring():
    """Taring es melengkung ke depan (-Z) seperti cakar yang keluar dari tanah."""
    b = _prisma(6, [(0, 0.50, 0, 0.10), (0.45, 0.52, 0, 0.04), (1.05, 0.44, 0, 0.0), (1.75, 0.33, 0, -0.14), (2.40, 0.20, 0, -0.42), (2.95, 0.012, 0, -0.86)], 0.16, 8)
    m = [b]
    for i, (a, s, c) in enumerate([(0.4, 0.42, 0.55), (2.6, 0.50, 0.50), (4.6, 0.38, 0.62)]):
        m.append(geser(_prisma(5, [(0, 0.36, 0, 0), (1.4, 0.26, 0.02, 0), (2.3, 0.02, 0.05, 0.03)], 0.2, 20 + i), V(np.cos(a) * 0.46, -0.1, np.sin(a) * 0.46 + 0.1), putar("y", -a) @ putar("z", -c), s))
    return gabung(*m)


def sabit():
    """Sabit es tebal bersegi, menghadap -Z. Mata pisaunya di luar, punggungnya bergerigi."""
    A, n = np.radians(98), 14; p, f, t = [], [], []
    def irisan(k):
        a = -A + 2 * A * k / n; q = np.cos(a / A * np.pi / 2) ** 0.75; l = 0.52 * q + 0.004; g = 0.10 * q * (1 + 0.8 * (k % 2)); h = 0.12 * q + 0.002
        titik = [(1.0, 0), (1 - l * 0.42, h), (1 - l - g, 0.0), (1 - l * 0.42, -h)]
        return [V(np.sin(a) * r, y, -np.cos(a) * r) for r, y in titik]
    I = [irisan(k) for k in range(n + 1)]
    for k in range(n):
        for i in range(4):
            j = (i + 1) % 4; o = len(p); p += [I[k][i], I[k + 1][i], I[k][j], I[k + 1][j]]
            u0 = (k % 6) / 6; t += [(u0, 1.0 if i in (0, 3) else 0.35), (u0 + 1 / 6, 1.0 if i in (0, 3) else 0.35), (u0, 0.35 if i in (0, 3) else 0.0), (u0 + 1 / 6, 0.35 if i in (0, 3) else 0.0)]
            f += [(o, o + 1, o + 2), (o + 2, o + 1, o + 3)]
    return Mesh(p, f, None, True, t)


def ruas():
    """Satu mata cambuk: butir memanjang di arah Z dengan leher sempit, disambung jadi cambuk."""
    prof = lengkung([(0.02, -0.62), (0.20, -0.52), (0.40, -0.22), (0.46, 0.05), (0.30, 0.38), (0.15, 0.56), (0.02, 0.64)], 9)
    m = lathe(prof, 10); m = geser(m, R=putar("x", np.pi / 2)); return m


def ombak():
    """Badan air dengan pucuk yang menggulung ke depan (-Z) dan punggung panjang yang landai. Lebar 2, tinggi 1. v 0..0,41 punggung, sisanya gulungan dan muka."""
    blk = lengkung([(2.5, 0.0), (2.05, 0.10), (1.6, 0.20), (1.15, 0.36), (0.72, 0.60), (0.34, 0.86), (-0.02, 1.0)], 24)
    dpn = lengkung([(-0.02, 1.0), (-0.30, 1.0), (-0.52, 0.88), (-0.60, 0.70), (-0.50, 0.55), (-0.36, 0.44), (-0.27, 0.28), (-0.30, 0.12), (-0.42, 0.0)], 24)
    def titik(prof, t):
        k = t * (len(prof) - 1); i = min(int(k), len(prof) - 2); return prof[i] * (1 - k + i) + prof[i + 1] * (k - i)
    def f(u, v):
        z, y = titik(blk, v / 0.41) if v < 0.41 else titik(dpn, (v - 0.41) / 0.59)
        x = 2 * u - 1; h = max(0.02, 1 - abs(x) ** 3.0) ** 0.62 * (0.95 + 0.05 * np.sin(x * 5 + 2) + 0.03 * np.sin(x * 11))
        # alun yang menyusul di punggungnya, supaya dari belakang terbaca air bergulung
        alun = 0.055 * np.sin(z * 7.5 + 1.2 * np.sin(x * 3)) * halus(z, 0.25, 0.7) * (1 - halus(z, 1.9, 2.45))
        return V(x * (1 + 0.10 * halus(z, 0.4, 2.4)), max(0, y + alun) * h, z * (0.62 + 0.38 * h) + 0.34 * x * x)
    m = kisi(24, 26, f); b = Mesh(m.p.copy(), m.f[:, ::-1].copy(), m.c.copy(), m.bersegi, m.t.copy()); b.muka = m.muka + 1
    return gabung(m, b)  # sisi dalam gulungannya juga kelihatan


def roda():
    """Roda api: pelek bulat, enam jari melengkung, dan pusat. Porosnya X, garis tengah 2."""
    cincin = kisi(30, 8, lambda u, v: V(0.17 * np.sin(v * TAU), np.sin(u * TAU) * (0.86 + 0.13 * np.cos(v * TAU)), np.cos(u * TAU) * (0.86 + 0.13 * np.cos(v * TAU))), True)
    m = [cincin]
    for i in range(6):
        a = TAU * i / 6; g = [V(0, np.sin(a + 0.9 * (r - 0.15)) * r, np.cos(a + 0.9 * (r - 0.15)) * r) for r in np.linspace(0.14, 0.80, 6)]
        m.append(pipa(g, lambda v: 0.10 - 0.04 * v, 6, gepeng=(V(1, 0, 0), 0.6)))
    pusat = geser(bola(), s=0.24); pusat.p[:, 0] *= 0.9; m.append(Mesh(pusat.p, pusat.f, pusat.c, False, pusat.t))
    return gabung(*m)


def heliks():
    """Dua pita angin yang melilit naik. u sepanjang pita, v lebarnya. Tinggi 6, jari-jari 1."""
    def pita(awal):
        def f(u, v):
            a = awal + u * TAU * 1.35; r = 1.0 - 0.18 * u + 0.05 * (v - 0.5); w = 0.95 * halus(u, 0, 0.22) * (1 - 0.98 * halus(u, 0.62, 1.0)) + 0.01
            return V(np.cos(a) * r, u * 5.2 + v * w, -np.sin(a) * r)
        return dua_muka(kisi(36, 2, f))
    return gabung(pita(0), pita(np.pi))


# ---------- umum ----------
def permata():
    """Batu elemen yang mengitari tokoh saat meracik."""
    return _prisma(7, [(-0.75, 0.05, 0, 0), (-0.1, 0.50, 0, 0), (0.22, 0.42, 0, 0), (0.62, 0.06, 0, 0)], 0.0, 1)


def tirai():
    """Aurora: lembar bergelombang yang melingkar."""
    def f(u, v):
        a = u * np.radians(200); r = 1 + 0.11 * np.sin(a * 6) + 0.10 * v
        return V(np.cos(a) * r, v + 0.10 * np.sin(a * 4) * (1 - v), -np.sin(a) * r)
    return dua_muka(kisi(44, 5, f))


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


DAFTAR = dict(lidah=lidah, bola=bola, tebas=tebas, corong=corong, rok=rok, piring=piring, alas=alas, kristal=kristal, gugus=gugus, tombak=tombak,
              serpih=serpih, retak=retak, permata=permata, tirai=tirai, tiang=tiang, taring=taring, sabit=sabit, ruas=ruas, ombak=ombak, roda=roda, heliks=heliks, boneka=boneka, kayubakar=kayubakar)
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
        p, n, c, f, t = m.siap(); f = f.reshape(-1); t = np.column_stack([t[:, 0], 1 - t[:, 1]])
        lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
        q = dict(POSITION=self.acc(p.astype("<f4"), "VEC3", 5126, 34962, True), NORMAL=self.acc(n.astype("<f4"), "VEC3", 5126, 34962),
                 TEXCOORD_0=self.acc(t.astype("<f4"), "VEC2", 5126, 34962), COLOR_0=self.acc(np.column_stack([lin, np.ones(len(lin))]).astype("<f4"), "VEC4", 5126, 34962))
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

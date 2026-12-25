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
    q = Mesh((m.p * np.asarray(s)) @ np.asarray(R).T + np.asarray(t), m.f, m.c, m.bersegi, m.t)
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


# ---------- listrik ----------
def jalur_petir(benih, n=11, ayun=0.13):
    """Garis patah dari (0,0,0) ke (0,1,0): simpangannya besar di tengah dan nol di dua ujung."""
    a = np.random.default_rng(benih); g = []
    for k in range(n):
        v = k / (n - 1); q = ayun * min(1, v * 5, (1 - v) * 5) * (1 if k % 2 else -1)
        w = a.uniform(-0.9, 0.9) + (benih % 3); g.append(V(np.cos(w) * q * a.uniform(0.5, 1.2), v + (a.uniform(-0.25, 0.25) / n if 0 < k < n - 1 else 0), np.sin(w) * q * a.uniform(0.5, 1.2)))
    return g


def petir(tebal=1.0, sisi=5):
    """Kilat setinggi 1: satu batang patah-patah dan tiga cabang. Selubungnya memakai jalur yang sama dengan jari-jari lebih besar."""
    g = jalur_petir(4); m = [pipa(g, lambda v: 0.020 * tebal * (1 - 0.35 * v), sisi)]
    for k, (d, l) in {2: ((0.8, 0.35, 0.3), 0.24), 5: ((-0.7, 0.45, 0.5), 0.28), 7: ((0.2, 0.4, -0.9), 0.20)}.items():
        d = V(*d) / np.linalg.norm(d); s = V(-d[1], d[0], 0.2)
        c = [g[k] + d * l * t + s * (0.035 if i % 2 else -0.035) * (0 < i < 4) for i, t in enumerate(np.linspace(0, 1, 5))]
        m.append(pipa(c, lambda v: 0.012 * tebal * (1 - 0.8 * v), sisi))
    return gabung(*m)


def selubung(): return petir(3.6, 6)


def menara():
    """Tiang besi berpucuk bola: kaki tiga, gelang kumparan, dan bola di puncak. Tinggi 6,4."""
    besi, tua, emas = (0.44, 0.47, 0.54), (0.24, 0.26, 0.32), (0.86, 0.66, 0.30); m = []
    m.append(pipa([V(0, y, 0) for y in np.linspace(0.2, 5.1, 8)], lambda v: 0.34 - 0.18 * v, 12, warna=lambda v: tua if v < 0.1 else besi))
    for k in range(3):
        w = k * TAU / 3; d = V(np.cos(w), 0, np.sin(w))
        m.append(pipa([d * 1.35 + V(0, 0, 0), d * 1.05 + V(0, 0.5, 0), d * 0.45 + V(0, 1.5, 0), d * 0.12 + V(0, 2.5, 0)], lambda v: 0.20 - 0.08 * v, 8, warna=lambda v: tua))
        m.append(pipa([d * 1.35 + V(0, -0.05, 0), d * 1.35 + V(0, 0.16, 0)], 0.34, 10, warna=lambda v: tua))
    for k in range(5):
        y = 2.5 + k * 0.48; r = 0.56 - 0.045 * k
        m.append(pipa([V(np.cos(q) * r, y, np.sin(q) * r) for q in np.linspace(0, TAU, 21)], 0.085, 7, warna=lambda v: emas))
    b = bola(); m.append(geser(Mesh(b.p, b.f, np.tile((0.93, 0.95, 1.0), (len(b.p), 1)), False, b.t), (0, 5.6, 0), s=0.72))
    return gabung(*m)


# ---------- tanah ----------
def derau3(p, benih, n=5):
    a = np.random.default_rng(benih); q = np.zeros(len(p))
    for k in range(n):
        d = a.normal(size=3); d /= np.linalg.norm(d); f = 1.6 * 1.55 ** k; q += np.sin(p @ d * f + a.uniform(0, TAU)) / 1.5 ** k
    return q / 2.2


def batu(benih=3, nu=26, nv=18):
    """Bongkah: bola yang dipepat beberapa bidang lalu diberi lekuk halus, jadi bersudut tumpul seperti batu sungai yang pecah."""
    m = kisi(nu, nv, lambda u, v: V(np.cos(u * TAU) * np.cos((v - 0.5) * np.pi), np.sin((v - 0.5) * np.pi), -np.sin(u * TAU) * np.cos((v - 0.5) * np.pi)), True); m.f = m.f[:, ::-1]
    a = np.random.default_rng(benih); p = m.p.copy()
    for _ in range(11):
        d = a.normal(size=3); d /= np.linalg.norm(d); h = a.uniform(0.70, 0.90); t = p @ d; p -= np.outer(np.maximum(0, t - h) * 0.88, d)
    m.p = p * (1 + 0.045 * derau3(p, benih + 1))[:, None]
    return m


def balok(w, h, l, benih, bulat=0.16, n=7, kasar=0.05):
    """Balok batu dengan tepi tumpul dan muka tidak rata. UV menurut muka terbesarnya."""
    p, f, uv = [], [], []
    for sumbu in range(3):
        for sisi in (-1, 1):
            o = len(p); u, v = [k for k in range(3) if k != sumbu]
            for j in range(n + 1):
                for i in range(n + 1):
                    q = np.zeros(3); q[sumbu] = sisi; q[u] = i / n * 2 - 1; q[v] = j / n * 2 - 1; p.append(q); uv.append((i / n * 0.5 + 0.25 * (sumbu == 1), j / n * 0.5 + 0.25 * sisi + 0.25))
            for j in range(n):
                for i in range(n):
                    a, b = o + j * (n + 1) + i, o + j * (n + 1) + i + 1; c, d = a + n + 1, b + n + 1
                    k = (sisi > 0) ^ (sumbu == 1); f += [(a, b, d), (a, d, c)] if k else [(a, d, b), (a, c, d)]
    p = np.array(p); s = V(w, h, l) / 2; q = p * s; dalam = np.clip(q, -(s - bulat), s - bulat); d = q - dalam; pj = np.linalg.norm(d, axis=1, keepdims=True)
    q = dalam + d / np.maximum(pj, 1e-9) * np.minimum(pj, bulat); arah = q / np.maximum(np.linalg.norm(q, axis=1, keepdims=True), 1e-9)
    return Mesh(q + arah * (kasar * derau3(q * 2.2 / max(w, h) * 1.6, benih))[:, None], f, None, False, uv)


def lempeng():
    """Satu lempeng dinding: tegak, kakinya lebih tebal, pucuknya miring dan gompal. Lebar 2, tinggi 3."""
    m = balok(2.0, 3.0, 1.0, 5, 0.20, 9, 0.10); y = (m.p[:, 1] + 1.5) / 3
    m.p[:, 0] *= 1.06 - 0.14 * y; m.p[:, 2] *= 1.22 - 0.42 * y; m.p[:, 1] += 0.24 * halus(y, 0.7, 1) * m.p[:, 0] - 0.30 * halus(y, 0.8, 1) * np.maximum(0, np.sin(m.p[:, 0] * 4 + 1))
    m.p[:, 2] += 0.07 * np.sin(m.p[:, 1] * 4.2); return m


def pilar():
    """Pilar bersegi enam dari ruas batu yang sedikit bergeser. Jari-jari 1, tinggi 4."""
    m = []; a = np.random.default_rng(8)
    for k, (y0, y1) in enumerate(((0, 1.15), (1.1, 1.95), (1.9, 3.05), (3.0, 4.0))):
        r = (1.0, 0.93, 0.97, 0.90)[k]; g = a.uniform(0, 1)
        def f(u, v, r=r, y0=y0, y1=y1, g=g):
            w = u * TAU; s = np.cos(np.pi / 6) / np.cos((w + g * 0.2) % (np.pi / 3) - np.pi / 6); q = r * (0.35 + 0.65 * s) * (1 - 0.10 * (1 - halus(v, 0, 0.12)) - 0.10 * halus(v, 0.88, 1))
            return V(np.cos(w) * q, y0 + (y1 - y0) * v, -np.sin(w) * q)
        q = kisi(24, 7, f, True); q.f = q.f[:, ::-1]; q.t = q.t * V(2, 0.28) + V(0, 0.25 * k); m.append(q)
    def tutup(u, v): return V(np.cos(u * TAU) * 0.81 * v, 4.0 + 0.10 * (1 - v) + 0.04 * np.sin(u * TAU * 3) * v, np.sin(u * TAU) * 0.81 * v)
    q = kisi(24, 4, tutup, True); q.f = q.f[:, ::-1]; m.append(q); return gabung(*m)


def kepalan():
    """Kepalan batu menghadap -Z: telapak, empat jari tertekuk yang celahnya dalam, ibu jari menyilang, pergelangan."""
    m = [geser(balok(1.75, 1.45, 1.25, 31, 0.30, 6, 0.05), (0, 0.02, 0.30)), geser(balok(1.25, 1.10, 1.0, 37, 0.30, 5, 0.06), (0.02, -0.05, 1.35))]
    for k in range(4):
        x = (k - 1.5) * 0.47; h = (0.62, 0.74, 0.70, 0.56)[k]
        m += [_bilah((x, h, 0.35), (x, h - 0.02, -0.62), 0.235), _bilah((x, h - 0.02, -0.66), (x, -0.36, -0.72), 0.245), _bilah((x, -0.50, -0.60), (x, -0.56, 0.0), 0.225)]
    m += [_bilah((-1.02, 0.10, 0.45), (-0.98, -0.22, -0.55), 0.25), _bilah((-0.92, -0.30, -0.80), (0.10, -0.34, -1.02), 0.235)]
    q = gabung(*m); q.p = q.p * (1 + 0.02 * derau3(q.p * 1.5, 12))[:, None]; return q


def _bilah(a, b, r, sisi=10, lapis=7):
    """Batang tumpul dari a ke b berjari-jari r: jari dan ibu jari kepalan."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L; s = np.cross(d, (0.3, 1, 0.2)); s /= np.linalg.norm(s); t = np.cross(d, s)
    def f(u, v):
        w = u * TAU; e = np.clip((v - 0.5) * 2, -1, 1); q = np.sqrt(np.clip(1 - np.abs(e) ** 5, 0, 1)); y = v * (L + 1.2 * r) - 0.6 * r; g = (np.abs(np.cos(w)) ** 4 + np.abs(np.sin(w)) ** 4) ** -0.25
        return V(*[a[i] + d[i] * y + (s[i] * np.cos(w) + t[i] * np.sin(w)) * r * q * g for i in range(3)])
    m = kisi(sisi, lapis, f, True); return m


def kubah():
    """Setengah bola untuk kurungan, dua muka supaya terlihat dari dalam."""
    m = kisi(28, 10, lambda u, v: V(np.cos(u * TAU) * np.cos(v * np.pi / 2), np.sin(v * np.pi / 2), -np.sin(u * TAU) * np.cos(v * np.pi / 2)), True); m.f = m.f[:, ::-1]; m.t = m.t * V(3, 1)
    return dua_muka(m)


def panggung():
    """Panggung persegi: muka atasnya rata untuk dipijak, sisinya bongkah bertumpuk. Lebar 2, tinggi 0,8."""
    m = [geser(balok(2.0, 0.42, 2.0, 61, 0.09, 8, 0.015), (0, 0.59, 0))]; a = np.random.default_rng(4)
    for k in range(4):
        for i in range(3):
            w = k * np.pi / 2; x = (i - 1) * 0.62; q = balok(0.66, 0.52, 0.42, 70 + k * 3 + i, 0.10, 3, 0.04)
            m.append(geser(geser(q, (x, 0.24 + a.uniform(-.03, .03), 0.80 + a.uniform(-.05, .07))), R=putar("y", w)))
    return gabung(*m)


def lembar():
    """Lembar tegak dua muka, lebar 2 tinggi 1, sedikit beruas supaya bisa dipakai melengkung."""
    return dua_muka(kisi(8, 4, lambda u, v: V(u * 2 - 1, v, 0.03 * np.sin(u * TAU))))


def bongkah():
    """Bongkah kotak bersudut tumpul, sisi 2: balok es, peti, dan bata besar."""
    return balok(2.0, 2.0, 2.0, 91, 0.10, 9, 0.02)


def luar(m):
    """Balik segitiganya kalau permukaannya menghadap ke dalam."""
    a, b, c = (m.p[m.f[:, i]] for i in range(3))
    if (np.cross(a, b) * c).sum() < 0: m.f = m.f[:, ::-1]
    return m


def gelang(nu=26, nv=9):
    """Gelang gemuk rebah, jari-jari 1: mata rantai, borgol, dan bingkai."""
    return luar(kisi(nu, nv, lambda u, v: V(np.cos(u * TAU) * (1 + 0.2 * np.cos(v * TAU)), 0.2 * np.sin(v * TAU), np.sin(u * TAU) * (1 + 0.2 * np.cos(v * TAU))), True))


def kait():
    """Mata kait bercakar dua, menghadap -Z, pangkalnya di belakang."""
    def sisi(k):
        g = [(k * 0.10, 0, 0.9), (k * 0.14, 0, 0.3), (k * 0.36, 0, -0.35), (k * 0.86, 0, -0.62), (k * 1.10, 0, -0.18), (k * 0.98, 0, 0.32)]
        return luar(pipa(lengkung(g, 18), lambda v: 0.20 * (1 - v ** 3) + 0.015, 9))
    b = luar(kisi(12, 8, lambda u, v: V(0.30 * np.sin(v * np.pi) * np.cos(u * TAU), 0.30 * np.sin(v * np.pi) * np.sin(u * TAU), 0.42 - 0.9 * v), True))
    return gabung(sisi(1), sisi(-1), b, geser(gelang(), (0, 0, 1.12), putar("z", np.pi / 2), 0.26))


def palu():
    """Palu tempa: kepala bersegi dengan dua gelang tebal di ujungnya, gagang ke bawah. Tinggi kira-kira 5."""
    k = [geser(balok(1.5, 1.35, 1.9, 101, 0.12, 5, 0.02), (0, 4.1, 0))]
    for z in (-1, 1): k += [geser(balok(1.95, 1.8, 0.62, 103 + z, 0.10, 5, 0.02), (0, 4.1, z * 1.12)), geser(balok(1.55, 1.4, 0.22, 107 + z, 0.08, 3, 0.015), (0, 4.1, z * 1.5))]
    k += [luar(pipa([(0, y, 0) for y in np.linspace(0.15, 3.6, 9)], lambda v: 0.17 + 0.03 * np.cos(v * 25), 10))]
    k += [geser(gelang(14, 6), (0, y, 0), s=0.24) for y in (0.3, 1.5, 3.2)] + [geser(balok(0.5, 0.45, 0.5, 111, 0.2, 3, 0.02), (0, 0.05, 0))]
    return gabung(*k)


def pedang():
    """Bilah lurus menghadap -Z, panjang 1 sampai ujungnya, dengan alur di tengah dan mata yang tipis."""
    def f(u, v):
        w = u * TAU; lebar = 0.062 * (1 - 0.18 * v) * (1 if v < 0.86 else max(0.0, 1 - ((v - 0.86) / 0.14) ** 1.6)); c, s = np.cos(w), np.sin(w)
        return V(lebar * np.sign(c) * abs(c) ** 0.9, 0.018 * np.sign(s) * abs(s) ** 1.7 * (1 - 0.35 * np.exp(-(c / 0.25) ** 2)) * (1 - 0.6 * v), -v)
    return luar(kisi(20, 22, f, True))


def bor():
    """Mata bor menghadap -Z: kerucut dengan tiga ulir dalam yang mengerucut. Panjang 3, jari-jari pangkal 1."""
    def f(u, v):
        w = u * TAU; r = (1 - v) ** 0.8 * (1 if v > 0.04 else v / 0.04); g = 0.5 + 0.5 * np.cos(3 * (w - v * 5.2)); r = r * (0.62 + 0.38 * g ** 0.6)
        return V(np.cos(w) * r, np.sin(w) * r, 1.0 - 3.0 * v)
    return luar(kisi(42, 24, f, True))


def tungku():
    """Tungku batu bulat bertutup kubah, mulutnya melengkung ke -Z, cerobong pendek di atas. Tinggi 3."""
    badan = lathe([(0.0, 0.0), (1.12, 0.0), (1.16, 0.3), (1.02, 0.42), (1.08, 0.9), (1.04, 1.5), (0.86, 1.98), (0.56, 2.28), (0.42, 2.36), (0.42, 2.92), (0.52, 3.0), (0.36, 3.02), (0.30, 2.7), (0.0, 2.6)], 26)
    d = derau3(badan.p * 2.2, 21); badan.p = badan.p * np.column_stack([1 + 0.035 * d, np.ones(len(d)), 1 + 0.035 * d])
    m = [badan]
    for i in range(9):
        a = np.pi * i / 8; m.append(geser(geser(balok(0.34, 0.30, 0.52, 120 + i, 0.12, 3, 0.04), (0.66, 0, 0), putar("z", 0)), (0, 0.72, -0.94), putar("z", a)))
    for x in (-0.66, 0.66): m.append(geser(balok(0.36, 0.55, 0.52, 131, 0.12, 3, 0.04), (x, 0.40, -0.94)))
    m.append(geser(balok(1.7, 0.22, 0.6, 133, 0.12, 4, 0.03), (0, 0.11, -0.98)))
    return gabung(*m)


def patung():
    """Sosok penyihir berdiri menghadap -Z, satu tangan terulur, memakai topi runcing. Tinggi kira-kira 6."""
    m = [_bilah((-0.5, 0.35, 0.05), (-0.48, 1.9, 0), 0.40), _bilah((0.5, 0.35, -0.12), (0.46, 1.9, 0), 0.40),
         lathe([(0.0, 1.0), (1.18, 1.0), (1.05, 1.5), (0.84, 2.2), (0.90, 2.9), (1.02, 3.6), (0.86, 4.0), (0.34, 4.2), (0.0, 4.25)], 18),
         _bilah((-1.05, 3.75, 0), (-1.28, 2.75, 0.08), 0.32), _bilah((-1.28, 2.7, 0.08), (-1.12, 1.95, -0.22), 0.28),
         _bilah((1.05, 3.75, 0), (1.25, 3.35, -0.8), 0.32), _bilah((1.25, 3.35, -0.85), (1.05, 3.75, -1.7), 0.28)]
    m = [luar(q) for q in m]
    m[2].p[:, 2] *= 0.72
    m.append(geser(luar(kisi(16, 10, lambda u, v: V(np.cos(u * TAU) * np.sin(v * np.pi), np.cos(v * np.pi), np.sin(u * TAU) * np.sin(v * np.pi)), True)), (0, 4.78, -0.02), s=0.58)); topi = lathe([(0.0, 5.02), (1.02, 4.98), (1.0, 5.08), (0.62, 5.16), (0.5, 5.6), (0.30, 6.05), (0.10, 6.45), (0.0, 6.55)], 18)
    topi = luar(topi); topi.p[:, 2] += 0.30 * np.clip(topi.p[:, 1] - 5.2, 0, 2) ** 1.5 * 0.5; m.append(topi)
    q = gabung(*m); q.p = q.p * (1 + 0.012 * derau3(q.p * 2, 23))[:, None]; return q


# ---------- makhluk penjaga: badan dari irisan sepanjang tulangnya, bulu dan zirahnya ditempel ----------
def keluar(m):
    """Seperti luar, untuk bagian yang tidak di pusat atau tidak tertutup."""
    p = m.p - m.p.mean(0); a, b, c = (p[m.f[:, i]] for i in range(3))
    if (np.cross(b - a, c - a) * (a + b + c)).sum() < 0: m.f = m.f[:, ::-1]
    return m


def kulit(iris, sisi=16, n=26, uv=(1, 1), datar_bawah=0.0):
    """Kulit licin lewat irisan (x, y, z, jari samping, jari tegak); irisannya tegak lurus jalannya."""
    k = np.array(iris, float); u = np.r_[0, np.cumsum(np.maximum(0.05, np.linalg.norm(np.diff(k[:, :3], axis=0), axis=1)))]; s = np.linspace(0, u[-1], n + 1)
    m = np.zeros_like(k); m[1:-1] = (k[2:] - k[:-2]) / (u[2:] - u[:-2])[:, None]; m[0] = (k[1] - k[0]) / (u[1] - u[0]); m[-1] = (k[-1] - k[-2]) / (u[-1] - u[-2])
    q = []
    for x in s:
        i = min(len(u) - 2, int(np.searchsorted(u, x, "right")) - 1); h = u[i + 1] - u[i]; w = (x - u[i]) / h
        q.append((2 * w ** 3 - 3 * w * w + 1) * k[i] + (w ** 3 - 2 * w * w + w) * h * m[i] + (3 * w * w - 2 * w ** 3) * k[i + 1] + (w ** 3 - w * w) * h * m[i + 1])
    q = np.array(q); g = np.gradient(q[:, :3], axis=0); g /= np.linalg.norm(g, axis=1, keepdims=True); X = V(1, 0, 0); tegaknya = []
    for d in g:  # arah tegaknya diteruskan dari irisan sebelumnya, jadi kulitnya tidak terpilin
        s = X - d * (X @ d); y = np.cross(d, s / np.linalg.norm(s)); acu = tegaknya[-1] if tegaknya else (V(0, 1, 0) if abs(d[1]) < 0.7 else V(0, 0, 1)); tegaknya.append(y if y @ acu >= 0 else -y)
    def f(a, v):
        i = int(round(v * n)); w = a * TAU; d = g[i]; samping = X - d * (X @ d); samping /= np.linalg.norm(samping); atas = tegaknya[i]
        r = q[i, 3:].clip(0.004); tegak = np.sin(w); tegak = tegak * (1 - datar_bawah) if tegak < 0 else tegak
        return q[i, :3] + samping * np.cos(w) * r[0] + atas * tegak * r[1]
    h = keluar(kisi(sisi, n, f, True)); h.t = h.t * V(*uv); return h


def gimbal(a, b, r, gepeng=0.45, atas=(0, 1, 0), sisi=4, lengkung_=0.0):
    """Sejumput bulu: kerucut gepeng dari a ke ujung runcing b."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L; s = np.cross(d, np.array(atas, float)); s /= max(np.linalg.norm(s), 1e-6); n = np.cross(s, d)
    def f(u, v):
        w = u * TAU; e = r * (1 - v) ** 0.8 * (0.55 + 0.45 * np.sin(min(1, v * 2.4 + 0.25) * np.pi / 2)); return a + d * L * v + s * np.cos(w) * e + n * (np.sin(w) * e * gepeng + lengkung_ * L * v * v)
    return keluar(kisi(sisi, 2, f, True))


def telur(c, r, nu=12, nv=8):
    return geser(keluar(kisi(nu, nv, lambda u, v: V(np.cos(u * TAU) * np.sin(v * np.pi) * r[0], np.cos(v * np.pi) * r[1], np.sin(u * TAU) * np.sin(v * np.pi) * r[2]), True)), c)


def balik(m):
    """Cermin kiri kanan."""
    q = Mesh(m.p * V(-1, 1, 1), m.f[:, ::-1], m.c, m.bersegi, m.t); q.muka = m.muka; return q


def serigala():
    """Badan serigala menghadap -Z: dada dalam, pinggang ramping, surai tebal, moncong terbuka, telinga tegak, ekor lebat. Kakinya terpisah."""
    m = [kulit([(0, .12, 1.32, .05, .05), (0, .10, 1.16, .27, .32), (0, .06, .84, .37, .43), (0, .10, .36, .31, .36), (0, .03, -.12, .40, .50), (0, -.02, -.60, .45, .62), (0, .16, -1.00, .40, .58),
                (0, .50, -1.30, .36, .50), (0, .82, -1.54, .36, .44), (0, 1.00, -1.80, .37, .37), (0, 1.01, -2.04, .33, .29), (0, .94, -2.20, .215, .195), (0, .89, -2.40, .165, .15), (0, .85, -2.58, .125, .115), (0, .83, -2.66, .03, .03)], 14, 30, (2, 2.4)),
         kulit([(0, .72, -1.92, .17, .08), (0, .65, -2.16, .145, .08), (0, .59, -2.38, .10, .06), (0, .58, -2.50, .02, .02)], 9, 7), telur((0, .89, -2.63), (.08, .065, .06), 8, 5)]
    for x in (-1, 1):
        m += [gimbal((x * .19, 1.18, -1.80), (x * .32, 1.74, -1.66), .19, .45, (0, 0, 1), 7), gimbal((x * .30, .98, -1.98), (x * .52, .74, -1.50), .20, .5), gimbal((x * .32, .80, -1.80), (x * .54, .42, -1.32), .22, .5), gimbal((x * .22, .66, -1.80), (x * .34, .26, -1.42), .20, .5)]
        m += [gimbal((x * (.10 + .01 * k), .80, -2.22 - .10 * k), (x * (.10 + .005 * k), .68 if k != 2 else .60, -2.23 - .10 * k), .032, 1, (0, 0, 1), 4) for k in range(4)]
    a = np.random.default_rng(17)
    # surai: baris jumput yang rebah ke belakang, makin ke punggung makin pendek
    for z, y, r, L, n in ((-1.58, .84, .36, .62, 7), (-1.34, .58, .40, .66, 9), (-1.06, .28, .43, .62, 9), (-.74, .10, .46, .50, 7), (-.34, .05, .44, .38, 7), (.12, .10, .39, .32, 5), (.62, .10, .36, .30, 5)):
        for k in range(n):
            w = np.pi * (-0.12 + 1.24 * (k + .5) / n) + a.uniform(-.08, .08); c, s = np.cos(w), np.sin(w); q = V(c * r * .92, y + s * r * 1.12, z); arah = V(c * .32, .10 + s * .30, 1) * L * a.uniform(.85, 1.2)
            m.append(gimbal(q, q + arah, .19, .40, V(c, s, 0)))
    for k in range(5): m.append(gimbal((a.uniform(-.2, .2), -.10 - .02 * k, -1.02 + .20 * k), (a.uniform(-.2, .2), -.72 - .05 * np.sin(k), -.92 + .24 * k), .17, .5, (0, 0, 1)))
    ekor = [V(0, .18, 1.22), V(0, .20, 1.56), V(0, .06, 1.90), V(0, .02, 2.24), V(0, .20, 2.56)]
    m.append(kulit([(0, .16, 1.10, .13, .13), (0, .18, 1.50, .16, .16), (0, .06, 1.90, .21, .21), (0, .06, 2.30, .17, .17), (0, .30, 2.80, .01, .01)], 9, 9))
    for i, q in enumerate(ekor):
        for k in range(5):
            w = k * TAU / 5 + i * .6; d = V(np.cos(w), np.sin(w), 0); m.append(gimbal(q + d * .11, q + d * .30 + V(0, .10 * (i > 2), .52), .13, .5, d))
    return gabung(*m)


def kakihewan():
    """Satu kaki binatang: paha di (0, 0, 0), telapak di bawah, menghadap -Z. Tinggi 1,7."""
    m = [kulit([(0, .34, .02, .06, .12), (0, .16, 0, .19, .34), (0, -.16, .02, .19, .32), (0, -.52, .10, .135, .20), (0, -.80, .20, .095, .125), (0, -1.10, .10, .085, .10), (0, -1.38, -.02, .10, .12), (0, -1.50, -.06, .05, .08)], 10, 14),
         telur((0, -1.47, -.14), (.165, .105, .23), 10, 6)]
    m += [telur((x, -1.50, -.33), (.062, .07, .10), 7, 5) for x in (-.10, 0, .10)] + [gimbal((x, -1.50, -.40), (x, -1.56, -.54), .032, .8, sisi=4) for x in (-.10, 0, .10)]
    m += [gimbal((x * .12, -.42, .18), (x * .16, -.74, .46), .12, .5, (0, 0, 1)) for x in (-1, 0, 1)]
    return gabung(*m)


def bulu(a, d, L, lebar, tebal=0.03, turun=0.10):
    """Sehelai bulu burung dari a ke arah d, ujungnya membulat runcing."""
    a, d = np.array(a, float), np.array(d, float); d /= np.linalg.norm(d); s = V(d[2], 0, -d[0]); s /= np.linalg.norm(s)
    def fn(p, v):
        c = p * TAU; g = lebar * 0.5 * np.sin(np.pi * min(1, v * 0.93 + 0.10)) ** 0.55
        return a + d * L * v + s * np.cos(c) * g + V(0, 1, 0) * (tebal * np.sin(c) * (1 - 0.7 * v) - turun * L * v * v)
    return keluar(kisi(8, 6, fn, True))


def elang():
    """Badan elang menghadap -Z tanpa sayap: kepala, paruh bengkok, dada berbulu, ekor kipas, cakar terlipat."""
    m = [kulit([(0, .02, 1.05, .05, .04), (0, .02, .80, .17, .13), (0, 0, .40, .29, .26), (0, -.02, -.05, .36, .36), (0, .03, -.46, .32, .34), (0, .15, -.78, .235, .25), (0, .22, -1.00, .225, .225), (0, .21, -1.20, .16, .165), (0, .19, -1.30, .05, .06)], 14, 22, (2, 1.6)),
         kulit([(0, .20, -1.22, .10, .10), (0, .20, -1.36, .085, .085), (0, .15, -1.50, .055, .065), (0, .04, -1.56, .025, .035), (0, -.05, -1.53, .004, .004)], 9, 10)]
    for x in (-1, 1):
        m.append(gimbal((x * .13, .33, -1.24), (x * .22, .34, -.88), .07, .5)); m.append(kulit([(x * .15, -.20, .30, .10, .10), (x * .18, -.38, .16, .07, .07), (x * .19, -.50, .02, .035, .035)], 7, 6))
        m += [gimbal((x * .19, -.49, .03), (x * .19 + k * .10, -.60, -.20 + .05 * abs(k)), .038, .8, sisi=4) for k in (-1, 0, 1)]
    for k in range(7):
        w = (k - 3) * .17; q = bulu((w * .5, .03 - .012 * abs(k - 3), .72), (np.sin(w), 0, np.cos(w)), 1.10 - .05 * abs(k - 3), .27, .03, .06); q.t = np.column_stack([q.t[:, 0] * .5 + .1 * k, q.t[:, 1]]); m.append(q)
    a = np.random.default_rng(23)
    for z, y, r, n in ((-.86, .17, .23, 7), (-.58, .07, .30, 8), (-.24, 0, .35, 8), (.12, -.01, .34, 7)):
        for k in range(n):
            w = k * TAU / n + z * 3; c, s = np.cos(w), np.sin(w); q = V(c * r * .93, y + s * r * .93, z); m.append(gimbal(q, q + V(c * .07, s * .07, .40), .13, .4, V(c, s, 0)))
    return gabung(*m)


def sayap():
    """Satu sayap kanan: pangkal di (0, 0, 0), terentang ke +X sejauh 3, bulu ujungnya menjari. Tepi depan di -Z."""
    m = []
    for lapis, (n, awal, jauh, lebar, y) in enumerate(((10, 0.10, 1.0, 0.27, 0.0), (8, 0.06, 0.62, 0.23, 0.055), (6, 0.04, 0.34, 0.19, 0.10))):
        for k in range(n):
            u = k / (n - 1); x = awal + (2.05 if lapis == 0 else 1.75 - 0.15 * lapis) * u; w = 0.12 + 1.32 * u ** 1.6
            L = jauh * (1.15 + 0.35 * np.sin(np.pi * u) + (0.35 * u if lapis == 0 else 0)); d = V(np.sin(w), 0, np.cos(w)); s = V(d[2], 0, -d[0]); a = V(x, y + 0.16 * np.sin(np.pi * u * 0.9), -0.30 - 0.12 * np.sin(np.pi * u) + 0.10 * u)
            def fn(p, v, a=a, d=d, s=s, L=L, lebar=lebar):
                c = p * TAU; g = lebar * 0.5 * np.sin(np.pi * min(1, v * 0.93 + 0.10)) ** 0.55; return a + d * L * v + s * np.cos(c) * g + V(0, 1, 0) * (0.030 * np.sin(c) * (1 - 0.7 * v) - 0.10 * L * v * v)
            q = keluar(kisi(8, 6, fn, True)); q.t = np.column_stack([q.t[:, 0] * 0.5 + 0.09 * k, q.t[:, 1]]); m.append(q)
    m.append(keluar(pipa(lengkung([(0, 0.02, -0.26), (0.75, 0.16, -0.46), (1.55, 0.18, -0.44), (2.25, 0.08, -0.22)], 14), lambda v: 0.115 * (1 - 0.65 * v), 9)))
    return gabung(*m)


def golem():
    """Dada, bahu, dan kepala golem batu menghadap -Z, dari bongkah yang saling mengunci. Lengan dan kakinya terpisah."""
    m = [balok(2.30, 1.75, 1.50, 201, 0.30, 6, 0.10), geser(balok(1.45, .80, 1.10, 203, .22, 4, .07), (0, -1.10, .02)), geser(batu(12, 14, 9), (0, .62, .38), s=(1.05, .80, .72)),
         geser(balok(1.12, 1.0, 1.0, 207, .22, 5, .06), (0, 1.62, -.60)), geser(balok(1.26, .32, .46, 209, .12, 4, .05), (0, 1.92, -1.04), putar("x", .15)), geser(balok(.94, .38, .58, 211, .12, 4, .05), (0, 1.20, -1.0)), geser(balok(.70, .60, .66, 213, .14, 4, .05), (0, .98, -.42))]
    for x in (-1, 1):
        m += [geser(batu(20 + x, 14, 9), (x * 1.42, .66, .02), putar("z", x * .4), (.74, .70, .78)), geser(balok(.92, .34, 1.05, 215 + x, .14, 4, .06), (x * 1.44, 1.16, .02), putar("z", -x * .30)), geser(balok(.80, .72, .34, 219 + x, .14, 3, .05), (x * .54, .28, -.80), putar("y", x * .18)),
              geser(balok(.62, .42, .30, 223 + x, .10, 2, .05), (x * .40, -.42, -.76)), geser(balok(.26, .32, .36, 227 + x, .08, 2, .04), (x * .50, 1.52, -1.02))]
    return gabung(*m)


def lengan():
    """Lengan golem dari bahu (0, 0, 0) menggantung ke bawah, berujung kepalan besar. Panjang 3,2."""
    m = [geser(batu(31, 14, 9), (0, -.18, 0), s=(.42, .52, .42)), geser(balok(.62, .80, .60, 233, .16, 4, .05), (0, -.78, .02)), geser(balok(1.02, 1.12, .98, 235, .20, 5, .07), (0, -1.62, 0)), geser(balok(1.16, .28, 1.12, 237, .10, 4, .05), (0, -1.28, 0)), geser(balok(1.10, .74, .84, 239, .16, 4, .05), (0, -2.48, .12))]
    m += [geser(balok(.30, .62, .42, 241 + k, .10, 3, .03), (x, -2.66 + .04 * (k % 2), -.42)) for k, x in enumerate((-.42, -.14, .14, .42))] + [geser(balok(.30, .30, .74, 247, .10, 3, .03), (.62, -2.40, -.22), putar("y", .3))]
    return gabung(*m)


def kesatria():
    """Kesatria berzirah menghadap -Z: helm bervisor dan berjambul, bahu berlapis, jubah di punggung, tangan kanan terulur. Tinggi 6,3."""
    satu = [keluar(_bilah((.42, 1.95, 0), (.46, 1.10, -.05), .30, 9, 5)), kulit([(.47, 1.22, -.04, .20, .20), (.47, .95, .02, .28, .30), (.47, .55, .04, .23, .25), (.47, .12, 0, .22, .24)], 10, 8), geser(telur((0, 0, 0), (.24, .20, .20), 9, 6), (.46, 1.14, -.20)),
            geser(balok(.46, .26, .86, 301, .11, 3, .01), (.48, .14, -.16))]
    for k in range(3):  # bahu: tiga lapis yang bertumpuk
        satu.append(geser(kisi(10, 3, lambda u, v: V(np.cos(u * TAU) * np.sin(v * 1.62) * .56, np.cos(v * 1.62) * .44, np.sin(u * TAU) * np.sin(v * 1.62) * .60), True), (1.10 + .10 * k, 4.02 - .24 * k, 0), putar("z", -.35 - .12 * k), 1 - .06 * k))
    satu[4:] = [keluar(q) for q in satu[4:]]
    m = satu + [balik(q) for q in satu]
    m += [kulit([(0, 2.15, 0, .62, .46), (0, 2.45, 0, .60, .44), (0, 2.80, 0, .66, .46), (0, 3.25, -.03, .88, .60), (0, 3.70, -.04, .98, .64), (0, 4.10, 0, .72, .46), (0, 4.32, 0, .30, .28)], 14, 12), geser(balok(.16, 1.25, .16, 303, .07, 2, .0), (0, 3.45, -.64), putar("x", .10))]
    for k in range(8):  # rok zirah: lempeng yang menggantung
        w = k * TAU / 8 + .39; m.append(geser(geser(balok(.60, 1.05, .14, 305 + k, .06, 2, .01), (0, -.50, 0), putar("x", .22)), (np.sin(w) * .60, 2.35, np.cos(w) * .48), putar("y", w)))
    helm = lathe([(0, 4.30), (.34, 4.32), (.46, 4.46), (.52, 4.78), (.52, 5.10), (.42, 5.42), (.20, 5.62), (0, 5.68)], 16); m.append(keluar(helm)); visor = balok(.78, .74, .52, 321, .16, 5, 0.0); visor.p[:, 2] += .25 * np.abs(visor.p[:, 0]); m.append(geser(visor, (0, 4.78, -.40)))
    for k in range(5): m.append(gimbal((0, 5.46 + .08 * np.sin(k), -.26 + .18 * k), (0, 5.98 - .06 * k, .10 + .32 * k), .24, .28, (1, 0, 0), 6))
    m += [keluar(_bilah((1.20, 3.70, 0), (1.42, 3.12, -.52), .24, 9, 5)), kulit([(1.44, 3.06, -.46, .22, .22), (1.36, 3.20, -.82, .27, .27), (1.18, 3.46, -1.36, .20, .20)], 9, 7), telur((1.10, 3.58, -1.60), (.22, .24, .26), 9, 6),
          keluar(_bilah((-1.20, 3.70, 0), (-1.44, 2.92, -.08), .24, 9, 5)), kulit([(-1.45, 2.90, -.04, .22, .22), (-1.32, 2.86, -.42, .27, .27), (-1.00, 2.92, -.88, .20, .20)], 9, 7), telur((-.90, 2.95, -1.04), (.22, .24, .24), 9, 6)]
    m += [keluar(pipa([(-.88, y, -1.10) for y in np.linspace(.10, 5.9, 5)], .075, 7))]
    jubah = kisi(10, 6, lambda u, v: V((u - .5) * (1.5 + 1.1 * (1 - v)), .45 + 3.55 * v, .46 + .55 * (1 - v) ** 1.5 + .09 * np.sin(u * 19) * (1 - v) - .30 * (2 * u - 1) ** 2)); m.append(dua_muka(jubah))
    return gabung(*m)


def kepalanaga():
    """Kepala naga menghadap -Z tanpa rahang bawah: moncong panjang, alis tebal, dua tanduk besar menyapu ke belakang, surai duri di pipi."""
    m = [kulit([(0, .02, 1.05, .05, .05), (0, .02, .92, .46, .44), (0, .08, .50, .50, .47), (0, .14, .10, .47, .43), (0, .10, -.30, .38, .33), (0, .02, -.72, .27, .22), (0, -.01, -1.12, .25, .20), (0, .00, -1.42, .23, .19), (0, -.03, -1.60, .14, .12), (0, -.05, -1.66, .02, .02)], 16, 26, (2, 2.2), .35)]
    for x in (-1, 1):
        m += [keluar(_bilah((x * .30, .36, -.02), (x * .16, .30, -.62), .13)), telur((x * .13, .13, -1.46), (.09, .08, .12), 8, 6), telur((x * .33, -.02, .22), (.19, .22, .34), 10, 7)]
        m.append(kulit([(x * .27, .36, .18, .02, .02), (x * .28, .40, .26, .15, .15), (x * .38, .72, .72, .13, .13), (x * .52, .92, 1.30, .09, .09), (x * .60, .88, 1.86, .055, .055), (x * .56, .70, 2.22, .005, .005)], 9, 16, (1, 3)))
        for a, b, r in (((x * .40, .14, .42), (x * .98, .34, 1.12), .15), ((x * .42, -.06, .40), (x * 1.02, -.12, 1.02), .15), ((x * .36, -.22, .42), (x * .80, -.56, .92), .13), ((x * .20, .44, .52), (x * .30, .84, 1.12), .10)): m.append(gimbal(a, b, r, .42, (0, 1, 0), 6))
        for k in range(6): m.append(gimbal((x * (.20 - .012 * k), -.10, -.62 - .16 * k), (x * (.205 - .012 * k), -.30 - .09 * (k in (2, 5)), -.64 - .16 * k), .042, 1, (0, 0, 1), 5))
    for k in range(5): m.append(gimbal((0, .30 + .10 * min(k, 2), -.44 + .30 * k), (0, .46 + .16 * min(k, 3), -.12 + .34 * k), .09, .4, (1, 0, 0), 5))
    return gabung(*m)


def rahangnaga():
    """Rahang bawah naga, engselnya di titik nol, menjulur ke -Z, dengan janggut duri."""
    m = [kulit([(0, .02, .18, .04, .04), (0, .00, .08, .33, .15), (0, -.04, -.40, .27, .12), (0, -.05, -.90, .20, .10), (0, -.03, -1.28, .16, .08), (0, -.02, -1.44, .02, .02)], 12, 14, (2, 2))]
    for x in (-1, 1):
        for k in range(5): m.append(gimbal((x * (.21 - .016 * k), .04, -.52 - .17 * k), (x * (.21 - .016 * k), .20 + .07 * (k == 4), -.55 - .17 * k), .038, 1, (0, 0, 1), 5))
        m.append(gimbal((x * .20, -.08, .02), (x * .42, -.44, .56), .12, .45, (0, 1, 0), 6))
    for k in range(3): m.append(gimbal((0, -.12, -1.10 + .34 * k), (0, -.40 - .05 * k, -.80 + .36 * k), .09, .5, (1, 0, 0), 5))
    return gabung(*m)


def badannaga():
    """Satu ruas badan naga sepanjang Z: sisiknya bertumpuk mengembang ke belakang, sirip di punggung, perut rata berlapis."""
    def f(u, v):
        w = u * TAU; r = .40 + .13 * halus(v, 0, .86) - .10 * halus(v, .86, 1); s = 1 + .055 * np.cos(w * 9) * halus(v, .2, .8); y = np.sin(w) * r * s; y *= .80 if y < 0 else 1
        return V(np.cos(w) * r * s, y, -.56 + 1.12 * v)
    m = [keluar(kisi(36, 9, f, True))]
    m.append(gimbal((0, .40, -.22), (0, 1.02, .62), .22, .22, (1, 0, 0), 8, .06))
    for x in (-1, 1): m.append(gimbal((x * .34, .26, -.10), (x * .66, .56, .54), .14, .35, (0, 1, 0), 6))
    return gabung(*m)


def kompas():
    """Ukiran segel rebah di lantai: dua gelang tipis, empat bilah panjang dan empat pendek. Jari-jari 1."""
    def cincin(r, l, h): return keluar(kisi(48, 6, lambda u, v: V(np.cos(u * TAU) * (r + l * np.cos(v * TAU)), h * np.sin(v * TAU) + h, np.sin(u * TAU) * (r + l * np.cos(v * TAU))), True))
    m = [cincin(.955, .045, .03), cincin(.50, .028, .025)]
    for k in range(8):
        a = k * TAU / 8; L, l = (.90, .115) if k % 2 == 0 else (.46, .075); c, s = np.cos(a), np.sin(a); d, n = V(c, 0, s), V(-s, 0, c)
        q = [d * .06, d * L * .34 + n * l, d * L, d * L * .34 - n * l]; atas = d * L * .34 + V(0, .10, 0)
        for i in range(4): m.append(Mesh([q[i], q[(i + 1) % 4], atas], [(0, 1, 2)], None, True))
    return gabung(*m)


def bintang5():
    """Bintang lima ujung yang gembung, rebah menghadap Y. Jari-jari 1."""
    n, p, f = 10, [V(0, .34, 0), V(0, -.34, 0)], []
    for ring, (k, h) in enumerate(((.5, .25), (.88, .10), (1, 0))):
        for i in range(n):
            a = i * TAU / n; r = (1 if i % 2 == 0 else .46) * k; p.append(V(np.sin(a) * r, h, np.cos(a) * r))
    for ring, (k, h) in enumerate(((.5, -.25), (.88, -.10))):
        for i in range(n):
            a = i * TAU / n; r = (1 if i % 2 == 0 else .46) * k; p.append(V(np.sin(a) * r, h, np.cos(a) * r))
    at = lambda ring, i: 2 + ring * n + i % n
    for i in range(n):
        f += [(0, at(0, i), at(0, i + 1)), (1, at(3, i + 1), at(3, i))]
        for a, b in ((0, 1), (1, 2)): f += [(at(a, i), at(b, i), at(b, i + 1)), (at(a, i), at(b, i + 1), at(a, i + 1))]
        for a, b in ((4, 3), (2, 4)): f += [(at(a, i), at(b, i), at(b, i + 1)), (at(a, i), at(b, i + 1), at(a, i + 1))]
    return keluar(Mesh(p, f))


DAFTAR = dict(lidah=lidah, bola=bola, tebas=tebas, corong=corong, rok=rok, piring=piring, alas=alas, kristal=kristal, gugus=gugus, tombak=tombak,
              serpih=serpih, retak=retak, permata=permata, tirai=tirai, tiang=tiang, taring=taring, sabit=sabit, ruas=ruas, ombak=ombak, roda=roda, heliks=heliks, boneka=boneka, kayubakar=kayubakar,
              petir=petir, selubung=selubung, menara=menara, batu=batu, lempeng=lempeng, pilar=pilar, kepalan=kepalan, kubah=kubah, panggung=panggung, lembar=lembar,
              bongkah=bongkah, gelang=gelang, kait=kait, palu=palu, pedang=pedang, bor=bor, tungku=tungku, patung=patung,
              serigala=serigala, kakihewan=kakihewan, elang=elang, sayap=sayap, golem=golem, lengan=lengan, kesatria=kesatria, kepalanaga=kepalanaga, rahangnaga=rahangnaga, badannaga=badannaga, kompas=kompas, bintang5=bintang5)
BATAS = 4000  # segitiga per mesh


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
        q = Path(str(jalur) + ".baru"); q.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(self.b)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(self.b), b"BIN\0") + self.b); q.replace(jalur)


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

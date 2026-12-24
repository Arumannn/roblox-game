#!/usr/bin/env python3
"""Gambar permukaan untuk bentuk skill dan gambar partikel tambahan. Pakai: python3 tekstur.py <folder repo>

Semua dihitung dari derau dan rumus sendiri. Nama t_* dipasang di mesh (warna + tembus), sisanya untuk partikel.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
from buku import API, Derau, halus, lereng

TAU = 2 * np.pi
T = Path(sys.argv[1]) / "assets/skill"
D = [Derau(k) for k in (41, 43, 47, 53)]


def uv(w, h):
    j, i = np.mgrid[0:h, 0:w].astype(np.float32); return (i + .5) / w, 1 - (j + .5) / h


def putar_derau(d, u, *sisa, r=1.0, okt=4):
    """Derau yang menyambung di u = 0 dan 1."""
    return d(np.cos(u * TAU) * r + sisa[0], np.sin(u * TAU) * r + sisa[1], sisa[2] if len(sisa) > 2 else 0.0, okt)


def tulis(nama, rgb, a, kecil=2):
    h, w = a.shape; a = np.clip(a, 0, 1).astype(np.float32); rgb = np.broadcast_to(np.clip(rgb, 0, 1), (h, w, 3)).astype(np.float32)
    g = np.dstack([rgb * a[..., None], a]).reshape(h // kecil, kecil, w // kecil, kecil, 4).mean((1, 3)); al = g[..., 3:]
    c = g[..., :3] / np.maximum(al, 1e-4)
    isi = rgb.reshape(h // kecil, kecil, w // kecil, kecil, 3).mean((1, 3)); c = np.where(al > 0.01, c, isi)
    q = (np.dstack([c, al[..., 0]]) * 255).round().astype(np.uint8)
    im = Image.fromarray(q, "RGBA"); im = im.convert("RGB") if (al > 0.997).all() else im
    im.save(T / f"{nama}.png", optimize=True); print(f"{nama:14} {im.size} {(T / f'{nama}.png').stat().st_size // 1024} KB")


def coretan(u, v, benih, n, tebal, panjang, miring=0.0):
    """Goresan memanjang di arah u (menyambung), tiap goresan punya letak, panjang, dan terang sendiri."""
    r = np.random.default_rng(benih); s = np.zeros_like(u)
    for _ in range(n):
        c, p, l, t, k = r.random(), r.random(), panjang * (0.35 + r.random()), tebal * (0.35 + 1.4 * r.random() ** 2), 0.35 + 0.65 * r.random()
        du = (u - p + 0.5) % 1 - 0.5; dv = v - c - miring * du
        for g in ((-1, 0, 1) if miring else (0,)):
            e = np.clip(1 - (du / l) ** 2, 0, 1); q = np.clip(1 - np.abs(dv + g) / (t * np.sqrt(e) + 1e-5), 0, 1) * (e > 0)
            s = np.maximum(s, q ** 1.4 * e ** 0.6 * k * (0.45 + 0.55 * np.clip(0.5 + du / l * 0.5, 0, 1)))
    return s


def permukaan():
    # lidah api: u keliling, v dari pangkal ke ujung
    u, v = uv(512, 1024)
    n = putar_derau(D[0], u, 0, v * 2.4, okt=4, r=0.9); n2 = putar_derau(D[1], u, 3, v * 5, okt=3, r=1.5)
    q = 1.08 - v * 1.02 + n * 0.75 + n2 * 0.25; tulis("t_api", lereng(np.clip(q * 0.95 - 0.02 - 0.30 * (1 - halus(v, 0, 0.35)), 0, 1), API), halus(q, 0.10, 0.34) * halus(v, 0.02, 0.30))
    # bola pijar: urat terang di antara kerak tua
    u, v = uv(1024, 512)
    n = putar_derau(D[1], u, 0, v * 2.6, r=1.2); urat = 1 - np.abs(n) * 2.6; q = 0.42 + 0.55 * urat + putar_derau(D[2], u, 5, v * 2, r=0.8) * 0.8
    tulis("t_bola", lereng(np.clip(q, 0.05, 1), API), np.ones_like(u))
    # pusaran angin untuk kulit corong
    u, v = uv(2048, 1024)
    s = np.maximum(coretan(u, v, 1, 80, 0.020, 0.30, 0.16), coretan(u, v, 2, 150, 0.007, 0.22, 0.16) * 0.9)
    s = np.maximum(s, coretan(u, v, 3, 14, 0.075, 0.34, 0.16) * 0.8)
    kabut = halus(putar_derau(D[0], u + v * 0.35, 0, v * 3.2, r=1.1) + 0.10, 0, 0.55) * 0.30
    tepi = halus(v, 0, 0.05) * (1 - halus(v, 0.88, 1.0))
    c = 0.80 + 0.20 * s; tulis("t_pusar", np.dstack([c, c, c]), np.clip(s * 0.95 + kabut, 0, 1) * tepi)
    # tebasan: u sepanjang busur, v dari ekor (0) ke mata pisau (1)
    u, v = uv(2048, 512); ujung = np.clip(np.sin(np.pi * u), 0, 1) ** 0.55
    tajam = halus(v, 0.88, 0.955) * (1 - halus(v, 0.965, 0.995)); isi = halus(v, 0.02, 0.92) ** 1.7
    g = np.maximum(coretan(u, v, 7, 46, 0.055, 0.50), coretan(u, v, 8, 110, 0.014, 0.34)); n = D[2](u * 7, v * 2.2, 0, 4)
    a = np.clip(tajam * 1.15 + isi * (0.22 + 1.0 * g + 0.30 * halus(n, -0.1, 0.5)), 0, 1) * ujung
    k = np.clip(0.55 + 0.45 * tajam + 0.35 * g, 0, 1); tulis("t_tebas_angin", lereng(k, [(0, (120, 190, 180)), (0.5, (196, 236, 226)), (1, (255, 255, 255))]), a)
    n = D[3](u * 9 + v * 1.5, v * 2.4, 1, 4); q = 0.10 + 1.02 * v ** 1.25 + n * 0.85 - 0.75 * (1 - ujung)
    tulis("t_tebas_api", lereng(np.clip(q * 0.95 + tajam * 0.5, 0, 1), API), halus(q, 0.12, 0.34) * (1 - halus(v, 0.965, 0.998)) * halus(ujung, 0.1, 0.5))
    # cakram pusaran
    u, v = uv(1024, 1024); x, y = u * 2 - 1, v * 2 - 1; r = np.hypot(x, y); w = np.arctan2(y, x) / TAU
    s = np.maximum(coretan((w + r * 0.55) % 1, r, 11, 46, 0.030, 0.30), coretan((w + r * 0.55) % 1, r, 12, 80, 0.010, 0.22))
    p = np.clip(s + 0.22 * halus(np.sin((w * 5 + r * 3.6) * TAU) * 0.5 + 0.5, 0.35, 1), 0, 1) * halus(r, 0.05, 0.28) * (1 - halus(r, 0.86, 0.99)); c = 0.82 + 0.18 * s
    tulis("t_piring", np.dstack([c] * 3), p)
    es(); air(); uap(); tanah(); lingkar()
    # tirai aurora: sinar tegak yang lebarnya berubah-ubah
    u, v = uv(1024, 512); n = putar_derau(D[0], u, 0, v * 0.25, r=3.4); m = putar_derau(D[1], u, 0, v * 0.12, r=9, okt=2)
    a = np.clip(0.35 + n * 1.3 + m * 0.7, 0, 1) * halus(v, 0, 0.10) * (1 - v) ** 1.25 * 1.7
    tulis("t_aurora", lereng(np.clip(v * 1.15 + n * 0.25, 0, 1), [(0, (200, 255, 214)), (0.18, (70, 246, 168)), (0.5, (54, 190, 226)), (0.8, (150, 92, 246)), (1, (214, 80, 214))]), a)


def air():
    """Ombak: u selebar ombak, v 0..0,41 punggung landai, lewat pucuk, lalu muka. Buih tebal di pucuk, jaring buih di punggung, aliran naik di muka."""
    u, v = uv(1024, 1024); n = D[0](u * 6, v * 5, 0, 4); h = D[1](u * 26, v * 20, 0, 4)
    alir = D[2](u * 20 + n * 0.7, v * 2.0, 3, 4); alus = D[3](u * 44, v * 3.0, 5, 3)
    garis = v + 0.022 * D[3](u * 9, 0 * v, 2, 4) + 0.008 * np.sin(u * TAU * 4)
    pucuk = np.exp(-((garis - 0.43) / 0.075) ** 2); blk = 1 - halus(v, 0.36, 0.46); jauh = np.abs(garis - 0.43)
    # jaring buih: garis tempat derau berganti tanda, seperti buih yang pecah di belakang ombak
    j1 = np.exp(-(D[1](u * 9 + 0.5 * n, v * 13 + 0.4 * n, 7, 3) / 0.055) ** 2); j2 = np.exp(-(D[2](u * 17, v * 24, 9, 3) / 0.07) ** 2)
    jaring = np.clip(0.85 * j1 + 0.55 * j2 * halus(v, 0.12, 0.40), 0, 1) * (0.35 + 0.65 * halus(v, 0.05, 0.40))
    luruh = halus(alir + 0.55 * alus, -0.02, 0.42) * np.exp(-(jauh / 0.20) ** 1.7) * (1 - blk) + 0.8 * halus(h + 0.6 * n, 0.0, 0.4) * np.exp(-(jauh / 0.13) ** 2) * blk
    kaki = halus(garis, 0.90, 0.99) * halus(h, -0.4, 0.2)
    buih = np.clip(pucuk * (0.85 + 0.8 * halus(h, -0.35, 0.3)) + luruh + 0.8 * jaring * blk + 0.2 * halus(alus, 0.1, 0.5) * (1 - blk) + kaki, 0, 1)
    q = np.clip(0.24 + 0.72 * np.exp(-(jauh / 0.17) ** 2) + 0.15 * alir * (1 - blk) + 0.16 * n + 0.10 * np.sin(v * 60 + 4 * n) * blk, 0, 1)
    rgb = lereng(q, [(0, (12, 98, 156)), (0.35, (24, 146, 196)), (0.65, (74, 204, 224)), (1, (190, 248, 244))]); b = buih[..., None]
    tepi = halus(u, 0.0, 0.07) * (1 - halus(u, 0.93, 1.0))
    tulis("t_air", rgb * (1 - b) + b * np.array([0.98, 1.0, 1.0]), np.clip(halus(v, 0.0, 0.14) * tepi, 0, 1))


def uap():
    """Kepulan uap untuk lidah dan tiang: u keliling, v dari pangkal ke ujung. Putih bergulung, ujung dan tepinya habis perlahan."""
    u, v = uv(1024, 1024); g = 0.5 + 0.5 * D[0](u * 6, v * 4, 0, 5); r = D[1](u * 12 + g, v * 7 + g, 2, 5); w = D[2](u * 4, v * 3, 5, 4)
    rgb = lereng(np.clip(0.55 + 0.6 * r + 0.25 * (g - 0.5), 0, 1), [(0, (176, 188, 202)), (0.5, (226, 233, 240)), (1, (255, 255, 255))])
    a = halus(g + 0.5 * r, 0.18 + 0.50 * v, 0.62 + 0.55 * v) * halus(v, 0.0, 0.05) * (1 - halus(v + 0.12 * w, 0.72, 1.0))
    tulis("t_uap", rgb, np.clip(a, 0, 1))


def es():
    """Es bening: lembar pecah tajam yang memudar ke satu sisi, inti biru tua, tepi segi dan ujung terang. u = 6 sisi kristal, v = tinggi."""
    u, v = uv(1024, 1024); s = u * 6; k = np.floor(s).astype(int) % 6; x = (s % 1) - 0.5; y = v * 5
    n, h = D[2](u * 5, v * 5, 2, 4), D[0](u * 16, v * 16, 0, 3)
    dalam = np.zeros_like(u); garis = np.zeros_like(u)
    for i in range(6):
        a = np.random.default_rng(i * 17 + 5); w = k == i
        for q in range(9):
            y0 = 0.25 + q * 0.55 + a.uniform(-.2, .2); m = a.uniform(-1.9, 1.9); kuat = a.uniform(.35, 1); arah = 1 if a.random() > .5 else -1
            d = (y - y0 - m * x) / np.hypot(1, m) * arah; potong = halus((x - a.uniform(-.45, .1)) * (1 if a.random() > .5 else -1), -0.05, 0.12)
            dalam = np.maximum(dalam, w * (d > 0) * np.exp(-np.maximum(d, 0) / a.uniform(.12, .5)) * kuat * (0.35 + 0.65 * potong))
            garis = np.maximum(garis, w * (1 - halus(np.abs(d), 0.004, 0.022)) * kuat * potong)
    sisi = np.abs(x) * 2; tepi = halus(sisi, 0.93, 0.995); pinggir = halus(sisi, 0.45, 1.0)
    q = np.clip(0.18 + 0.52 * dalam + 0.20 * n + 0.10 * h + 0.42 * halus(v, 0.55, 1.0) + 0.26 * pinggir + 0.16 * (1 - halus(v, 0, 0.12)), 0, 1)
    rgb = lereng(q, [(0, (14, 74, 150)), (0.22, (32, 122, 198)), (0.48, (88, 192, 236)), (0.74, (178, 236, 252)), (1, (246, 255, 255))])
    pt = np.clip(garis * 0.85 + tepi * 0.8, 0, 1)[..., None]
    tulis("t_es", rgb * (1 - pt) + pt, np.ones_like(u))


def tanah():
    u, v = uv(1024, 1024); x, y = u * 2 - 1, v * 2 - 1; r = np.hypot(x, y); w = np.arctan2(y, x)
    n = D[0](x * 2.2, y * 2.2, 0, 5); h = D[1](x * 7, y * 7, 0, 4)
    # tanah beku: bunga es bercabang dari tengah
    cabang = np.zeros_like(u); a = np.random.default_rng(3)
    for k in range(13):
        s = k / 13 * TAU + a.random() * 0.3; p, q = x * np.cos(s) + y * np.sin(s), -x * np.sin(s) + y * np.cos(s); q = q + 0.05 * np.sin(p * 9 + k); l = 0.62 + 0.36 * a.random()
        cabang = np.maximum(cabang, np.clip(1 - np.abs(q) / (0.022 * np.clip(1 - p / l, 0, 1) + 1e-5), 0, 1) * (p > 0))
        for m in np.arange(0.12, l - 0.05, 0.075):
            for g in (-1, 1):
                b = 0.9; pp, qq = p - m, q; e, f = pp * np.cos(b) + g * qq * np.sin(b), -pp * np.sin(b) + g * qq * np.cos(b); L = 0.24 * (1 - m / l) + 0.03
                cabang = np.maximum(cabang, np.clip(1 - np.abs(f) / (0.011 * np.clip(1 - e / L, 0, 1) + 1e-5), 0, 1) * (e > 0))
    batas = halus(0.88 + n * 0.55 - r, 0, 0.26) * (1 - halus(r, 0.86, 0.99))
    c = np.clip(0.45 + n * 0.5 + h * 0.4 + cabang * 0.6 - 0.15 * (1 - r), 0, 1)
    tulis("t_beku", lereng(c, [(0, (96, 178, 226)), (0.5, (170, 224, 246)), (1, (250, 255, 255))]), batas * np.clip(0.52 + 0.35 * halus(h, 0, 0.4) + cabang, 0, 1))
    # tanah gosong: arang di tengah, retakan masih membara
    urat = 1 - halus(np.abs(D[2](x * 2.6, y * 2.6, 0, 3)), 0.0, 0.045); bara = urat * halus(1.05 - r + n * 0.6, 0.35, 0.95)
    rgb = lereng(np.clip(0.3 + h * 0.9, 0, 1), [(0, (16, 11, 10)), (1, (62, 44, 34))]); rgb = rgb * (1 - bara[..., None]) + lereng(np.clip(bara * 0.9, 0, 1), API) * bara[..., None]
    tulis("t_gosong", rgb, halus(0.92 + n * 0.75 - r, 0, 0.45) * (1 - halus(r, 0.84, 0.99)) * 0.94)
    # cahaya lembut yang jatuh di tanah
    q = np.clip(1 - r, 0, 1); tulis("t_cahaya", np.ones(3), q ** 1.9, 4)


def lingkar():
    """Lingkaran sihir: cincin, tanda jam, segi bersilang, dan aksara karangan sendiri."""
    u, v = uv(1024, 1024); x, y = u * 2 - 1, v * 2 - 1; r = np.hypot(x, y); w = np.arctan2(y, x)
    garis = lambda d, t: 1 - halus(np.abs(d), t, t + 0.004)
    s = garis(r - 0.965, 0.009) + garis(r - 0.925, 0.003) + garis(r - 0.755, 0.005) + garis(r - 0.40, 0.004) + garis(r - 0.36, 0.002)
    g = (w / TAU * 72) % 1; s = s + (np.abs(g - 0.5) < 0.09) * (r > 0.90) * (r < 0.925)
    for k in range(2):
        for i in range(3):
            a = i * TAU / 3 + k * np.pi / 3; s = s + garis(x * np.cos(a) + y * np.sin(a) - 0.3775, 0.004) * (r < 0.755)
    a = np.random.default_rng(12); m = 24; sel = np.floor(w / TAU * m) % m; p = ((w / TAU * m) % 1 - 0.5) * 2; q = (r - 0.84) / 0.062
    for i in range(m):
        d = np.zeros_like(u); titik = [(a.uniform(-.55, .55), a.uniform(-.85, .85)) for _ in range(4)]
        for (x0, y0), (x1, y1) in zip(titik, titik[1:]):
            dx, dy = x1 - x0, y1 - y0; t = np.clip(((p - x0) * dx + (q - y0) * dy) / (dx * dx + dy * dy + 1e-6), 0, 1); d = np.maximum(d, 1 - halus(np.hypot(p - x0 - t * dx, (q - y0 - t * dy)), 0.07, 0.14))
        s = s + d * (sel == i) * (np.abs(q) < 1.05)
    s = np.clip(s, 0, 1); sinar = 0.30 * halus(r, 0.60, 0.95) * (r < 0.965) + 0.10 * (r < 0.965)
    tulis("t_lingkar", np.ones(3), np.clip(s + sinar * (1 - s), 0, 1))


def partikel():
    u, v = uv(512, 512); x, y = u * 2 - 1, v * 2 - 1; r = np.hypot(x, y); w = np.arctan2(y, x); q = 1 - halus(r, 0.75, 0.98)
    sinar = lambda a, t: np.clip(1 - np.abs(-x * np.sin(a) + y * np.cos(a)) / (t * np.clip(1 - np.abs(x * np.cos(a) + y * np.sin(a)), 0, 1) ** 1.6 + 1e-5), 0, 1)
    k = np.clip(np.exp(-(r / 0.17) ** 2) * 1.2 + 0.40 * np.exp(-(r / 0.42) ** 2) + sinar(0, 0.05) + sinar(np.pi / 2, 0.05) + 0.6 * sinar(np.pi / 4, 0.03) + 0.6 * sinar(-np.pi / 4, 0.03), 0, 1); tulis("kilat", np.ones(3), k * q)
    n = D[3](x * 3, y * 3, 0, 4); g = np.exp(-((r - 0.80) / 0.035) ** 2) + 0.42 * halus(r, 0.35, 0.80) * (r < 0.80) * halus(n + 0.12 * np.sin(w * 26), -0.15, 0.5); tulis("gelombang", np.ones(3), g * (1 - halus(r, 0.88, 0.97)))
    tulis("coret", np.ones(3), np.clip(1 - np.abs(x) / (0.075 * np.clip(1 - np.abs(y), 0, 1) ** 0.7 + 1e-5), 0, 1) ** 0.8, 4)
    Image.new("RGB", (16, 16), (255, 255, 255)).save(T / "putih.png"); Image.new("RGB", (16, 16), (44, 44, 44)).save(T / "licin.png")


def ikon():
    """Tiga lambang putih di tombol HP: nyala, angin, dan bunga es."""
    from PIL import ImageDraw
    from math import cos, sin, pi
    def simpan(nama, gambar):
        im = Image.new("L", (1024, 1024)); gambar(ImageDraw.Draw(im)); im = im.resize((256, 256), Image.LANCZOS)
        hasil = Image.new("RGBA", im.size, (255, 255, 255, 0)); hasil.putalpha(im); hasil.save(T / f"ikon_{nama}.png", optimize=True)
    def bezier(titik, n=40):
        hasil = []
        for i in range(0, len(titik) - 3, 3):
            a, b, c, d = (np.array(q, float) for q in titik[i:i + 4])
            hasil += [tuple((1 - t) ** 3 * a + 3 * (1 - t) ** 2 * t * b + 3 * (1 - t) * t * t * c + t ** 3 * d) for t in np.linspace(0, 1, n)]
        return hasil
    def garis(d, titik, tebal):
        d.line(titik, fill=255, width=tebal, joint="curve")
        for x, y in (titik[0], titik[-1]): d.ellipse((x - tebal / 2, y - tebal / 2, x + tebal / 2, y + tebal / 2), fill=255)
    def api(d):
        d.polygon(bezier([(560, 60), (600, 260), (830, 400), (830, 650), (830, 850), (690, 965), (512, 965), (330, 965), (194, 850), (194, 660), (194, 520), (270, 430), (330, 350), (345, 440), (380, 480), (430, 500), (410, 340), (470, 170), (560, 60)]), fill=255)
        d.polygon(bezier([(530, 560), (560, 660), (650, 690), (650, 800), (650, 880), (590, 915), (512, 915), (430, 915), (375, 870), (375, 790), (375, 690), (490, 670), (530, 560)]), fill=70)
    def angin(d):
        garis(d, bezier([(110, 400), (300, 400), (480, 400), (640, 400), (800, 400), (820, 180), (660, 170), (580, 166), (540, 220), (560, 280)]), 74)
        garis(d, bezier([(190, 560), (420, 560), (600, 560), (780, 560), (960, 560), (960, 340), (830, 350), (800, 352), (780, 370), (775, 395)]), 74)
        garis(d, bezier([(110, 720), (240, 720), (380, 720), (500, 720), (660, 720), (670, 920), (530, 920), (470, 920), (430, 880), (440, 830)]), 74)
    def es(d):
        for k in range(6):
            a = k * pi / 3 + pi / 6; p = lambda r, s=0: (512 + r * cos(a) - s * sin(a), 512 + r * sin(a) + s * cos(a))
            garis(d, [p(0), p(430)], 62)
            for g in (-1, 1): garis(d, [p(225), p(355, g * 130)], 50)
    simpan("api", api); simpan("angin", angin); simpan("es", es)


if __name__ == "__main__":
    for fn in (globals()[n] for n in (sys.argv[2:] or ["permukaan", "partikel", "ikon"])): fn()

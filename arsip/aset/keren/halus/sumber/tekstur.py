# Tekstur gaya halus, dibuat sendiri dari rumus (tanpa gambar orang lain). Semua bisa diubin.
import numpy as np, sys
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter as gf, map_coordinates
from PIL import Image, ImageDraw, ImageFilter
N = 1024; O = '/root/work/tx/'
yy, xx = np.mgrid[0:N, 0:N] / N
def lerp(a, b, t): return a + (b - a) * t
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def norm(a): a = a - a.min(); return a / a.max()
def perlin(fx, fy, seed, x=xx, y=yy):
    r = np.random.default_rng(seed); a = r.random((fy, fx)) * 2 * np.pi; gx, gy = np.cos(a), np.sin(a); X, Y = x * fx, y * fy; i, j = np.floor(X).astype(int), np.floor(Y).astype(int); u, v = X - i, Y - j
    f = lambda t: t * t * t * (t * (t * 6 - 15) + 10); d = lambda di, dj: gx[(j + dj) % fy, (i + di) % fx] * (u - di) + gy[(j + dj) % fy, (i + di) % fx] * (v - dj)
    return lerp(lerp(d(0, 0), d(1, 0), f(u)), lerp(d(0, 1), d(1, 1), f(u)), f(v)) * 1.5
def fbm(fx, fy, oct, seed, x=xx, y=yy, g=0.5):
    s, a, t = 0, 1, 0
    for o in range(oct): s = s + a * perlin(fx << o, fy << o, seed + o * 17, x, y); t += a; a *= g
    return s / t
def worley(cx, cy, seed, x=xx, y=yy, jit=0.9, k=2):  # jarak F1, F2 dalam satuan sel, bisa diubin
    r = np.random.default_rng(seed); gx, gy = np.meshgrid(np.arange(cx), np.arange(cy)); p = np.stack([(gx + 0.5 + (r.random((cy, cx)) - 0.5) * jit), (gy + 0.5 + (r.random((cy, cx)) - 0.5) * jit)], -1).reshape(-1, 2); pp = np.concatenate([p + [dx * cx, dy * cy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)]); ids = np.tile(np.arange(len(p)), 9)
    d, i = cKDTree(pp).query(np.stack([(x % 1) * cx, (y % 1) * cy], -1).reshape(-1, 2), k=k); return [d[:, q].reshape(x.shape) for q in range(k)], ids[i[:, 0]].reshape(x.shape)
def normal(h, k): gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * N / 2 * k; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * N / 2 * k; n = np.stack([-gx, gy, np.ones_like(h)], -1); return n / np.linalg.norm(n, axis=-1, keepdims=True)
def simpan(nm, warna, h, k, kasar):
    ao = np.clip(1 - (gf(h, 14, mode='wrap') - h) * 2.2, 0.25, 1); ao = gf(ao, 1, mode='wrap')
    Image.fromarray((np.clip(warna, 0, 1) * 255).astype('uint8')).save(O + nm + '-warna.png'); n = normal(h, k); Image.fromarray(((n * 0.5 + 0.5) * 255).astype('uint8')).save(O + nm + '-normal.png'); kasar = np.broadcast_to(kasar, h.shape); Image.fromarray((np.clip(np.stack([ao, kasar, h * 0], -1), 0, 1) * 255).astype('uint8')).save(O + nm + '-arm.png')
def ramp(t, stops):
    t = np.clip(t, 0, 1); r = np.zeros(t.shape + (3,)); hx = lambda s: np.array([int(s[i:i + 2], 16) / 255 for i in (1, 3, 5)])
    for c in range(3): r[..., c] = np.interp(t, [s[0] for s in stops], [hx(s[1])[c] for s in stops])
    return r
def kulit():
    wx = xx + 0.035 * fbm(3, 3, 3, 5) + 0.012 * fbm(8, 8, 3, 9); wy = yy + 0.03 * fbm(4, 4, 3, 21)
    (a, b), _ = worley(11, 2, 3, wx, wy, 0.95); pel = smooth(-0.05, 0.6, b - a); (c, d), _ = worley(26, 5, 8, wx + 0.01 * fbm(9, 9, 2, 2), wy, 0.95); kecil = smooth(0.0, 0.35, d - c)
    ser = 1 - np.abs(fbm(26, 3, 4, 31, wx, wy)) * 2.0; hal = fbm(60, 10, 3, 77, wx, wy)
    h = norm(pel * 0.42 + kecil * 0.2 * pel + ser * 0.34 + hal * 0.10); h = gf(h, 0.9, mode='wrap'); big = fbm(3, 2, 4, 55) * 0.5 + 0.5
    w = ramp(h * 0.85 + hal * 0.12 + 0.05, [(0, '#2a1f2c'), (0.25, '#463747'), (0.5, '#67556a'), (0.75, '#877388'), (1, '#ad9aa4')]); hg = ramp(h, [(0, '#1f1a22'), (0.5, '#6d5a55'), (1, '#b9a48e')]); w = lerp(w, hg, (smooth(0.35, 0.8, big) * 0.55)[..., None]); lum = smooth(0.52, 0.8, fbm(5, 3, 4, 91) * 0.5 + 0.5 + (0.45 - h) * 0.3)[..., None] * 0.6; w = lerp(w, ramp(h, [(0, '#1c2a16'), (1, '#6f8a48')]), lum); simpan('kulit', w, h, 0.055, 0.92 - h * 0.12)
def batu():
    wx, wy = xx + 0.03 * fbm(4, 4, 4, 1), yy + 0.03 * fbm(4, 4, 4, 2); (a, b), idx = worley(4, 4, 6, wx, wy); r = np.random.default_rng(4).random(16)
    f = fbm(4, 4, 6, 12) * 0.5 + 0.5; halus = fbm(24, 24, 4, 40) * 0.5 + 0.5; retak = 1 - smooth(0.0, 0.035, b - a) * 1.0; retak = retak * smooth(0.45, 0.6, fbm(3, 3, 3, 71) * 0.5 + 0.5); (p, _), _i = worley(38, 38, 9); lubang = (1 - smooth(0.05, 0.3, p)) * smooth(0.55, 0.7, fbm(7, 7, 3, 33) * 0.5 + 0.5)
    h = norm(f * 0.6 + halus * 0.16 + r[idx] * 0.05 - gf(retak, 1.2, mode='wrap') * 0.28 - lubang * 0.12); w = ramp(f * 0.6 + halus * 0.4, [(0.2, '#565066'), (0.45, '#7d768c'), (0.65, '#a09aab'), (0.9, '#cdc8d0')]); w = lerp(w, ramp(halus, [(0, '#6b6258'), (1, '#b8ab98')]), (smooth(0.5, 0.75, fbm(3, 3, 4, 18) * 0.5 + 0.5) * 0.5)[..., None]); w *= (1 - gf(retak, 1.4, mode='wrap') * 0.55 - lubang * 0.3)[..., None]
    (q, _), _i = worley(9, 9, 14, xx + 0.02 * fbm(9, 9, 3, 3), yy + 0.02 * fbm(9, 9, 3, 4)); lic = (1 - smooth(0.16, 0.3, q + 0.12 * fbm(30, 30, 3, 5))) * smooth(0.52, 0.62, fbm(3, 3, 3, 23) * 0.5 + 0.5); w = lerp(w, ramp(halus, [(0, '#8c9a72'), (1, '#cdd6a8')]), lic[..., None] * 0.7); simpan('batu', w, h, 0.05, 0.88 - halus * 0.1)
def lumut():
    hs = 0
    for c, s, k in ((14, 3, 0.45), (34, 5, 0.33), (80, 8, 0.22)): (a, _), _i = worley(c, c, s, xx + 0.01 * fbm(8, 8, 2, s), yy + 0.01 * fbm(8, 8, 2, s + 50)); hs = hs + k * np.sqrt(np.clip(1 - (a * 1.15) ** 2, 0, 1))
    h = norm(hs + 0.12 * fbm(6, 6, 4, 88)); v = fbm(4, 4, 5, 61) * 0.5 + 0.5; w = ramp(h * 0.75 + v * 0.25, [(0.1, '#101f0e'), (0.4, '#29481f'), (0.65, '#48702c'), (0.85, '#6f963c'), (1, '#a2bb5e')]); w = lerp(w, w * [1.18, 1.02, 0.7], (smooth(0.55, 0.85, v) * 0.6)[..., None]); simpan('lumut', w, h, 0.07, 0.97)
def tudung():  # kulit jamur: kelabu terang supaya warnanya dari cat titik
    f = fbm(5, 5, 5, 3) * 0.5 + 0.5; (a, _), _i = worley(46, 46, 5); pori = 1 - smooth(0.05, 0.4, a); g = fbm(40, 40, 3, 9) * 0.5 + 0.5; (c, d), _i = worley(11, 11, 21, xx + 0.03 * fbm(5, 5, 3, 7), yy + 0.03 * fbm(5, 5, 3, 8)); sisik = 0.75 + 0.25 * smooth(0.0, 0.5, d - c)
    h = norm(sisik * 0.35 + g * 0.18 - pori * 0.10 + f * 0.3); w = ramp(f * 0.45 + sisik * 0.35 + g * 0.2, [(0, '#8e8a90'), (0.5, '#cfcacb'), (1, '#fffaf4')]); simpan('tudung', w, h, 0.02, 0.42 + f * 0.16)
def batang():  # daging batang jamur berserat
    s = fbm(34, 2, 4, 6, xx + 0.02 * fbm(4, 3, 3, 1), yy) * 0.5 + 0.5; f = fbm(4, 3, 4, 13) * 0.5 + 0.5; h = norm(s * 0.7 + f * 0.3); w = ramp(h, [(0, '#94879c'), (0.5, '#cfc4cc'), (1, '#f7efe6')]); simpan('batang', w, h, 0.02, 0.7)
def bilah(im, x, y, L, w, a, lk, c0, c1, z, S):  # satu helai rumput dilukis dengan ujung lancip
    n = 9; px = [(x + np.sin(a + lk * t) * L * t, y - np.cos(a + lk * t) * L * t) for t in np.linspace(0, 1, n)]; d1, d2, d3 = im
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            if not (-L < px[-1][0] + ox < S + L and -L < px[-1][1] + oy < S + L): continue
            for i in range(n - 1):
                t = i / (n - 1); ww = w * (1 - t ** 1.6) + 0.6; (xa, ya), (xb, yb) = px[i], px[i + 1]; dx, dy = xb - xa, yb - ya; q = np.hypot(dx, dy) + 1e-6; nx, ny = -dy / q * ww / 2, dx / q * ww / 2; w2 = (w * (1 - ((i + 1) / (n - 1)) ** 1.6) + 0.6) / ww; pol = [(xa + ox + nx, ya + oy + ny), (xb + ox + nx * w2, yb + oy + ny * w2), (xb + ox - nx * w2, yb + oy - ny * w2), (xa + ox - nx, ya + oy - ny)]; c = [int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3)]; d1.polygon(pol, fill=tuple(c)); d2.polygon(pol, fill=int(np.clip(60 + z * 110 + t * 85, 0, 255))); d1.line([pol[0], pol[1]], fill=tuple(min(255, int(k * 1.18)) for k in c), width=1)
def rumput():
    r = np.random.default_rng(8); S = N; A = Image.new('RGB', (S, S), (34, 44, 18)); B = Image.new('L', (S, S), 20); im = (ImageDraw.Draw(A), ImageDraw.Draw(B), None); pal = [((38, 62, 20), (112, 146, 52)), ((44, 74, 24), (138, 170, 62)), ((52, 80, 28), (160, 184, 78)), ((60, 74, 30), (176, 172, 92)), ((34, 66, 34), (96, 150, 74))]; M = 9000
    for i in range(M): z = i / M; p = pal[r.choice(5, p=[.32, .3, .2, .06, .12])]; k = 0.62 + z * 0.42; bilah(im, r.random() * S, r.random() * S, 34 + r.random() * 58, 3.2 + r.random() * 3.6, r.random() * 6.283, (r.random() - 0.5) * 1.6, [c * k for c in p[0]], [c * k for c in p[1]], z, S)
    w = np.asarray(A) / 255.0; h = gf(np.asarray(B) / 255.0, 0.8, mode='wrap'); v = (fbm(3, 3, 4, 3) * 0.5 + 0.5)[..., None]; w = w * lerp(np.array([0.86, 0.9, 0.86]), np.array([1.14, 1.08, 0.92]), v); simpan('rumput', w, h, 0.03, 0.9)
def daun(nm, seed, pal, tipe):  # kartu rumpun daun, dengan alfa
    S = N; r = np.random.default_rng(seed); K = 2; A = Image.new('RGBA', (S * K, S * K), pal[0][0] + (0,)); d = ImageDraw.Draw(A); H = Image.new('L', (S * K, S * K), 0); dh = ImageDraw.Draw(H); L = []
    for i in range(190 if tipe == 'rumpun' else 0):
        a = r.random() * 6.283; q = r.random() ** 0.62 * 0.33; L.append((0.5 + np.cos(a) * q, 0.5 + np.sin(a) * q * 0.92, a + (r.random() - 0.5) * 1.5, 0.095 + r.random() * 0.06, i / 190))
    if tipe == 'pakis':
        for i in range(26):
            t = 1 - i / 26; y = 0.96 - t * 0.9; ln = 0.30 * np.sin(np.pi * np.clip(t * 0.86 + 0.1, 0, 1)) ** 0.8 * (1 - t * 0.25)
            for s in (-1, 1): L.append((0.5 + np.sin(t * 2.2) * 0.02, y, (0 if s > 0 else np.pi) - s * 0.5, max(0.03, ln * 1.2), 0.3 + 0.6 * (i / 26)))
        d.line([(S * K * (0.5 + np.sin(t * 2.2) * 0.02), S * K * (0.98 - t * 0.92)) for t in np.linspace(0, 1, 20)], fill=(70, 96, 40, 255), width=12)
    for (x, y, a, ln, z) in L:
        p = pal[r.integers(len(pal))]; n = 14; wd = ln * (0.24 if tipe == 'rumpun' else 0.1); ct = []; cx, cy = np.cos(a), np.sin(a); bend = (r.random() - 0.5) * 0.5
        for t in np.linspace(0, 1, n): ax = a + bend * t; ct.append((x + np.cos(ax) * ln * t, y + np.sin(ax) * ln * t, wd * np.sin(np.pi * t ** 0.78) ** 0.9))
        for side, sh in ((1, 1.0), (-1, 0.80)):
            pol = [(px * S * K, py * S * K) for px, py, _ in ct] + [((px - cy * w * side) * S * K, (py + cx * w * side) * S * K) for px, py, w in ct[::-1]]; k = sh * (0.55 + 0.55 * z); c = tuple(int(np.clip(lerp(p[0][q], p[1][q], 0.35 + 0.65 * z) * k, 0, 255)) for q in range(3)); d.polygon(pol, fill=c + (255,)); dh.polygon(pol, fill=int(60 + 150 * z + (22 if side > 0 else 0)))
        d.line([(px * S * K, py * S * K) for px, py, _ in ct], fill=tuple(int(min(255, q * (0.75 + 0.5 * z))) for q in p[1]) + (255,), width=5)
    A = A.resize((S, S), Image.LANCZOS); al = np.asarray(A)[..., 3] / 255.0; rgb = np.asarray(A)[..., :3] / 255.0; m = al > 0.5; from scipy.ndimage import distance_transform_edt as edt; ix = edt(~m, return_distances=False, return_indices=True); rgb = rgb[ix[0], ix[1]]; h = gf(np.asarray(H.resize((S, S), Image.LANCZOS)) / 255.0, 1.6)
    Image.fromarray((np.dstack([rgb, al]) * 255).astype('uint8')).save(O + nm + '-warna.png'); Image.fromarray(((normal(h, 0.02) * 0.5 + 0.5) * 255).astype('uint8')).save(O + nm + '-normal.png')
def insang():  # bawah tudung: u keliling, v dari batang ke tepi
    U, V = xx, yy; g = np.abs(((U * 96 + 0.05 * fbm(8, 4, 3, 2)) % 1) * 2 - 1); g2 = np.abs(((U * 192 + 0.5) % 1) * 2 - 1); h = norm(g * 0.8 + g2 * 0.25 * smooth(0.4, 0.7, V) + 0.1 * fbm(20, 6, 3, 4)); w = ramp(h * 0.8 + V * 0.2, [(0, '#a08c86'), (0.45, '#dccbb8'), (1, '#fff6e2')]); simpan('insang', w, h, 0.02, 0.8)
if __name__ == '__main__':
    a = sys.argv[1:] or ['kulit', 'batu', 'lumut', 'tudung', 'batang', 'rumput', 'insang', 'rumpun', 'pakis']
    for k in a:
        if k == 'rumpun': daun('rumpun', 4, [((24, 58, 26), (92, 150, 52)), ((28, 70, 34), (120, 172, 60)), ((22, 64, 44), (74, 146, 78)), ((40, 74, 26), (158, 186, 74))], 'rumpun')
        elif k == 'pakis': daun('pakis', 6, [((26, 60, 22), (96, 152, 50)), ((30, 70, 26), (118, 170, 62))], 'pakis')
        else: globals()[k]()
        print(k)

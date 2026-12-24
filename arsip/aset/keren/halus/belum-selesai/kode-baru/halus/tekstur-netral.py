# Tekstur netral (hampir putih) yang dipakai bersama semua biome. Warnanya datang dari cat titik / warna part. Semua dibuat dari rumus.
import sys, os, numpy as np; sys.path.insert(0, os.path.dirname(__file__)); import dasar_tekstur as D; from dasar_tekstur import *
O = '/root/work/txn/'; lin = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
def kecil(a, n): k = a.shape[0] // n; return a.reshape(n, k, n, k, -1).mean((1, 3))
def tulis(nm, w, h, k, u=512, rata=0.70, kontras=1.0):  # w: lum 0..1 atau rgb; rata = rata-rata linear akhir
    if w.ndim == 2: w = np.dstack([w] * 3)
    ao = np.clip(1 - (gf(h, 12, mode='wrap') - h) * 1.6, .35, 1); w = lin(np.clip(w, 0, 1)) * (1 + (gf(ao, 1, mode='wrap')[..., None] - 1) * .7); w = w / w.mean(); w = 1 + (w - 1) * kontras; w = np.clip(w * rata, 0.02, 1)
    Image.fromarray((np.clip(srgb(kecil(w, u)), 0, 1) * 255 + .5).astype('uint8')).save(O + nm + '-warna.png', optimize=True); n = kecil(normal(h, k), u); n /= np.linalg.norm(n, axis=2, keepdims=True); Image.fromarray(((n * .5 + .5) * 255).astype('uint8')).save(O + nm + '-normal.png', optimize=True); print(nm, u, round(float(w.mean()), 2), flush=True)
hx = lambda s: np.array([int(s[i:i + 2], 16) / 255 for i in (1, 3, 5)])
def batu():
    wx, wy = xx + .03 * fbm(4, 4, 4, 1), yy + .03 * fbm(4, 4, 4, 2); (a, b), idx = worley(4, 4, 6, wx, wy); r = np.random.default_rng(4).random(16); f = fbm(4, 4, 6, 12) * .5 + .5; hl = fbm(24, 24, 4, 40) * .5 + .5; rt = (1 - smooth(0, .035, b - a)) * smooth(.45, .6, fbm(3, 3, 3, 71) * .5 + .5); (p, _), _i = worley(38, 38, 9); lb = (1 - smooth(.05, .3, p)) * smooth(.55, .7, fbm(7, 7, 3, 33) * .5 + .5)
    h = norm(f * .6 + hl * .16 + r[idx] * .05 - gf(rt, 1.2, mode='wrap') * .28 - lb * .12); w = .52 + f * .36 + hl * .22; w = w * (1 - gf(rt, 1.4, mode='wrap') * .45 - lb * .25); v = (smooth(.35, .75, fbm(3, 3, 4, 18) * .5 + .5))[..., None]; tulis('batu', w[..., None] * lerp(np.array([.96, .98, 1.04]), np.array([1.05, 1.0, .92]), v), h, .05)
def bata():  # susunan balok batu: 4 lajur per ubin, tepinya aus
    R = 4; wy = yy + .004 * fbm(6, 6, 3, 2); wx = xx + .004 * fbm(6, 6, 3, 3); row = np.floor(wy * R).astype(int) % R; rr = np.random.default_rng(3); W = [np.array([0, .24, .5, .77]), np.array([.11, .4, .63, .9]), np.array([.02, .3, .52, .8]), np.array([.16, .37, .69, .93])]; dx = np.full(xx.shape, 9.); idn = np.zeros(xx.shape, int)
    for q in range(R):
        m = row == q; e = W[q]; X = wx[m] % 1; k = (np.searchsorted(e, X, 'right') - 1) % 4; L = (X - e[k]) % 1; Rr = (e[(k + 1) % 4] - X) % 1; dx[m] = np.minimum(L, Rr); idn[m] = q * 4 + k
    fy = (wy * R) % 1; dy = np.minimum(fy, 1 - fy) / R; d = np.minimum(dx, dy); d = -np.log(np.exp(-d * 90) * .0 + np.exp(-dx * 90) + np.exp(-dy * 90)) / 90; f = fbm(8, 8, 5, 12) * .5 + .5; hl = fbm(40, 40, 3, 4) * .5 + .5; b = smooth(.002, .016 + .008 * f, d); ton = rr.random(16)[idn]; h = norm(b * .5 + f * .28 * b + hl * .06 + ton * .06); w = (.62 + ton * .2 + f * .2 + hl * .1) * lerp(.5, 1, b); tint = rr.random((16, 1))[idn]; tulis('bata', w[..., None] * lerp(np.array([.97, .99, 1.03]), np.array([1.05, 1, .93]), tint), h, .045)
def sirap():  # sirap/genteng: lajur bertumpuk, ujung membulat
    R, Cc = 6, 6; wy = yy * R; row = np.floor(wy).astype(int); fy = wy - row; best = np.zeros(xx.shape); ton = np.zeros(xx.shape); rr = np.random.default_rng(5).random((R + 1, Cc)); isi = np.zeros(xx.shape, bool)
    for lap in (0, 1):  # lap 0: sirap lajur ini; lap 1: lajur di atasnya yang menutup sampai ke sini
        rw = (row - lap) % R; x = (xx * Cc + (rw % 2) * .5) % Cc; c = np.floor(x).astype(int) % Cc; fx = x - np.floor(x); t = (fy + lap) / 1.35; ujung = 1 - .16 * (np.abs(fx - .5) * 2) ** 2.5 - .05 * rr[rw, c]; di = (t < ujung) & (fx > .025) & (fx < .975); tinggi = .30 + t * .62 - (np.abs(fx - .5) * 2) ** 6 * .1 + rr[rw, c] * .06; tinggi = np.where(di, tinggi, 0); m = di & (tinggi > best); best = np.where(m, tinggi, best); ton = np.where(m, rr[rw, c], ton)
    g = fbm(30, 6, 4, 6) * .5 + .5; h = gf(best + g * .07, 1.1, mode='wrap'); w = (.5 + ton * .3 + g * .22) * lerp(.35, 1, smooth(.1, .5, best)); tulis('sirap', w, norm(h), .06)
def kayu():  # papan mendatar dengan serat
    R = 5; row = np.floor(yy * R).astype(int); fy = yy * R - row; rr = np.random.default_rng(6); off = rr.random(R)[row]; ton = rr.random(R)[row]; xs = (xx + off) % 1; s = fbm(4, 44, 5, 8, xx, yy + .012 * fbm(4, 3, 3, 9)) * .5 + .5; s2 = np.abs(np.sin((yy * R * 9 + fbm(3, 5, 3, 21) * 3.2 + off * 9) * np.pi)); d = np.minimum(fy, 1 - fy) / R; sm = np.minimum(xs, 1 - xs); e = smooth(0, .009, d) * smooth(0, .004, sm); h = norm(e * .55 + s * .3 + s2 * .08); w = (.52 + ton * .2 + s * .3 + s2 * .1) * lerp(.4, 1, e); tulis('kayu', w[..., None] * np.array([1.03, 1, .95]), h, .035)
def kulit():
    a = np.asarray(Image.open('/root/work/tx/kulit-warna.png')).astype(float) / 255; w = a.mean(2); r = lerp(np.ones(3), a / np.maximum(.05, w[..., None]), .25); wx = xx + .035 * fbm(3, 3, 3, 5) + .012 * fbm(8, 8, 3, 9); wy = yy + .03 * fbm(4, 4, 3, 21); (p, q), _ = worley(11, 2, 3, wx, wy, .95); pel = smooth(-.05, .6, q - p); (c, d), _ = worley(26, 5, 8, wx + .01 * fbm(9, 9, 2, 2), wy, .95); k = smooth(0, .35, d - c); ser = 1 - np.abs(fbm(26, 3, 4, 31, wx, wy)) * 2; h = gf(norm(pel * .42 + k * .2 * pel + ser * .34 + fbm(60, 10, 3, 77, wx, wy) * .1), .9, mode='wrap'); tulis('kulit', w[..., None] * r, h, .055, rata=.62)
def emas():  # logam tempa: lekuk palu halus dan goresan
    (a, b), i = worley(12, 12, 4, xx + .01 * fbm(6, 6, 3, 1), yy + .01 * fbm(6, 6, 3, 2)); r = fbm(4, 4, 5, 3) * .5 + .5; g = fbm(60, 6, 3, 9) * .5 + .5; h = norm(np.sqrt(np.clip(a, 0, 1)) * .5 + r * .3 + g * .06); w = .72 + r * .2 + a * .12 + g * .08; tulis('emas', w, h, .018, u=256, rata=.8, kontras=.8)
def kain():
    n = 64; u, v = xx * n, yy * n; a = np.abs(np.sin(u * np.pi)); b = np.abs(np.sin(v * np.pi)); s = ((np.floor(u) + np.floor(v)) % 2); h = np.where(s > 0, a * .6 + b * .4 * .3, b * .6 + a * .4 * .3); lp = fbm(3, 2, 4, 5) * .5 + .5; w = .68 + h * .25 + lp * .2; tulis('kain', w, norm(h * .5 + lp * .8), .03, rata=.8)
def es():
    f = fbm(3, 3, 6, 2) * .5 + .5; (a, b), i = worley(5, 5, 3, xx + .05 * fbm(4, 4, 3, 5), yy + .05 * fbm(4, 4, 3, 6)); r1 = 1 - smooth(0, .03, b - a); (c, d), j = worley(13, 13, 8, xx + .03 * fbm(6, 6, 3, 7), yy + .03 * fbm(6, 6, 3, 8)); r2 = (1 - smooth(0, .025, d - c)) * smooth(.5, .62, f); g = fbm(16, 16, 4, 11) * .5 + .5; ton = np.random.default_rng(2).random(25)[i]; h = norm(f * .5 + ton * .12 - gf(r1, 1.5, mode='wrap') * .2); w = .60 + f * .25 + g * .1 + ton * .08 + gf(r1, 1.6, mode='wrap') * .30 + r2 * .18; tulis('es', w[..., None] * lerp(np.array([.86, .96, 1.06]), np.ones(3), smooth(.4, .9, w)[..., None]), h, .022, rata=.78)
def salju():
    f = fbm(3, 3, 6, 2) * .5 + .5; g = fbm(20, 20, 5, 5) * .5 + .5; k = np.random.default_rng(1).random((N, N)); h = norm(f * .7 + g * .25 + gf(k, 1.2, mode='wrap') * .5); w = .84 + f * .1 + g * .06 + (k > .996) * .1; tulis('salju', w[..., None] * lerp(np.array([.94, .97, 1.03]), np.ones(3), smooth(.3, .7, f)[..., None]), h, .03, rata=.9)
def pasir():  # batu pasir berlapis
    v = yy + .025 * fbm(3, 3, 4, 2); s = sum(a * np.sin(2 * np.pi * (v * k + p)) for a, k, p in ((.4, 5, .1), (.3, 9, .4), (.22, 17, .7), (.12, 31, .2))) * .5 + .5; f = fbm(5, 5, 6, 6) * .5 + .5; k = gf(np.random.default_rng(4).random((N, N)), .9, mode='wrap'); (a, _), _i = worley(20, 9, 9); lb = (1 - smooth(.1, .42, a)) * smooth(.55, .7, fbm(6, 4, 3, 8) * .5 + .5); h = norm(s * .42 + f * .5 + (k - .5) * .5 - lb * .25); w = (.58 + s * .16 + f * .22 + (k - .5) * .5) * (1 - lb * .25); tulis('pasir', w[..., None] * lerp(np.array([1.04, .99, .92]), np.array([.99, 1, 1.0]), s[..., None]), h, .04)
def karang():
    (a, b), i = worley(22, 22, 5, xx + .012 * fbm(8, 8, 3, 1), yy + .012 * fbm(8, 8, 3, 2)); p = smooth(.12, .5, a); f = fbm(4, 4, 5, 3) * .5 + .5; g = fbm(50, 50, 2, 8) * .5 + .5; h = norm(p * .6 + f * .4 + g * .08); w = (.55 + f * .25 + g * .12) * lerp(.62, 1.05, p); tulis('karang', w, h, .04)
def dedaun():  # tumpukan daun kecil rapat, untuk badan semak, pinus, kelopak
    r = np.random.default_rng(8); A = Image.new('L', (N, N), 70); B = Image.new('L', (N, N), 20); da, db = ImageDraw.Draw(A), ImageDraw.Draw(B); M = 2600
    for q in range(M):
        z = q / M; x, y, a, L = r.random() * N, r.random() * N, r.random() * 6.283, 44 + r.random() * 44; t = np.linspace(0, 1, 10); w = L * .2 * np.sin(np.pi * t ** .8); bx, by = np.cos(a) * L * t, np.sin(a) * L * t; tn = 90 + z * 110 + r.random() * 40
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if not (-90 < x + ox < N + 90 and -90 < y + oy < N + 90): continue
                for sd, k in ((1, 1), (-1, .8)): pol = [(x + ox + bx[i], y + oy + by[i]) for i in range(10)] + [(x + ox + bx[i] - np.sin(a) * w[i] * sd, y + oy + by[i] + np.cos(a) * w[i] * sd) for i in range(9, -1, -1)]; da.polygon(pol, fill=int(tn * k)); db.polygon(pol, fill=int(40 + z * 180 + (14 if sd > 0 else 0)))
                da.line([(x + ox, y + oy), (x + ox + bx[-1], y + oy + by[-1])], fill=int(min(255, tn * 1.2)), width=2)
    tulis('dedaun', np.asarray(A) / 255., gf(np.asarray(B) / 255., 1., mode='wrap'), .03, rata=.6)
def tudung():
    f = fbm(5, 5, 5, 3) * .5 + .5; (a, _), _i = worley(46, 46, 5); po = 1 - smooth(.05, .4, a); g = fbm(40, 40, 3, 9) * .5 + .5; h = norm(g * .25 - po * .1 + f * .4); tulis('tudung', .66 + f * .22 + g * .12 - po * .06, h, .018, u=256, rata=.78)
def lumut():
    hs = 0
    for c, s, k in ((14, 3, .45), (34, 5, .33), (80, 8, .22)): (a, _), _i = worley(c, c, s, xx + .01 * fbm(8, 8, 2, s), yy + .01 * fbm(8, 8, 2, s + 50)); hs = hs + k * np.sqrt(np.clip(1 - (a * 1.15) ** 2, 0, 1))
    h = norm(hs + .12 * fbm(6, 6, 4, 88)); v = fbm(4, 4, 5, 61) * .5 + .5; tulis('lumut', (.3 + h * .6 + v * .15)[..., None] * lerp(np.array([1.1, 1, .8]), np.array([.92, 1, .95]), v[..., None]), h, .07, u=256, rata=.62)
def tanah():  # hamparan rumput pendek, netral
    a = np.asarray(Image.open('/root/work/tx/rumput-warna.png')).astype(float) / 255; g = lin(a); g = g / g.mean((0, 1)); h = np.asarray(Image.open('/root/work/tx/rumput-normal.png')).astype(float) / 255 * 2 - 1; w = np.clip(lerp(g.mean(2, keepdims=True), g, .5) * .55, .02, 1); Image.fromarray((srgb(kecil(w, 512)) * 255).astype('uint8')).save(O + 'tanah-warna.png', optimize=True); n = kecil(h, 512); n /= np.linalg.norm(n, axis=2, keepdims=True); Image.fromarray(((n * .5 + .5) * 255).astype('uint8')).save(O + 'tanah-normal.png', optimize=True); print('tanah')
def air():
    h = norm(fbm(4, 4, 4, 3) + .5 * np.abs(fbm(7, 7, 3, 9))); tulis('air', .8 + .1 * h, h, .012, u=256, rata=.85, kontras=.3)
for k in sys.argv[1:]: globals()[k]()

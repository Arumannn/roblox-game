# Dua atlas tumbuhan netral 1024: daun (rumpun, pakis, bilah, bunga) dan daun2 (jarum, palem, kelp, kipas karang)
import numpy as np; from PIL import Image, ImageDraw; from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as gf
O = '/root/work/txn/'; lin = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
def tulis(nm, a, n): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype('uint8')).save(O + nm + '-warna.png', optimize=True); Image.fromarray((np.clip(n, 0, 1) * 255 + .5).astype('uint8')).save(O + nm + '-normal.png', optimize=True)
a = np.asarray(Image.open('/root/work/txr/daun-warna.png')).astype(float) / 255; n = np.asarray(Image.open('/root/work/txr/daun-normal.png')).astype(float) / 255; g = lin(a[..., :3]); lum = (g * [.3, .55, .15]).sum(2)
for r in (0, 512):
    for c in (0, 512):
        s = np.s_[r:r + 512, c:c + 512]; m = a[s][..., 3] > .5; k = .5 / lum[s][m].mean(); L = lum[s] * k; w = g[s] / np.maximum(1e-3, lum[s])[..., None]; w = w / w[m].mean(0); q = L[..., None] * (1 + (w - 1) * .35) if not (r == 512 and c == 512) else g[s] * .95; a[s] = np.dstack([srgb(np.clip(q, .01, 1)), a[s][..., 3]])
tulis('daun', a, n)
K = 1536
def petak(f):
    im = Image.new('RGBA', (K, K), (200, 200, 200, 0)); h = Image.new('L', (K, K), 0); f(ImageDraw.Draw(im), ImageDraw.Draw(h), np.random.default_rng(4)); A = np.asarray(im.resize((512, 512), Image.LANCZOS)).astype(float) / 255; m = A[..., 3] > .5; ix = edt(~m, return_distances=False, return_indices=True); H = gf(np.asarray(h.resize((512, 512), Image.LANCZOS)) / 255., 1.2); gy, gx = np.gradient(H); v = np.dstack([-gx * 5, gy * 5, np.ones_like(H)]); v /= np.linalg.norm(v, axis=2, keepdims=True); return np.dstack([A[..., :3][ix[0], ix[1]], A[..., 3]]), v * .5 + .5
def helai(d, h, P, W, c, z):  # pita dengan sisi terang dan gelap
    P = np.array(P); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-9; N = np.stack([-T[:, 1], T[:, 0]], 1); W = np.array(W)[:, None]
    for s, k in ((1, 1), (-1, .8)): pol = [tuple(p) for p in P] + [tuple(p) for p in (P + N * W * s)[::-1]]; q = int(min(255, c * k)); d.polygon(pol, fill=(q, q, q, 255)); h.polygon(pol, fill=int(np.clip(z + (16 if s > 0 else 0), 0, 255)))
def jarum(d, h, r):  # ranting pinus: anak ranting penuh jarum
    L = [((.5, .99), (.5, .06), 1.0)] + [((.5, .92 - i * .085), (.5 + s * (.44 - i * .036), .92 - i * .085 - .20 + i * .008), .8) for i in range(9) for s in (-1, 1)]
    for q, ((x0, y0), (x1, y1), k) in enumerate(L):
        n = int(70 * np.hypot(x1 - x0, y1 - y0) / .5) + 8; a0 = np.arctan2(y1 - y0, x1 - x0); d.line([(x0 * K, y0 * K), (x1 * K, y1 * K)], fill=(110, 105, 100, 255), width=11)
        for i in range(n):
            t = i / n; x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t; s = 1 if i % 2 else -1; a = a0 + s * (.55 + r.random() * .5); l = (.085 if q else .06) * (1 - t * .35); u = np.linspace(0, 1, 6); helai(d, h, [((x + np.cos(a - s * .3 * w) * l * w) * K, (y + np.sin(a - s * .3 * w) * l * w) * K) for w in u], 6.4 * np.sin(np.pi * (u * .9 + .08)) + .8, 130 + 110 * r.random() * (.4 + t * .6) + 20 * t, 90 + 100 * r.random())
def palem(d, h, r):
    xs = lambda t: .5 + .02 * np.sin(t * 3); d.line([(xs(t) * K, (.99 - t * .95) * K) for t in np.linspace(0, 1, 20)], fill=(235, 235, 225, 255), width=20)
    for i in range(30):
        t = i / 30; y = .97 - t * .9; l = .47 * np.sin(np.pi * np.clip(t * .8 + .14, 0, 1)) ** .7
        for s in (-1, 1): u = np.linspace(0, 1, 10); a = .35 + t * .55; helai(d, h, [((xs(t) + s * np.cos(a) * l * w) * K, (y - np.sin(a) * l * w * .8 + l * .28 * w * w) * K) for w in u], 21 * np.sin(np.pi * (u ** .7 * .93 + .05)) + 1, 150 + 80 * r.random() + 20 * t, 110 + 60 * r.random())
def kelp(d, h, r):
    for j in range(3):
        x0 = .22 + j * .28; ph = r.random() * 6; X = lambda t: x0 + .05 * np.sin(t * 5 + ph); u = np.linspace(0, 1, 40); H = .97 - .1 * j * .5; helai(d, h, [(X(t) * K, (.995 - t * H) * K) for t in u], 20 * (1 - u * .8), 190, 120)
        for i in range(15):
            t = .06 + i / 15 * .92; s = 1 if i % 2 else -1; w = np.linspace(0, 1, 12); l = .17 * (1 - t * .35); a = .5 + r.random() * .4; helai(d, h, [((X(t) + s * np.cos(a) * l * q) * K, (.995 - t * H - np.sin(a) * l * q - .02 * np.sin(q * 6)) * K) for q in w], 38 * np.sin(np.pi * (w ** .8 * .95 + .03)) * (1 - t * .3) + 1, 130 + 90 * r.random(), 90 + 110 * r.random())
def kipas(d, h, r):  # kipas karang bercabang halus
    def go(x, y, a, l, w, k):
        x1, y1 = x + np.cos(a) * l, y - np.sin(a) * l; c = int(130 + 11 * k + r.random() * 20); d.line([(x * K, y * K), (x1 * K, y1 * K)], fill=(c, c, c, 255), width=max(7, int(w))); h.line([(x * K, y * K), (x1 * K, y1 * K)], fill=int(70 + k * 18), width=max(5, int(w * .7))); d.ellipse((x1 * K - w / 2, y1 * K - w / 2, x1 * K + w / 2, y1 * K + w / 2), fill=(c, c, c, 255))
        if k >= 8 or not (.03 < x1 < .97 and .03 < y1): return
        for s in ((-1, 1) if k < 6 or r.random() < .8 else (r.choice([-1, 1]),)): go(x1, y1, a + s * (.16 + r.random() * .22), l * (.84 + r.random() * .1), w * .76, k + 1)
    for a in (.75, 1.15, 1.57, 2.0, 2.4): go(.5, .985, a, .135, 34, 0)
A, B = np.zeros((1024, 1024, 4)), np.zeros((1024, 1024, 3))
for (r, c), f in zip(((0, 0), (0, 1), (1, 0), (1, 1)), (jarum, palem, kelp, kipas)): s = np.s_[r * 512:r * 512 + 512, c * 512:c * 512 + 512]; A[s], B[s] = petak(f)
tulis('daun2', A, B); bg = lambda p: Image.alpha_composite(Image.new('RGBA', (1024, 1024), (40, 90, 140, 255)), Image.open(O + p)).convert('RGB').resize((700, 700)); W = Image.new('RGB', (1400, 700)); W.paste(bg('daun-warna.png'), (0, 0)); W.paste(bg('daun2-warna.png'), (700, 0)); W.save('/root/work/ta.jpg')

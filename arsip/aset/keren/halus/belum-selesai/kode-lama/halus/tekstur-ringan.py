# python3 src/halus/tekstur-ringan.py : tekstur hemat di /root/work/txr dari tekstur halus (tx/). AO dilebur ke warna, kasar jadi satu angka per bahan.
import numpy as np, os; from PIL import Image, ImageDraw
O = '/root/work/txr/'; os.makedirs(O, exist_ok=True); A = lambda n: np.asarray(Image.open('/root/work/tx/' + n + '.png')).astype(float) / 255
lin = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
def kecil(a, n): k = a.shape[0] // n; return a.reshape(n, k, n, k, -1).mean((1, 3))
def nrm(a, n, kuat=1.0): v = kecil(a[..., :3] * 2 - 1, n); v[..., :2] *= kuat; v /= np.linalg.norm(v, axis=2, keepdims=True); return v * .5 + .5
def S(n, a): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype('uint8')).save(O + n + '.png', optimize=True)
for n, u in dict(kulit=512, batu=512, lumut=256, rumput=512, tudung=256, batang=256, insang=512).items():
    w, ar = lin(A(n + '-warna')[..., :3]), A(n + '-arm'); S(n + '-warna', srgb(kecil(w * (1 + (ar[..., :1] - 1) * .75), u))); S(n + '-normal', nrm(A(n + '-normal'), u)); print(n, u, 'kasar', round(ar[..., 1].mean(), 3))
# atlas tumbuhan 1024: rumpun daun, pakis, bilah rumput, bunga
at, no = np.zeros((1024, 1024, 4)), np.zeros((1024, 1024, 3)); no[...] = (.5, .5, 1)
def taruh(r, c, w4, n3): at[r * 512:r * 512 + 512, c * 512:c * 512 + 512] = w4; no[r * 512:r * 512 + 512, c * 512:c * 512 + 512] = n3
def daun(n, tint): a = A(n + '-warna'); w = kecil(lin(a[..., :3]) * tint, 512); return np.dstack([srgb(w), kecil(a[..., 3:], 512)])
taruh(0, 0, daun('rumpun', np.ones(3)), nrm(A('rumpun-normal'), 512)); taruh(0, 1, daun('pakis', lin(np.array([0xa8, 0xf0, 0xdc]) / 255)), nrm(A('pakis-normal'), 512))
def tutup(im):  # warna merembes ke luar tepi supaya tidak ada garis gelap
    from scipy.ndimage import distance_transform_edt as edt; a = np.asarray(im.resize((512, 512), Image.LANCZOS)).astype(float) / 255; m = a[..., 3] > .5; ix = edt(~m, return_distances=False, return_indices=True); return np.dstack([a[..., :3][ix[0], ix[1]], a[..., 3]])
r = np.random.default_rng(3); K = 1536; im = Image.new('RGBA', (K, K), (30, 60, 20, 0)); d = ImageDraw.Draw(im); c0, c1 = np.array([0x1f, 0x3d, 0x12]), np.array([0x6a, 0x98, 0x36])
for i in range(46):
    x = K * (.07 + .86 * r.random()); L = K * (.5 + .47 * r.random()) * (.72 + .28 * i / 46 if i < 23 else 1 - .3 * (i - 23) / 23); w = K * (.02 + .012 * r.random()); b = (r.random() - .5) * .62; k = .72 + .5 * (i / 46); n = 16; P = []
    for t in np.linspace(0, 1, n + 1): P.append((np.clip(x + b * K * .5 * t * t, K * .02, K * .98), K - L * t * (1 - .1 * t * abs(b)), w * (1 - t ** 1.7) + 1))
    for j in range(n):
        t = j / n; c = (c0 + (c1 - c0) * t ** .8) * k; (xa, ya, wa), (xb, yb, wb) = P[j], P[j + 1]
        d.polygon([(xa - wa, ya + 1), (xa, ya + 1), (xb, yb), (xb - wb, yb)], fill=tuple(int(min(255, q)) for q in c) + (255,)); d.polygon([(xa, ya + 1), (xa + wa, ya + 1), (xb + wb, yb), (xb, yb)], fill=tuple(int(min(255, q * .82)) for q in c) + (255,))
taruh(1, 0, tutup(im), np.array([.5, .5, 1.]))
im = Image.new('RGBA', (K, K), (220, 210, 240, 0)); d = ImageDraw.Draw(im); cx, cy = K * .25, K * .5
for k in range(6):
    a = k / 6 * 6.2832; px, py = cx + np.cos(a) * K * .125, cy + np.sin(a) * K * .125; pol = [(px + np.cos(a) * np.cos(t) * K * .115 - np.sin(a) * np.sin(t) * K * .062, py + np.sin(a) * np.cos(t) * K * .115 + np.cos(a) * np.sin(t) * K * .062) for t in np.linspace(0, 6.283, 40)]; d.polygon(pol, fill=(228, 220, 246, 255)); d.line([(cx, cy), (cx + np.cos(a) * K * .2, cy + np.sin(a) * K * .2)], fill=(196, 184, 224, 255), width=9)
d.ellipse((cx - K * .045, cy - K * .045, cx + K * .045, cy + K * .045), fill=(242, 190, 70, 255)); d.rectangle((K * .735, K * .02, K * .765, K), fill=(66, 112, 40, 255)); taruh(1, 1, tutup(im), np.array([.5, .5, 1.])); S('daun-warna', at); S('daun-normal', no)
# rune: dipanggang dari pahatan versi halus (kedalaman 0.42, setengah lebar 0.21), tiga huruf berjajar
RN = [[[(0, -2.3), (0, 2.3)], [(0, .2), (-1.05, 1.7)], [(0, .2), (1.05, 1.7)]], [[(0, -2.3), (0, 2.3)], [(0, 1.2), (1.1, .2)], [(1.1, .2), (0, -.8)]], [[(-.7, -2.2), (-.7, 2.2)], [(-.7, 2.2), (.8, .8)], [(-.7, .4), (.9, -1.2)], [(.9, -1.2), (.9, -2.2)]]]; UK = [(2.7, 13.4), (2.5, 11), (2.9, 15)]
N = 1024; W = np.zeros((N, N, 4)); H = np.zeros((N, N))
for q, (rn, (w, h)) in enumerate(zip(RN, UK)):
    x0, x1 = q * 341, q * 341 + 341; sx, sy = w * .42, h * .115; X, Y = np.meshgrid((np.arange(x1 - x0) + .5) / (x1 - x0) * 3.2 - 1.6, 2.75 - (np.arange(N) + .5) / N * 5.5); g = np.full(X.shape, 9.)
    for (a, b), (c, e) in rn: a, b, c, e = a * sx, b * sy, c * sx, e * sy; dx, dy = c - a, e - b; t = np.clip(((X * sx - a) * dx + (Y * sy - b) * dy) / (dx * dx + dy * dy), 0, 1); g = np.minimum(g, np.hypot(X * sx - a - dx * t, Y * sy - b - dy * t))
    s = lambda a, b, v: np.clip((v - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((v - a) / (b - a), 0, 1)); H[:, x0:x1] = -.3 * (1 - s(.17, .3, g)) + .1 * (1 - s(.08, .13, g)); k = .46 + .46 * s(.14, .28, g) + .16 * (1 - s(.06, .13, g)); base = np.array([.50, .485, .515]); W[:, x0:x1, :3] = np.clip(k, 0, 1.0)[..., None] * base; W[:, x0:x1, 3] = 1 - s(.235, .275, g)
gy, gx = np.gradient(H, 5.5 * 1.5 / N); v = np.dstack([-gx * .8, gy * .8, np.ones_like(H)]); v /= np.linalg.norm(v, axis=2, keepdims=True); S('rune-warna', kecil(W, 512)); S('rune-normal', kecil(v * .5 + .5, 512))
mb = lambda D: sum(np.prod(Image.open(D + f).size) for f in os.listdir(D)) ; print({D: (len(os.listdir(D)), 'piksel', mb(D)) for D in ('/root/work/tx/', O)})

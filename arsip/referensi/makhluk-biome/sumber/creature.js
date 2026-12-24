// shared parts for the creatures: eyes, feathers, wings, strips, fur
import * as K from './kit.js';
const { THREE, V, R, col, mat, glow, mesh, ball, group, tube, scatter, clamp } = K;
const DS = THREE.DoubleSide;
/* eye that looks along d; local +z = gaze, +y = up */
export function eyeAt(p, pos, d, r, o = {}) {
  const g = group(p, ...pos); g.quaternion.setFromRotationMatrix(new THREE.Matrix4().lookAt(V(...d), V(0, 0, 0), V(0, 1, 0)));
  const dark = mat(o.c ?? 0x17131f, { rough: 0.1, tex: 0, bump: 0, noCaustic: true }); const f = o.flat ?? 0.7;
  if (o.white) ball(r * (o.wk ?? 1.32), mat(o.white, { rough: 0.35, tex: 0, bump: 0, noCaustic: true }), g, 0, 0, -r * 0.42, 1, 1, f);
  if (o.iris) { ball(r, mat(o.iris, { rough: 0.2, tex: 0, bump: 0, emissive: col(o.iris).multiplyScalar(o.ie ?? 0.25), noCaustic: true }), g, 0, 0, 0, 1, 1, f); ball(r * (o.pk ?? 0.66), dark, g, 0, 0, r * 0.32, 1, 1, f); } else ball(r, dark, g, 0, 0, 0, 1, 1, f);
  const h = glow(0xffffff, 1.25), zf = o.iris ? 0.72 : 0.6; ball(r * 0.27, h, g, -r * 0.3, r * 0.36, r * zf, 1, 1, 0.5).castShadow = false; ball(r * 0.12, h, g, r * 0.3, -r * 0.3, r * (zf + 0.02), 1, 1, 0.5).castShadow = false;
  if (o.lid) { const q = new THREE.SphereGeometry(r * 1.16, 28, 14, 0, 6.2832, 0, Math.PI * (o.la ?? 0.4)); const e = mesh(q, mat(o.lid, { tex: 0.08, bump: 0.3, side: DS }), g); e.scale.z = f * 1.12; e.rotation.x = o.lr ?? 0.15; }
  return g;
}
export const eyes = (p, [x, y, z], [dx, dy, dz], r, o) => [1, -1].map(s => eyeAt(p, [x, y, z * s], [dx, dy, dz * s], r, o));
/* closed eye: a small arc */
export const line = (p, pts, r = 0.02, c = 0x2a1c24) => { const m = mat(c, { tex: 0, bump: 0 }); if (pts.length === 3) { const [a, b, d] = pts; pts = Array.from({ length: 9 }, (_, i) => { const t = i / 8; return a.map((_, k) => a[k] * (1 - t) * (1 - 2 * t) + b[k] * 4 * t * (1 - t) + d[k] * t * (2 * t - 1)); }); } const e = tube(pts, r, r, m, p, 28, 8); for (const q of [pts[0], pts[pts.length - 1]]) ball(r, m, p, ...q); return e; };
/* little animal mouth drawn on the head surface: a short line under the nose and two upturned arcs */
export const smileW = (h, me, y0, y1, w, r, c, up = 0.6) => { const P = (y, z) => onSurf(me, [3, y, z], [0, y, z], r * 0.2); const m = mat(c, { tex: 0, bump: 0 }); tube([P(y0, 0), P((y0 + y1) / 2, 0), P(y1, 0)], r, r, m, h, 8, 8); for (const q of [1, -1]) { const L = Array.from({ length: 9 }, (_, i) => { const t = i / 8; return P(y1 - Math.sin(t * Math.PI * 0.8) * w * 0.35 + t * t * w * up, q * t * w); }); tube(L, r, r, m, h, 24, 8); ball(r, m, h, ...L[8]); } };
/* one feather, root at origin, length 1 along +z, flat in y */
export function featherG(w = 0.3, curl = 0.12, th = 0.05) {
  const g = new THREE.SphereGeometry(0.5, 14, 18); g.rotateX(Math.PI / 2); g.translate(0, 0, 0.5); const p = g.attributes.position;
  for (let i = 0; i < p.count; i++) { const z = p.getZ(i); p.setXYZ(i, p.getX(i) * w * (0.62 + 0.62 * z), p.getY(i) * th - curl * z * z, z); }
  g.computeVertexNormals(); return g;
}
/* feather wing in a side=+z frame: forward +x, out +z. returns the group that flaps (rotation.x) */
export function wing(parent, side, o = {}) {
  const { at = [0, 0, 0], span = 2, chord = 0.9, n = 13, cols = [0xffffff, 0xeeeeee, 0xdddddd], tip = null, up = 0.3, sweep = 0, twist = 0, fold = 1, w = 0.34, em = 0.06, tipL = 0.75, arm = 0.1, curl = 0.14, glowTip = 0 } = o;
  const M = group(parent, at[0], at[1], at[2] * side); M.scale.z = side; const g = group(M); g.rotation.order = 'YXZ'; g.rotation.set(-up, sweep, twist);
  const cv = new THREE.CatmullRomCurve3([V(0, 0, 0), V(0.16 * span, 0, 0.22 * span * fold), V(0.2 * span, 0, 0.42 * span * fold), V(0.06 * span, 0, 0.66 * span * fold)]);
  const F = [featherG(w, curl), featherG(w * 1.25, curl * 0.7), featherG(w * 1.6, curl * 0.6)]; const zf = V(0, 0, 1), k = new THREE.Color();
  [[n, 0, 1, 0.04, 1], [n - 2, 0.055, 0.6, 0.03, 0.92], [n - 3, 0.1, 0.34, 0.02, 0.86]].forEach(([m, dy, L, s0, s1], l) => { const c = col(cols[l]), tc = tip ? col(tip) : null;
    scatter(F[l], mat(0xffffff, { tex: 0.06, bump: 0.3, scale: 5, rough: 0.75, emissive: col(cols[l]).multiplyScalar(em) }), m, i => { const u = i / (m - 1), s = s0 + (s1 - s0) * Math.pow(u, 0.85); const q = cv.getPoint(s); const a = Math.pow(u, 1.45) * (1.3 * fold); const len = L * chord * (0.95 + tipL * K.smooth(0.25, 0.8, u) * (l ? 0.7 : 1) - 0.16 * K.smooth(0.86, 1, u)); const d = V(-Math.cos(a), 0, Math.sin(a)); if (tc && l === 0) k.copy(c).lerp(tc, K.smooth(0.35, 1, s)); else k.copy(c); const v = 0.94 + (i % 2) * 0.08; return { p: [q.x, dy * span * 0.4 - i * 0.004 * span, q.z], q: new THREE.Quaternion().setFromUnitVectors(zf, d), s: [len, len * 0.9, len], c: k.multiplyScalar(v).getHex() }; }, g); });
  tube(Array.from({ length: 9 }, (_, i) => cv.getPoint(i / 8).add(V(0, 0.026 * span, 0))), t => arm * (1.25 - t * 0.75), 0, mat(cols[2], { tex: 0.06, bump: 0.3 }), g, 30, 12); const e = cv.getPoint(1); ball(arm * 0.5, mat(cols[2], { tex: 0.06, bump: 0.3 }), g, e.x, 0.026 * span, e.z);
  return g;
}
/* flat strip along a curve. w(t) half width, up(t) = direction of the flat normal */
export function strip(parent, pts, w, m, o = {}) {
  const cv = new THREE.CatmullRomCurve3(pts.map(p => Array.isArray(p) ? V(...p) : p)), n = o.seg ?? 90, k = 6, pos = [], c = [], ix = []; const up = o.up ?? (() => V(0, 1, 0)), cl = o.color;
  for (let i = 0; i <= n; i++) { const t = i / n, p = cv.getPointAt(t), T = cv.getTangentAt(t), u = up(t), s = V(0, 0, 0).crossVectors(T, u).normalize(), nn = V(0, 0, 0).crossVectors(s, T).normalize(); for (let j = 0; j <= k; j++) { const q = j / k * 2 - 1, W = w(t); pos.push(p.x + s.x * q * W + nn.x * (1 - q * q) * W * 0.25, p.y + s.y * q * W + nn.y * (1 - q * q) * W * 0.25, p.z + s.z * q * W + nn.z * (1 - q * q) * W * 0.25); if (cl) { const e = cl(t, q); c.push(e.r, e.g, e.b); } } }
  for (let i = 0; i < n; i++) for (let j = 0; j < k; j++) { const a = i * (k + 1) + j; ix.push(a, a + 1, a + k + 1, a + 1, a + k + 2, a + k + 1); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); if (cl) g.setAttribute('color', new THREE.Float32BufferAttribute(c, 3)); g.setIndex(ix); g.computeVertexNormals(); return mesh(g, m, parent);
}
/* tufts laid over a blob mesh. d(x,y,z,n) returns the lay direction */
const tuftG = (() => { const g = new THREE.ConeGeometry(0.5, 1, 6, 4); g.translate(0, 0.5, 0); g.scale(1, 1, 0.45); const p = g.attributes.position; for (let i = 0; i < p.count; i++) { const y = p.getY(i); p.setZ(i, p.getZ(i) - y * y * 0.18); } g.computeVertexNormals(); return g; })();
export function fur(me, n, o = {}) {
  const { len = 0.3, wid = 0.1, down = 1, lift = 0.35, ok = () => 1, c = null, vary = 0.3, em = 0.03, geo = tuftG, dirF = null, sink = 0.02, rough = 0.9 } = o; const P = me.geometry.attributes.position, N = me.geometry.attributes.normal, C = me.geometry.attributes.color; const p = V(0, 0, 0), nn = V(0, 0, 0), d = V(0, 0, 0), k = new THREE.Color(), up = V(0, 1, 0), M = new THREE.Matrix4(), sx = V(0, 0, 0), fz = V(0, 0, 0);
  const im = scatter(geo, mat(0xffffff, { tex: 0.05, bump: 0.2, rough, emissive: col(c ?? 0x808080).multiplyScalar(em) }), n, () => { const i = Math.floor(R() * P.count); p.fromBufferAttribute(P, i); nn.fromBufferAttribute(N, i); const s = ok(p.x, p.y, p.z, nn); if (!s) return null; if (dirF) d.copy(dirF(p, nn)); else d.set(0, -down, 0); d.addScaledVector(nn, -d.dot(nn)).addScaledVector(nn, lift); d.x += (R() - 0.5) * 0.35; d.z += (R() - 0.5) * 0.35; d.normalize(); sx.crossVectors(d, nn); if (sx.lengthSq() < 1e-4) return null; sx.normalize(); fz.crossVectors(sx, d); M.makeBasis(sx, d, fz); if (c) k.set(c); else k.setRGB(C.getX(i), C.getY(i), C.getZ(i)); k.multiplyScalar(1 - vary / 2 + R() * vary); const L = len * s * (0.75 + R() * 0.5); return { p: [p.x - nn.x * sink, p.y - nn.y * sink, p.z - nn.z * sink], q: new THREE.Quaternion().setFromRotationMatrix(M), s: [wid * (0.8 + R() * 0.4), L, wid], c: k.getHex() }; }, me.parent, { nofit: true });
  im.position.copy(me.position); im.quaternion.copy(me.quaternion); im.scale.copy(me.scale); return im;
}
/* chain of caps along a curve with radius function, for tails, necks, tentacles */
export const chain = (pts, r, c, k = 0.12, n = 14) => { const cv = new THREE.CatmullRomCurve3(pts.map(p => V(...p))); const P = Array.from({ length: n + 1 }, (_, i) => cv.getPoint(i / n)); return P.slice(0, -1).map((a, i) => K.cap(a.toArray(), P[i + 1].toArray(), r(i / n), r((i + 1) / n), typeof c === 'function' ? c(i / n) : c, k)); };
export const cloud = (p, x, y, z, sx, seed, sz = 0.72, shade = 0x9fc0ee) => { const r = K.rng(seed), pr = []; for (let i = 0; i < 34; i++) { const a = i / 34 * 6.283 * 2, k = 0.78 + r() * 0.3, q = (0.32 + r() * 0.36) * Math.min(1, sx / 2); pr.push(K.ell([Math.cos(a) * sx * k, -0.32 - r() * 0.3 + (i % 3 ? 0 : 0.18), Math.sin(a) * sx * k * sz], [q * 1.1, q * 0.95, q], 0xffffff, 0.07)); } pr.push(K.ell([0, -0.35, 0], [sx * 0.95, 0.42, sx * sz * 0.97], 0xffffff, 0.3)); const e = K.blob(pr, { cell: 0.09, tint: (c, X, Y) => c.lerp(col(shade), K.smooth(-0.1, -0.95, Y) * 0.7), m: { tex: 0.02, bump: 0.2, emissive: 0x283038 } }, p); e.position.set(x, y, z); return e; };
/* point on a mesh surface (mesh-local), hit from `from` towards `to` */
export const onSurf = (me, from, to, off = 0) => { const m = new THREE.Mesh(me.geometry, new THREE.MeshBasicMaterial({ side: DS })); const a = V(...from), d = V(...to).sub(a).normalize(); const h = new THREE.Raycaster(a, d).intersectObject(m)[0]; return h ? h.point.addScaledVector(d, -off).toArray() : to; };

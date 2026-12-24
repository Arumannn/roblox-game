// Mesin pembuat aset: bentuk dasar ringan + warna per titik + bayangan sudut (AO) yang dipanggang ke warna.
import * as THREE from 'three';
import { mergeVertices } from 'three/addons/utils/BufferGeometryUtils.js';
import { MeshBVH } from 'three-mesh-bvh'; import { MeshoptSimplifier } from 'meshoptimizer'; import { lipat, haluskan, profil, bulat, segiN, kartu, jadiGeo } from './halus/bentuk.mjs'; export { lipat, haluskan, profil, bulat, segiN, kartu, jadiGeo }; await MeshoptSimplifier.ready;
const tanda = (g, o) => { g.userData = { ...g.userData, ...o }; return g; }; export { tanda };
export { THREE };
export const V = (x, y, z) => new THREE.Vector3(x, y, z);
export const C = c => (c && c.isColor ? c.clone() : new THREE.Color(c));
const peta = new Map(), bhDari = c => typeof c === 'number' ? peta.get(c) : c?.bh;
export const mix = (a, b, t) => { const r = C(a).lerp(C(b), Math.max(0, Math.min(1, t))), q = t < 0.5 ? bhDari(a) ?? bhDari(b) : bhDari(b) ?? bhDari(a); if (q) r.bh = q; return r; };
export { bhDari };
export const lerp = (a, b, t) => a + (b - a) * t;
export const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
export const TAU = Math.PI * 2;
export function rng(seed) { let s = (seed * 2654435761) >>> 0; return () => { s = (s + 0x6D2B79F5) >>> 0; let t = s; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const hash3 = (x, y, z) => { let h = Math.imul(x | 0, 374761393) ^ Math.imul(y | 0, 668265263) ^ Math.imul(z | 0, 2147483647); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const sm = t => t * t * (3 - 2 * t);
export function noise(x, y, z) { const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z), u = sm(x - xi), v = sm(y - yi), w = sm(z - zi), c = (i, j, k) => hash3(xi + i, yi + j, zi + k); return lerp(lerp(lerp(c(0, 0, 0), c(1, 0, 0), u), lerp(c(0, 1, 0), c(1, 1, 0), u), v), lerp(lerp(c(0, 0, 1), c(1, 0, 1), u), lerp(c(0, 1, 1), c(1, 1, 1), u), v), w); }

/* ---------- bentuk dasar ---------- */
const geoFrom = (pos, idx) => { const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx); return g; };
// kotak dengan tepi dipotong: 24 titik, 44 segitiga, tampak membulat. taper = skala sisi atas
export function rbox(w, h, d, b = 0.12, taper = 1, taperZ = taper) {
  b = Math.min(b, w * 0.45, h * 0.45, d * 0.45); const pos = [], nor = [], idx = [], id = {};
  const H = [w / 2, h / 2, d / 2];
  for (const sx of [-1, 1]) for (const sy of [-1, 1]) for (const sz of [-1, 1]) for (let a = 0; a < 3; a++) {
    const s = [sx, sy, sz], p = s.map((q, i) => q * (H[i] - (i === a ? 0 : b))); const k = sy > 0 ? 1 : 0;
    p[0] *= k ? taper : 1; p[2] *= k ? taperZ : 1; id[[sx, sy, sz, a]] = pos.length / 3; pos.push(...p); const n = [0, 0, 0]; n[a] = s[a]; nor.push(...n);
  }
  const P = i => V(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]);
  const tri = (a, b2, c) => { const A = P(a), n = P(b2).sub(A).cross(P(c).sub(A)); const m = P(a).add(P(b2)).add(P(c)); (n.dot(m) >= 0) ? idx.push(a, b2, c) : idx.push(a, c, b2); };
  const quad = (a, b2, c, d2) => { tri(a, b2, c); tri(a, c, d2); };
  for (let a = 0; a < 3; a++) { const u = (a + 1) % 3, v = (a + 2) % 3; for (const s of [-1, 1]) { const k = (p, q) => { const e = [0, 0, 0]; e[a] = s; e[u] = p; e[v] = q; return id[[...e, a]]; }; quad(k(-1, -1), k(1, -1), k(1, 1), k(-1, 1)); } }
  for (let a = 0; a < 3; a++) { const u = (a + 1) % 3, v = (a + 2) % 3; for (const p of [-1, 1]) for (const q of [-1, 1]) { const k = (t, f) => { const e = [0, 0, 0]; e[a] = t; e[u] = p; e[v] = q; return id[[...e, f]]; }; quad(k(-1, u), k(1, u), k(1, v), k(-1, v)); } }
  for (const x of [-1, 1]) for (const y of [-1, 1]) for (const z of [-1, 1]) tri(id[[x, y, z, 0]], id[[x, y, z, 1]], id[[x, y, z, 2]]);
  const g = geoFrom(pos, idx); g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3)); return g;
}
export const cyl = (rt, rb, h, seg = 10) => tanda(new THREE.CylinderGeometry(rt, rb, h, Math.max(Math.min(seg, 14), bulat(Math.max(rt, rb))), 1), { lp: 62 });
export const cylN = (rt, rb, h, n) => tanda(n >= 10 ? new THREE.CylinderGeometry(rt, rb, h, Math.max(n, bulat(rb)), 1) : segiN(rt, rb, h, n), { lp: n >= 10 ? 62 : n >= 6 ? 28 : 32 });
export const cone = (r, h, seg = 10) => { const n = Math.max(Math.min(seg, 12), bulat(r)), g = new THREE.LatheGeometry([[0, -h / 2], [r * 0.94, -h / 2], [r, -h / 2 + Math.min(r * 0.12, h * 0.05)], [r * 0.52, h * 0.02], [0, h / 2]].map(q => new THREE.Vector2(...q)), n); return tanda(g, { lp: 75 }); };
export const latheN = (pts, seg = 6) => tanda(new THREE.LatheGeometry(pts.map(p => new THREE.Vector2(p[0], p[1])), seg), { lp: 12 });
export const lathe = (pts, seg = 12) => { const R = Math.max(...pts.map(p => p[0])); return tanda(new THREE.LatheGeometry(profil(pts, R > 1.2 ? 3 : 2).map(p => new THREE.Vector2(p[0], p[1])), Math.max(Math.min(seg, 14), bulat(R))), { lp: 62 }); };
export const torus = (R, r, a = 6, b = 14, arc = TAU) => tanda(new THREE.TorusGeometry(R, r, r > 0.4 ? 8 : r > 0.12 ? 6 : 4, Math.max(8, Math.round(bulat(R) * 2.2 * arc / TAU)), arc), { lp: 100 });
export function ico(r, d = 1) { const g = new THREE.IcosahedronGeometry(r, d); g.deleteAttribute('uv'); g.deleteAttribute('normal'); return mergeVertices(g, 1e-4); }
export function blob(r, d = 2, amp = 0.2, seed = 1, f = 1.6, sq = [1, 1, 1]) {
  const g = ico(1, r > 1.4 ? Math.max(3, Math.min(d + 2, 5)) : r > 0.5 ? 3 : 2), p = g.attributes.position;
  for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); const k = r * (1 + (noise(x * f + seed * 7.3 + 20, y * f + 11, z * f + seed * 3.1 + 5) - 0.5) * 2 * amp); p.setXYZ(i, x * k * sq[0], y * k * sq[1], z * k * sq[2]); }
  g.computeVertexNormals(); return tanda(g, { lp: 100 });
}
// batang/tali: titik + jari-jari; ujung tertutup
export function tube(pts, r, o = {}) {
  const r9 = typeof r === 'function' ? Math.max(r(0.02), r(0.3), r(0.6)) : Array.isArray(r) ? Math.max(...r) : r, lurus = pts.length === 2; const seg = lurus ? (o.seg ?? 1) : Math.round((o.seg ?? Math.max(2, pts.length * 2 - 2)) * (r9 > 0.3 ? 1.7 : 1.25)), rs = Math.max(r9 < 0.09 ? 4 : 5, Math.min(bulat(r9), 16)), { bump = 0, seed = 1 } = o; const cv = pts.length === 2 ? new THREE.LineCurve3(V(...pts[0]), V(...pts[1])) : new THREE.CatmullRomCurve3(pts.map(p => V(...p)), !!o.closed, 'catmullrom', 0.5);
  const R = typeof r === 'function' ? r : Array.isArray(r) ? t => { const k = t * (r.length - 1), i = Math.min(r.length - 2, Math.floor(k)); return lerp(r[i], r[i + 1], k - i); } : () => r;
  const fr = cv.computeFrenetFrames(seg, false), pos = [], idx = [];
  for (let i = 0; i <= seg; i++) { const t = i / seg, c = cv.getPoint(t), rr = Math.max(0.01, R(t)); for (let j = 0; j < rs; j++) { const a = j / rs * TAU, k = rr * (1 + bump * (noise(t * 9 + seed, Math.cos(a) * 1.6 + 7, Math.sin(a) * 1.6 + seed) - 0.5) * 2); const q = c.clone().addScaledVector(fr.normals[i], Math.cos(a) * k).addScaledVector(fr.binormals[i], Math.sin(a) * k); pos.push(q.x, q.y, q.z); } }
  for (let i = 0; i < seg; i++) for (let j = 0; j < rs; j++) { const a = i * rs + j, b = i * rs + (j + 1) % rs, c = a + rs, d = b + rs; idx.push(a, b, c, b, d, c); }
  const A = pos.length / 3, p0 = cv.getPoint(0), p1 = cv.getPoint(1); const cap = (c, base, flip) => { const n = pos.length / 3; pos.push(c.x, c.y, c.z); for (let j = 0; j < rs; j++) { const q = base + j; pos.push(pos[q * 3], pos[q * 3 + 1], pos[q * 3 + 2]); } for (let j = 0; j < rs; j++) { const a = n + 1 + j, b = n + 1 + (j + 1) % rs; flip ? idx.push(n, b, a) : idx.push(n, a, b); } };
  cap(p0, 0, true); cap(p1, seg * rs, false); void A;
  const g = geoFrom(pos, idx); g.computeVertexNormals(); return tanda(fixWinding(g), { lp: rs <= 5 ? 80 : 66 });
}
function fixWinding(g) { // pastikan sisi luar menghadap keluar (volume bertanda positif)
  const p = g.attributes.position, ix = g.index.array; let vol = 0; const a = V(0, 0, 0), b = V(0, 0, 0), c = V(0, 0, 0);
  for (let i = 0; i < ix.length; i += 3) { a.fromBufferAttribute(p, ix[i]); b.fromBufferAttribute(p, ix[i + 1]); c.fromBufferAttribute(p, ix[i + 2]); vol += a.dot(b.clone().cross(c)); }
  if (vol < 0) { for (let i = 0; i < ix.length; i += 3) { const t = ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = t; } g.computeVertexNormals(); } return g;
}
export function prism(pts, depth, o = {}) { // bentuk 2D (x,y) ditebalkan ke arah z, tengah di z=0
  const s = new THREE.Shape(pts.map(p => new THREE.Vector2(p[0], p[1]))); const g = new THREE.ExtrudeGeometry(s, { depth, bevelEnabled: !!o.bevel, bevelSize: o.bevel || 0, bevelThickness: o.bevel || 0, bevelSegments: 1, curveSegments: 6 }); g.translate(0, 0, -depth / 2); g.deleteAttribute('uv'); return g;
}
export const archPts = (w, h, n = 10, tip = 0) => { n = Math.max(n, 9); const r = w / 2, p = [[-r, 0], [r, 0]]; for (let i = 0; i <= n; i++) { const a = i / n * Math.PI; p.push([Math.cos(a) * r, h - r + Math.sin(a) * r + tip * Math.pow(Math.sin(a), 6)]); } return p; };
// lembaran tebal tertutup dari grid f(u,v)->[x,y,z]; th = tebal sepanjang arah normal
export function sheet(f, nu, nv, th = 0.15, dir = null) {
  const top = [], idx = [], W = nv + 1; for (let i = 0; i <= nu; i++) for (let j = 0; j <= nv; j++) top.push(V(...f(i / nu, j / nv)));
  const nn = top.map(() => V(0, 0, 0)); const q = (i, j) => i * W + j;
  for (let i = 0; i < nu; i++) for (let j = 0; j < nv; j++) { const a = top[q(i, j)], b = top[q(i + 1, j)], c = top[q(i, j + 1)], d = top[q(i + 1, j + 1)]; const n = b.clone().sub(a).cross(c.clone().sub(a)).add(d.clone().sub(c).cross(d.clone().sub(b)).negate().multiplyScalar(-1)); for (const k of [q(i, j), q(i + 1, j), q(i, j + 1), q(i + 1, j + 1)]) nn[k].add(n); }
  const pos = []; const N = top.length; top.forEach(p => pos.push(p.x, p.y, p.z)); top.forEach((p, i) => { const n = dir ? V(...dir) : nn[i].lengthSq() > 1e-9 ? nn[i].normalize() : V(0, 1, 0); const e = p.clone().addScaledVector(n, -th); pos.push(e.x, e.y, e.z); });
  for (let i = 0; i < nu; i++) for (let j = 0; j < nv; j++) { const a = q(i, j), b = q(i + 1, j), c = q(i, j + 1), d = q(i + 1, j + 1); idx.push(a, b, c, b, d, c, a + N, c + N, b + N, b + N, c + N, d + N); }
  const side = (a, b) => { const n = pos.length / 3; for (const k of [a, b, a + N, b + N]) pos.push(pos[k * 3], pos[k * 3 + 1], pos[k * 3 + 2]); idx.push(n, n + 2, n + 1, n + 1, n + 2, n + 3); };
  for (let i = 0; i < nu; i++) { side(q(i, 0), q(i + 1, 0)); side(q(i + 1, nv), q(i, nv)); } for (let j = 0; j < nv; j++) { side(q(0, j + 1), q(0, j)); side(q(nu, j), q(nu, j + 1)); }
  const g = geoFrom(pos, idx); g.computeVertexNormals(); return tanda(fixWinding(g), { lp: 48 });
}
export function leaf(len, wid, fold = 0.25) { const g = geoFrom([0, 0, 0, -wid / 2, 0, len * 0.45, wid / 2, 0, len * 0.45, 0, wid * fold, len * 0.5, 0, -0.05 * len, len], [0, 1, 3, 1, 4, 3, 4, 2, 3, 2, 0, 3, 0, 2, 1, 1, 2, 4]); const h = g.toNonIndexed(); h.computeVertexNormals(); return h; }

/* ---------- kelas bahan ---------- */
export const daftarWarna = (o) => { for (const [k, v] of Object.entries(o)) for (const c of [].concat(v)) { peta.set(C(c).getHex(), k); if (typeof c === 'number') peta.set(c, k); } }; export const daftarT = T => { daftarWarna({ emas: [T.trim], kain: [T.cloth], kayu: [T.door] }); return T; };
export const kelasWarna = c => typeof c === 'function' ? c.bh : Array.isArray(c) ? (c.bh ?? kelasWarna(c[1]) ?? kelasWarna(c[0])) : c?.isColor ? (c.bh ?? peta.get(c.getHex())) : peta.get(c); export const jadi = (bh, c) => { const f = typeof c === 'function' ? (...a) => c(...a) : Array.isArray(c) ? [...c] : C(c); f.bh = bh; return f; };
/* ---------- perakit ---------- */
export class Piece {
  constructor(name) { this.name = name; this.slot = { main: [], neon: [], daun: [] }; this.stack = [new THREE.Matrix4()]; }
  get m() { return this.stack[this.stack.length - 1]; }
  at(x, y, z, fn, ry = 0, s = 1, rx = 0, rz = 0) { const S = Array.isArray(s) ? V(...s) : V(s, s, s); this.stack.push(this.m.clone().multiply(new THREE.Matrix4().compose(V(x, y, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(rx, ry, rz, 'YXZ')), S))); fn(this); this.stack.pop(); return this; }
  // color: hex | (posisiLokal, normal, k) => Color ; o: x,y,z,rx,ry,rz,s,neon,flat,tri(warna per segitiga)
  add(geo, color, o = {}) {
    if (geo.type === 'IcosahedronGeometry' && geo.parameters.detail < 4) { const r = geo.parameters.radius; geo = tanda(new THREE.IcosahedronGeometry(r, r > 2 ? 4 : r > 0.6 ? 3 : 2), { lp: 100 }); } else if (geo.type === 'SphereGeometry' || geo.type === 'LatheGeometry' && geo.userData.lp === undefined) tanda(geo, { lp: 70 }); else if (geo.type === 'OctahedronGeometry') tanda(geo, { lp: 5 });
    let g = geo.clone(); g.deleteAttribute('uv'); const kls = o.bh ?? geo.userData.bh ?? kelasWarna(color) ?? this.bh ?? 'batu';
    if (o.warp) { const p = g.attributes.position; for (let i = 0; i < p.count; i++) { const r = o.warp(p.getX(i), p.getY(i), p.getZ(i)); p.setXYZ(i, r[0], r[1], r[2]); } }
    if (o.tri) { if (g.index) g = g.toNonIndexed(); g.computeVertexNormals(); } else g = lipat(g, o.lp ?? geo.userData.lp ?? 42);
    const p = g.attributes.position, n = g.attributes.normal, col = new Float32Array(p.count * 3), a = V(0, 0, 0), b = V(0, 0, 0), jit = o.jit ? 1 + (o.rnd ? o.rnd() - 0.5 : 0) * o.jit : 1;
    for (const q of p.array) if (!Number.isFinite(q)) throw new Error('NaN di ' + this.name); g.computeBoundingBox(); const bb = g.boundingBox;
    for (let i = 0; i < p.count; i++) { a.fromBufferAttribute(p, i); b.fromBufferAttribute(n, i); let c; if (o.tri) { const k = Math.floor(i / 3); c = C(o.tri(k)); } else if (typeof color === 'function') c = C(color(a, b, (a.y - bb.min.y) / Math.max(1e-6, bb.max.y - bb.min.y))); else if (Array.isArray(color)) c = mix(color[0], color[1], (a.y - bb.min.y) / Math.max(1e-6, bb.max.y - bb.min.y)); else c = C(color); col[i * 3] = c.r * jit; col[i * 3 + 1] = c.g * jit; col[i * 3 + 2] = c.b * jit; }
    g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    const s = o.s ?? 1, S = Array.isArray(s) ? V(...s) : V(s, s, s);
    const M = this.m.clone().multiply(new THREE.Matrix4().compose(V(o.x || 0, o.y || 0, o.z || 0), new THREE.Quaternion().setFromEuler(new THREE.Euler(o.rx || 0, o.ry || 0, o.rz || 0, 'YXZ')), S)); g.applyMatrix4(M);
    if (M.determinant() < 0) { if (!g.index) g.setIndex([...Array(p.count).keys()]); const ix = g.index.array; for (let i = 0; i < ix.length; i += 3) { const t = ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = t; } }
    g.userData = { bh: kls }; this.slot[o.neon ? 'neon' : 'main'].push(g); return this;
  }
  // kartu daun: titik dan arah dalam ruang lokal, atlas 'daun' atau 'daun2'
  helai(L, q = 0, atlas = 'daun', seg = 1) { if (!L.length) return this; const g = kartu(L.map(k => ({ ...k, c: (c => [c.r, c.g, c.b])(C(k.c)) })), q, seg); g.applyMatrix4(this.m); g.normalizeNormals(); g.userData = { bh: atlas }; this.slot.daun.push(g); return this; }
  box(w, h, d, c, x = 0, y = 0, z = 0, o = {}) { return this.add(Math.min(w, h, d) < 0.24 && !o.taper ? new THREE.BoxGeometry(w, h, d) : rbox(w, h, d, o.b ?? Math.min(0.18, Math.min(w, h, d) * 0.22), o.taper ?? 1, o.taperZ ?? o.taper ?? 1), c, { x, y: y + h / 2, z, ...o }); }
  bar(a, b, r, c, o = {}) { return this.add(tube([a, b], o.r2 !== undefined ? [r, o.r2] : r, { seg: 1, rs: o.rs || 5 }), c, o); }
  beam(a, b, w, d, c, o = {}) { const A = V(...a), B = V(...b), L = A.distanceTo(B), q = new THREE.Quaternion().setFromUnitVectors(V(0, 1, 0), B.clone().sub(A).normalize()), g = Math.min(w, d) < 0.32 ? new THREE.BoxGeometry(w, L, d) : rbox(w, L, d, Math.min(w, d) * 0.22); g.applyQuaternion(q); return this.add(g, c, { x: (A.x + B.x) / 2, y: (A.y + B.y) / 2, z: (A.z + B.z) / 2, ...o }); }
}
const cache = new Map();
export const pieces = new Map();
export const definePiece = (name, fn, o = {}) => { if (pieces.has(name)) throw new Error('dobel ' + name); pieces.set(name, { name, fn, o }); return name; };
export const assets = [];
// parts: 'nama' atau [nama, x,y,z, ryDerajat, skala]
export const asset = (id, name, biome, kind, parts, o = {}) => { assets.push({ id, name, biome, kind, parts: parts.map(p => typeof p === 'string' ? [p, 0, 0, 0, 0, 1] : [p[0], p[1] || 0, p[2] || 0, p[3] || 0, p[4] || 0, p[5] || 1]), ...o }); };
export const single = (id, name, biome, kind, fn, o = {}) => { definePiece(id, fn, o); asset(id, name, biome, kind, [id], o); };

export function merge(list) {
  let nv = 0; const pos = [], nor = [], col = [], idx = [];
  for (const g of list) { pos.push(...g.attributes.position.array); nor.push(...g.attributes.normal.array); col.push(...g.attributes.color.array); const ix = g.index ? g.index.array : [...Array(g.attributes.position.count).keys()]; for (const i of ix) idx.push(i + nv); nv += g.attributes.position.count; }
  const g = geoFrom(pos, idx); g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3)); return g;
}
export function clean(g) { // buang segitiga tanpa luas, gabung titik kembar
  const m = mergeVertices(g, 1e-3), p = m.attributes.position, ix = m.index.array, out = [], a = V(0, 0, 0), b = V(0, 0, 0), c = V(0, 0, 0);
  for (let i = 0; i < ix.length; i += 3) { a.fromBufferAttribute(p, ix[i]); b.fromBufferAttribute(p, ix[i + 1]); c.fromBufferAttribute(p, ix[i + 2]); if (b.sub(a).cross(c.sub(a)).length() > 1e-6) out.push(ix[i], ix[i + 1], ix[i + 2]); }
  const map = new Map(), k2 = []; const idx = out.map(i => { if (!map.has(i)) { map.set(i, k2.length); k2.push(i); } return map.get(i); }); const r = new THREE.BufferGeometry();
  for (const n of ['position', 'normal', 'color']) { const s = m.attributes[n].array, d = new Float32Array(k2.length * 3); k2.forEach((o, i) => { d[i * 3] = s[o * 3]; d[i * 3 + 1] = s[o * 3 + 1]; d[i * 3 + 2] = s[o * 3 + 2]; }); if (n === 'normal') for (let i = 0; i < d.length; i += 3) { const l = Math.hypot(d[i], d[i + 1], d[i + 2]); if (l < 1e-6) { d[i] = 0; d[i + 1] = 1; d[i + 2] = 0; } else { d[i] /= l; d[i + 1] /= l; d[i + 2] /= l; } } r.setAttribute(n, new THREE.BufferAttribute(d, 3)); }
  r.setIndex(idx); return r;
}
export const SET = { ao: 0.6 };
function bakeAO(g, occ, { ao = SET.ao, dist = 5, ground = true, tint = 0x2a1c3a } = {}) {
  if (!ao) return; const bvh = new MeshBVH(occ.clone()), p = g.attributes.position, n = g.attributes.normal, c = g.attributes.color, R = rng(9), dirs = []; const T = C(tint);
  for (let i = 0; i < 28; i++) { const u = (i + 0.5) / 28, a = i * 2.39996, r = Math.sqrt(u); dirs.push([r * Math.cos(a), r * Math.sin(a), Math.sqrt(1 - u)]); } void R;
  const ray = new THREE.Ray(), N = V(0, 0, 0), t = V(0, 0, 0), b = V(0, 0, 0);
  for (let i = 0; i < p.count; i++) {
    N.fromBufferAttribute(n, i); t.set(Math.abs(N.x) > 0.9 ? 0 : 1, Math.abs(N.x) > 0.9 ? 1 : 0, 0).cross(N).normalize(); b.crossVectors(N, t); let o = 0;
    for (const d of dirs) { ray.origin.fromBufferAttribute(p, i).addScaledVector(N, 0.03); ray.direction.set(0, 0, 0).addScaledVector(t, d[0]).addScaledVector(b, d[1]).addScaledVector(N, d[2]).normalize(); const h = bvh.raycastFirst(ray, THREE.DoubleSide); let q = 0; if (h && h.distance < dist && h.face.normal.dot(ray.direction) < 0) q = 1 - h.distance / dist * 0.7; if (ground && ray.direction.y < -0.05) { const gd = (p.getY(i)) / -ray.direction.y; if (gd >= -0.05 && gd < dist) q = Math.max(q, 0.55 * (1 - gd / dist)); } o += q; }
    const k = clamp(o / dirs.length * ao * 1.25, 0, 0.8); c.setXYZ(i, c.getX(i) * lerp(1, 0.25 + T.r, k), c.getY(i) * lerp(1, 0.2 + T.g, k), c.getZ(i) * lerp(1, 0.3 + T.b, k));
  }
}
// buang segitiga yang tidak menambah bentuk; tepi, normal, dan warna dijaga
export function ringkas(g, e) { if (!e || g.index.count < 60) return g; const n = g.attributes.position.count, A = new Float32Array(n * 6), N = g.attributes.normal.array, K = g.attributes.color.array; for (let i = 0; i < n; i++) { for (let k = 0; k < 3; k++) { A[i * 6 + k] = N[i * 3 + k]; A[i * 6 + 3 + k] = K[i * 3 + k]; } } const [r] = MeshoptSimplifier.simplifyWithAttributes(new Uint32Array(g.index.array), g.attributes.position.array, 3, A, 6, [0.35, 0.35, 0.35, 0.5, 0.5, 0.5], null, 0, e, ['ErrorAbsolute']); const h = g.clone(); h.setIndex([...r]); return clean(h); }
function gabungDaun(l) { const at = {}, ix = []; let nv = 0; for (const k of ['position', 'normal', 'uv', 'color']) at[k] = []; for (const g of l) { for (const k in at) at[k].push(...g.attributes[k].array); for (const i of g.index.array) ix.push(i + nv); nv += g.attributes.position.count; } const g = new THREE.BufferGeometry(); for (const k in at) g.setAttribute(k, new THREE.Float32BufferAttribute(at[k], k === 'uv' ? 2 : 3)); g.setIndex(ix); return g; }
SET.err = 0.02; SET.lapis = null;
export function buildPiece(name) {
  if (cache.has(name)) return cache.get(name); const d = pieces.get(name); if (!d) throw new Error('tidak ada bagian ' + name); const P = new Piece(name); P.bh = d.o.bh; d.fn(P);
  const r = { kelas: {} }; const all = P.slot.main.length + P.slot.neon.length ? clean(merge([...P.slot.main, ...P.slot.neon])) : null; const gr = {}; for (const g of P.slot.main) (gr[g.userData.bh] ??= []).push(g);
  for (const [k, l] of Object.entries(gr)) { let g = clean(merge(l)); if (d.o.lapis !== 0 && SET.lapis) SET.lapis(name, k, g, r.kelas); bakeAO(g, all, d.o); r.kelas[k] = r.kelas[k] ? merge([r.kelas[k], ringkas(g, d.o.err ?? SET.err)]) : ringkas(g, d.o.err ?? SET.err); }
  if (P.slot.neon.length) r.neon = ringkas(clean(merge(P.slot.neon)), 0.01); if (P.slot.main.length) r.main = merge(Object.values(r.kelas)); const dn = {}; for (const g of P.slot.daun) (dn[g.userData.bh] ??= []).push(g); r.daun = {}; for (const [k, l] of Object.entries(dn)) r.daun[k] = gabungDaun(l);
  r.nyala = P.slot.neon; cache.set(name, r); return r;
}

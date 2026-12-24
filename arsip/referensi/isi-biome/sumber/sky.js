import * as K from './kit.js';
const { THREE, V, S, R, col, mat, glow, mesh, rng, fbm, noise3, smooth, clamp, box, cyl, ball, lathe, group, tube, blob, cap, ell, mz, eye, chunk, grass, flowers, foliage, tree, rocks, house, tower, lampPost, fence, path, ropeBridge, waterMat, pool, ribbon, fallMat, puff, motes, nofit, gateTile, bark, scatter, plight, windowUnit } = K;
const WILD = [0xffffff, 0xff9a86, 0x8fb4ff, 0xffd36b];
const stoneM = () => [mat(0xb9ae9c, { tex: 0.3, scale: 2, bump: 1.6 }), mat(0x9c9284, { tex: 0.3, scale: 2, bump: 1.6 })];
const isle = (o = {}) => chunk({ r: 5.5, depth: 5.2, taper: 0.93, top: 0x718f3e, top2: 0x55752c, side: 0x9a7455, side2: 0x6d4c3c, edge: 0.1, ...o });
const under = (g, r = 5.5, d = 4) => { for (let i = 0; i < 16; i++) { const a = i / 16 * 6.283; puff(g, Math.cos(a) * r * (0.7 + R() * 0.5), -d - R() * 1.2, Math.sin(a) * r * 0.7, 2 + R() * 1.4, 0xffffff, 0.75); } };
const hill = (k = 0.7, s = 5) => (x, z) => (fbm(x / s + 9, 2, z / s, 3) - 0.45) * k * 2;

export const desa = () => {
  const g = isle({ r: 6.2, depth: 5, h: hill(0.35), paint: (c, x, z) => c.lerp(col(0xc9a877), smooth(1.25, 0.75, Math.hypot(x - 0.2, z - 1.0) - 0.4)) }); const H = g.H, st = stoneM();
  house(g, -3.1, H(-3.1, -0.9), -0.9, 0.55, { w: 2.1, d: 2.3, roof: 0x2f86a0 }); house(g, 2.9, H(2.9, -1.3), -1.3, -0.5, { w: 2.2, d: 2.5, h: 1.8, rise: 1.5, roof: 0x3a6fa8 }); house(g, 0, H(0, -3.6), -3.6, 0.05, { w: 1.9, d: 1.9, h: 1.3, roof: 0x2f9a92, chimney: false });
  tower(g, -1.9, H(-1.9, -3.7) - 0.1, -3.7, 0.72, 4.0, { roof: 0x2f86a0, stone: 0xb0a494 });
  path(g, [[0.2, 5.4], [0.3, 3.6], [0.2, 2.2]], st, { w: 1.1 }); path(g, [[-0.9, 0.9], [-1.7, 0.7], [-2.3, 0.65]], st, { w: 0.7 }); path(g, [[1.2, 0.7], [1.8, 0.45]], st, { w: 0.7 }); path(g, [[0.1, -0.4], [0.05, -2.2]], st, { w: 0.7 });
  // well in the square
  const w = group(g, 0.2, H(0.2, 1), 1.0); for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283; for (let k = 0; k < 2; k++) box(0.34, 0.26, 0.2, st[(i + k) % 2], w, Math.sin(a + k * 0.26) * 0.62, 0.14 + k * 0.27, Math.cos(a + k * 0.26) * 0.62, a + k * 0.26); }
  pool(w, 0, 0.36, 0, 0.52, 0.52, waterMat({ foam: 0 }), 0); const wd = mat(0x8a5c38, { tex: 0.3, scale: 4 }); for (const s of [-1, 1]) box(0.11, 1.5, 0.11, wd, w, s * 0.66, 1.1, 0); cyl(0.06, 0.06, 1.3, wd, w, 0, 1.55, 0, 10).rotation.z = Math.PI / 2; for (const s of [-1, 1]) { const q = box(0.85, 0.07, 1.7, mat(0x2f86a0, { tex: 0.25, scale: 3 }), w, 0, 2.03, s * 0.35, Math.PI / 2); q.rotation.set(0, Math.PI / 2, s * 0.6); q.rotation.order = 'YXZ'; }
  cyl(0.012, 0.012, 0.5, wd, w, 0, 1.3, 0, 5); lathe([[0, 0], [0.11, 0], [0.14, 0.22], [0.12, 0.22]], wd, w, 0, 0.86, 0, 14);
  tree(g, -4.9, 1.0, 1.15, 0x9cc24a, 0x5f9430, 1); tree(g, 4.7, 0.9, 1.0, 0xf0b23a, 0xc97a22, 2); tree(g, 2.2, -4.4, 1.1, 0x86b43c, 0x4f8428, 3); fence(g, [[-4.4, 3.2], [-3.2, 4.2], [-1.6, 4.9]]); fence(g, [[1.8, 5.0], [3.4, 4.2], [4.5, 3.1]]);
  for (const [x, z] of [[-0.9, 3.4], [1.5, 2.9]]) lampPost(g, x, z);
  const ok = (x, z) => Math.hypot(x - 0.2, z - 1) > 1.9 && !(Math.abs(x - 0.25) < 0.75 && z > 1); grass(g, 7000, { ok }); flowers(g, 260, WILD, { ok: (x, z) => ok(x, z) && z > 1.4, q0: 0.35 }); under(g, 6, 4.6);
  return { az: 12, el: 27 };
};

export const kincirAngin = () => {
  const g = isle({ r: 4.6, h: hill(0.3) }); const H = g.H, st = stoneM(); const m = group(g, -0.3, H(-0.3, -0.8), -0.8);
  const body = lathe(Array.from({ length: 20 }, (_, i) => { const t = i / 19; return [1.55 - t * 0.68 + 0.1 * (1 - t) ** 3, t * 4.3]; }), mat(0xefe0c4, { tex: 0.14, scale: 1.6, bump: 1.2 }), m); cyl(1.72, 1.78, 0.55, st[1], m, 0, 0.15, 0, 32); for (let i = 0; i < 14; i++) { const a = i / 14 * 6.28; box(0.55 + R() * 0.2, 0.3, 0.2, st[i % 2], m, Math.sin(a) * 1.7, 0.25, Math.cos(a) * 1.7, a); }
  const wd = mat(0x6a452c, { tex: 0.3, scale: 4, bump: 1.4 }); for (const y of [2.1, 4.25]) { const r = 1.55 - y / 4.3 * 0.68; mesh(new THREE.TorusGeometry(r + 0.04, 0.07, 10, 48), wd, m, 0, y, 0).rotation.x = Math.PI / 2; }
  // balcony
  cyl(1.75, 1.6, 0.12, wd, m, 0, 2.15, 0, 32); for (let i = 0; i < 18; i++) { const a = i / 18 * 6.283; cyl(0.035, 0.035, 0.5, wd, m, Math.sin(a) * 1.66, 2.45, Math.cos(a) * 1.66, 6); } mesh(new THREE.TorusGeometry(1.66, 0.045, 8, 48), wd, m, 0, 2.7, 0).rotation.x = Math.PI / 2;
  const n = 9; for (let i = 0; i < n; i++) { const a = i / n, b = (i + 1) / n, f = t => 1.2 * Math.pow(1 - t, 0.75); cyl(f(b) + 0.01, f(a) * 1.03, 0.2, mat(i % 2 ? 0x2f86a0 : 0x276f88, { tex: 0.25, scale: 3 }), m, 0, 4.42 + i * 0.185, 0, 32); } ball(0.1, mat(0xe8b64c, { metal: 0.8, rough: 0.3 }), m, 0, 6.1, 0);
  // hub + four lattice sails
  const hub = group(m, 0, 4.72, 0); cyl(0.13, 0.13, 1.6, wd, hub, 0, 0, 1.0, 14).rotation.x = Math.PI / 2; ball(0.24, mat(0xe8b64c, { metal: 0.7, rough: 0.35 }), hub, 0, 0, 1.85, 1, 1, 0.7);
  const sail = group(hub, 0, 0, 1.72); sail.rotation.z = 0.42; const cl = mat(0xfff3dc, { side: THREE.DoubleSide, tex: 0.08, scale: 3, bump: 0.4 }), cl2 = mat(0xe0604a, { side: THREE.DoubleSide, tex: 0.08, scale: 3, bump: 0.4 });
  for (let k = 0; k < 4; k++) { const q = group(sail); q.rotation.z = k * Math.PI / 2; box(0.12, 3.5, 0.1, wd, q, 0, 1.75, 0); for (let i = 0; i < 9; i++) box(0.86, 0.045, 0.05, wd, q, 0.42, 0.75 + i * 0.33, 0.02); for (const x of [0.43, 0.84]) box(0.045, 2.75, 0.05, wd, q, x, 2.08, 0.02); const cg = new THREE.PlaneGeometry(0.76, 2.6, 8, 20); const p = cg.attributes.position; for (let i = 0; i < p.count; i++) { const u = p.getX(i) / 0.76, v = p.getY(i) / 2.6; p.setZ(i, Math.cos(u * Math.PI) * 0.14 + Math.cos(v * 9 * 3.1) * 0.015); } cg.computeVertexNormals(); mesh(cg, k % 2 ? cl2 : cl, q, 0.45, 2.08, 0.07); }
  const d = group(m, 0, 0.35, 1.56); d.rotation.x = -0.12; box(0.9, 1.35, 0.16, wd, d, 0, 0.6, 0); box(0.7, 1.2, 0.14, mat(0xc0683a, { tex: 0.3, scale: 5 }), d, 0, 0.56, 0.05); ball(0.045, mat(0xe8b64c, { metal: 0.8 }), d, 0.23, 0.55, 0.14);
  windowUnit(m, 1.08, 1.35, 0.92, 0.86, 0.4, 0.55, { arch: true }).rotation.x = -0.1; windowUnit(m, -1.05, 1.35, 0.95, -0.83, 0.4, 0.55, { arch: true }); windowUnit(m, 0, 3.35, 1.05, 0, 0.36, 0.5, { arch: true });
  // wheat field
  const ear = new THREE.CapsuleGeometry(0.03, 0.14, 4, 6); ear.translate(0, 0.62, 0); const stalk = new THREE.CylinderGeometry(0.01, 0.012, 0.6, 4); stalk.translate(0, 0.3, 0); const wg = K.mergeGeometries([ear.toNonIndexed(), stalk.toNonIndexed()]);
  const inW = (x, z) => x > 1.7 && x < 3.9 && z > 0.2 && z < 2.6 && Math.hypot(x, z) < 4.1; const inW2 = (x, z) => x < -1.9 && x > -3.9 && z > 0.8 && z < 2.8 && Math.hypot(x, z) < 4.1;
  scatter(wg, mat(0xf0bf4a, { emissive: 0x3a2500, tex: 0.15 }), 900, () => { const [x, y, z] = g.rnd(); if (!inW(x, z) && !inW2(x, z)) return null; return { p: [Math.round(x * 5.5) / 5.5 + (R() - 0.5) * 0.05, y, z], r: [(R() - 0.5) * 0.3, R() * 6, 0.12], s: 0.9 + R() * 0.35, v: 0.85 + R() * 0.3 }; }, g);
  for (let i = 0; i < 3; i++) { const b = blob([ell([0, 0.28, 0], [0.24, 0.3, 0.2], 0xd9c08c), ell([0, 0.62, 0], [0.1, 0.1, 0.09], 0xc9ae78, 0.12)], { cell: 0.05 }, g); b.position.set(1.15 + i * 0.48, H(1.2 + i * 0.4, 1.9), 1.7 + (i % 2) * 0.3); b.rotation.y = i; }
  path(g, [[-0.2, 1.4], [-0.1, 2.8], [0.3, 4.4]], st, { w: 0.9 }); const ok = (x, z) => !inW(x, z) && !inW2(x, z) && !(Math.abs(x) < 0.7 && z > 0) && Math.hypot(x + 0.3, z + 0.8) > 1.7; grass(g, 4500, { ok }); flowers(g, 140, WILD, { ok }); fence(g, [[-3.9, 0.3], [-4.0, 1.8], [-3.0, 3.1], [-1.7, 3.7]]); tree(g, -3.1, -1.7, 0.95, 0x9cc24a, 0x5f9430, 5); under(g, 4.6, 4.4);
  return { az: 24, el: 14 };
};

export const jembatanTali = () => {
  const mk = (x, y, r, s) => isle({ r, depth: 3.4 * s, x, y, seed: x * 0.7 + 3, h: hill(0.2) }); const a = mk(-5.6, 0, 2.7, 1), b = mk(5.6, 1.0, 3.0, 1.15); const st = stoneM();
  ropeBridge([-3.3, 0.12, 0.4], [3.1, 1.12, 0.4], { sag: 1.0, w: 1.15 });
  tree(a, -1.0, -0.9, 0.95, 0xf5a7bd, 0xd9718f, 4); tree(b, 0.9, -1.1, 1.1, 0x9cc24a, 0x5f9430, 6); lampPost(a, 0.6, 1.5); lampPost(b, 1.0, 1.9); rocks(b, 5, st, { r1: 0.45, q0: 0.5 });
  path(a, [[-1.9, 1.2], [-0.5, 0.7], [1.9, 0.4]], st, { w: 0.8 }); path(b, [[-1.9, 0.4], [-0.3, 0.6], [1.5, 1.4]], st, { w: 0.8 });
  for (const q of [a, b]) { const ok = (x, z) => Math.abs(z - 0.6) > 0.55 || Math.abs(x) > 2.2; grass(q, 2400, { ok }); flowers(q, 90, WILD, { ok }); }
  const wd = mat(0x8a5c38, { tex: 0.3, scale: 4 }); const sg = group(b, -1.0, b.H(-1, 1.9), 1.75, 0.2); cyl(0.05, 0.06, 0.9, wd, sg, 0, 0.42, 0, 8); box(0.85, 0.32, 0.07, wd, sg, 0.12, 0.75, 0.05).rotation.z = 0.06;
  for (let i = 0; i < 16; i++) puff(S, (R() - 0.5) * 15, -3.4 - R(), -1 + R() * 3, 1.6 + R(), 0xffffff, 0.75);
  for (let i = 0; i < 5; i++) { const s = new THREE.Shape(); s.moveTo(-1, 0.25); s.quadraticCurveTo(-0.5, 0.45, 0, 0); s.quadraticCurveTo(0.5, 0.45, 1, 0.25); s.quadraticCurveTo(0.5, 0.22, 0, -0.16); s.quadraticCurveTo(-0.5, 0.22, -1, 0.25); const e = mesh(new THREE.ShapeGeometry(s), new THREE.MeshBasicMaterial({ color: 0x2b4a66, side: THREE.DoubleSide }), S, -1.6 + i * 0.75, 3.4 + (i % 3) * 0.45, -1, { cast: false }); e.scale.setScalar(0.24); e.rotation.z = (i - 2) * 0.1; }
  return { az: 14, el: 17 };
};

export const airTerjun = () => {
  const P = [0.2, -0.9], basin = (x, z) => { const q = Math.hypot((x - P[0]) / 2.2, (z - P[1]) / 1.7); return q; }; const ch = (x, z) => z > -0.6 ? smooth(1.05, 0.6, Math.abs(x - 0.2 - Math.sin(z * 0.9) * 0.18)) : 0;
  const hill2 = (x, z) => 1.9 * smooth(1.2, 3.2, -z + Math.abs(x) * 0.35) * smooth(1.0, 1.7, basin(x, z));
  const h = (x, z) => hill2(x, z) + hill(0.2)(x, z) * (1 - ch(x, z)) - 0.75 * smooth(1.12, 0.7, basin(x, z)) * 1 - 0.38 * ch(x, z) * smooth(0.6, 1.1, basin(x, z));
  const g = isle({ r: 5.2, depth: 5.4, h, paint: (c, x, z, y, q) => { if (basin(x, z) < 1.15 || ch(x, z) > 0.25) c.lerp(col(0xb59a72), 0.8); } }); const st = stoneM(); const H = g.H;
  const wm = waterMat({ deep: 0x1c7fa6, shallow: 0x62d0d8, foam: 0.7 }); pool(g, P[0], -0.2, P[1], 2.18, 1.7, wm, 0.03);
  const cx = z => 0.2 + Math.sin(z * 0.9) * 0.18; let z1 = 3; while (Math.hypot(cx(z1), z1) < g.rad(Math.atan2(z1, cx(z1))) * 0.985) z1 += 0.02; const fx = cx(z1); ribbon(g, Array.from({ length: 9 }, (_, i) => { const t = i / 8, z = 0.45 + t * (z1 - 0.45); return [cx(z), -0.19 - t * 0.05 - (i > 7 ? 0.1 : 0), z, 0.86]; }), waterMat({ deep: 0x1c7fa6, shallow: 0x62d0d8, foam: 0.7, flow: [3, 0.7] }));
  // main fall over the lip
  const fall = (x, y0, z0, w, drop, push) => { const n = 40, pos = [], uv = [], ix = []; for (let i = 0; i <= n; i++) for (let j = 0; j <= 12; j++) { const t = i / n, u = j / 12 * 2 - 1; const z = z0 + push * Math.sqrt(t) * 1.0, y = y0 - drop * t * t * 0.55 - drop * t * 0.45; pos.push(x + u * w * (1 + t * 0.22), y, z + (1 - u * u) * 0.16); uv.push(j / 12, t); } for (let i = 0; i < n; i++) for (let j = 0; j < 12; j++) { const a = i * 13 + j; ix.push(a, a + 13, a + 1, a + 1, a + 13, a + 14); } const q = new THREE.BufferGeometry(); q.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); q.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); q.setIndex(ix); q.computeVertexNormals(); return mesh(q, fallMat(0x58bfe6, 0xf6fdff, 1, 0.7), g, 0, 0, 0, { cast: false, recv: false }); };
  fall(fx, -0.33, z1 - 0.02, 0.86, 5.2, 0.8); fall(fx, -0.35, z1 - 0.05, 0.8, 5.0, 0.55);
  // upper cascade feeding the pond
  fall(0.1, H(0.1, -3.0) + 0.06, -3.0, 0.55, H(0.1, -3.0) + 0.2, 0.75); ribbon(g, [4.25, 3.95, 3.6, 3.3, 3.0].map((z, i) => [0.1, H(0.1, -z) + 0.09, -z + 0.02, 0.36 + i * 0.047]), waterMat({ deep: 0x1c7fa6, shallow: 0x62d0d8, flow: [3, 0.7] }), 30);
  for (const s of [-1, 1]) for (let i = 0; i < 6; i++) { const z = 0.9 + i * 0.75, x = 0.25 + s * (1.08 + R() * 0.12); const e = mesh(K.rockGeo(0.24 + R() * 0.2, i + s, 0.4, 3), st[i % 2], g, x, H(x, z) + 0.06, z); e.scale.y = 0.7; } for (const [x, z, r] of [[-0.35, -4.4, 0.42], [0.3, -4.5, 0.5], [-1.05, -3.0, 0.62], [1.2, -3.0, 0.7], [-2.35, -1.3, 0.45], [2.75, -1.1, 0.5]]) mesh(K.rockGeo(r, x, 0.35, 4), st[1], g, x, H(x, z) + r * 0.15, z);
  for (let i = 0; i < 9; i++) puff(g, 0.1 + (R() - 0.5) * 1.6, -0.05 + R() * 0.25, -2.05 + R() * 0.4, 0.35 + R() * 0.2, 0xffffff, 0.5); for (let i = 0; i < 22; i++) puff(g, fx + (R() - 0.5) * 4.5, -5.5 + R() * 0.8, z1 + 0.4 + (R() - 0.5) * 1.6, 0.9 + R() * 0.9, 0xffffff, 0.75);
  tree(g, -3.2, 0.7, 1.15, 0x9cc24a, 0x5f9430, 7); tree(g, 3.75, -0.3, 1.0, 0xf5a7bd, 0xd9718f, 8); tree(g, -2.4, -3.1, 1.0, 0x86b43c, 0x4f8428, 9); tree(g, 2.6, -3.0, 0.85, 0x9cc24a, 0x5f9430, 2);
  const ok = (x, z) => basin(x, z) > 1.25 && ch(x, z) < 0.05 && !(Math.abs(x) < 0.75 && z < -2); grass(g, 6000, { ok }); flowers(g, 230, WILD, { ok }); const lil = mat(0x5fa84a, { side: THREE.DoubleSide }); for (const [x, z] of [[-0.9, -0.7], [1.3, -0.4], [1.0, -1.4]]) { mesh(new THREE.CylinderGeometry(0.24, 0.24, 0.03, 24, 1, false, 0.3, 5.7), lil, g, x, -0.17, z); ball(0.07, mat(0xffc0d8, { emissive: 0x502030 }), g, x, -0.1, z); }
  // rainbow in the spray
  const rb = new THREE.Mesh(new THREE.RingGeometry(2.0, 2.55, 80, 1, 0.25, Math.PI * 0.8), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, vertexShader: `varying vec2 p; void main(){ p=position.xy; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`, fragmentShader: `varying vec2 p; void main(){ float t=(length(p)-2.0)/0.55; vec3 c=clamp(abs(fract(vec3(0.78-t*0.78)+vec3(0.0,0.667,0.333))*6.0-3.0)-1.0,0.0,1.0); float a=atan(p.y,p.x); gl_FragColor=vec4(c*0.9+0.1, 0.42*smoothstep(0.0,0.2,t)*smoothstep(1.0,0.8,t)*smoothstep(0.25,0.8,a)*smoothstep(2.75,2.2,a)); }` })); rb.position.set(fx + 0.5, -4.7, 6.7); rb.userData.nofit = true; g.add(rb);
  return { az: 24, el: 24 };
};

export const sakuraRaksasa = () => {
  const g = isle({ r: 5, depth: 3.6, h: (x, z) => 0.7 * smooth(3.6, 0.5, Math.hypot(x, z)) + hill(0.15)(x, z) }); const c = 0x7a4a3a, H = g.H; const st = stoneM();
  const pr = [cap([0, 0.3, 0], [0.35, 2.2, 0.1], 0.95, 0.72, c, 0.5), cap([0.35, 2.2, 0.1], [-0.15, 4.2, 0], 0.72, 0.6, c, 0.4), cap([-0.15, 4.2, 0], [-1.6, 6.0, 0.4], 0.52, 0.3, c, 0.35), cap([-0.15, 4.2, 0], [1.3, 5.8, -0.2], 0.55, 0.34, c, 0.35), cap([1.3, 5.8, -0.2], [3.0, 6.7, 0.3], 0.34, 0.2, c, 0.25), cap([-1.6, 6.0, 0.4], [-3.0, 6.4, 0.2], 0.3, 0.17, c, 0.25), cap([-0.1, 4.6, 0], [0.1, 7.2, -0.6], 0.4, 0.2, c, 0.3), cap([0.3, 3.3, 0.2], [1.9, 4.3, 1.4], 0.3, 0.17, c, 0.3), cap([0.3, 2.9, 0], [-1.7, 4.2, 1.2], 0.3, 0.16, c, 0.3)];
  for (let i = 0; i < 9; i++) { const a = i / 9 * 6.283 + 0.2, l = 1.9 + (i % 3) * 0.45; const p = [Math.cos(a) * 0.6, 0.85, Math.sin(a) * 0.6], m = [Math.cos(a + 0.15) * l * 0.62, H(Math.cos(a) * l * 0.6, Math.sin(a) * l * 0.6) + 0.12, Math.sin(a + 0.15) * l * 0.62], e = [Math.cos(a) * l, H(Math.cos(a) * l, Math.sin(a) * l) - 0.12, Math.sin(a) * l]; pr.push(cap(p, m, 0.36, 0.22, c, 0.4), cap(m, e, 0.22, 0.1, c, 0.2)); }
  blob(pr, { cell: 0.085, disp: (x, y, z) => (Math.sin(Math.atan2(z, x - 0.1) * 11 + y * 1.4 + fbm(x, y, z) * 3) * 0.035 + (fbm(x * 1.5, y * 1.5, z * 1.5) - 0.47) * 0.16), tint: (k, x, y, z) => k.multiplyScalar(0.75 + fbm(x * 2, y * 0.8, z * 2) * 0.55), m: { tex: 0.3, scale: 2.4, bump: 2 } }, g);
  const L = [[-3.3, 6.9, 0.2, 1.35], [-1.8, 7.3, 0.8, 1.5], [-0.2, 8.2, -0.6, 1.75], [1.6, 7.5, -0.4, 1.6], [3.3, 7.3, 0.4, 1.4], [0.4, 7.3, 1.2, 1.3], [-2.4, 6.6, -1.0, 1.2], [2.3, 6.8, 1.2, 1.15], [2.1, 4.9, 1.7, 0.85], [-1.95, 4.75, 1.45, 0.85], [4.3, 6.5, 0.2, 0.9], [-4.3, 6.1, 0.3, 0.85], [0.9, 8.4, 0.3, 1.1]];
  for (let i = 0; i < 22; i++) { const q = L[i % 9], a = R() * 6.28; L.push([q[0] + Math.cos(a) * q[3] * 0.85, q[1] + (R() - 0.3) * 0.9, q[2] + Math.sin(a) * q[3] * 0.85, 0.4 + R() * 0.4]); } foliage(L.map(a => [a[0], a[1], a[2], a[3], 0.78]), { c: 0xffc6d8, c2: 0xe2799c, inner: 0xd06a8c, dens: 260, size: 0.24, em: 0.14 }, g);
  // swing, falling petals, lanterns, bench
  const rp = mat(0xe0c490); for (const x of [1.35, 1.95]) tube([[x, 4.35, 1.5], [x, 2.0, 1.5]], 0.018, 0.018, rp, g, 2, 6); box(0.8, 0.07, 0.3, mat(0x9a6a40, { tex: 0.3, scale: 4 }), g, 1.65, 1.98, 1.5);
  scatter(new THREE.SphereGeometry(0.05, 6, 4), mat(0xffc0d4, { emissive: 0x5a2a3a }), 420, i => { if (i < 300) { const [x, y, z] = g.rnd(0.15); return { p: [x, y + 0.03, z], r: [0, R() * 6, 0], s: [1.3, 0.25, 0.9] }; } const x = (R() - 0.5) * 10, z = (R() - 0.5) * 6; return { p: [x, 1 + R() * 6, z], r: [R() * 6, R() * 6, 0], s: [1.4, 0.25, 1] }; }, g, { nofit: true });
  for (const [x, y, z] of [[-1.7, 3.5, 1.3], [-3.0, 5.0, 0.6], [3.1, 5.2, 0.9]]) { cyl(0.01, 0.01, 0.7, rp, g, x, y + 0.55, z, 5); const l = K.lantern(0xffc063, 2.4); l.position.set(x, y, z); g.add(l); }
  path(g, [[0.2, 4.7], [0.4, 3.5], [0.2, 2.5]], st, { w: 1 }); grass(g, 5200, { ok: (x, z) => Math.hypot(x, z) > 1.2 && !(Math.abs(x - 0.3) < 0.65 && z > 2.2), c: 0x7aa640 }); flowers(g, 90, [0xffffff, 0xffb0c8], { q0: 0.5 }); under(g, 5, 3.2);
  return { az: 10, el: 12 };
};

const sheep = (p, x, y, z, ry, s, o = {}) => {
  const g = group(p, x, y, z, ry, s); const w = 0xfcfaf6, r = rng(o.seed ?? 5); const pr = [ell([0, 1.05, 0], [0.95, 0.68, 0.68], w, 0.12)];
  for (let i = 0; i < 46; i++) { const yy = 1 - 2 * (i + 0.5) / 46, a = i * 2.39996, q = Math.sqrt(1 - yy * yy); pr.push(ell([Math.cos(a) * q * 0.9, 1.08 + yy * 0.62, Math.sin(a) * q * 0.66], [0.27 + r() * 0.06, 0.26, 0.27], w, 0.05)); } for (const q of [[-0.98, 1.2, 0, 0.24], [-1.12, 1.3, 0.0, 0.17]]) pr.push(ell([q[0], q[1], q[2]], [q[3], q[3], q[3]], w, 0.05));
  blob(pr, { cell: 0.05, tint: (c, X, Y) => c.lerp(col(0xa9c4ea), smooth(0.95, 0.35, Y) * 0.6), m: { tex: 0.05, bump: 0.6, scale: 5, emissive: 0x20262e } }, g);
  const f = 0x4a3f52; blob([ell([1.12, 1.32, 0], [0.3, 0.33, 0.27], f, 0.12), ell([1.34, 1.2, 0], [0.22, 0.19, 0.19], 0x5d5066, 0.12), mz(ell([1.02, 1.42, 0.36], [0.09, 0.07, 0.2], f, 0.06, { rot: [0.35, 0, 0] })), mz(ell([1.52, 1.23, 0.07], [0.03, 0.022, 0.022], 0x2a2230, 0, { paint: true, soft: 0.015 }))], { cell: 0.03, m: { tex: 0.05, bump: 0.2 } }, g);
  for (const q of [[1.02, 1.62, 0], [0.98, 1.6, 0.16], [0.98, 1.6, -0.16], [1.14, 1.62, 0.08], [1.14, 1.62, -0.08]]) ball(0.15, mat(w, { tex: 0.03, emissive: 0x20262e }), g, ...q); for (const z of [-0.215, 0.215]) eye(g, 1.29, 1.4, z, 0.062);
  for (const s of [-1, 1]) mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(Array.from({ length: 16 }, (_, i) => { const a = -0.6 + i / 15 * 5.2, rr = 0.2 - i * 0.008; return V(0.98 - Math.cos(a) * rr + 0.02, 1.47 + Math.sin(a) * rr, s * (0.27 + i * 0.012)); })), 40, 0.052, 10), mat(0xf0c45c, { metal: 0.35, rough: 0.4, tex: 0.1 }), g);
  for (const [a, b] of [[0.5, 0.3], [0.5, -0.3], [-0.5, 0.3], [-0.5, -0.3]]) { cyl(0.085, 0.075, 0.6, mat(f), g, a, 0.3, b, 14); cyl(0.09, 0.1, 0.12, mat(0x2c2432), g, a, 0.05, b, 14); } return g;
};
export const dombaAwan = () => {
  const cl = (x, y, z, sx, seed) => { const r = rng(seed), pr = []; for (let i = 0; i < 34; i++) { const a = i / 34 * 6.283 * 2, k = 0.78 + r() * 0.3, q = 0.32 + r() * 0.36; pr.push(ell([Math.cos(a) * sx * k, -0.32 - r() * 0.3 + (i % 3 ? 0 : 0.18), Math.sin(a) * sx * k * 0.72], [q * 1.1, q * 0.95, q], 0xffffff, 0.07)); } pr.push(ell([0, -0.35, 0], [sx * 0.95, 0.42, sx * 0.7], 0xffffff, 0.3)); const e = blob(pr, { cell: 0.09, tint: (c, X, Y) => c.lerp(col(0x9fc0ee), smooth(-0.1, -0.95, Y) * 0.7), m: { tex: 0.02, bump: 0.2, emissive: 0x283038 } }); e.position.set(x, y, z); return e; };
  cl(-0.6, 0, 0.6, 2.6, 3); cl(2.9, 1.5, -1.6, 1.5, 5); cl(-4.5, 2.2, -1.8, 1.25, 8);
  sheep(S, -0.7, 0.08, 0.6, -0.5, 1.15); sheep(S, 2.9, 1.58, -1.6, -2.5, 0.85, { seed: 9 }); sheep(S, -4.5, 2.28, -1.8, -0.2, 0.6, { seed: 12 });
  for (let i = 0; i < 9; i++) puff(S, (R() - 0.5) * 10, -1.4 + R() * 4.5, -4, 1 + R(), 0xffffff, 0.45); motes(50, () => [(R() - 0.5) * 9, R() * 4, R() * 2], 0.1, 0xffffff, 0.8);
  return { az: 18, el: 12, pad: 0.86 };
};

export const pausTerbang = () => {
  const b = 0x4f86b8, bl = 0xf1ead8, dk = 0x3d6f9f; const w = group(S);
  const pr = [ell([0.6, 0, 0], [4.3, 1.9, 1.95], b, 0.5), ell([3.0, -0.15, 0], [2.4, 1.6, 1.7], b, 0.6), cap([-2.4, 0.1, 0], [-6.3, 1.1, 0], 1.25, 0.42, b, 0.9), cap([-6.3, 1.1, 0], [-7.3, 1.55, 0], 0.42, 0.3, b, 0.3), mz(ell([-7.9, 1.8, 1.15], [0.8, 0.2, 1.5], dk, 0.3, { rot: [-0.25, 0.55, 0.35] })), K.paddle([[2.3, -0.9, 1.35, 0.3], [1.8, -1.35, 2.35, 0.25], [0.95, -1.75, 3.3, 0.2], [-0.2, -2.0, 4.0, 0.12]], [0.46, 0.02, 0.15], dk).map(mz), ell([0.8, -1.05, 0], [5.0, 1.35, 1.95], bl, 0, { paint: true, soft: 0.12 })];
  blob(pr, { cell: 0.1, disp: (x, y, z) => { const m = smooth(-0.35, -0.75, y) * smooth(-2.5, 0, x) * smooth(5.6, 4.6, x); return m * 0.045 * Math.sin(Math.atan2(z, -y + 0.3) * 26); }, tint: (c, x, y, z) => { c.multiplyScalar(0.86 + fbm(x * 0.8, y * 0.8, z * 0.8) * 0.3); if (y > 0.2) for (let i = 0; i < 26; i++) { const px = -5 + (i * 2.71) % 9, a = (i * 1.7) % 2.2 - 1.1; const d = Math.hypot(x - px, z - Math.sin(a) * 1.8) ; if (d < 0.17) c.lerp(col(0xbfe0f2), 0.55); } }, m: { tex: 0.08, bump: 0.4, rough: 0.6 } }, w);
  for (const s of [-1, 1]) { tube(Array.from({ length: 12 }, (_, i) => { const t = i / 11; const x = 5.15 - t * 2.9, y = -0.28 - 0.32 * Math.sin(t * 2.4) + t * 0.18; const zz = 1.72 * Math.sqrt(Math.max(0, 1 - ((x - 3.0) / 2.42) ** 2 - ((y + 0.15) / 1.62) ** 2)); return [x, y, s * (Math.max(zz, 0.1) + 0.06 + t * 0.12)]; }), 0.035, 0.03, mat(0x2a4c70), w, 30, 6); eye(w, 2.75, 0.12, s * 1.86, 0.16); }
  // island garden on its back
  const g = chunk({ parent: w, r: 2.55, sx: 1.25, sz: 0.8, x: 0.2, y: 2.15, depth: 1.15, taper: 0.45, top: 0x86ab42, top2: 0x64902f, side: 0x9a7455, side2: 0x6d4c3c, h: hill(0.18, 3) }); const H = g.H;
  house(g, -1.1, H(-1.1, -0.1), -0.1, 0.5, { w: 2, d: 2.1, h: 1.35, roof: 0xd8604a, side: 1 }).scale.setScalar(0.62); tree(g, 1.35, -0.2, 0.95, 0xffc6d8, 0xe2799c, 4); tree(g, 0.2, -1.0, 0.7, 0x9cc24a, 0x5f9430, 6); tree(g, -2.4, 0.1, 0.55, 0x9cc24a, 0x5f9430, 3); path(g, [[-0.6, 0.9], [0.4, 0.8], [1.4, 0.95]], stoneM(), { w: 0.35, st: 0.28 }); grass(g, 2200, { h0: 0.08, h1: 0.2 }); flowers(g, 90, WILD, { h: 0.16, s: 0.8 }); fence(g, [[0.2, 1.45], [1.2, 1.35], [2.1, 0.9]]);
  const fl = mesh(new THREE.PlaneGeometry(0.4, 1.35, 6, 10), fallMat(0x58bfe6, 0xf6fdff, 0.95, 0.6), g, 2.0, -0.75, 1.62, { cast: false }); fl.rotation.set(-0.1, 0.4, Math.PI);
  w.rotation.z = 0.06; for (const [x, y, z, s] of [[-7, -2.2, 1.5, 1.8], [-4.5, -2.9, 2, 2.2], [-1, -3.3, 2.4, 2], [3, -3.0, 2.2, 2.1], [6, -2.4, 1.6, 1.8], [7.6, 1.8, -3, 1.6], [-8.6, 4, -4, 1.8], [-3, 5.4, -5, 1.8]]) for (let i = 0; i < 3; i++) puff(S, x + (R() - 0.5) * 2, y + (R() - 0.5) * 0.6, z, s * (0.6 + R() * 0.5), 0xffffff, 0.75);
  motes(70, () => [(R() - 0.5) * 16, (R() - 0.3) * 6, 2 + R() * 2], 0.12, 0xfff2c0, 0.8);
  return { az: 24, el: 12, pad: 0.93 };
};

export const gerbang = () => {
  const g = isle({ r: 5.2, depth: 3.8, h: hill(0.15) }); gateTile(g, { stone: 0xa09684, trim: 0xc2b79f, rune: 0x8fe6ff, seed: 5 }); const st = stoneM(); path(g, [[0, 2.0], [0.2, 3.4], [0, 4.9]], st, { w: 1.3, cols: 3 }); const ok = (x, z) => !(Math.abs(x) < 3.4 && z < 1.3 && z > -2.5) && !(Math.abs(x) < 0.85 && z > 1); grass(g, 5200, { ok }); flowers(g, 220, WILD, { ok }); tree(g, -4.1, -1.2, 0.8, 0x9cc24a, 0x5f9430, 4); tree(g, 4.2, -1.4, 0.7, 0xf5a7bd, 0xd9718f, 5); for (const x of [-1.5, 1.5]) lampPost(g, x, 2.7); rocks(g, 8, st, { q0: 0.6, r1: 0.4, ok }); under(g, 5, 3.4);
  return { az: 16, el: 14 };
};

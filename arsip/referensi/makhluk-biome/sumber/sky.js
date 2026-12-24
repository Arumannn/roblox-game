import * as K from './kit.js';
const { THREE, V, S, R, col, mat, glow, mesh, rng, fbm, noise3, smooth, clamp, box, cyl, ball, lathe, group, tube, blob, cap, ell, mz, eye, chunk, grass, flowers, foliage, tree, rocks, house, tower, lampPost, fence, path, ropeBridge, waterMat, pool, ribbon, fallMat, puff, motes, nofit, gateTile, bark, scatter, plight, windowUnit } = K;
const WILD = [0xffffff, 0xff9a86, 0x8fb4ff, 0xffd36b];
const stoneM = () => [mat(0xb9ae9c, { tex: 0.3, scale: 2, bump: 1.6 }), mat(0x9c9284, { tex: 0.3, scale: 2, bump: 1.6 })];
const isle = (o = {}) => chunk({ r: 5.5, depth: 5.2, taper: 0.93, top: 0x718f3e, top2: 0x55752c, side: 0x9a7455, side2: 0x6d4c3c, edge: 0.1, ...o });
const under = (g, r = 5.5, d = 4) => { for (let i = 0; i < 16; i++) { const a = i / 16 * 6.283; puff(g, Math.cos(a) * r * (0.7 + R() * 0.5), -d - R() * 1.2, Math.sin(a) * r * 0.7, 2 + R() * 1.4, 0xffffff, 0.75); } };
const hill = (k = 0.7, s = 5) => (x, z) => (fbm(x / s + 9, 2, z / s, 3) - 0.45) * k * 2;

import * as C from './creature.js'; const { eyeAt, eyes, line, featherG, wing, strip, fur, chain, cloud, smileW } = C; const DS = THREE.DoubleSide;

/* ---- burung layang ekor pita ---- */
const kiteBird = (p, x, y, z, ry, s, o = {}) => {
  const { bank = 0.3, pitch = 0.12, flap = 0.35, wave = 0 } = o; const g0 = group(p, x, y, z, ry, s), g = group(g0); g.rotation.set(bank, 0, pitch);
  const A = 0xe8583e, B = 0xfff1da, D = 0x1f7f8c, Y = 0xffc64a;
  blob([ell([0, 0, 0], [0.88, 0.36, 0.36], A, 0.2), cap([-0.5, 0.02, 0], [-1.15, 0.1, 0], 0.24, 0.09, A, 0.2), ell([0.1, -0.34, 0], [1.0, 0.27, 0.36], B, 0, { paint: true, soft: 0.05 })], { cell: 0.035, m: { tex: 0.05, bump: 0.25, scale: 6, emissive: 0x180604 } }, g);
  blob([ell([0.86, 0.2, 0], [0.37, 0.35, 0.35], A, 0.1), cap([0.5, 0.05, 0], [0.8, 0.16, 0], 0.28, 0.27, A, 0.1), ell([1.0, 0.02, 0], [0.3, 0.17, 0.36], B, 0, { paint: true, soft: 0.04 }), ell([1.02, 0.24, 0], [0.2, 0.09, 0.4], D, 0, { paint: true, soft: 0.03 })], { cell: 0.03, m: { tex: 0.05, bump: 0.25, scale: 6, emissive: 0x180604 } }, g);
  const bk = mat(Y, { rough: 0.4, tex: 0.04, bump: 0.1 }); const b1 = mesh(new THREE.ConeGeometry(0.115, 0.34, 20), bk, g, 1.33, 0.17, 0); b1.rotation.z = -Math.PI / 2 - 0.12; b1.scale.z = 0.85;
  eyes(g, [1.04, 0.27, 0.27], [0.55, 0.12, 1], 0.085);
  for (let i = 0; i < 3; i++) { const f = mesh(featherG(0.28, -0.25, 0.08), mat([Y, D, Y][i], { tex: 0.05, bump: 0.2 }), g, 0.74 - i * 0.1, 0.5 - i * 0.02, 0); f.scale.setScalar(0.42 - i * 0.05); f.rotation.set(0.0, -Math.PI / 2, 0); f.rotation.order = 'YXZ'; f.rotation.x = -0.75 + i * 0.25; }
  for (const q of [1, -1]) wing(g, q, { at: [0.12, 0.14, 0.24], span: 2.3, chord: 1.15, n: 15, cols: [B, A, D], tip: D, up: flap, w: 0.27, arm: 0.075, tipL: 0.75, em: 0.09 });
  // tail: short fan and two long ribbons
  for (let i = -2; i <= 2; i++) { const f = mesh(featherG(0.34, 0.05), mat(i % 2 ? A : D, { tex: 0.05, bump: 0.2 }), g, -1.02, 0.1 + Math.abs(i) * 0.012, i * 0.045); f.scale.setScalar(0.62 - Math.abs(i) * 0.05); f.rotation.y = -Math.PI / 2 - i * 0.24; }
  for (const q of [1, -1]) { const L = Array.from({ length: 12 }, (_, i) => { const t = i / 11; return [-1.12 - t * 3.5, 0.12 + Math.sin(t * 7.5 + wave + q * 0.5) * 0.42 * t + t * 0.25, q * (0.05 + t * 0.62) + Math.sin(t * 6 + wave) * 0.2 * t]; }); const c1 = col(Y), c2 = col(0xff9a3c), c3 = col(D);
    strip(g, L, t => 0.055 + 0.035 * t + 0.15 * smooth(0.8, 0.92, t) * Math.sqrt(Math.max(0, 1 - ((t - 0.91) / 0.09) ** 2 * (t > 0.91 ? 1 : 0))), mat(0xffffff, { vc: true, side: DS, tex: 0.05, bump: 0.2, emissive: 0x33200a }), { up: t => V(0, 1, q * (0.35 + Math.sin(t * 6) * 0.35)), color: t => c1.clone().lerp(c2, smooth(0.2, 0.75, t)).lerp(c3, smooth(0.8, 0.84, t)) }); }
  return g0;
};
export const burungLayang = () => {
  kiteBird(S, 0.3, 0, 0, -0.62, 1, { bank: 0.62, pitch: 0.16, flap: 0.22 });
  nofit(kiteBird(S, 2.25, -2.55, -1.2, -0.75, 0.4, { bank: 0.2, pitch: 0.1, flap: 0.7, wave: 2 })); nofit(kiteBird(S, -2.6, 1.3, -6, -0.5, 0.36, { bank: 0.5, pitch: 0.2, flap: 0.05, wave: 4 }));
  for (let i = 0; i < 12; i++) puff(S, (R() - 0.5) * 10, -2.6 - R() * 1.6, -2 - R() * 2, 1.4 + R(), 0xffffff, 0.7); motes(30, () => [(R() - 0.5) * 7, (R() - 0.5) * 5, R()], 0.1, 0xffffff, 0.7);
  return { az: 6, el: 20, pad: 0.88 };
};

/* ---- kelinci bersayap ---- */
const bunny = (p, x, y, z, ry, s, o = {}) => {
  const g = group(p, x, y, z, ry, s); const w = 0xfff6ea, br = 0xc98a62, pk = 0xf2a3a0; const M = { tex: 0.03, bump: 0.2, scale: 6, emissive: 0x1e1a18 }; const hop = o.hop;
  if (hop) g.rotation.set(0, ry, 0.28, 'YXZ');
  const F = hop ? [[0.45, 0.62, 0.17], [0.95, 0.42, 0.18]] : [[0.4, 0.72, 0.17], [0.5, 0.14, 0.17]];
  blob([ell([-0.32, 0.6, 0], [0.62, 0.55, 0.5], w, 0.2), ell([0.12, 0.88, 0], [0.42, 0.52, 0.38], w, 0.25), ell([0.4, 0.85, 0], [0.2, 0.36, 0.26], 0xffffff, 0.12)], { cell: 0.035, m: M }, g);
  for (const q of [1, -1]) { blob([cap(F[0], F[1], 0.15, 0.105, w, 0.1), ell([F[1][0] + 0.08, F[1][1] - 0.05, F[1][2]], [0.17, 0.09, 0.11], w, 0.06)], { cell: 0.028, m: M }, g).scale.z = q;
    blob(hop ? [ell([-0.45, 0.42, 0.4], [0.4, 0.3, 0.2], w, 0.1), cap([-0.7, 0.3, 0.42], [-1.25, 0.06, 0.42], 0.13, 0.1, w, 0.1)] : [ell([-0.26, 0.42, 0.4], [0.42, 0.38, 0.2], w, 0.1), ell([0.06, 0.095, 0.44], [0.4, 0.1, 0.14], w, 0.08)], { cell: 0.03, m: M }, g).scale.z = q; }
  blob([ell([-1.0, 0.62, 0], [0.2, 0.2, 0.2], 0xffffff, 0.08), ell([-1.1, 0.7, 0.06], [0.14, 0.14, 0.13], 0xffffff, 0.06), ell([-1.08, 0.56, -0.07], [0.14, 0.13, 0.13], 0xffffff, 0.06)], { cell: 0.03, m: M }, g);
  const h = group(g, 0.36, 1.58, 0, o.turn ?? 0); h.rotation.z = hop ? -0.2 : 0;
  const hm = blob([ell([0, 0, 0], [0.44, 0.4, 0.4], w, 0.12), ell([0.3, -0.12, 0], [0.22, 0.18, 0.2], 0xffffff, 0.12), mz(ell([0.12, -0.13, 0.26], [0.2, 0.18, 0.16], w, 0.1)), ell([0.05, 0.42, 0], [0.22, 0.16, 0.16], br, 0, { paint: true, soft: 0.08 })], { cell: 0.03, m: M }, h);
  ball(0.05, mat(pk, { rough: 0.35, tex: 0 }), h, 0.515, -0.04, 0, 0.8, 0.75, 1.25); smileW(h, hm, -0.075, -0.13, 0.075, 0.011, 0x8a5a50);
  eyes(h, [0.29, 0.07, 0.275], [0.62, 0.08, 1], 0.09);
  for (const q of [1, -1]) { const e = group(h, -0.06, 0.32, q * 0.17); e.rotation.set(q * (o.ear?.[q > 0 ? 0 : 1] ?? 0.2), 0, o.earZ ?? 0.22); blob([ell([0, 0.46, 0], [0.115, 0.56, 0.19], w, 0.05), ell([0.12, 0.46, 0], [0.09, 0.42, 0.115], pk, 0, { paint: true, soft: 0.05 }), ell([0, 1.04, 0], [0.2, 0.2, 0.25], br, 0, { paint: true, soft: 0.08 })], { cell: 0.028, m: M }, e); }
  for (const q of [1, -1]) wing(g, q, { at: [-0.12, 1.05, 0.33], span: 1.45, chord: 0.72, n: 10, cols: [0xffffff, 0xcfe6fb, 0x9cc8f0], tip: 0x8fc0f0, up: o.up ?? 0.7, sweep: o.sweep ?? 0.2, twist: o.twist ?? 0.55, w: 0.36, arm: 0.08, tipL: 0.8, em: 0.1 });
  return g;
};
export const kelinciBersayap = () => {
  const g = isle({ r: 2.5, depth: 1.5, taper: 0.7, h: hill(0.3), seed: 4 }); const H = g.H; bunny(g, -0.35, H(-0.35, 0.35) - 0.02, 0.35, -0.95, 1.15, { turn: 0.15, ear: [0.35, 0.12] }); bunny(g, 2.55, H(1.65, -0.7) + 0.95, -0.6, -0.4, 0.62, { hop: true, up: 0.45, earZ: 0.7 });
  const ok = (x, z) => Math.hypot((x + 0.3) / 1.2, (z - 0.4) / 0.95) > 1; grass(g, 2600, { h0: 0.1, h1: 0.24, ok }); flowers(g, 70, WILD, { h: 0.2, ok: (x, z) => ok(x, z) && Math.hypot(x, z) > 1.4 }); rocks(g, 4, stoneM(), { q0: 0.7, r0: 0.12, r1: 0.26 });
  for (let i = 0; i < 7; i++) puff(S, (R() - 0.5) * 7, -2.4 - R(), -1.5 - R(), 1.3 + R() * 0.7, 0xffffff, 0.7); return { az: 6, el: 11 };
};

/* ---- naga awan kecil ---- */
export const nagaAwan = () => {
  const c = 0x8f7be0, be = 0xffeccd, wh = 0xffffff, hn = 0xf2bd55; const g = group(S, 0, 0, 0, -0.42); const M = { tex: 0.05, bump: 0.25, scale: 5, emissive: 0x120e26 };
  const P = [[-3.1, 1.5, 0.3], [-2.55, 0.75, 0.45], [-1.6, 0.35, 0.3], [-0.6, 0.85, -0.05], [0.35, 0.75, 0], [1.0, 1.05, 0.05], [1.45, 1.75, 0]]; const rad = t => 0.1 + 0.42 * Math.pow(Math.sin(Math.PI * clamp(0.06 + t * 0.78, 0, 1)), 0.8); const cv = new THREE.CatmullRomCurve3(P.map(p => V(...p)));
  blob(chain(P, rad, c, 0.1, 40), { cell: 0.04, tint: (k, X, Y, Z, nx, ny, nz) => { const f = smooth(-0.3, -0.55, ny + (X > 1.1 ? -nx * 0.75 : 0)); k.lerp(col(be), f); }, m: M }, g);
  // cloud mane along the back, cloud tail
  const puffs = []; for (let i = 0; i < 15; i++) { const t = 0.1 + i / 14 * 0.86, q = cv.getPoint(t), T = cv.getTangent(t), n = V(-T.y, T.x, 0).normalize(); const r = 0.15 + 0.13 * Math.sin(t * 3) + (t > 0.8 ? 0.1 : 0); const d = rad(t) + r * 0.32; puffs.push(ell([q.x + n.x * d, q.y + n.y * d, q.z + (i % 2 ? 0.06 : -0.06)], [r * 1.15, r, r * 0.95], wh, 0.06)); }
  const cm = { tex: 0.02, bump: 0.15, emissive: 0x282838 }; const tint = (k, X, Y, Z, nx, ny) => k.lerp(col(0xb9b4ee), smooth(0.1, -0.9, ny) * 0.6); blob(puffs, { cell: 0.035, tint, m: cm }, g);
  blob([[-3.2, 1.7, 0.3, 0.34], [-3.5, 1.95, 0.35, 0.28], [-3.05, 2.05, 0.25, 0.26], [-3.42, 1.55, 0.3, 0.22], [-3.35, 2.25, 0.3, 0.19]].map(a => ell(a.slice(0, 3), [a[3], a[3] * 0.92, a[3]], wh, 0.06)), { cell: 0.035, tint, m: cm }, g);
  // head
  const h = group(g, 1.75, 2.25, 0, 0.0); h.scale.setScalar(1.18);
  blob([ell([0, 0, 0], [0.52, 0.45, 0.47], c, 0.15), ell([0.5, -0.14, 0], [0.34, 0.24, 0.33], c, 0.2), mz(ell([0.7, -0.03, 0.15], [0.12, 0.09, 0.1], c, 0.08)), ell([0.45, -0.38, 0], [0.6, 0.18, 0.4], be, 0, { paint: true, soft: 0.05 }), mz(ell([0.8, 0.0, 0.16], [0.04, 0.03, 0.03], 0x3a2c66, 0, { paint: true, soft: 0.015 })), mz(ell([0.3, -0.06, 0.42], [0.1, 0.07, 0.1], 0xf59ab8, 0, { paint: true, soft: 0.05 }))], { cell: 0.032, m: M }, h);
  for (const q of [1, -1]) line(h, [[0.83, -0.2, q * 0.03], [0.74, -0.235, q * 0.2], [0.52, -0.22, q * 0.33], [0.4, -0.15, q * 0.375]], 0.016, 0x3a2c66);
  eyes(h, [0.27, 0.14, 0.34], [0.75, 0.08, 1], 0.125);
  for (const q of [1, -1]) { blob([cap([-0.08, 0.34, q * 0.2], [-0.28, 0.72, q * 0.32], 0.1, 0.07, hn, 0.05), cap([-0.28, 0.72, q * 0.32], [-0.3, 0.98, q * 0.27], 0.07, 0.035, hn, 0.05), cap([-0.2, 0.6, q * 0.28], [-0.5, 0.78, q * 0.42], 0.06, 0.03, hn, 0.05)], { cell: 0.025, m: { tex: 0.08, rough: 0.5, emissive: 0x2a1a04 } }, h);
    blob([ell([-0.32, -0.02, q * 0.46], [0.24, 0.22, 0.17], wh, 0.06), ell([-0.42, 0.2, q * 0.42], [0.2, 0.18, 0.16], wh, 0.06), ell([-0.36, -0.25, q * 0.4], [0.2, 0.18, 0.16], wh, 0.06), ell([-0.56, 0.02, q * 0.4], [0.2, 0.2, 0.18], wh, 0.06)], { cell: 0.03, tint, m: cm }, h);
    tube([[0.78, -0.08, q * 0.22], [1.0, 0.0, q * 0.42], [1.05, 0.28, q * 0.62], [0.9, 0.5, q * 0.78]], 0.028, 0.012, mat(hn, { emissive: 0x3a2606 }), h, 24, 7); }
  blob([ell([-0.05, 0.46, 0], [0.2, 0.16, 0.18], wh, 0.06), ell([-0.26, 0.42, 0], [0.22, 0.2, 0.2], wh, 0.06), ell([0.1, 0.42, 0], [0.13, 0.11, 0.13], wh, 0.06)], { cell: 0.028, tint, m: cm }, h);
  // legs
  const leg = (x, y, z, q, a) => { const l = group(g, x, y, z); l.rotation.z = a; blob([cap([0, 0, 0], [0.12, -0.42, q * 0.1], 0.19, 0.12, c, 0.08), cap([0.12, -0.42, q * 0.1], [0.3, -0.52, q * 0.1], 0.12, 0.12, c, 0.06), ...[-1, 0, 1].map(k => cap([0.32, -0.52, q * 0.1 + k * 0.08], [0.46, -0.56, q * 0.1 + k * 0.12], 0.06, 0.045, be, 0.03))], { cell: 0.026, m: M }, l); };
  leg(0.75, 0.7, 0.34, 1, 0.25); leg(0.75, 0.75, -0.34, -1, 0.5); leg(-1.35, 0.25, 0.62, 1, -0.45); leg(-1.35, 0.3, -0.05, -1, -0.2);
  cloud(S, -0.2, -0.75, 0.55, 1.7, 3); nofit(cloud(S, 3.2, 0.2, -2.6, 1.0, 5)); nofit(cloud(S, -3.7, -0.7, -2.4, 1.2, 8)); for (let i = 0; i < 8; i++) puff(S, (R() - 0.5) * 9, -1.6 + R() * 4.5, -4, 1 + R(), 0xffffff, 0.45); motes(40, () => [(R() - 0.5) * 7, R() * 4 - 0.5, R() * 2], 0.1, 0xffffff, 0.8);
  return { az: 4, el: 9, pad: 0.88 };
};

/* ---- dandelion raksasa ---- */
const seedG = (() => { const gs = []; const c = (r0, r1, L, a, b, y) => { const q = new THREE.CylinderGeometry(r1, r0, L, 5, 1); q.translate(0, L / 2, 0); q.rotateX(a); q.rotateY(b); q.translate(0, y, 0); return q; }; gs.push(c(0.013, 0.011, 1, 0, 0, 0)); for (let i = 0; i < 18; i++) { const a = 0.95 + (i % 3) * 0.2; gs.push(c(0.011, 0.005, 0.46, a, i / 18 * 6.283, 1)); } return K.mergeGeometries(gs); })();
const fluff = () => mat(0xffffff, { tex: 0.02, bump: 0, emissive: 0x6a7480, rough: 0.6 });
export const dandelionRaksasa = () => {
  const g = isle({ r: 2.9, depth: 1.6, taper: 0.7, h: hill(0.35), seed: 9 }); const H = g.H; const st = mat(0x86b04a, { tex: 0.1, scale: 3, bump: 0.6, emissive: 0x141e06 }); const X = -0.9, Z = -0.1, y0 = H(X, Z); const top = V(X + 0.25, y0 + 4.5, Z);
  tube([[X, y0 - 0.1, Z], [X - 0.18, y0 + 1.4, Z], [X + 0.02, y0 + 3, Z], top.toArray()], t => 0.17 - t * 0.05 + Math.max(0, 0.08 - t), 0, st, g, 60, 16);
  // leaves with toothed edge
  for (let i = 0; i < 9; i++) { const a = i / 9 * 6.283 + 0.3, L = 1.5 + (i % 3) * 0.25; const e = strip(g, [[X, y0 + 0.06, Z], [X + Math.cos(a) * L * 0.35, y0 + 0.5 + (i % 2) * 0.12, Z + Math.sin(a) * L * 0.35], [X + Math.cos(a) * L * 0.75, y0 + 0.55, Z + Math.sin(a) * L * 0.75], [X + Math.cos(a) * L, y0 + 0.28, Z + Math.sin(a) * L]], t => 0.03 + 0.3 * Math.sin(Math.PI * Math.pow(t, 0.8)) * (0.6 + 0.4 * ((t * 6) % 1)), mat(i % 2 ? 0x5f9236 : 0x76a83e, { side: DS, tex: 0.15, scale: 3, bump: 0.6, emissive: 0x101c06 })); }
  const core = V(top.x, top.y + 0.1, top.z), hr = 0.42; mesh(K.rockGeo(hr, 3, 0.05, 4), mat(0xf2e6b8, { tex: 0.2, scale: 6, bump: 1.5 }), g, core.x, core.y, core.z);
  for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283; const e = mesh(featherG(0.3, 0.35, 0.05), st, g, core.x, core.y - 0.34, core.z); e.scale.setScalar(0.62); e.rotation.set(0.55, a, 0, 'YXZ'); }
  const N = 260, up = V(0, 1, 0), dirs = []; for (let i = 0; i < N; i++) { const yy = 1 - 2 * (i + 0.5) / N, a = i * 2.39996, q = Math.sqrt(1 - yy * yy); const d = V(Math.cos(a) * q, yy, Math.sin(a) * q); if (d.y < -0.86) continue; if (d.dot(V(0.86, 0.42, 0.3).normalize()) > 0.86) continue; dirs.push(d); }
  const place = d => ({ p: core.clone().addScaledVector(d, hr * 0.97).toArray(), q: new THREE.Quaternion().setFromUnitVectors(up, d).multiply(new THREE.Quaternion().setFromAxisAngle(up, R() * 6)), s: 1.05 }); scatter(seedG, fluff(), dirs.length, i => place(dirs[i]), g); const ag = new THREE.SphereGeometry(0.045, 8, 8); ag.scale(1, 2.6, 1); ag.translate(0, 0.08, 0); scatter(ag, mat(0xd0a878, { emissive: 0x3a2a18 }), dirs.length, i => ({ ...place(dirs[i]), s: 1 }), g);
  // floating seeds; the big one carries a rider
  const fly = (x, y, z, s, rz, rider) => { const q = group(S, x, y, z, R() * 6, s); q.rotation.set(0, rider ? 0.35 : R() * 6, rz, 'YXZ'); const m = fluff(); const sg = mesh(seedG, m, q); sg.scale.set(1.5, 1.35, 1.5); const sg2 = mesh(seedG, m, q, 0, 0.02, 0); sg2.scale.set(1.35, 1.36, 1.35); sg2.rotation.y = 0.17; const a = mesh(new THREE.SphereGeometry(0.1, 20, 16), mat(0x9a6438, { tex: 0.25, scale: 5, bump: 1 }), q, 0, 0, 0); a.scale.set(rider ? 3.0 : 1, rider ? 0.9 : 2, rider ? 2.2 : 1); return q; };
  const f = fly(2.15, 2.5, 0.6, 2.2, -0.08, true); const he = K.hero({ suit: 0x3a6ea5, cape: 0xd8483a, hat: 0xe8b64c }); he.scale.setScalar(0.27); he.position.set(-0.17, 0.075, 0.03); f.add(he);
  fly(0.7, 6.1, -0.6, 0.8, 0.35); fly(3.9, 5.2, -1.2, 0.8, -0.3);
  const ok = (x, z) => Math.hypot(x - X, z - Z) > 0.5; grass(g, 2800, { h0: 0.1, h1: 0.24, ok }); flowers(g, 70, WILD, { h: 0.2, ok: (x, z) => Math.hypot(x - X, z - Z) > 1.7 }); rocks(g, 4, stoneM(), { q0: 0.75, r0: 0.12, r1: 0.28 });
  for (let i = 0; i < 7; i++) puff(S, (R() - 0.5) * 8, -2.6 - R(), -1.5 - R(), 1.4 + R() * 0.7, 0xffffff, 0.7); return { az: 8, el: 8 };
};

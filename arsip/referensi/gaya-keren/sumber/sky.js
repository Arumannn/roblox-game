import * as K from './cool.js';
const { THREE, S, V, R, col, mat, kmat, metal, glow, mesh, group, rng, fbm, smooth, puff, scatter, tube, foliage, cloth, clothM } = K;
export const biome = () => {
  K.begin({ sky: 'dawn', a: 0x143a78, b: 0x6b90b8, c: 0xf0a468, sun: [-0.16, 0.20, -1], sunC: 0xffc27a, sunK: 0.95, ex: 0.95, env: 0.75, ground: 0x6b5a58, hemi: [0xa9c4ee, 0x8a6a58, 0.7] });
  const rock = kmat(0x5a5560, { tex: 0.35, scale: 0.9, bump: 2.6, rough: 0.92, strata: 0.7, ss: 0.8, top: 0x5f7f33, tk: [0.78, 0.98] }), far = kmat(0x625c6c, { tex: 0.35, scale: 0.6, bump: 2, strata: 0.7, ss: 0.5, top: 0x7c9444, tk: [0.62, 0.86] });
  const st = kmat(0xe6dccf, { tex: 0.16, scale: 1.3, bump: 0.9, rough: 0.65, strata: 0.15 }), roof = kmat(0x24557a, { tex: 0.2, scale: 2, bump: 0.8, rough: 0.35, metal: 0.45 }), gold = metal(0xe0a83e, { rough: 0.28 });
  // foreground ledge
  const lg = group(S, 0, 0, 0); const l1 = K.crag(lg, -6.2, 0.1, 5.2, 6.0, 14, 11, rock, { n: 60, sx: 1.25, sz: 0.72, top: 0.05 }); const l2 = K.crag(lg, -2.9, 0.0, 3.4, 2.5, 9, 12, rock, { n: 26, sx: 1.25, sz: 0.7, top: 0.04 });
  K.blades([l1, l2], 5200, [-9, 0.6, 0.5, 8], { h0: 0.08, h1: 0.34, c: 0x7f9a35, c2: 0xe0c070, clump: 0.38 });
  { const r = rng(8), gs = []; for (const [x, z, s] of [[-0.75, 3.5, 0.3], [-1.1, 4.3, 0.42], [-4.6, 2.3, 0.6], [-5.3, 2.6, 0.4], [-1.45, 2.6, 0.25], [-4.4, 5.9, 0.34]]) { const q = K.onTop([l1, l2], x, z, 30, 0.2); if (q) gs.push(K.moved(K.shardGeo([[s * 1.3, s * 0.35], [s * 0.9, s * 0.8], [0, s], [-0.4, s]], 6, r, { tilt: 0.35 }), q.x, q.y, q.z)); } mesh(K.mergeGeometries(gs), rock, S); }
  // hero
  K.wanderer(S, -2.75, 0.16, 3.6, 0.1, { wind: 0.7 });
  // main island
  const M = group(S, 7, 1.5, -62); K.crag(M, 0, 0, 0, 19, 44, 3, far, { n: 260, top: 0.09, sx: 1.15, sz: 0.8, h: (x, z) => 3.5 * Math.exp(-(x * x + z * z) / 90) });
  const gate = K.bladeGate(M, 21, 2.6, { stone: kmat(0x5b5f70, { tex: 0.3, scale: 0.8, bump: 2 }), trim: gold, rune: 0xffe2a0, k: 4, gap: [0.11, 0.19] }); gate.position.set(0, 21.5, -6); gate.rotation.z = 0.1;
  const T = (x, z, h, r, o = {}) => K.needle(M, x, 0.8 + 3.2 * Math.exp(-(x * x + z * z) / 90), z, h, r, { stone: st, roof, trim: gold, k: 2.6, ...o });
  T(0, 0, 24, 2.7, { tiers: 5, fins: 8 }); T(-5.4, 1.2, 14.5, 1.7); T(5.6, 0.8, 16.5, 1.8); T(-9.6, 2.6, 9.5, 1.3); T(10.2, 2.4, 10.5, 1.35); T(-3.2, 6, 8, 1.1); T(3.4, 6.2, 9, 1.15); T(-13.6, 3.2, 6, 0.95); T(14.6, 3, 6.5, 0.95); T(7.4, 6.4, 5.6, 0.85); T(-7.4, 6.6, 5.2, 0.8);
  // causeway of floating slabs from the ledge to the island
  { const r = rng(4), a = V(0.9, -0.5, -1.2), c = V(1.5, 0.3, -24), b = V(7, 4.2, -47); const cv = new THREE.QuadraticBezierCurve3(a, c, b); const gs = []; for (let i = 0; i < 30; i++) { const t = Math.pow(i / 29, 1.15), p = cv.getPoint(t); const w = 1.15 + t * 1.6; gs.push(K.moved(K.shardGeo([[0.08, w * 0.95], [-0.08, w], [-0.5, w * 0.72], [-1.1 - r() * 1.4, w * 0.12]], 6, r, { tilt: 0.03, jit: 0.12 }), p.x + (r() - 0.5) * 0.3, p.y + (r() - 0.5) * 0.25, p.z)); } mesh(K.mergeGeometries(gs), kmat(0xa89c94, { tex: 0.3, scale: 1.2, bump: 1.6, top: 0xcabfb0, tk: [0.6, 0.9] }), S); }
  // side islands
  const isl = [[-34, 3, -70, 8, 24, 21, 1], [-23, -3, -44, 4.2, 14, 22, 0], [36, 6, -84, 8.5, 26, 23, 1], [27, -2.5, -40, 4.4, 15, 24, 2], [-52, 12, -120, 11, 34, 25, 1], [62, 14, -130, 13, 40, 26, 1], [-14, 13, -105, 5, 18, 27, 0], [-19, 9.5, -52, 1.6, 6, 28, 0]];
  for (const [x, y, z, r, l, s, k] of isl) { K.crag(S, x, y, z, r, l, s, far, { n: Math.round(40 + r * 8), sz: 0.8 }); if (k === 1) { K.needle(S, x, y - 0.2, z, r * 1.25, r * 0.17, { stone: st, roof, trim: gold, k: 2.4 }); K.needle(S, x + r * 0.42, y - 0.2, z + r * 0.12, r * 0.75, r * 0.12, { stone: st, roof, trim: gold, k: 2.4, tiers: 3 }); K.needle(S, x - r * 0.45, y - 0.2, z + r * 0.05, r * 0.62, r * 0.11, { stone: st, roof, trim: gold, k: 2.4, tiers: 3 }); } }
  // wind-swept red tree on the ledge side island
  const tree = (x, y, z, s, sd) => { const t = group(S, x, y, z, 0, s), r = rng(sd); const bk = mat(0x3d2c2b, { tex: 0.35, scale: 3, bump: 2 }); const tr = [[0, -0.3, 0], [0.25, 1.0, 0.1], [-0.1, 2.0, 0], [0.55, 3.0, 0.1], [1.3, 3.7, 0]]; tube(tr, q => 0.34 * (1 - q * 0.75) + Math.max(0, 0.1 - q) * 2.4, 0, bk, t, 40, 10); const L = [[1.6, 4.1, 0, 1.0], [2.9, 3.85, 0.3, 0.95], [4.1, 3.5, 0.1, 0.7], [0.3, 4.3, -0.5, 0.75], [-1.2, 3.2, 0.2, 0.8], [2.1, 3.0, 0.9, 0.7], [-0.2, 3.2, -0.9, 0.55], [3.2, 4.5, -0.5, 0.65]]; for (const [a, b, c] of L) tube([[0.15, 2.2, 0], [(a + 0.2) * 0.5, (b + 2.1) * 0.5, c * 0.6], [a, b - 0.15, c]], 0.12, 0.03, bk, t, 20, 7); foliage(L.map(q => [...q, 0.42]), { c: 0xe0523a, c2: 0x8f1c2c, dens: 170, size: 0.24, em: 0.16 }, t); };
  tree(26.4, -2.4, -39.5, 1.15, 3); tree(-7.35, 0.1, 2.5, 0.84, 8); tree(7 - 17.2, 2.1, -58, 1.1, 5); tree(7 + 18.2, 2.1, -58.5, 1.0, 6);
  // long waterfalls
  const fall = (x, y, z, w, h) => { const e = mesh(new THREE.PlaneGeometry(w, h, 1, 1), K.fallMat(0xa8cfe6, 0xffffff, 0.62, 0.2), S, x, y - h / 2, z, { cast: false }); const p = e.geometry.attributes.uv; for (let i = 0; i < 4; i++) p.setY(i, 1 - p.getY(i)); };
  fall(-1.9, 1.6, -46.4, 0.8, 22); fall(-0.6, 1.5, -46.0, 0.4, 20); fall(17.5, 1.5, -46.9, 0.7, 22); fall(-35, 2.9, -63.3, 0.8, 18); fall(35.5, 5.9, -76.6, 0.9, 20); 
  // birds
  { const bm = new THREE.MeshBasicMaterial({ color: 0x1a2030, side: THREE.DoubleSide }), r = rng(9); for (let i = 0; i < 17; i++) { const s = 0.35 + r() * 0.35, a = r() * 0.6; const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([0, 0, 0.3, 0, 0, -0.3, -1.2, 0.55 - a, -0.1, -1.2, 0.55 - a, -0.1, 0, 0, -0.3, -2.4, 0.2 - a, -0.5, 0, 0, 0.3, 1.2, 0.55 - a, -0.1, 0, 0, -0.3, 1.2, 0.55 - a, -0.1, 2.4, 0.2 - a, -0.5, 0, 0, -0.3], 3)); const e = mesh(g, bm, S, -17 + i * 0.95 + r() * 1.5, 19 + Math.sin(i * 0.8) * 1.6 + r() * 2 + i * 0.25, -48 - r() * 10); e.scale.setScalar(s); e.rotation.set(0.5, -0.5 + r() * 0.5, r() * 0.4 - 0.2); } }
  // petals on the wind
  { const pg = new THREE.PlaneGeometry(0.075, 0.045); scatter(pg, mat(0xffffff, { side: THREE.DoubleSide, tex: 0, bump: 0, emissive: 0x3a0c08 }), 260, () => { const t = R(); return { p: [-9 + t * 17, 1.2 + Math.sin(t * 5) * 0.9 + R() * 2.6, 6 - t * 9 + (R() - 0.5) * 3], r: [R() * 6, R() * 6, R() * 6], s: 0.6 + R() * 0.9, c: R() < 0.7 ? 0xe0523a : 0xffa070 }; }, S, { cast: false }); }
  K.sunLight(0xffc88c, 5.2, [-0.42, 0.34, -0.72], [4, 8, -45], 62); K.sunLight(0xcfdcff, 1.15, [0.5, 0.75, 0.9], [4, 8, -45], 62, { shadow: false }); K.sunLight(0xffb070, 1.1, [-1, 0.25, 0.35], [4, 8, -45], 62, { shadow: false });
  const cam = K.camera([0.4, 2.15, 11.2], [2.2, 7.6, -40], 46);
  K.shootCool(cam, { fog: [0.0056, -4, 0.0, 0.1], clouds: { y0: -26, y1: -5.5, f: 0.085, k: 1.3, cov: 0.2, far: 420, amb: 0x8b93bd, lit: 0xffd2a0, lk: 1.35, near: 6 }, ao: 0.8, rays: { k: 0.3, th: 1.0, c: 0xffb878 }, bloom: [0.3, 0.65, 1.0], sat: 1.12, con: 1.1, vig: 0.4, shTint: [-0.01, 0.0, 0.02] });
};

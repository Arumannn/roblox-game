import { THREE, mergeGeometries, shared, rng, noise3, fbm, clamp, smooth, mat, glow, mesh, rockGeo, glassMat, runeGate, ringSegment, hero, lantern, makeRenderer, render, GLSL_NOISE, W, H } from './lib.js';
export { THREE, mergeGeometries, shared, rng, noise3, fbm, clamp, smooth, mat, glow, mesh, rockGeo, glassMat, runeGate, ringSegment, hero, lantern, GLSL_NOISE };
export const V = (x, y, z) => new THREE.Vector3(x, y, z);
export const S = new THREE.Scene();
export const R = rng(77);
export const col = c => new THREE.Color(c);
const DS = THREE.DoubleSide;

/* ================= stage ================= */
export const THEME = {
  sky:    { top: 0x3f8fd6, mid: 0x9fd0ee, bot: 0xeaf4f6, sun: 0xffe9c4, si: 3.3, sp: [-7, 11, 8], hs: 0xbfe0ff, hg: 0x8f9a6a, hi: 1.15, fill: 0xcfe4ff, fi: 0.5, ex: 0.92, bloom: [0.22, 0.5, 1.0], sat: 1.12, con: 1.05, cloud: 0.55 },
  forest: { top: 0x04122b, mid: 0x0a3a50, bot: 0x0f5a5e, sun: 0x9fdcff, si: 2.0, sp: [-6, 11, 7], hs: 0x4f9fd0, hg: 0x123c34, hi: 1.25, fill: 0xb48cff, fi: 0.8, ex: 1.0, bloom: [0.5, 0.55, 0.9], sat: 1.15, con: 1.05, cloud: 0.2, stars: 0.5 },
  ice:    { top: 0x15185a, mid: 0x3d43a0, bot: 0x8d8fdc, sun: 0xdfe2ff, si: 2.3, sp: [-7, 11, 7], hs: 0x8f9cf0, hg: 0x4a4a9a, hi: 1.1, fill: 0xffc9e0, fi: 0.45, ex: 0.9, bloom: [0.4, 0.55, 0.95], sat: 1.12, con: 1.05, cloud: 0.15, stars: 1 },
  desert: { top: 0x4a2c78, mid: 0xd06f58, bot: 0xf2a566, sun: 0xffbe80, si: 3.5, sp: [-9, 9, 7], hs: 0xa99cf0, hg: 0xb4683c, hi: 1.0, fill: 0xffd9b0, fi: 0.5, ex: 0.9, bloom: [0.32, 0.5, 0.95], sat: 1.08, con: 1.04, cloud: 0.5 },
  desertNight: { top: 0x0c1138, mid: 0x323a86, bot: 0x8a5a86, sun: 0xc9d8ff, si: 2.7, sp: [-7, 11, 7], hs: 0x7f8fe0, hg: 0x5a3c50, hi: 1.05, fill: 0xffb080, fi: 0.5, ex: 0.95, bloom: [0.38, 0.55, 0.92], sat: 1.1, con: 1.05, cloud: 0.25, stars: 1 },
  seaDeep: { top: 0x0f6a90, mid: 0x07395f, bot: 0x031a38, sun: 0x9fe4ff, si: 2.0, sp: [-4, 13, 6], hs: 0x3f90c8, hg: 0x1a1c48, hi: 1.05, fill: 0x9a90ff, fi: 0.7, ex: 0.98, bloom: [0.45, 0.55, 0.92], sat: 1.12, con: 1.05, rays: 0.6 },
  sea:    { top: 0x2fb0c4, mid: 0x0a6488, bot: 0x04294a, sun: 0xb4f3ff, si: 2.6, sp: [-4, 13, 6], hs: 0x55b8e8, hg: 0x1c2450, hi: 1.15, fill: 0x9a90ff, fi: 0.7, ex: 0.95, bloom: [0.42, 0.55, 0.95], sat: 1.12, con: 1.06, rays: 1 },
};
let T, renderer;
export function stage(name) {
  T = THEME[name]; if (name.startsWith('sea')) { shared.caustic = 0.32; shared.causticColor.set(0x74e8ff); }
  renderer = makeRenderer(); renderer.toneMappingExposure = T.ex;
  const bg = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, uniforms: { a: { value: col(T.top) }, b: { value: col(T.mid) }, c: { value: col(T.bot) }, cl: { value: T.cloud ?? 0 }, st: { value: T.stars ?? 0 }, ry: { value: T.rays ?? 0 }, asp: { value: W / H } },
    vertexShader: `varying vec2 u; void main(){ u=uv; gl_Position=vec4(position.xy,0.99999,1.0); }`,
    fragmentShader: `uniform vec3 a,b,c; uniform float cl,st,ry,asp; varying vec2 u; ${GLSL_NOISE}
      void main(){ vec3 k=mix(c,b,smoothstep(0.0,0.45,u.y)); k=mix(k,a,smoothstep(0.4,1.05,u.y));
        vec2 p=vec2(u.x*asp,u.y);
        float n=fbm3(vec3(p*vec2(1.6,4.2)+3.0,1.0))+0.4*fbm3(vec3(p*vec2(5.0,12.0),4.0)); k=mix(k, mix(c,vec3(1.0),0.3), smoothstep(0.72,1.0,n)*cl*0.55);
        vec2 g=p*190.0; float s=step(0.9975,h31(vec3(floor(g),1.0)))*smoothstep(0.5,0.1,length(fract(g)-0.5)); k+=vec3(0.8,0.9,1.0)*s*st*smoothstep(0.3,0.8,u.y)*1.5;
        float an=(p.x-asp*0.35)/(1.7-u.y); float r=smoothstep(0.45,0.8,vn(vec3(an*9.0,2.0,0.0)))*smoothstep(0.1,1.0,u.y); k+=vec3(0.25,0.75,0.9)*r*ry*0.32;
        k+=mix(b,vec3(1.0),0.2)*0.22*smoothstep(0.62,0.0,length((u-vec2(0.5,0.5))*vec2(1.0,0.95)));
        gl_FragColor=vec4(k,1.0); }` }));
  bg.frustumCulled = false; bg.renderOrder = -100; bg.userData.nofit = true; S.add(bg);
  const es = new THREE.Scene(); es.add(new THREE.Mesh(new THREE.SphereGeometry(50, 32, 20), new THREE.ShaderMaterial({ side: THREE.BackSide, uniforms: { a: { value: col(T.top) }, b: { value: col(T.mid) }, c: { value: col(T.hg) }, s: { value: col(T.sun) }, d: { value: V(...T.sp).normalize() } },
    vertexShader: `varying vec3 p; void main(){ p=normalize(position); gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
    fragmentShader: `uniform vec3 a,b,c,s,d; varying vec3 p; void main(){ vec3 n=normalize(p); vec3 k=mix(c*0.5,b,smoothstep(-0.2,0.1,n.y)); k=mix(k,a,smoothstep(0.1,0.7,n.y)); k+=s*pow(max(dot(n,d),0.0),60.0)*5.0; k+=vec3(1.0)*smoothstep(0.75,0.95,dot(n,normalize(vec3(0.8,0.5,0.5))))*0.7; gl_FragColor=vec4(k,1.0); }` })));
  S.environment = new THREE.PMREMGenerator(renderer).fromScene(es, 0.02, 0.1, 200).texture; S.environmentIntensity = 0.45;
  S.add(new THREE.HemisphereLight(T.hs, T.hg, T.hi));
}
export function shoot(o = {}) {
  const { az = 25, el = 24, fov = 28, pad = 0.9, roll = 0, sun, shift = [0, 0], zoom = 1 } = o;
  S.updateMatrixWorld(true);
  // sample points for framing
  const pts = []; const v = V(0, 0, 0), m4 = new THREE.Matrix4(); const bb = new THREE.Box3();
  S.traverse(e => {
    if (!e.isMesh) return; let n = e, skip = false; while (n) { if (n.userData.nofit) skip = true; n = n.parent; } if (skip) return;
    const p = e.geometry.attributes.position; const step = Math.max(1, Math.floor(p.count / (e.isInstancedMesh ? 3 : 400)));
    const add = mm => { for (let i = 0; i < p.count; i += step) { v.fromBufferAttribute(p, i).applyMatrix4(mm); pts.push(v.clone()); bb.expandByPoint(v); } };
    if (e.isInstancedMesh) { const st = Math.max(1, Math.floor(e.count / 300)); for (let i = 0; i < e.count; i += st) { e.getMatrixAt(i, m4); m4.premultiply(e.matrixWorld); add(m4); } } else add(e.matrixWorld);
  });
  const cam = new THREE.PerspectiveCamera(fov, W / H, 0.5, 600);
  const A = az * Math.PI / 180, E = el * Math.PI / 180; const d = V(Math.sin(A) * Math.cos(E), Math.sin(E), Math.cos(A) * Math.cos(E));
  const tgt = bb.getCenter(V(0, 0, 0)); let dist = bb.getSize(V(0, 0, 0)).length() * 1.5;
  for (let it = 0; it < 25; it++) {
    cam.position.copy(tgt).addScaledVector(d, dist); cam.lookAt(tgt); cam.updateMatrixWorld(true); cam.updateProjectionMatrix();
    let x0 = 9, x1 = -9, y0 = 9, y1 = -9; for (const p of pts) { v.copy(p).project(cam); x0 = Math.min(x0, v.x); x1 = Math.max(x1, v.x); y0 = Math.min(y0, v.y); y1 = Math.max(y1, v.y); }
    const hh = Math.tan(fov * Math.PI / 360) * dist; const right = V(1, 0, 0).applyQuaternion(cam.quaternion), up = V(0, 1, 0).applyQuaternion(cam.quaternion);
    tgt.addScaledVector(right, (x0 + x1) / 2 * hh * W / H).addScaledVector(up, (y0 + y1) / 2 * hh);
    dist *= 1 + (Math.max((x1 - x0) / 2, (y1 - y0) / 2) / pad - 1) * 0.7;
  }
  dist /= zoom; { const hh = Math.tan(fov * Math.PI / 360) * dist; const right = V(1, 0, 0).applyQuaternion(cam.quaternion), up = V(0, 1, 0).applyQuaternion(cam.quaternion); tgt.addScaledVector(right, shift[0] * hh).addScaledVector(up, shift[1] * hh); }
  cam.position.copy(tgt).addScaledVector(d, dist); cam.lookAt(tgt); if (roll) cam.rotateZ(roll); cam.updateMatrixWorld(true);
  const c = bb.getCenter(V(0, 0, 0)), rad = bb.getSize(V(0, 0, 0)).length() / 2;
  // lights follow the camera azimuth so every tile is lit from the same side
  const rot = p => V(...p).applyAxisAngle(V(0, 1, 0), A);
  const sun1 = new THREE.DirectionalLight(T.sun, T.si); sun1.position.copy(c).addScaledVector(rot(sun ?? T.sp).normalize(), rad * 2); sun1.target.position.copy(c); sun1.castShadow = true; sun1.shadow.mapSize.set(4096, 4096);
  const sc = sun1.shadow.camera; sc.left = sc.bottom = -rad; sc.right = sc.top = rad; sc.near = 0.1; sc.far = rad * 4; sun1.shadow.bias = -0.0003; sun1.shadow.normalBias = rad * 0.0065; sun1.shadow.radius = 2.5;
  const fill = new THREE.DirectionalLight(T.fill, T.fi); fill.position.copy(c).addScaledVector(rot([9, 3, 6]).normalize(), rad * 2); fill.target.position.copy(c);
  const rim = new THREE.DirectionalLight(T.hs, 1.1); rim.position.copy(c).addScaledVector(rot([5, 6, -9]).normalize(), rad * 2); rim.target.position.copy(c);
  S.add(sun1, sun1.target, fill, fill.target, rim, rim.target);
  S.traverse(e => { if (e.userData.bill) { e.quaternion.copy(cam.quaternion); if (e.parent !== S) { const pq = e.parent.getWorldQuaternion(new THREE.Quaternion()).invert(); e.quaternion.premultiply(pq); } e.rotateZ(e.userData.bill); } });
  render(renderer, S, cam, { bloom: o.bloom ?? T.bloom, sat: T.sat, con: T.con, aoRadius: o.ao ?? 0.7 });
}

/* ================= primitives ================= */
export const box = (w, h, d, m, parent, x = 0, y = 0, z = 0, ry = 0, bevel = Math.min(w, h, d) * 0.14) => {
  const s = new THREE.Shape(); const a = w / 2 - bevel, b = h / 2 - bevel;
  s.moveTo(-a, -b); s.lineTo(a, -b); s.lineTo(a, b); s.lineTo(-a, b); s.closePath();
  const g = new THREE.ExtrudeGeometry(s, { depth: d - bevel * 2, bevelEnabled: true, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 2 });
  g.translate(0, 0, -(d - bevel * 2) / 2); const e = mesh(g, m, parent, x, y, z); e.rotation.y = ry; return e;
};
export const cyl = (rt, rb, h, m, p, x = 0, y = 0, z = 0, seg = 24) => mesh(new THREE.CylinderGeometry(rt, rb, h, seg), m, p, x, y, z);
export const ball = (r, m, p, x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1) => { const e = mesh(new THREE.SphereGeometry(r, 28, 20), m, p, x, y, z); e.scale.set(sx, sy, sz); return e; };
export const lathe = (pts, m, p, x = 0, y = 0, z = 0, seg = 36) => mesh(new THREE.LatheGeometry(pts.map(a => new THREE.Vector2(...a)), seg), m, p, x, y, z);
export const group = (p = S, x = 0, y = 0, z = 0, ry = 0, s = 1) => { const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; g.scale.setScalar(s); p.add(g); return g; };
export function tubeGeo(pts, r0, r1 = r0, seg = 40, rs = 8) {
  const c = new THREE.CatmullRomCurve3(pts.map(p => Array.isArray(p) ? V(...p) : p)); const g = new THREE.TubeGeometry(c, seg, 1, rs); const p = g.attributes.position; const q = V(0, 0, 0), v = V(0, 0, 0);
  for (let i = 0; i <= seg; i++) { c.getPointAt(i / seg, q); const t = i / seg, r = typeof r0 === 'function' ? r0(t) : r0 + (r1 - r0) * t; for (let j = 0; j <= rs; j++) { const k = i * (rs + 1) + j; v.fromBufferAttribute(p, k).sub(q).multiplyScalar(r).add(q); p.setXYZ(k, v.x, v.y, v.z); } }
  g.computeVertexNormals(); return g;
}
export const tube = (pts, r0, r1, m, p = S, seg = 40, rs = 8) => mesh(tubeGeo(pts, r0, r1, seg, rs), m, p);
export const nofit = e => { e.userData.nofit = true; return e; };
export const plight = (c, i, d, x, y, z, p = S) => { const l = new THREE.PointLight(c, i, d, 1.9); l.position.set(x, y, z); p.add(l); return l; };

/* ================= organic mesher (signed distance blobs, surface nets) ================= */
export const cap = (a, b, ra, rb, c, k = 0.15, o = {}) => ({ t: 'c', a, b, ra, rb, c, k, ...o });
export const ell = (p, r, c, k = 0.15, o = {}) => ({ t: 'e', p, r, c, k, ...o });
export const mz = q => { const o = { ...q }; if (q.t === 'c') { o.a = [q.a[0], q.a[1], -q.a[2]]; o.b = [q.b[0], q.b[1], -q.b[2]]; } else { o.p = [q.p[0], q.p[1], -q.p[2]]; if (q.rot) o.rot = [-q.rot[0], -q.rot[1], q.rot[2]]; } return [q, o]; };
/* flat paddle: three parallel tapered chains along a swept line; chord = blade width direction */
export const paddle = (P, chord, c, k = 0.25) => [-1, 0, 1].flatMap(q => P.slice(0, -1).map((p, i) => { const n = P[i + 1], w = [i / (P.length - 1), (i + 1) / (P.length - 1)].map(t => (0.45 + 0.9 * Math.sin(Math.PI * Math.min(1, 0.18 + t * 0.8))) * q); return cap([p[0] + chord[0] * w[0], p[1] + chord[1] * w[0], p[2] + chord[2] * w[0]], [n[0] + chord[0] * w[1], n[1] + chord[1] * w[1], n[2] + chord[2] * w[1]], p[3], n[3], c, k); }));
export function blobGeo(prims, { cell = 0.08, disp = null, colorK = 14, tint = null } = {}) {
  const P = prims.flat(3).map(p => { const o = { ...p }; o.c = p.c == null ? null : col(p.c); if (p.t === 'e' && p.rot) { o.q = new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(...p.rot)).invert().elements; } if (p.t === 'c') { o.ba = [p.b[0] - p.a[0], p.b[1] - p.a[1], p.b[2] - p.a[2]]; o.l2 = o.ba[0] ** 2 + o.ba[1] ** 2 + o.ba[2] ** 2 || 1e-6; } return o; });
  const D = (p, x, y, z) => {
    if (p.t === 'c') { const ax = x - p.a[0], ay = y - p.a[1], az = z - p.a[2]; const h = clamp((ax * p.ba[0] + ay * p.ba[1] + az * p.ba[2]) / p.l2, 0, 1); const dx = ax - p.ba[0] * h, dy = ay - p.ba[1] * h, dz = az - p.ba[2] * h; return Math.sqrt(dx * dx + dy * dy + dz * dz) - (p.ra + (p.rb - p.ra) * h); }
    let X = x - p.p[0], Y = y - p.p[1], Z = z - p.p[2];
    if (p.q) { const e = p.q, a = e[0] * X + e[4] * Y + e[8] * Z, b = e[1] * X + e[5] * Y + e[9] * Z, c = e[2] * X + e[6] * Y + e[10] * Z; X = a; Y = b; Z = c; }
    if (p.box) { const qx = Math.abs(X) - p.r[0], qy = Math.abs(Y) - p.r[1], qz = Math.abs(Z) - p.r[2]; return Math.hypot(Math.max(qx, 0), Math.max(qy, 0), Math.max(qz, 0)) + Math.min(Math.max(qx, qy, qz), 0) - (p.rd ?? 0.1); }
    const k0 = Math.sqrt((X / p.r[0]) ** 2 + (Y / p.r[1]) ** 2 + (Z / p.r[2]) ** 2), k1 = Math.sqrt((X / p.r[0] ** 2) ** 2 + (Y / p.r[1] ** 2) ** 2 + (Z / p.r[2] ** 2) ** 2);
    return k1 < 1e-6 ? -Math.min(...p.r) : k0 * (k0 - 1) / k1;
  };
  const shape = P.filter(p => !p.paint);
  const f = (x, y, z) => { let d = 1e3; for (const p of shape) { const e = D(p, x, y, z); if (p.sub) { const k = p.k, h = Math.max(k - Math.abs(d + e), 0) / k; d = Math.max(d, -e) + h * h * k * 0.25; } else { const k = p.k, h = Math.max(k - Math.abs(d - e), 0) / k; d = Math.min(d, e) - h * h * k * 0.25; } } return disp ? d + disp(x, y, z) : d; };
  const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
  for (const p of shape) if (!p.sub) for (let i = 0; i < 3; i++) { if (p.t === 'c') { lo[i] = Math.min(lo[i], p.a[i] - p.ra, p.b[i] - p.rb); hi[i] = Math.max(hi[i], p.a[i] + p.ra, p.b[i] + p.rb); } else { const r = p.q ? Math.max(...p.r) * (p.box ? 1.75 : 1) : p.r[i] + (p.box ? 0.2 : 0); lo[i] = Math.min(lo[i], p.p[i] - r); hi[i] = Math.max(hi[i], p.p[i] + r); } }
  for (let i = 0; i < 3; i++) { lo[i] -= 0.35 + cell * 2; hi[i] += 0.35 + cell * 2; }
  const n = lo.map((l, i) => Math.ceil((hi[i] - l) / cell / 8) * 8 + 1); const [nx, ny, nz] = n; const F = new Float32Array(nx * ny * nz).fill(1);
  const I = (i, j, k) => i + nx * (j + ny * k); const B = 8, hd = B * cell * 0.5 * 1.7321;
  for (let bk = 0; bk < nz; bk += B) for (let bj = 0; bj < ny; bj += B) for (let bi = 0; bi < nx; bi += B) {
    const c = f(lo[0] + (bi + 4) * cell, lo[1] + (bj + 4) * cell, lo[2] + (bk + 4) * cell); const far = Math.abs(c) > hd * 2.2 + 0.45;
    for (let k = bk; k < Math.min(bk + B, nz); k++) for (let j = bj; j < Math.min(bj + B, ny); j++) for (let i = bi; i < Math.min(bi + B, nx); i++) F[I(i, j, k)] = far ? Math.sign(c) : f(lo[0] + i * cell, lo[1] + j * cell, lo[2] + k * cell);
  }
  const vid = new Int32Array(nx * ny * nz).fill(-1), pos = [], idx = [];
  const E = [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]];
  for (let k = 0; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
    const c = []; let s = 0; for (let q = 0; q < 8; q++) { const v = F[I(i + (q & 1), j + ((q >> 1) & 1), k + (q >> 2))]; c.push(v); if (v < 0) s++; } if (s === 0 || s === 8) continue;
    let x = 0, y = 0, z = 0, m = 0; for (const [a, b] of E) if ((c[a] < 0) !== (c[b] < 0)) { const t = c[a] / (c[a] - c[b]); x += (a & 1) + t * ((b & 1) - (a & 1)); y += ((a >> 1) & 1) + t * (((b >> 1) & 1) - ((a >> 1) & 1)); z += (a >> 2) + t * ((b >> 2) - (a >> 2)); m++; }
    vid[I(i, j, k)] = pos.length / 3; pos.push(lo[0] + (i + x / m) * cell, lo[1] + (j + y / m) * cell, lo[2] + (k + z / m) * cell);
  }
  const quad = (a, b, c, d, fl) => { if (a < 0 || b < 0 || c < 0 || d < 0) return; fl ? idx.push(a, c, b, a, d, c) : idx.push(a, b, c, a, c, d); };
  for (let k = 1; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) {
    const a = F[I(i, j, k)] < 0;
    if (a !== F[I(i + 1, j, k)] < 0) quad(vid[I(i, j - 1, k - 1)], vid[I(i, j, k - 1)], vid[I(i, j, k)], vid[I(i, j - 1, k)], !a);
    if (a !== F[I(i, j + 1, k)] < 0) quad(vid[I(i - 1, j, k - 1)], vid[I(i - 1, j, k)], vid[I(i, j, k)], vid[I(i, j, k - 1)], !a);
    if (a !== F[I(i, j, k + 1)] < 0) quad(vid[I(i - 1, j - 1, k)], vid[I(i, j - 1, k)], vid[I(i, j, k)], vid[I(i - 1, j, k)], !a);
  }
  const N = new Float32Array(pos.length), C = new Float32Array(pos.length); const e = cell * 0.7, c = new THREE.Color(), t = new THREE.Color();
  for (let i = 0; i < pos.length; i += 3) {
    const x = pos[i], y = pos[i + 1], z = pos[i + 2]; const gx = f(x + e, y, z) - f(x - e, y, z), gy = f(x, y + e, z) - f(x, y - e, z), gz = f(x, y, z + e) - f(x, y, z - e), l = Math.hypot(gx, gy, gz) || 1; N[i] = gx / l; N[i + 1] = gy / l; N[i + 2] = gz / l;
    let w = 0; c.setRGB(0, 0, 0); let mn = 1e9; const ds = shape.map(p => p.c ? Math.abs(D(p, x, y, z)) : 1e3); mn = Math.min(...ds);
    shape.forEach((p, q) => { if (!p.c) return; const k = Math.exp(-(ds[q] - mn) * colorK); c.r += p.c.r * k; c.g += p.c.g * k; c.b += p.c.b * k; w += k; }); c.multiplyScalar(1 / (w || 1));
    for (const p of P) if (p.paint) { const k = smooth(p.soft ?? 0.06, -(p.soft ?? 0.06), D(p, x, y, z)); if (k > 0) c.lerp(p.c, k); }
    if (tint) tint(c, x, y, z, N[i], N[i + 1], N[i + 2]);
    C[i] = c.r; C[i + 1] = c.g; C[i + 2] = c.b;
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.BufferAttribute(N, 3)); g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setIndex(idx); return g;
}
export const blob = (prims, o = {}, parent = S) => mesh(blobGeo(prims, o), mat(0xffffff, { vc: true, tex: 0.1, scale: 3, bump: 0.5, rough: 0.8, ...o.m }), parent);
export const eye = (p, x, y, z, r, dir = 1, c = 0x14121c) => { ball(r, mat(c, { rough: 0.12, tex: 0, bump: 0 }), p, x, y, z); const s = Math.sign(z) || 1; mesh(new THREE.SphereGeometry(r * 0.3, 10, 8), glow(0xffffff, 1.3), p, x + r * 0.5 * dir, y + r * 0.45, z + s * r * 0.68, { cast: false }); };

/* ================= ground chunk ================= */
export function chunk(o = {}) {
  const { r = 6, sx = 1, sz = 1, h = () => 0, top = 0x7da24a, top2 = 0x5d8a38, side = 0x8a6a4e, side2 = 0x6a4a3a, depth = 1.7, taper = 0.72, edge = 0.09, seed = 1, x: X = 0, y: Y = 0, z: Z = 0, paint = null, tm = {}, sm: smo = {}, parent = S, lip = 0.22 } = o;
  const g = group(parent, X, Y, Z); const na = 220, nr = 90; const pos = [], cl = [], ix = [];
  const rad = a => r * (1 + (fbm(Math.cos(a) * 1.6 + seed * 7, Math.sin(a) * 1.6, seed, 4) - 0.47) * edge * 4);
  const c1 = col(top), c2 = col(top2), c = new THREE.Color();
  for (let i = 0; i <= nr; i++) for (let j = 0; j < na; j++) { const a = j / na * Math.PI * 2, q = i / nr, rr = rad(a) * q, x = Math.cos(a) * rr * sx, z = Math.sin(a) * rr * sz; const y = h(x, z) - Math.pow(smooth(0.93, 1, q), 2) * lip; pos.push(x, y, z);
    c.copy(c1).lerp(c2, smooth(0.38, 0.62, fbm(x * 0.6 + seed, 1, z * 0.6, 3))); if (paint) paint(c, x, z, y, q); cl.push(c.r, c.g, c.b); }
  for (let i = 0; i < nr; i++) for (let j = 0; j < na; j++) { const a = i * na + j, b = i * na + (j + 1) % na, d = a + na, e = b + na; ix.push(a, b, d, b, e, d); }
  const tg = new THREE.BufferGeometry(); tg.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); tg.setAttribute('color', new THREE.Float32BufferAttribute(cl, 3)); tg.setIndex(ix); tg.computeVertexNormals();
  mesh(tg, mat(0xffffff, { vc: true, tex: 0.12, scale: 1.4, bump: 1, rough: 0.95, ...tm }), g);
  const p2 = [], c3 = [], i2 = [], ns = 46; const s1 = col(side), s2 = col(side2);
  for (let i = 0; i <= ns; i++) for (let j = 0; j < na; j++) { const a = j / na * Math.PI * 2, t = i / ns; const n = fbm(Math.cos(a) * 3.2 + seed, t * 2.2 + seed * 3, Math.sin(a) * 3.2, 4) - 0.47, st = fbm(Math.cos(a) * 9, seed, Math.sin(a) * 9, 3) - 0.47;
    let k = 1 - Math.pow(t, 1.25) * taper; k *= 1 + (n * 0.5 + st * 0.28) * smooth(0, 0.1, t); k = Math.min(k, 1.02 - t * 0.3); if (i === ns) k = 0; const rr = rad(a) * k, x = Math.cos(a) * rr * sx, z = Math.sin(a) * rr * sz; const ye = h(Math.cos(a) * rad(a) * sx, Math.sin(a) * rad(a) * sz) - lip; p2.push(x, ye * (1 - t) - t * depth * (1 + (fbm(Math.cos(a) * 2, seed + 5, Math.sin(a) * 2) - 0.47) * 0.9 * smooth(1, 0.55, t)) , z);
    c.copy(s1).lerp(s2, smooth(0.35, 0.65, fbm(Math.cos(a) * 2 + 3, t * 7 + n * 2, Math.sin(a) * 2))); if (t < 0.07) c.lerp(c2, 0.6); c3.push(c.r, c.g, c.b); }
  for (let i = 0; i < ns; i++) for (let j = 0; j < na; j++) { const a = i * na + j, b = i * na + (j + 1) % na, d = a + na, e = b + na; i2.push(a, b, d, b, e, d); }
  const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(p2, 3)); sg.setAttribute('color', new THREE.Float32BufferAttribute(c3, 3)); sg.setIndex(i2); sg.computeVertexNormals();
  mesh(sg, mat(0xffffff, { vc: true, tex: 0.3, scale: 1.1, bump: 2, rough: 0.95, side: DS, ...smo }), g);
  g.H = h; g.rad = rad; g.r = r; g.sx = sx; g.sz = sz;
  g.rnd = (q0 = 0, q1 = 0.94) => { const a = R() * 6.2832, q = Math.sqrt(q0 * q0 + R() * (q1 * q1 - q0 * q0)); const rr = rad(a) * q; const x = Math.cos(a) * rr * sx, z = Math.sin(a) * rr * sz; return [x, h(x, z), z]; };
  return g;
}

/* ================= vegetation ================= */
export function scatter(geo, m, n, place, parent = S, o = {}) {
  const im = new THREE.InstancedMesh(geo, m, n); const M = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), s = V(1, 1, 1), p = V(0, 0, 0), c = new THREE.Color(); let k = 0;
  for (let i = 0; i < n; i++) { const a = place(i); if (!a) continue; p.set(...a.p); if (a.q) q.copy(a.q); else { e.set(...(a.r ?? [0, 0, 0]), 'YXZ'); q.setFromEuler(e); } Array.isArray(a.s) ? s.set(...a.s) : s.setScalar(a.s ?? 1); im.setMatrixAt(k, M.compose(p, q, s)); im.setColorAt(k, a.c ? c.set(a.c) : c.setScalar(a.v ?? 1)); k++; }
  im.count = k; im.castShadow = o.cast ?? true; im.receiveShadow = true; im.frustumCulled = false; if (o.nofit) im.userData.nofit = true; parent.add(im); return im;
}
const bladeG = (() => { const g = new THREE.ConeGeometry(0.035, 1, 3, 3); g.translate(0, 0.5, 0); const p = g.attributes.position; for (let i = 0; i < p.count; i++) p.setX(i, p.getX(i) + p.getY(i) ** 2 * 0.28); g.computeVertexNormals(); return g; })();
export function grass(g, n, o = {}) {
  const { c = 0x6d9a35, em = 0x1a2c08, h0 = 0.12, h1 = 0.34, q0 = 0, q1 = 0.985, ok = () => true } = o;
  return scatter(bladeG, mat(c, { emissive: em, tex: 0.25, scale: 1.2, bump: 0 }), n, () => { const [x, y, z] = g.rnd(q0, q1); if (!ok(x, z)) return null; const h = h0 + R() * (h1 - h0); return { p: [x, y - 0.03, z], r: [(R() - 0.5) * 0.8, R() * 6.3, (R() - 0.5) * 0.8], s: [1, h, 1], v: 0.75 + R() * 0.5 }; }, g, { nofit: true });
}
const petalG = (() => { const gs = []; for (let i = 0; i < 5; i++) { const s = new THREE.SphereGeometry(0.05, 6, 5); s.scale(1.2, 0.35, 0.8); s.translate(0.07, 0, 0); s.rotateY(i / 5 * 6.283); gs.push(s); } return mergeGeometries(gs); })();
export function flowers(g, n, cols, o = {}) {
  const { h = 0.26, ok = () => true, q0 = 0, q1 = 0.93, s = 1, ei = 0.12 } = o; const pts = [];
  for (let i = 0; i < n; i++) { const [x, y, z] = g.rnd(q0, q1); if (ok(x, z)) pts.push([x, y + h * (0.7 + R() * 0.6), z, cols[Math.floor(R() * cols.length)]]); }
  for (const c of cols) { const L = pts.filter(p => p[3] === c); if (L.length) scatter(petalG, mat(c, { emissive: col(c).multiplyScalar(ei), tex: 0.05, bump: 0 }), L.length, i => ({ p: L[i], r: [(R() - 0.5) * 0.7, R() * 6, (R() - 0.5) * 0.7], s: s * (0.8 + R() * 0.6) }), g, { nofit: true }); }
  if (pts.length) scatter(new THREE.SphereGeometry(0.035, 6, 5), mat(0xffd84a, { emissive: 0x5a4200 }), pts.length, i => ({ p: [pts[i][0], pts[i][1] + 0.02, pts[i][2]], s }), g, { cast: false, nofit: true });
}
const leafG = (() => { const g = new THREE.PlaneGeometry(1, 0.62, 2, 2); const p = g.attributes.position; for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i); const k = 1 - Math.abs(x) * 1.7; p.setY(i, y * Math.max(k, 0.05)); p.setZ(i, -Math.abs(y) * 0.5 - x * x * 0.5); } g.computeVertexNormals(); return g; })();
export function foliage(list, o = {}, parent = S) {
  const { c = 0x7fae3a, c2 = 0x4f8428, dens = 130, size = 0.26, em = 0.1, inner = c2 } = o; const items = []; const zf = V(0, 0, 1), up = V(0, 1, 0);
  const im = mat(col(inner).lerp(col(c), 0.4), { tex: 0.3, scale: 3, bump: 2, emissive: col(inner).multiplyScalar(em) }); const A = col(c), B = col(c2), t = new THREE.Color();
  for (const [x, y, z, r, sy = 0.85] of list) { const e = mesh(rockGeo(r * 0.86, x * 3 + z, 0.3, 3), im, parent, x, y, z); e.scale.y = sy; const n = Math.floor(r * r * dens); for (let i = 0; i < n; i++) { const d = V(R() * 2 - 1, R() * 2 - 1, R() * 2 - 1); if (d.lengthSq() > 1 || d.lengthSq() < 0.01) { i--; continue; } d.normalize(); const k = r * (0.88 + R() * 0.2 + (noise3(d.x * 2.5 + x, d.y * 2.5 + y, d.z * 2.5 + z) - 0.5) * 0.3); const p = [x + d.x * k, y + d.y * k * sy, z + d.z * k]; const dir = d.clone().add(V((R() - 0.5) * 0.9, (R() - 0.5) * 0.9 + 0.15, (R() - 0.5) * 0.9)).normalize(); const q = new THREE.Quaternion().setFromUnitVectors(zf, dir).multiply(new THREE.Quaternion().setFromAxisAngle(zf, R() * 6.3)); items.push({ p, q, s: size * (0.7 + R() * 0.7), c: t.copy(B).lerp(A, clamp(0.5 + d.y * 0.5 + (R() - 0.5) * 0.55, 0, 1)).getHex() }); } }
  return scatter(leafG, mat(0xffffff, { side: DS, tex: 0.08, bump: 0, rough: 0.7, emissive: col(c).multiplyScalar(em) }), items.length, i => items[i], parent);
}
export const bark = () => mat(0x7a5236, { tex: 0.35, scale: 2.6, bump: 2.2 });
export function tree(g, x, z, s = 1, c = 0x86b43c, c2 = 0x558a2a, seed = 1) {
  const r = rng(seed * 91 + 7), y = g.H(x, z); const t = group(g, x, y, z, r() * 6, s); const m = bark();
  tube([[0, -0.15, 0], [0.05, 0.6, 0.03], [-0.04, 1.2, 0], [0.05, 1.7, 0]], q => 0.22 - q * 0.1 + Math.max(0, 0.12 - q) * 1.0, 0, m, t);
  tube([[0, 0.95, 0], [0.35, 1.3, 0.1], [0.6, 1.6, 0.15]], 0.09, 0.05, m, t, 12); tube([[0, 1.05, 0], [-0.35, 1.45, -0.1], [-0.55, 1.7, -0.1]], 0.08, 0.05, m, t, 12);
  foliage([[0, 2.35, 0, 0.8], [0.68, 1.95, 0.2, 0.55], [-0.62, 2.05, -0.12, 0.58], [0.08, 2.0, 0.6, 0.5], [-0.1, 2.05, -0.6, 0.5]], { c, c2, dens: 150, size: 0.24 }, t); return t;
}
export function pine(g, x, z, s = 1, o = {}) {
  const { c = 0x3f6a72, snow = 0xeef2ff, hy } = o; const t = group(g, x, hy ?? g.H(x, z), z, R() * 6, s); cyl(0.12, 0.17, 0.7, bark(), t, 0, 0.3, 0, 12);
  const items = [], tm = col(c), sn = col(snow), k = new THREE.Color(); const N = 7;
  for (let l = 0; l < N; l++) { const q = l / (N - 1), y = 0.6 + q * 2.3, rr = 1.02 * (1 - q * 0.86); const n = Math.floor(30 - q * 18); mesh(new THREE.ConeGeometry(rr * 0.78, 0.7, 14), mat(c, { tex: 0.3, scale: 4, bump: 1 }), t, 0, y + 0.1, 0);
    for (let i = 0; i < n * 2; i++) { const a = i / n * Math.PI + R() * 0.2, rr2 = rr * (i % 2 ? 0.7 : 0.95) * (0.9 + R() * 0.2); items.push({ p: [Math.cos(a) * rr2 * 0.62, y + (i % 2 ? 0.15 : 0), Math.sin(a) * rr2 * 0.62], r: [0, -a, -0.42 - R() * 0.12], s: [rr2 * 0.62, 0.13, 0.17], c: k.copy(tm).multiplyScalar(0.8 + R() * 0.4).getHex() }); if (R() < 0.85) items.push({ p: [Math.cos(a) * rr2 * 0.66, y + 0.075 + (i % 2 ? 0.15 : 0), Math.sin(a) * rr2 * 0.66], r: [0, -a, -0.42], s: [rr2 * 0.5, 0.1, 0.15], c: k.copy(sn).getHex() }); } }
  const g0 = new THREE.SphereGeometry(1, 8, 6); g0.scale(0.75, 1, 1); scatter(g0, mat(0xffffff, { tex: 0.15, scale: 5, bump: 0.6 }), items.length, i => items[i], t); ball(0.12, mat(snow), t, 0, 3.28, 0, 0.8, 1.8, 0.8); return t;
}
export function rocks(g, n, m, o = {}) { const { r0 = 0.1, r1 = 0.4, q0 = 0, q1 = 0.92, ok = () => true, sy = 0.7 } = o; for (let i = 0; i < n; i++) { const [x, y, z] = g.rnd(q0, q1); if (!ok(x, z)) continue; const r = r0 + R() * R() * (r1 - r0); const e = mesh(rockGeo(r, i + x, 0.45, 3), Array.isArray(m) ? m[i % m.length] : m, g, x, y + r * 0.2, z); e.rotation.y = R() * 6; e.scale.y = sy; } }
export function palm(g, x, z, h, lean, seed) {
  const r = rng(seed), y = g.H(x, z) - 0.15; const leafM = [mat(0x4f9a35, { side: DS, emissive: 0x17350a, tex: 0.2, scale: 4, bump: 0 }), mat(0x78b534, { side: DS, emissive: 0x233f08, tex: 0.2, scale: 4, bump: 0 })], tm = mat(0x96653a, { tex: 0.35, scale: 3, bump: 1.5 });
  const cv = new THREE.QuadraticBezierCurve3(V(x, y, z), V(x + lean * 0.2, y + h * 0.6, z), V(x + lean, y + h, z + lean * 0.2)); const n = 20;
  for (let i = 0; i < n; i++) { const t = i / n, p = cv.getPoint(t + 0.02), tan = cv.getTangent(t + 0.02), rr = (0.27 - t * 0.12) * h / 5; cyl(rr * 1.15, rr * 0.85, h / n * 1.1, tm, g, p.x, p.y, p.z, 12).quaternion.setFromUnitVectors(V(0, 1, 0), tan); }
  const tp = cv.getPoint(1), L = h * 0.42;
  const leaf = (len, wid) => { const gs = [], N = 24, sp = t => V(t * len, Math.sin(t * Math.PI * 0.72) * len * 0.3 - t * t * len * 0.3, 0); gs.push(tubeGeo(Array.from({ length: 10 }, (_, i) => sp(i / 9)), 0.035 * h / 5, 0.015, 20, 5).toNonIndexed());
    for (let i = 1; i < N; i++) for (const s of [-1, 1]) { const t = i / N, a = sp(t), l = wid * Math.sin(t * Math.PI * 0.9 + 0.25), b = sp(Math.min(1, t + 0.11)); b.z += s * l; b.y -= l * 0.42; const c = sp(Math.min(1, t + 0.045)); const q = new THREE.BufferGeometry(); q.setAttribute('position', new THREE.Float32BufferAttribute([a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z], 3)); q.computeVertexNormals(); q.setAttribute('uv', new THREE.Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2)); gs.push(q); } return mergeGeometries(gs); };
  for (let i = 0; i < 12; i++) { const l = mesh(leaf(L * (0.85 + r() * 0.35), L * 0.26), leafM[i % 2], g, tp.x, tp.y, tp.z); l.rotation.set((r() - 0.5) * 0.3, i / 12 * 6.283 + r() * 0.3, 0.05 + r() * 0.4, 'YXZ'); }
  for (let i = 0; i < 4; i++) ball(0.13 * h / 5, mat(0x9a5a22), g, tp.x + Math.cos(i * 1.7) * 0.17, tp.y - 0.15, tp.z + Math.sin(i * 1.7) * 0.17);
}

/* ================= buildings ================= */
export function windowUnit(p, x, y, z, ry, w = 0.42, h = 0.5, o = {}) {
  const { frame = 0x3a2a22, k = 1.7, c = 0xffb85a, arch = false } = o; const g = group(p, x, y, z, ry); const fm = mat(frame, { tex: 0.2, scale: 4 });
  if (arch) { const s = new THREE.Shape(); s.moveTo(-w / 2, -h / 2); s.lineTo(w / 2, -h / 2); s.lineTo(w / 2, h / 2 - w / 2); s.absarc(0, h / 2 - w / 2, w / 2, 0, Math.PI, false); s.closePath(); mesh(new THREE.ExtrudeGeometry(s, { depth: 0.04, bevelEnabled: true, bevelSize: 0.05, bevelThickness: 0.02, bevelSegments: 2 }), fm, g, 0, 0, -0.02); const e = mesh(new THREE.ShapeGeometry(s), glow(c, k), g, 0, 0, 0.045, { cast: false }); e.scale.setScalar(0.94); }
  else { box(w + 0.1, h + 0.1, 0.07, fm, g, 0, 0, 0.0); mesh(new THREE.PlaneGeometry(w, h), glow(c, k), g, 0, 0, 0.04, { cast: false }); }
  box(0.035, h, 0.03, fm, g, 0, 0, 0.055, 0, 0.005); box(w, 0.035, 0.03, fm, g, 0, h * 0.04, 0.055, 0, 0.005); return g;
}
export function house(p, x, y, z, ry, o = {}) {
  const { w = 2, d = 2.4, h = 1.5, rise = 1.3, roof = 0x2f7f96, wall = 0xe9d8b8, wood = 0x4a3326, stone = 0x8a8078, snow = false, chimney = true, win = {}, side = 2, door = true, ov = 0.26, loft = true } = o;
  const g = group(p, x, y, z, ry); const wm = mat(wall, { tex: 0.12, scale: 2, bump: 0.8 }), tm = mat(wood, { tex: 0.25, scale: 4, bump: 1 }), sm2 = mat(stone, { tex: 0.35, scale: 2.5, bump: 2.5 }), rm = [mat(roof, { tex: 0.25, scale: 3, bump: 1 }), mat(col(roof).multiplyScalar(0.8), { tex: 0.25, scale: 3, bump: 1 })];
  box(w + 0.16, 0.4, d + 0.16, sm2, g, 0, 0.1, 0); const s = new THREE.Shape(); s.moveTo(-w / 2, 0); s.lineTo(w / 2, 0); s.lineTo(w / 2, h); s.lineTo(0, h + rise); s.lineTo(-w / 2, h); s.closePath(); const bg = new THREE.ExtrudeGeometry(s, { depth: d, bevelEnabled: false }); bg.translate(0, 0, -d / 2); mesh(bg, wm, g, 0, 0.28, 0); const y0 = 0.28, t = 0.11;
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) box(t * 1.3, h, t * 1.3, tm, g, sx * w / 2, y0 + h / 2, sz * d / 2, 0, 0.015);
  for (const sz of [-1, 1]) { box(w + t, t, t, tm, g, 0, y0 + h - 0.02, sz * (d / 2 + 0.01), 0, 0.015); box(w, t, t, tm, g, 0, y0 + 0.06, sz * (d / 2 + 0.01), 0, 0.015); box(t * 0.8, rise * 0.8, t * 0.7, tm, g, 0, y0 + h + rise * 0.4, sz * (d / 2 + 0.005), 0, 0.01);
    for (const sx of [-1, 1]) { const L = Math.hypot(w * 0.2, h * 0.8); const e = box(t * 0.7, L, t * 0.6, tm, g, sx * w * 0.385, y0 + h * 0.52, sz * (d / 2 + 0.005), 0, 0.01); e.rotation.z = sx * 0.2; } }
  for (const sx of [-1, 1]) { box(t, t, d, tm, g, sx * (w / 2 + 0.01), y0 + h - 0.02, 0, 0, 0.015); box(t, t, d, tm, g, sx * (w / 2 + 0.01), y0 + 0.06, 0, 0, 0.015); for (let i = 1; i <= side; i++) { box(t * 0.8, h, t * 0.8, tm, g, sx * (w / 2 + 0.005), y0 + h / 2, -d / 2 + d * i / (side + 1), 0, 0.01); }
    for (let i = 0; i <= side; i++) windowUnit(g, sx * (w / 2 + 0.03), y0 + h * 0.55, -d / 2 + d * (i + 0.5) / (side + 1), sx * Math.PI / 2, Math.min(0.4, d / (side + 1) * 0.55), 0.48, win); }
  const th = Math.atan2(rise, w / 2), L = Math.hypot(w / 2, rise) + ov, n = Math.max(5, Math.round(L / 0.3)), D = d + ov * 2;
  for (const sx of [-1, 1]) { const q = group(g, 0, y0 + h + rise + 0.03, 0); q.rotation.z = -sx * th; for (let i = 0; i < n; i++) { const rl = L / n; const e = box(rl * 1.25, 0.075, D - (i % 2) * 0.03, rm[i % 2], q, sx * (i + 0.5) * rl, 0.055, 0, 0, 0.02); e.rotation.z = -sx * 0.09 * -1; }
    for (const sz of [-1, 1]) box(L, 0.13, 0.07, tm, q, sx * L / 2, 0.02, sz * (D / 2 + 0.01), 0, 0.015);
    if (snow) { const sg = new THREE.BoxGeometry(L * 1.0, 0.17, D + 0.05, 24, 3, 30); const pp = sg.attributes.position; for (let i = 0; i < pp.count; i++) { let X = pp.getX(i), Y = pp.getY(i), Z = pp.getZ(i); const e = Math.max(smooth(0.8, 1, Math.abs(X) / (L / 2)), smooth(0.9, 1, Math.abs(Z) / (D / 2 + 0.025))); if (Y > 0) Y = Y * (1 - e * 0.7) + (noise3(X * 2.5 + x, sx, Z * 2.5 + z) - 0.4) * 0.09; else Y -= smooth(0.9, 1, sx * X / (L / 2)) * 0.06; X += (noise3(Z * 4, x, sx) - 0.5) * 0.12 * smooth(0.5, 1, sx * X / (L / 2)); pp.setXYZ(i, X, Y, Z); } sg.computeVertexNormals(); mesh(sg, snowM(), q, sx * (L / 2 + 0.02), 0.19, 0);
      for (let i = 0; i < 9; i++) { const ln = 0.12 + R() * 0.24; const c = mesh(new THREE.ConeGeometry(0.028, ln, 6), mat(0xcfe8ff, { rough: 0.1, emissive: 0x2a4a70, tex: 0 }), q, sx * (L - 0.02), -0.02, -D / 2 + 0.2 + R() * (D - 0.4)); c.rotation.z = sx * th + Math.PI; c.position.x += -sx * Math.sin(-th) * 0 ; c.position.y -= ln * 0.3; } } }
  if (!snow) tube([[0, y0 + h + rise + 0.09, -D / 2], [0, y0 + h + rise + 0.09, D / 2]], 0.075, 0.075, rm[1], g, 4); else tube([[0, y0 + h + rise + 0.2, -D / 2 + 0.02], [0, y0 + h + rise + 0.24, 0], [0, y0 + h + rise + 0.2, D / 2 - 0.02]], 0.13, 0.13, snowM(), g, 10);
  if (door) { const dg = group(g, w * -0.02, y0, d / 2 + 0.03); box(0.62, 1.02, 0.08, tm, dg, 0, 0.5, 0.0); box(0.48, 0.92, 0.07, mat(o.doorC ?? 0x9a5a30, { tex: 0.3, scale: 5 }), dg, 0, 0.47, 0.03); ball(0.03, mat(0xe0b050, { metal: 0.8, rough: 0.3 }), dg, 0.16, 0.45, 0.09); box(0.8, 0.12, 0.4, sm2, dg, 0, -0.1, 0.16); windowUnit(g, w * 0.33, y0 + h * 0.55, d / 2 + 0.03, 0, 0.3, 0.42, win); windowUnit(g, -w * 0.34, y0 + h * 0.55, d / 2 + 0.03, 0, 0.3, 0.42, win); }
  if (loft) { windowUnit(g, 0, y0 + h + rise * 0.33, d / 2 + 0.05, 0, 0.32, 0.4, win); }
  if (chimney) { const cx = w * 0.24, cy = y0 + h + rise * 0.52; box(0.34, 1.15, 0.34, sm2, g, cx, cy + 0.35, -d * 0.2); box(0.44, 0.12, 0.44, sm2, g, cx, cy + 0.95, -d * 0.2); if (snow) ball(0.22, snowM(), g, cx, cy + 1.02, -d * 0.2, 1, 0.45, 1); for (let i = 0; i < 4; i++) puff(g, cx + i * 0.16, cy + 1.25 + i * 0.32, -d * 0.2, 0.35 + i * 0.16, 0xffffff, 0.32 - i * 0.06); }
  return g;
}
let _sn; export const snowM = () => _sn ??= mat(0xeef1ff, { tex: 0.06, scale: 1.5, bump: 0.8, rough: 0.7, emissive: 0x20264a });
export function tower(p, x, y, z, r, h, o = {}) {
  const { stone = 0x9a9288, trim = 0xc0b8a8, roof = 0x2f7f96, kind = 'spire', snow = false, win = {}, flag = 0xd8473a, rows = 2, face = 0, rh = 2.7, winR = [-0.6, 0.35] } = o; const g = group(p, x, y, z); const sm2 = mat(stone, { tex: 0.36, scale: 2, bump: 2.6 }), tm = mat(trim, { tex: 0.25, scale: 2, bump: 1.5 }), rm = [mat(roof, { tex: 0.25, scale: 3, bump: 1 }), mat(col(roof).multiplyScalar(0.8), { tex: 0.25, scale: 3, bump: 1 })];
  cyl(r, r * 1.12, h, sm2, g, 0, h / 2, 0, 28); cyl(r * 1.18, r * 1.24, 0.22, tm, g, 0, 0.1, 0, 28); cyl(r * 1.2, r * 1.04, 0.26, tm, g, 0, h, 0, 28);
  for (let k = 0; k < rows; k++) for (const a of winR) { const aa = face + a + k * 0.5, yy = h * (0.35 + 0.42 * k), rr = r * (1.12 - 0.12 * yy / h) + 0.0; windowUnit(g, Math.sin(aa) * rr, yy, Math.cos(aa) * rr, aa, r * 0.36, r * 0.62, { arch: true, ...win }); }
  let top = h + 0.13;
  if (kind === 'spire') { const n = 9, R0 = r * 1.42, HH = r * rh; for (let i = 0; i < n; i++) { const a = i / n, b = (i + 1) / n; mesh(new THREE.CylinderGeometry(R0 * (1 - b) + 0.01, R0 * (1 - a) * 1.03, HH / n * 1.06, 28), snow ? snowM() : rm[i % 2], g, 0, top + HH * (a + b) / 2, 0); } if (snow) cyl(R0 * 1.0, R0 * 1.04, 0.1, rm[0], g, 0, top, 0, 28); top += HH; }
  else if (kind === 'dome') { lathe(Array.from({ length: 24 }, (_, i) => { const t = i / 23; return [r * 1.22 * Math.pow(Math.cos(t * Math.PI / 2), 0.7) * (1 + 0.1 * Math.sin(t * Math.PI)), t * r * 1.7]; }), rm[0], g, 0, top, 0); top += r * 1.7; }
  else if (kind === 'crown') { for (let i = 0; i < 10; i++) { const a = i / 10 * 6.283; box(r * 0.42, 0.36, r * 0.26, tm, g, Math.sin(a) * r * 1.06, h + 0.28, Math.cos(a) * r * 1.06, a); if (snow) box(r * 0.44, 0.1, r * 0.3, snowM(), g, Math.sin(a) * r * 1.06, h + 0.5, Math.cos(a) * r * 1.06, a); } cyl(r, r, 0.1, snow ? snowM() : sm2, g, 0, h + 0.14, 0); return g; }
  ball(0.08, mat(0xe8b64c, { metal: 0.8, rough: 0.3 }), g, 0, top + 0.05, 0); if (flag) { cyl(0.018, 0.018, 0.7, mat(0x4a3a30), g, 0, top + 0.4, 0, 6); const s = new THREE.Shape(); s.moveTo(0, 0); s.lineTo(0.46, -0.13); s.lineTo(0, -0.26); mesh(new THREE.ShapeGeometry(s), mat(flag, { side: DS, emissive: col(flag).multiplyScalar(0.2) }), g, 0.01, top + 0.74, 0); } return g;
}
export function lampPost(g, x, z, o = {}) { const { c = 0xffc063, k = 2.6, h = 1.2, m = 0x3a2b22, snow = false, i = 5 } = o; const y = o.y ?? g.H(x, z); cyl(0.12, 0.15, 0.12, mat(0x8a8078), g, x, y + 0.05, z, 10); cyl(0.035, 0.045, h, mat(m), g, x, y + h / 2, z, 8); const l = lantern(c, k); l.position.set(x, y + h + 0.17, z); g.add(l); if (snow) ball(0.17, snowM(), g, x, y + h + 0.5, z, 1, 0.45, 1); plight(c, i, 5, x, y + h + 0.2, z + 0.1, g); }
export function fence(g, pts, o = {}) { const m = mat(o.c ?? 0x8a6040, { tex: 0.3, scale: 4 }); const cv = new THREE.CatmullRomCurve3(pts.map(([x, z]) => V(x, g.H(x, z), z))); const n = Math.round(cv.getLength() / 0.5); const P = []; for (let i = 0; i <= n; i++) { const p = cv.getPointAt(i / n); p.y = g.H(p.x, p.z); P.push(p); box(0.09, 0.62, 0.09, m, g, p.x, p.y + 0.25, p.z, R(), 0.015); if (o.snow) ball(0.07, snowM(), g, p.x, p.y + 0.57, p.z, 1, 0.6, 1); } for (const y of [0.2, 0.42]) tube(P.map(p => V(p.x, p.y + y, p.z)), 0.032, 0.032, m, g, n * 4, 5); }
export function path(g, pts, m, o = {}) { const cv = new THREE.CatmullRomCurve3(pts.map(([x, z]) => V(x, 0, z))); const w = o.w ?? 0.8, st = o.st ?? 0.42; const n = Math.round(cv.getLength() / st); for (let i = 0; i <= n; i++) { const p = cv.getPointAt(i / n), t = cv.getTangentAt(i / n), nn = V(-t.z, 0, t.x); const k = o.cols ?? 2; for (let j = 0; j < k; j++) { const u = (j + 0.5) / k - 0.5 + (i % 2 ? 0.08 : -0.08); const x = p.x + nn.x * u * w + (R() - 0.5) * 0.07, z = p.z + nn.z * u * w + (R() - 0.5) * 0.07; box(w / k * (0.8 + R() * 0.14), 0.12, st * (0.78 + R() * 0.14), Array.isArray(m) ? m[Math.floor(R() * m.length)] : m, g, x, g.H(x, z) + 0.02, z, Math.atan2(t.x, t.z) + (R() - 0.5) * 0.2, 0.03); } } }
export function ropeBridge(a, b, o = {}, p = S) {
  const { sag = 0.9, w = 0.9, wood = 0xa06e42, rope = 0xd8bc8a, post = 1.1 } = o; const A = V(...a), B = V(...b), L = A.distanceTo(B), n = Math.round(L / 0.26); const dir = B.clone().sub(A).setY(0).normalize(), nn = V(-dir.z, 0, dir.x); const at = t => A.clone().lerp(B, t).add(V(0, -sag * 4 * t * (1 - t), 0)); const wm = [mat(wood, { tex: 0.3, scale: 4, bump: 1.4 }), mat(col(wood).multiplyScalar(0.8), { tex: 0.3, scale: 4, bump: 1.4 })], rm = mat(rope, { tex: 0.25, scale: 9, bump: 1 });
  for (let i = 0; i <= n; i++) { const t = i / n, q = at(t), q2 = at(Math.min(1, t + 0.01)), q1 = at(Math.max(0, t - 0.01)); if (i % 11 === 6 && !o.whole) continue; const e = box(0.21, 0.06, w * (0.95 + R() * 0.12), wm[i % 2], p, q.x, q.y, q.z, 0, 0.015); e.rotation.order = 'YXZ'; e.rotation.y = -Math.atan2(dir.z, dir.x) + (R() - 0.5) * 0.06; e.rotation.z = Math.atan2(q2.y - q1.y, Math.hypot(q2.x - q1.x, q2.z - q1.z)); }
  for (const s of [-1, 1]) { const off = nn.clone().multiplyScalar(s * w * 0.52); const low = [], hi = []; for (let i = 0; i <= 20; i++) { const q = at(i / 20).add(off); low.push(q.clone().add(V(0, 0.02, 0))); hi.push(q.clone().add(V(0, post * 0.78 - 0.18 * 4 * (i / 20) * (1 - i / 20), 0))); } tube(low, 0.03, 0.03, rm, p, 60, 6); tube(hi, 0.035, 0.035, rm, p, 60, 6); for (let i = 1; i < 20; i++) tube([low[i], hi[i]], 0.016, 0.016, rm, p, 2, 5); for (const q of [A, B]) { const g0 = q.clone().add(off); cyl(0.075, 0.095, post + 0.35, wm[1], p, g0.x, g0.y + post / 2 - 0.2, g0.z, 10); mesh(new THREE.TorusGeometry(0.1, 0.035, 8, 16), rm, p, g0.x, g0.y + post * 0.78, g0.z).rotation.x = Math.PI / 2; ball(0.1, wm[0], p, g0.x, g0.y + post + 0.02, g0.z, 1, 0.8, 1); } }
}

/* ================= water, mist, particles ================= */
export function waterMat(o = {}) {
  const { deep = 0x0c5a78, shallow = 0x3fb6c0, sky = 0xbfe4ff, glowC = 0x000000, gk = 0, edge = 1, foam = 0.5, moon = null, flow = [1, 2.4], freq = 1.2 } = o;
  return new THREE.ShaderMaterial({ side: DS, uniforms: { d: { value: col(deep) }, s: { value: col(shallow) }, k: { value: col(sky) }, g: { value: col(glowC).multiplyScalar(gk) }, fo: { value: foam }, mo: { value: moon ? new THREE.Vector3(...moon) : V(0, 0, 0) }, fl: { value: new THREE.Vector2(...flow) }, fq: { value: freq }, L: { value: V(-0.5, 0.75, 0.45).normalize() } },
    vertexShader: `attribute float e; varying float ve; varying vec3 w; void main(){ ve=e; w=(modelMatrix*vec4(position,1.0)).xyz; gl_Position=projectionMatrix*viewMatrix*vec4(w,1.0); }`,
    fragmentShader: `uniform vec3 d,s,k,g,mo,L; uniform float fo,fq; uniform vec2 fl; varying float ve; varying vec3 w; ${GLSL_NOISE}
      float wv(vec2 p){ return vn(vec3(p*fl*fq,0.0))*0.6+vn(vec3(p*fl*fq*2.3,3.0))*0.4; }
      void main(){ vec2 p=w.xz; float h=0.06; vec2 gr=vec2(wv(p+vec2(h,0.0))-wv(p-vec2(h,0.0)),wv(p+vec2(0.0,h))-wv(p-vec2(0.0,h))); vec3 n=normalize(vec3(-gr.x*1.6,1.0,-gr.y*1.6)); vec3 V=normalize(cameraPosition-w);
        float f=0.06+0.7*pow(1.0-max(dot(n,V),0.0),3.0); vec3 c=mix(d,s,smoothstep(0.35,1.0,ve+(vn(vec3(p*2.0,1.0))-0.5)*0.2)); c=mix(c,k,f); c+=k*pow(max(dot(reflect(-L,n),V),0.0),60.0)*1.4;
        float ca=pow(1.0-abs(vn(vec3(p*fl*1.7+gr*3.0,6.0))-0.5)*2.0,8.0); c+=mix(s,k,0.5)*ca*0.22; c+=g*(0.35+1.2*ca+0.4*smoothstep(0.4,1.0,ve));
        if(mo.z>0.0){ vec2 q=p+gr*0.9-mo.xy; float r=length(q)/mo.z; float m=smoothstep(1.0,0.94,r); c=mix(c,vec3(0.86,0.95,0.88)*(0.82+0.18*vn(vec3(q*3.0,1.0))),m); c+=vec3(0.35,0.7,0.8)*exp(-max(r-1.0,0.0)*2.6)*0.3*(1.0-m); }
        c=mix(c,vec3(0.95,1.0,1.0),smoothstep(0.93,1.0,ve+(vn(vec3(p*4.0,2.0))-0.5)*0.1)*fo); gl_FragColor=vec4(c,1.0); }` });
}
export function pool(p, x, y, z, rx, rz, m, wob = 0.08, seed = 3) { const n = 140, nr = 24, pos = [], e = [], ix = []; for (let i = 0; i <= nr; i++) for (let j = 0; j < n; j++) { const a = j / n * 6.28319, k = 1 + (fbm(Math.cos(a) * 1.4 + seed, Math.sin(a) * 1.4, seed) - 0.47) * wob * 4, q = i / nr; pos.push(Math.cos(a) * rx * k * q, 0, Math.sin(a) * rz * k * q); e.push(q); } for (let i = 0; i < nr; i++) for (let j = 0; j < n; j++) { const a = i * n + j, b = i * n + (j + 1) % n; ix.push(a, b, a + n, b, b + n, a + n); } const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('e', new THREE.Float32BufferAttribute(e, 1)); g.setIndex(ix); g.computeVertexNormals(); return mesh(g, m, p, x, y, z, { cast: false }); }
export const poolR = (a, wob = 0.08, seed = 3) => 1 + (fbm(Math.cos(a) * 1.4 + seed, Math.sin(a) * 1.4, seed) - 0.47) * wob * 4;
/* river ribbon along a curve; pts = [x,y,z,halfWidth] */
export function ribbon(p, pts, m, seg = 120, nw = 14) { const cv = new THREE.CatmullRomCurve3(pts.map(q => V(q[0], q[1], q[2]))); const wv = t => { const k = t * (pts.length - 1), i = Math.min(Math.floor(k), pts.length - 2); return pts[i][3] + (pts[i + 1][3] - pts[i][3]) * smooth(0, 1, k - i); }; const pos = [], e = [], uv = [], ix = []; for (let i = 0; i <= seg; i++) { const t = i / seg, c = cv.getPoint(t), T = cv.getTangent(t), n = V(-T.z, 0, T.x); if (n.lengthSq() < 0.02) n.copy(ribbon.last ?? V(1, 0, 0)); n.normalize(); ribbon.last = n.clone(); for (let j = 0; j <= nw; j++) { const u = j / nw * 2 - 1; pos.push(c.x + n.x * u * wv(t), c.y, c.z + n.z * u * wv(t)); e.push(Math.abs(u)); uv.push(j / nw, t); } } for (let i = 0; i < seg; i++) for (let j = 0; j < nw; j++) { const a = i * (nw + 1) + j; ix.push(a, a + 1, a + nw + 1, a + 1, a + nw + 2, a + nw + 1); } const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('e', new THREE.Float32BufferAttribute(e, 1)); g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); g.setIndex(ix); g.computeVertexNormals(); return mesh(g, m, p, 0, 0, 0, { cast: false }); }
export const fallMat = (a = 0x5fc4e8, b = 0xffffff, op = 1, fadeEnd = 0.55) => new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: DS, uniforms: { a: { value: col(a) }, b: { value: col(b) }, o: { value: op }, f: { value: fadeEnd } }, vertexShader: `varying vec2 u; void main(){ u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `uniform vec3 a,b; uniform float o,f; varying vec2 u; ${GLSL_NOISE} void main(){ float s=vn(vec3(u.x*22.0,u.y*5.0,0.0))*0.6+vn(vec3(u.x*55.0,u.y*9.0,2.0))*0.4; float ed=smoothstep(0.0,0.12,u.x)*smoothstep(1.0,0.88,u.x); float al=(0.72+0.28*s)*(1.0-smoothstep(f,1.0,u.y))*(0.35+0.65*ed); gl_FragColor=vec4(mix(a,b,smoothstep(0.3,0.75,s)),al*o); }` });
let _pt; function puffTex() { if (_pt) return _pt; const n = 256, c = document.createElement('canvas'); c.width = c.height = n; const x = c.getContext('2d'), d = x.createImageData(n, n); for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) { const u = i / n * 2 - 1, v = j / n * 2 - 1, r = Math.hypot(u, v); const f = fbm(u * 2.6 + 5, v * 2.6, 1, 5); const a = clamp((1 - r * 1.05) * 1.5 + (f - 0.5) * 1.9 * (1 - smooth(0.6, 1, r)) , 0, 1) * smooth(1, 0.72, r); const k = (j * n + i) * 4, sh = 232 + 23 * clamp(1 - (v + 1) / 2 + (f - 0.5), 0, 1); d.data[k] = d.data[k + 1] = d.data[k + 2] = sh; d.data[k + 3] = a * 255; } x.putImageData(d, 0, 0); _pt = new THREE.CanvasTexture(c); _pt.colorSpace = THREE.SRGBColorSpace; return _pt; }
export function puff(p, x, y, z, s, c = 0xffffff, op = 0.6, o = {}) { const e = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.MeshBasicMaterial({ map: o.add ? haloTex() : puffTex(), color: col(c).multiplyScalar(o.add ? 1 : 1.35), transparent: true, opacity: op, depthWrite: false, blending: o.add ? THREE.AdditiveBlending : THREE.NormalBlending })); e.position.set(x, y, z); if (o.add) s *= 1.5; e.scale.set(s * (o.sx ?? 1), s * (o.sy ?? 1), s); e.userData.bill = (o.rot ?? R() * 6) || 0.001; e.userData.nofit = true; e.renderOrder = o.ro ?? 5; p.add(e); return e; }
let _ht; const haloTex = () => { if (_ht) return _ht; const n = 256, c = document.createElement('canvas'); c.width = c.height = n; const x = c.getContext('2d'), d = x.createImageData(n, n); for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) { const r = Math.hypot(i / n * 2 - 1, j / n * 2 - 1), a = r >= 1 ? 0 : Math.pow(1 - r, 2.2) * (1 - r * r); const k = (j * n + i) * 4; d.data[k] = d.data[k + 1] = d.data[k + 2] = 255; d.data[k + 3] = a * 255 + (a > 0.002 ? R() - 0.5 : 0); } x.putImageData(d, 0, 0); return _ht = new THREE.CanvasTexture(c); };
let _dt; const dotTex = () => { if (_dt) return _dt; const c = document.createElement('canvas'); c.width = c.height = 64; const x = c.getContext('2d'), g = x.createRadialGradient(32, 32, 0, 32, 32, 32); g.addColorStop(0, '#fff'); g.addColorStop(0.3, 'rgba(255,255,255,0.65)'); g.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = g; x.fillRect(0, 0, 64, 64); return _dt = new THREE.CanvasTexture(c); };
export function motes(n, fn, size, c, op = 0.9, p = S) { n = Math.floor(n); const a = new Float32Array(n * 3); for (let i = 0; i < n; i++) a.set(fn(i), i * 3); const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(a, 3)); const e = new THREE.Points(g, new THREE.PointsMaterial({ map: dotTex(), color: col(c), size, transparent: true, opacity: op, depthWrite: false, blending: THREE.AdditiveBlending })); p.add(e); return e; }
export function crystal(p, x, y, z, r, h, c, o = {}) { const g0 = new THREE.CylinderGeometry(r * 0.82, r, h, 6, 1).toNonIndexed(), g1 = new THREE.ConeGeometry(r * 0.82, r * 1.5, 6, 1).toNonIndexed(); g0.translate(0, h / 2, 0); g1.translate(0, h + r * 0.75, 0); const g = mergeGeometries([g0, g1]); g.computeVertexNormals(); const e = mesh(g, mat(c, { rough: 0.12, tex: 0.12, scale: 2, bump: 0.2, emissive: col(c).multiplyScalar(o.e ?? 0.35), flat: true }), p, x, y, z); e.rotation.set(o.rx ?? 0, o.ry ?? R() * 6, o.rz ?? 0, 'ZXY'); return e; }
export function mushroom(p, x, y, z, h, r, c, o = {}) { const g = group(p, x, y, z, R() * 6); g.rotation.z = (R() - 0.5) * (o.tilt ?? 0.16); const sm2 = mat(o.stem ?? 0xd8d4e6, { tex: 0.12, scale: 4, bump: 1.2, emissive: 0x1a2038 }); lathe(Array.from({ length: 16 }, (_, i) => { const t = i / 15; return [h * 0.13 * (1.25 - t * 0.55 + Math.pow(1 - t, 4) * 0.5), t * h]; }), sm2, g, 0, -0.05, 0, 20);
  const P = []; for (let i = 0; i <= 20; i++) { const t = i / 20 * Math.PI * 0.53; P.push([Math.sin(t) * r, Math.cos(t) * r * 0.72]); } mesh(new THREE.LatheGeometry(P.reverse().map(a => new THREE.Vector2(...a)), 48), mat(c, { tex: 0.14, scale: 2, bump: 0.8, rough: 0.55, emissive: col(c).multiplyScalar(o.e ?? 0.3), side: DS }), g, 0, h * 0.92, 0);
  const y1 = h * 0.92 + Math.cos(Math.PI * 0.53) * r * 0.72; mesh(new THREE.LatheGeometry([[h * 0.08, y1 + r * 0.2], [r * 0.5, y1 + r * 0.12], [r * 0.985, y1 + 0.01]].map(a => new THREE.Vector2(...a)), 48), new THREE.MeshBasicMaterial({ color: col(o.under ?? c).lerp(col(0xffffff), 0.35).multiplyScalar(o.uk ?? 1.3), side: DS }), g, 0, 0, 0, { cast: false });
  for (let i = 0; i < (o.dots ?? 14); i++) { const a = i * 2.4, t = 0.18 + Math.sqrt((i + 0.5) / (o.dots ?? 14)) * 1.2, d = V(Math.sin(t) * Math.cos(a), Math.cos(t), Math.sin(t) * Math.sin(a)); const e = mesh(new THREE.SphereGeometry(r * (0.06 + (i * 37 % 10) / 10 * 0.055), 14, 10), mat(0xf4f0ff, { emissive: 0x5a6a80 }), g, d.x * r, h * 0.92 + d.y * r * 0.72, d.z * r); e.scale.z = 0.3; e.quaternion.setFromUnitVectors(V(0, 0, 1), V(d.x * 0.72, d.y, d.z * 0.72).normalize()); } return g; }

/* ================= the shared rune gate tile ================= */
export function gateTile(g, o = {}) {
  const { stone = 0x9b8f7a, trim = 0xb8ac94, rune = 0x7fe8ff, seed = 5, k = 2.6, y = 0, z = -0.6 } = o; const sm2 = mat(stone, { tex: 0.35, scale: 1.8, bump: 2 }), tm = mat(trim, { tex: 0.3, scale: 1.8, bump: 1.6 });
  const G = group(g, 0, y, z); [[6.6, 3.4], [5.9, 2.8], [5.2, 2.2]].forEach(([w, d], i) => box(w, 0.36, d, i % 2 ? sm2 : tm, G, 0, 0.1 + i * 0.36, 0));
  for (let i = 0; i < 3; i++) box(2.2, 0.3, 0.42, i % 2 ? sm2 : tm, G, 0, 0.08 + i * 0.3 - 0.04, 2.35 - i * 0.36);
  const q = runeGate({ radius: 12, width: 2.5, stone, runeColor: rune, k, gap: [0.1, 0.25], seed }); q.scale.setScalar(0.265); q.position.set(0, 1.0 + 0.265 * 12.9, 0); G.add(q);
  for (const s of [-1, 1]) { box(0.62, 0.95, 0.62, sm2, G, s * 2.2, 1.42, 0.68); box(0.78, 0.18, 0.78, tm, G, s * 2.2, 1.98, 0.68); mesh(new THREE.OctahedronGeometry(0.16), glow(rune, 2.2), G, s * 2.2, 2.42, 0.68, { cast: false }).scale.y = 1.5; }
  const f = mesh(ringSegment(10.75, 13.25, 0, 0.5, 1.3), sm2, g, 0, 0, 0); f.scale.setScalar(0.265); f.geometry.center(); f.rotation.set(-Math.PI / 2 + 0.12, 0, 0.7); f.position.set(3.2, g.H(3.2, 2.7) + 0.27, 2.75);
  plight(rune, 16, 9, 0, y + 3.5, z + 2.2, g); motes(60, () => [(R() - 0.5) * 7, 0.6 + R() * 7, (R() - 0.5) * 4], 0.13, rune, 0.8, g); return G;
}

/* river that runs rim to rim across a chunk and spills over the front edge; cx(z) is the centre line, k its wave number, amp its slope factor */
export function riverRim(g, cx, slope, hw, y, m, fall, sx = 1) {
  const lim = d => { let z = 0; while (Math.hypot(cx(z) / sx, z) < g.rad(Math.atan2(z, cx(z) / sx)) * 0.99) z += d * 0.03; return z; }; const z0 = lim(-1), z1 = lim(1), pts = [];
  for (let i = 0; i <= 20; i++) { const z = z0 + i / 20 * (z1 - z0); pts.push([cx(z), y - (i > 19 ? 0.1 : 0), z, hw]); } ribbon(g, pts, m, 160);
  const n = 30, pos = [], uv = [], ix = [], t0 = slope(z1), L = Math.hypot(1, t0); for (let i = 0; i <= n; i++) for (let j = 0; j <= 12; j++) { const t = i / n, u = j / 12 * 2 - 1, k = 1.0 * Math.sqrt(t); pos.push(cx(z1) + u * hw / L + t0 / L * k, y - 0.08 - t * t * 2.2 - t * 0.7, z1 - u * hw * t0 / L + k / L); uv.push(j / 12, t); }
  for (let i = 0; i < n; i++) for (let j = 0; j < 12; j++) { const a = i * 13 + j; ix.push(a, a + 13, a + 1, a + 1, a + 13, a + 14); } const q = new THREE.BufferGeometry(); q.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); q.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); q.setIndex(ix); q.computeVertexNormals(); mesh(q, fall, g, 0, 0, 0, { cast: false, recv: false });
}

/* overlap test between separate groups (creatures and props): prints the vertex count of A that lies inside B, by ray parity */
export function check(name) {
  S.updateMatrixWorld(true); const gs = []; const collect = p => { for (const c of p.children) { if (!c.isGroup || c.userData.nofit) continue; let n = 0; c.traverse(e => { if (e.isMesh && !e.material.transparent) n++; }); if (n >= 2) gs.push(c); } }; collect(S); for (const c of [...S.children]) if (c.isGroup && c.H) { gs.splice(gs.indexOf(c), 1); collect(c); }
  const info = gs.map((g, i) => { const b = new THREE.Box3(), v = [], ms = []; g.traverse(e => { if (!e.isMesh || e.isInstancedMesh || e.material.transparent) return; ms.push(e); const p = e.geometry.attributes.position, st = Math.max(1, Math.floor(p.count / 1200)); for (let k = 0; k < p.count; k += st) { const q = V(p.getX(k), p.getY(k), p.getZ(k)).applyMatrix4(e.matrixWorld); v.push(q); b.expandByPoint(q); } }); return { i, b, v, ms, p: g.position.toArray().map(a => +a.toFixed(1)).join(',') }; });
  let hit = 0; const rc = new THREE.Raycaster(), d = V(0.31, 0.93, 0.17).normalize(); for (const A of info) for (const B of info) { if (A === B || !A.b.intersectsBox(B.b)) continue; const mm = B.ms.map(m => { const c = m.clone(); c.matrixWorld.copy(m.matrixWorld); c.material = new THREE.MeshBasicMaterial({ side: DS }); return c; }); let n = 0, t = 0; const c = A.v.filter(q => B.b.containsPoint(q)), st = Math.max(1, Math.floor(c.length / 250)); for (let k = 0; k < c.length; k += st) { t++; rc.set(c[k], d); if (mm.some(m => rc.intersectObject(m, false).length % 2 === 1)) n++; } if (n) { hit++; console.log(name, 'A', A.p, 'inside B', B.p, n + '/' + t + ' of ' + c.length); } }
  console.log(name, 'groups', gs.length, 'pairs overlapping', hit);
}

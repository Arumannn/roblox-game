import { THREE, mergeGeometries, shared, rng, noise3, fbm, clamp, smooth, mat, glow, mesh, rockGeo, runeGate, hero, lantern, makeRenderer, render, GLSL_NOISE } from './lib.js';

shared.caustic = 0.38; shared.causticColor.set(0x74e8ff);
const R = rng(44);
const renderer = makeRenderer();
renderer.toneMappingExposure = 0.92;
const scene = new THREE.Scene();
const FOG = new THREE.Color(0x053a58);
scene.fog = new THREE.FogExp2(FOG, 0.0135);
const camera = new THREE.PerspectiveCamera(50, 16 / 9, 0.1, 900);
camera.position.set(0.2, 6.2, 15); camera.lookAt(0, 7.0, -20);
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const UP = V(0, 1, 0);

/* ---------- water backdrop ---------- */
const bg = new THREE.Mesh(new THREE.SphereGeometry(500, 64, 40), new THREE.ShaderMaterial({
  side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { f: { value: FOG } },
  vertexShader: `varying vec3 d; void main(){ d=position; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `uniform vec3 f; varying vec3 d; ${GLSL_NOISE}
    void main(){ vec3 n=normalize(d); float h=n.y;
      vec3 c=mix(vec3(0.001,0.022,0.055), f, smoothstep(-0.2,0.02,h));
      c=mix(c, vec3(0.006,0.1,0.19), smoothstep(0.03,0.2,h));
      c=mix(c, vec3(0.015,0.22,0.34), smoothstep(0.18,0.45,h));
      vec2 p=n.xz/(n.y+0.08);
      float w=fbm3(vec3(p*3.2,0.0)); float r=pow(1.0-abs(fbm3(vec3(p*5.0+w*2.5,2.0))-0.5)*2.0,7.0);
      c+=vec3(0.35,0.9,1.0)*r*smoothstep(0.2,0.42,h)*0.3;
      float s=max(dot(n,normalize(vec3(-0.12,0.46,-0.88))),0.0);
      c+=vec3(0.4,0.95,1.0)*(pow(s,22.0)*0.16+pow(s,200.0)*0.5);
      gl_FragColor=vec4(c,1.0); }`
}));
scene.add(bg);
const pm = new THREE.PMREMGenerator(renderer);
{ const s2 = new THREE.Scene(); s2.add(bg.clone()); scene.environment = pm.fromScene(s2, 0.03, 0.1, 1000).texture; scene.environmentIntensity = 0.35; }

/* ---------- light ---------- */
const sun = new THREE.DirectionalLight(0xa8f0ff, 1.9);
sun.position.set(-14, 50, 0); sun.target.position.set(0, 0, -20); sun.castShadow = true;
sun.shadow.mapSize.set(4096, 4096); const sc = sun.shadow.camera; sc.left = -50; sc.right = 50; sc.top = 50; sc.bottom = -45; sc.near = 1; sc.far = 130;
sun.shadow.bias = -0.0004; sun.shadow.normalBias = 0.1;
scene.add(sun, sun.target);
scene.add(new THREE.HemisphereLight(0x46a8e0, 0x14102e, 0.85));
const fill = new THREE.DirectionalLight(0x8f8cff, 0.6); fill.position.set(14, 10, 26); scene.add(fill);

/* ---------- sea floor ---------- */
function height(x, z) {
  const path = 1 - smooth(4, 13, Math.abs(x));
  let h = (fbm(x / 17, 2, z / 17, 4) - 0.45) * 7 * (1 - path * 0.93);
  h += (fbm(x / 4, 5, z / 4, 3) - 0.45) * 0.5 * (1 - path * 0.6);
  return h;
}
{
  const g = new THREE.PlaneGeometry(360, 360, 460, 460); g.rotateX(-Math.PI / 2);
  const p = g.attributes.position, col = new Float32Array(p.count * 3), c = new THREE.Color();
  const sand = new THREE.Color(0xb9b193), dark = new THREE.Color(0x56706a), moss = new THREE.Color(0x2f6e58), rose = new THREE.Color(0x8c5a86);
  for (let i = 0; i < p.count; i++) {
    const x = p.getX(i), z = p.getZ(i) - 60; p.setXYZ(i, x, height(x, z), z);
    c.copy(sand).lerp(dark, smooth(0.45, 0.65, fbm(x / 9, 0, z / 9)));
    c.lerp(moss, smooth(0.55, 0.7, fbm(x / 6, 4, z / 6)) * smooth(3, 8, Math.abs(x)));
    c.lerp(rose, smooth(0.6, 0.74, fbm(x / 5, 8, z / 5)) * smooth(4, 9, Math.abs(x)));
    col.set([c.r, c.g, c.b], i * 3);
  }
  g.setAttribute('color', new THREE.BufferAttribute(col, 3)); g.computeVertexNormals();
  mesh(g, mat(0xffffff, { vc: true, tex: 0.16, scale: 1.1, bump: 1.6, rough: 0.95, ripple: 0.35 }), scene);
}

/* ---------- materials ---------- */
const stone = mat(0x8fa7a4, { tex: 0.36, scale: 0.9, bump: 2 });
const stone2 = mat(0x6b8790, { tex: 0.36, scale: 0.9, bump: 2 });
const pale = mat(0xb9c4b4, { tex: 0.3, scale: 1.0, bump: 1.8 });
const moss = mat(0x3f8a5e, { tex: 0.4, scale: 2.5, bump: 2.5 });
const roof = mat(0x2f7f86, { tex: 0.35, scale: 1.6, bump: 2, rough: 0.6, metal: 0.25 });
const gold = mat(0xd9a94a, { metal: 0.8, rough: 0.4, tex: 0.25, scale: 2 });
const box = (w, h, d, m, parent, x, y, z, ry = 0, bevel = 0.1) => {
  const s = new THREE.Shape(); const a = w / 2 - bevel, b = h / 2 - bevel;
  s.moveTo(-a, -b); s.lineTo(a, -b); s.lineTo(a, b); s.lineTo(-a, b); s.closePath();
  const g = new THREE.ExtrudeGeometry(s, { depth: d - bevel * 2, bevelEnabled: true, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 2 });
  g.translate(0, 0, -(d - bevel * 2) / 2);
  const e = mesh(g, m, parent, x, y, z); e.rotation.y = ry; return e;
};

/* ---------- old road + temple stairs ---------- */
for (let z = 12; z > -19; z -= 1.3) for (let i = -1; i <= 1; i++) {
  if (R() < 0.08 && i !== 0) continue;
  const x = i * 1.3 + (R() - 0.5) * 0.3, zz = z + (R() - 0.5) * 0.3;
  const s = box(1.14 + R() * 0.1, 0.24, 1.08 + R() * 0.1, R() > 0.5 ? stone : pale, scene, x, height(x, zz) + 0.04, zz, (R() - 0.5) * 0.2);
  s.rotation.z = (R() - 0.5) * 0.08;
}
const TZ = -32;
for (let i = 0; i < 9; i++) box(9.6 - i * 0.22, 0.44, 1.0, i % 2 ? pale : stone, scene, 0, 0.2 + i * 0.44, -20.2 - i * 0.82);
box(22, 4.0, 11, stone2, scene, 0, 1.9, TZ - 1.2);
box(23, 0.45, 12, pale, scene, 0, 4.05, TZ - 1.2);
for (const s of [-1, 1]) { box(1.6, 3.2, 8, stone, scene, s * 5.6, 1.5, -24); box(2.0, 0.4, 8.4, pale, scene, s * 5.6, 3.2, -24); }
const PY = 4.28;

/* ---------- rune gate with faint portal ---------- */
const gate = runeGate({ radius: 8.6, width: 1.7, stone: 0x7d9a98, runeColor: 0x6fffe6, k: 3.0, gap: [0.1, 0.23], seed: 12 });
gate.position.set(0, PY + 8.4, TZ - 1); scene.add(gate);
{
  const m = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, 
    vertexShader: `varying vec2 u; void main(){ u=uv*2.0-1.0; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
    fragmentShader: `varying vec2 u; ${GLSL_NOISE} void main(){ float r=length(u), a=atan(u.y,u.x);
      float s=fbm3(vec3(cos(a+r*5.0)*2.2, sin(a+r*5.0)*2.2, r*3.5));
      float k=(smoothstep(0.4,0.75,s)*0.7+pow(max(1.0-r,0.0),2.0)*1.3)*smoothstep(1.0,0.7,r);
      vec3 c=mix(vec3(0.004,0.09,0.13), vec3(0.16,0.85,0.78), clamp(k*0.55,0.0,1.0));
      gl_FragColor=vec4(c, 0.94*smoothstep(1.0,0.86,r)); }` });
  mesh(new THREE.CircleGeometry(7.8, 96), m, scene, 0, PY + 8.4, TZ - 1.2, { cast: false, recv: false });
  const pl = new THREE.PointLight(0x55ffdd, 45, 28, 1.8); pl.position.set(0, PY + 6, TZ + 3); scene.add(pl);
}

/* ---------- sunken city ---------- */
function column(parent, x, y, z, h, broken, r = 0.6) {
  box(r * 3, 0.45, r * 3, stone2, parent, x, y + 0.2, z);
  const cg = new THREE.CylinderGeometry(r, r * 1.15, h, 40, 16); const p = cg.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const px = p.getX(i), py = p.getY(i), pz = p.getZ(i), a = Math.atan2(pz, px);
    if (Math.hypot(px, pz) > 0.01) { const f = 1.05 - 0.09 * Math.sqrt(Math.abs(Math.sin(a * 8))); p.setX(i, px * f); p.setZ(i, pz * f); }
    if (broken && py > h / 2 - 0.02) p.setY(i, py + (noise3(px * 3 + x, 0, pz * 3 + z) - 0.55) * 1.5);
  }
  cg.computeVertexNormals(); mesh(cg, stone, parent, x, y + 0.4 + h / 2, z);
  if (!broken) { box(r * 2.7, 0.3, r * 2.7, pale, parent, x, y + 0.55 + h, z); box(r * 3.2, 0.28, r * 3.2, stone2, parent, x, y + 0.84 + h, z); }
}
for (const s of [-1, 1]) { column(scene, s * 9.4, PY, TZ + 2.2, 8.4, false); column(scene, s * 11.2, PY, TZ - 3.2, 6.2, s > 0); }
column(scene, -6.4, height(-6.4, -4), -4, 3.6, true, 0.55); column(scene, 6.6, height(6.6, -9), -9, 5.4, true, 0.55);
column(scene, -7.2, height(-7.2, -14), -14, 6.4, false, 0.55); column(scene, 7.4, height(7.4, -1), -1, 1.8, true, 0.55);
for (const [x, z, ry, l] of [[7.8, -5, 0.6, 3], [-8.6, -8, -0.5, 2.4], [5.6, 4.5, -0.9, 1.7]]) mesh(new THREE.CylinderGeometry(0.55, 0.55, l, 28), stone, scene, x, height(x, z) + 0.4, z).rotation.set(0, ry, Math.PI / 2);

const winM = glow(0xffc060, 1.9), winC = glow(0x5fe8ff, 1.5);
function windowArch(g, x, y, z, ry, m, s = 1) {
  const sh = new THREE.Shape(); sh.moveTo(-0.3, -0.5); sh.lineTo(0.3, -0.5); sh.lineTo(0.3, 0.2); sh.absarc(0, 0.2, 0.3, 0, Math.PI, false); sh.lineTo(-0.3, -0.5);
  const w = new THREE.Mesh(new THREE.ShapeGeometry(sh), m); w.position.set(x, y, z); w.rotation.y = ry; w.scale.setScalar(s); g.add(w);
}
function tower(x, z, r, h, kind, lean = 0, m = winC) {
  const g = new THREE.Group(); g.position.set(x, height(x, z) - 1, z); g.rotation.z = lean; scene.add(g);
  mesh(new THREE.CylinderGeometry(r, r * 1.12, h, 14), stone2, g, 0, h / 2, 0);
  for (const y of [0.33, 0.66, 1.0]) mesh(new THREE.CylinderGeometry(r * 1.2, r * 1.14, 0.55, 14), pale, g, 0, h * y, 0);
  for (let row = 0; row < 3; row++) for (let i = -2; i <= 2; i++) {
    if (noise3(x + i * 3.1, row * 2.3, z) < 0.4) continue;
    const a = i * 0.45 - Math.atan2(x, -(z - 15)) * 0.6; const rr = r * 1.11 - row * r * 0.035;
    windowArch(g, Math.sin(a) * rr, h * (0.17 + row * 0.3), Math.cos(a) * rr, a, m, r * 0.42);
  }
  if (kind === 'dome') {
    mesh(new THREE.SphereGeometry(r * 1.18, 32, 18, 0, Math.PI * 2, 0, Math.PI / 2), roof, g, 0, h + 0.2, 0).scale.y = 1.15;
    mesh(new THREE.SphereGeometry(r * 0.18, 16, 12), gold, g, 0, h + 0.3 + r * 1.36, 0);
    mesh(new THREE.ConeGeometry(r * 0.08, r * 0.8, 8), gold, g, 0, h + 0.3 + r * 1.8, 0);
  } else if (kind === 'spire') {
    mesh(new THREE.ConeGeometry(r * 1.35, r * 3.2, 14), roof, g, 0, h + r * 1.6, 0);
    mesh(new THREE.SphereGeometry(r * 0.16, 12, 8), gold, g, 0, h + r * 3.25, 0);
  } else for (let i = 0; i < 9; i++) if (noise3(i, x, z) > 0.35) { const a = i / 9 * Math.PI * 2; box(r * 0.45, 0.5 + noise3(i * 2, z, x) * 1.6, r * 0.35, stone, g, Math.sin(a) * r, h + 0.6, Math.cos(a) * r, a); }
}
tower(-19, -36, 3.0, 13, 'dome', 0.04); tower(-26, -26, 2.2, 8, 'broken', -0.09, winM); tower(-27, -50, 3.2, 22, 'spire', -0.02, winM);
tower(-14, -58, 2.6, 24, 'spire', 0.03); tower(-40, -55, 4, 16, 'dome', 0); tower(-18, -19, 1.7, 5, 'broken', 0.14, winM);
tower(19, -38, 3.2, 15, 'dome', -0.05, winM); tower(27, -28, 2.0, 9, 'spire', 0.12); tower(27, -54, 3.0, 23, 'spire', 0.02);
tower(14, -62, 2.4, 19, 'broken', -0.04); tower(42, -52, 4.2, 14, 'dome', 0, winM); tower(18, -20, 1.8, 6, 'broken', -0.16);
tower(-55, -90, 6, 30, 'spire'); tower(52, -95, 7, 26, 'dome'); tower(-34, -105, 5, 36, 'spire', 0, winM); tower(32, -110, 5, 40, 'spire'); tower(3, -120, 9, 24, 'dome');
function arch(x, z, r, h, ry, brokenTop) {
  const g = new THREE.Group(); g.position.set(x, height(x, z), z); g.rotation.y = ry; scene.add(g);
  for (const s of [-1, 1]) { box(1.1, h, 1.2, stone, g, s * r, h / 2, 0); box(1.4, 0.35, 1.5, pale, g, s * r, h + 0.1, 0); }
  const N = 11; for (let i = 0; i < N; i++) { if (brokenTop && i >= 6 && i <= 8) continue;
    const a0 = i / N * Math.PI, a1 = (i + 0.96) / N * Math.PI; const sh = new THREE.Shape(); sh.absarc(0, 0, r + 0.55, a0, a1, false); sh.absarc(0, 0, r - 0.55, a1, a0, true);
    const eg = new THREE.ExtrudeGeometry(sh, { depth: 1.1, bevelEnabled: true, bevelSize: 0.07, bevelThickness: 0.07, bevelSegments: 2 }); eg.translate(0, 0, -0.55);
    mesh(eg, i % 3 ? stone : pale, g, 0, h + 0.25, 0); }
  for (let i = 0; i < 40; i++) { const s = R() > 0.5 ? 1 : -1; mesh(rockGeo(0.14 + R() * 0.18, i + x, 0.5, 2), moss, g, s * r + (R() - 0.5) * 1.1, R() * h, 0.6, { cast: false }).scale.z = 0.5; }
}
arch(-13.5, -13, 3.0, 4.6, 0.45, false); arch(14, -10, 2.6, 4.0, -0.55, true);

/* ---------- coral garden ---------- */
const coralCols = [0xff5f8f, 0xff8a3d, 0xa56bff, 0xffc93c, 0x2fd9c0, 0xff4fc3, 0xe8535a];
const coralM = coralCols.map(c => mat(c, { emissive: new THREE.Color(c).multiplyScalar(0.16), tex: 0.22, scale: 5, bump: 1.2, rough: 0.6 }));
function branchCoral(x, z, s, m) {
  const geos = []; const r = rng(Math.floor(x * 97 + z * 131));
  (function grow(p, dir, len, rad, depth) {
    const mid = p.clone().addScaledVector(dir, len * 0.5).add(V((r() - 0.5) * len * 0.3, 0, (r() - 0.5) * len * 0.3));
    const end = p.clone().addScaledVector(dir, len);
    geos.push(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(p, mid, end), 6, rad, 7));
    const tip = new THREE.SphereGeometry(rad * 1.1, 7, 5); tip.translate(end.x, end.y, end.z); geos.push(tip);
    if (depth > 0) for (let i = 0; i < (depth > 1 ? 3 : 2); i++) {
      const d = dir.clone().add(V((r() - 0.5) * 1.5, r() * 0.5, (r() - 0.5) * 1.5)).normalize();
      grow(end.clone(), d, len * (0.68 + r() * 0.2), rad * 0.72, depth - 1);
    }
  })(V(0, 0, 0), UP.clone(), s * 0.75, s * 0.13, 3);
  const e = mesh(mergeGeometries(geos), m, scene, x, height(x, z) - 0.1, z); return e;
}
function brainCoral(x, z, s, m) {
  const g = new THREE.SphereGeometry(s, 96, 64); const p = g.attributes.position, v = V(0, 0, 0);
  for (let i = 0; i < p.count; i++) { v.fromBufferAttribute(p, i); const n = noise3(v.x * 4 / s + x, v.y * 4 / s, v.z * 4 / s); v.multiplyScalar(1 + 0.11 * Math.abs(Math.sin(n * 26)) - 0.05); p.setXYZ(i, v.x, v.y * 0.72, v.z); }
  g.computeVertexNormals(); mesh(g, m, scene, x, height(x, z) + s * 0.28, z);
}
function tubeSponge(x, z, s, m) {
  for (let i = 0; i < 6; i++) {
    const h = s * (0.8 + R() * 1.8), rr = s * (0.16 + R() * 0.14);
    const pts = []; for (let k = 0; k <= 14; k++) { const t = k / 14; pts.push(new THREE.Vector2(rr * (0.75 + 0.3 * t + 0.14 * Math.sin(t * 9)), t * h)); }
    pts.push(new THREE.Vector2(rr * 1.0, h + 0.02), new THREE.Vector2(rr * 0.72, h - 0.12 * s));
    const e = mesh(new THREE.LatheGeometry(pts, 20), m, scene, x + (R() - 0.5) * s * 1.4, height(x, z) - 0.1, z + (R() - 0.5) * s); e.rotation.set((R() - 0.5) * 0.35, 0, (R() - 0.5) * 0.35); e.material.side = THREE.DoubleSide;
  }
}
function fanCoral(x, z, s, col) {
  const c = document.createElement('canvas'); c.width = c.height = 512; const k = c.getContext('2d'); k.strokeStyle = '#fff'; k.lineCap = 'round';
  const r = rng(Math.floor(x * 31 + z * 17));
  (function grow(px, py, a, len, w, d) { const nx = px + Math.cos(a) * len, ny = py - Math.sin(a) * len; k.lineWidth = w; k.beginPath(); k.moveTo(px, py); k.lineTo(nx, ny); k.stroke();
    if (d > 0) for (const off of [-0.45, 0.05, 0.48]) grow(nx, ny, a + off + (r() - 0.5) * 0.25, len * 0.74, w * 0.66, d - 1); })(256, 505, Math.PI / 2, 130, 20, 5);
  const t = new THREE.CanvasTexture(c); t.anisotropy = 8;
  const m = new THREE.MeshStandardMaterial({ color: col, map: t, alphaTest: 0.4, side: THREE.DoubleSide, emissive: new THREE.Color(col).multiplyScalar(0.3), emissiveMap: t });
  const e = mesh(new THREE.PlaneGeometry(s * 2.4, s * 2.4), m, scene, x, height(x, z) + s * 1.1, z); e.rotation.y = -x * 0.04 + (R() - 0.5) * 0.5;
}
function anemone(x, z, s, m, tipCol) {
  const y = height(x, z);
  mesh(new THREE.CylinderGeometry(s * 0.45, s * 0.6, s * 0.5, 20), m, scene, x, y + s * 0.2, z);
  for (let i = 0; i < 46; i++) {
    const a = R() * 6.3, rr = Math.sqrt(R()) * s * 0.42; const p0 = V(x + Math.cos(a) * rr, y + s * 0.4, z + Math.sin(a) * rr);
    const out = V(Math.cos(a), 0, Math.sin(a)); const p1 = p0.clone().addScaledVector(out, s * 0.25).add(V(0, s * 0.5, 0)), p2 = p0.clone().addScaledVector(out, s * 0.6 + R() * 0.2).add(V((R() - 0.5) * 0.3, s * (0.65 + R() * 0.4), 0));
    mesh(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(p0, p1, p2), 8, s * 0.055, 5), m, scene, 0, 0, 0, { cast: false });
    mesh(new THREE.SphereGeometry(s * 0.085, 8, 6), glow(tipCol, 1.5), scene, p2.x, p2.y, p2.z, { cast: false, recv: false });
  }
}
// rocky outcrops that carry the coral
for (const [x, z, s] of [[-12, 4, 2.2], [11.5, 3, 2.0], [-16, -3, 2.8], [16, -4, 3.0], [-21, -12, 3.2], [22, -13, 3.6], [-9.5, 9, 1.1], [9, 9.5, 1.0]]) {
  const e = mesh(rockGeo(s, x + z, 0.45, 5), stone2, scene, x, height(x, z) + s * 0.15, z); e.scale.y = 0.62;
  for (let i = 0; i < 14; i++) { const a = R() * 6.3; mesh(rockGeo(s * 0.16, i * 3 + x, 0.5, 2), i % 3 ? moss : coralM[i % 7], scene, x + Math.cos(a) * s * 0.8, height(x, z) + s * 0.45 + R() * s * 0.2, z + Math.sin(a) * s * 0.8, { cast: false }).scale.y = 0.5; }
}
branchCoral(-8.8, 5.5, 1.7, coralM[0]); branchCoral(9.2, 6.2, 1.5, coralM[1]); branchCoral(-12.5, -1, 2.2, coralM[2]); branchCoral(13, -1.5, 2.0, coralM[5]);
branchCoral(-6, 9, 0.9, coralM[1]); branchCoral(12, 8, 1.1, coralM[3]); branchCoral(-9.6, -10, 1.6, coralM[6]); branchCoral(10, -13, 1.7, coralM[2]);
branchCoral(-17, -8, 2.4, coralM[1]); branchCoral(18, -9, 2.3, coralM[0]);
brainCoral(-6.8, 4, 0.9, coralM[3]); brainCoral(7.4, 7, 0.8, coralM[2]); brainCoral(11.5, -6, 1.3, coralM[4]); brainCoral(-11, 7.5, 1.1, coralM[6]); brainCoral(-5.4, -10, 0.8, coralM[5]);
tubeSponge(-10, 1.5, 1.2, coralM[3]); tubeSponge(8.6, 1.5, 1.0, coralM[2]); tubeSponge(14, 5, 1.3, coralM[6]); tubeSponge(-13, -9, 1.4, coralM[5]);
fanCoral(-11.4, 3.2, 1.8, 0xff4f7a); fanCoral(11.2, 2.0, 1.9, 0xa56bff); fanCoral(-14.5, -5, 2.3, 0xff8a3d); fanCoral(15.5, -6, 2.4, 0xff5fb0); fanCoral(7.6, -12, 1.4, 0xffc93c);
anemone(-5.6, 7.2, 0.85, coralM[5], 0xffe27a); anemone(5.8, 5.6, 0.95, coralM[1], 0x9ffcff); anemone(-7.8, -0.5, 0.8, coralM[4], 0xff9ad5);
// small coral cushions, starfish, pebbles
for (let i = 0; i < 260; i++) {
  const s = R() > 0.5 ? 1 : -1, x = s * (3 + Math.pow(R(), 1.4) * 20), z = 12 - R() * 34, r = 0.08 + R() * R() * 0.4;
  mesh(rockGeo(r, i, 0.5, 2), R() < 0.55 ? coralM[i % 7] : (R() < 0.5 ? moss : pale), scene, x, height(x, z) + r * 0.3, z, { cast: false }).scale.y = 0.7;
}
for (const [x, z] of [[-3.6, 8], [4, 2], [-4.4, -3], [3.4, 9.5], [4.6, -7]]) {
  const sh = new THREE.Shape(); for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2, rr = i % 2 ? 0.14 : 0.45; i ? sh.lineTo(Math.cos(a) * rr, Math.sin(a) * rr) : sh.moveTo(rr, 0); }
  const g = new THREE.ExtrudeGeometry(sh, { depth: 0.06, bevelEnabled: true, bevelSize: 0.06, bevelThickness: 0.07, bevelSegments: 3 }); g.rotateX(-Math.PI / 2);
  mesh(g, coralM[1], scene, x, height(x, z) + 0.12, z).rotation.y = R() * 3;
}

/* ---------- seagrass + kelp (instanced) ---------- */
{
  const g = new THREE.PlaneGeometry(0.1, 1, 1, 6); g.translate(0, 0.5, 0); const p = g.attributes.position;
  for (let i = 0; i < p.count; i++) { const y = p.getY(i); p.setX(i, p.getX(i) * (1 - y * 0.8) + Math.sin(y * 2.6) * 0.18); p.setZ(i, y * y * 0.25); } g.computeVertexNormals();
  const n = 6000, im = new THREE.InstancedMesh(g, mat(0x3fae74, { emissive: 0x06301e, side: THREE.DoubleSide, tex: 0.3, scale: 1.5, bump: 0 }), n);
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), s = V(1, 1, 1), c = new THREE.Color(); let cx = 0, cz = 0;
  for (let i = 0; i < n; i++) {
    if (i % 30 === 0) { cx = (R() > 0.5 ? 1 : -1) * (3.2 + Math.pow(R(), 1.3) * 22); cz = 13 - R() * 42; }
    const x = cx + (R() - 0.5) * 1.8, z = cz + (R() - 0.5) * 1.8, h = 0.3 + R() * 1.0;
    q.setFromAxisAngle(UP, R() * 6.3); s.set(1, h, 1); im.setMatrixAt(i, m.compose(V(x, height(x, z) - 0.05, z), q, s));
    im.setColorAt(i, c.setHSL(0.38 + R() * 0.12 - 0.06, 0.2, 0.55 + R() * 0.35));
  }
  im.receiveShadow = true; scene.add(im);
}
const kelpM = [mat(0x2f8a4a, { side: THREE.DoubleSide, emissive: 0x08301c, tex: 0.3, scale: 2, bump: 0 }), mat(0x6e8f2c, { side: THREE.DoubleSide, emissive: 0x1d2a06, tex: 0.3, scale: 2, bump: 0 })];
function kelp(x, z, h, seed) {
  const r = rng(seed); const y0 = height(x, z) - 0.2; const ph = r() * 6;
  const at = t => V(x + Math.sin(t * 5 + ph) * 0.7 * t, y0 + t * h, z + Math.cos(t * 4 + ph) * 0.4 * t);
  const curve = new THREE.CatmullRomCurve3(Array.from({ length: 14 }, (_, i) => at(i / 13)));
  mesh(new THREE.TubeGeometry(curve, 60, 0.07, 6), kelpM[seed % 2], scene, 0, 0, 0);
  const blade = new THREE.Shape(); blade.moveTo(0, 0); blade.bezierCurveTo(0.3, 0.45, 0.9, 0.3, 1.6, 0); blade.bezierCurveTo(0.9, -0.12, 0.35, -0.35, 0, 0);
  const bg2 = new THREE.ShapeGeometry(blade, 10); const p = bg2.attributes.position;
  for (let i = 0; i < p.count; i++) { const px = p.getX(i); p.setZ(i, Math.sin(px * 4) * 0.1); p.setY(i, p.getY(i) - px * px * 0.14); } bg2.computeVertexNormals();
  for (let i = 1; i < h * 2.6; i++) { const t = i / (h * 2.6); const l = mesh(bg2, kelpM[seed % 2], scene, 0, 0, 0); l.position.copy(curve.getPoint(t)); l.rotation.set((r() - 0.5) * 0.6, i * 2.4 + r(), 0.35 + r() * 0.5, 'YXZ'); l.scale.setScalar(0.6 + r() * 0.6); }
}
[[-15, 2, 15], [-17.5, -1, 19], [-13.8, 6, 9], [-20, -6, 16], [-11.8, -18, 12], [-23, -15, 20], [16, 1, 14], [18.5, -3, 20], [14.2, 6.5, 8], [21, -10, 17], [12.4, -19, 11], [25, -20, 19]].forEach(([x, z, h], i) => kelp(x, z, h, i + 3));

/* ---------- light posts along the road ---------- */
for (const [x, z] of [[-3, 0], [3.1, -6], [-3.1, -12], [3, -17]]) {
  const y = height(x, z);
  box(0.6, 0.35, 0.6, stone2, scene, x, y + 0.15, z);
  mesh(new THREE.CylinderGeometry(0.1, 0.13, 1.9, 10), stone, scene, x, y + 1.2, z);
  mesh(new THREE.IcosahedronGeometry(0.27, 2), glow(0x6af0d2, 1.5), scene, x, y + 2.4, z, { cast: false, recv: false });
  mesh(new THREE.TorusGeometry(0.32, 0.05, 8, 24), gold, scene, x, y + 2.14, z).rotation.x = Math.PI / 2;
  const pl = new THREE.PointLight(0x55ffd8, 9, 9, 2); pl.position.set(x, y + 2.4, z + 0.3); scene.add(pl);
}

/* ---------- diver ---------- */
{
  const h = hero({ suit: 0xd9712f, cape: 0x8e2438, hat: 0x5a2c1e, boots: 0x3a4a58, helmet: true });
  h.position.set(-0.5, height(-0.5, 1.4) + 0.65, 1.4); h.scale.setScalar(1.15); h.rotation.x = -0.07; scene.add(h);
  const l = lantern(0xffc46b, 3.5); l.position.set(0.45, height(-0.5, 1.4) + 1.4, 1.1); scene.add(l);
  const pl = new THREE.PointLight(0xffb060, 14, 9, 2); pl.position.set(0.55, 2.0, 1.6); scene.add(pl);
}

/* ---------- jellyfish, fish, whale, bubbles, plankton ---------- */
function jelly(x, y, z, s, col) {
  const g = new THREE.Group(); g.position.set(x, y, z); g.scale.setScalar(s); g.rotation.z = (R() - 0.5) * 0.4; scene.add(g);
  const bell = (r, op, k) => new THREE.Mesh(new THREE.SphereGeometry(r, 40, 20, 0, Math.PI * 2, 0, Math.PI * 0.55), new THREE.MeshBasicMaterial({ color: new THREE.Color(col).multiplyScalar(k), transparent: true, opacity: op, side: THREE.DoubleSide, depthWrite: false, blending: THREE.AdditiveBlending }));
  g.add(bell(1, 0.28, 1.4)); const inner = bell(0.55, 0.6, 2.2); inner.position.y = 0.15; g.add(inner);
  const rim = new THREE.Mesh(new THREE.TorusGeometry(0.985, 0.045, 8, 60), glow(col, 2)); rim.rotation.x = Math.PI / 2; rim.position.y = -0.15; g.add(rim);
  for (let i = 0; i < 10; i++) { const a = i / 10 * 6.3; const pts = Array.from({ length: 8 }, (_, k) => V(Math.cos(a) * 0.75 * (1 - k * 0.05) + Math.sin(k * 1.4 + i) * 0.14, -0.15 - k * 0.38, Math.sin(a) * 0.75 * (1 - k * 0.05)));
    g.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 30, 0.022, 4), new THREE.MeshBasicMaterial({ color: new THREE.Color(col).multiplyScalar(1.3), transparent: true, opacity: 0.6, depthWrite: false }))); }
  const pl = new THREE.PointLight(col, 10 * s, 12, 2); g.add(pl);
}
jelly(-10.5, 12.6, -4, 1.3, 0xc58bff); jelly(-14.5, 9.8, -9, 0.8, 0xff86cf); jelly(10.8, 13.4, -6, 1.1, 0x66e8ff); jelly(14.2, 10.2, -12, 0.75, 0xc58bff); jelly(-7, 17.5, -20, 0.9, 0x66e8ff);
function fishGeo() {
  const body = new THREE.SphereGeometry(0.5, 14, 10).toNonIndexed(); body.scale(1, 0.48, 0.24);
  const tail = new THREE.ConeGeometry(0.22, 0.34, 4).toNonIndexed(); tail.rotateZ(-Math.PI / 2); tail.scale(1, 1.2, 0.2); tail.translate(-0.6, 0, 0);
  const fin = new THREE.ConeGeometry(0.12, 0.26, 4).toNonIndexed(); fin.scale(1, 1, 0.15); fin.translate(0, 0.27, 0);
  return mergeGeometries([body, tail, fin]);
}
function school(cx, cy, cz, n, col, dir, spread, s) {
  const im = new THREE.InstancedMesh(fishGeo(), mat(col, { emissive: new THREE.Color(col).multiplyScalar(0.22), rough: 0.35, metal: 0.25, tex: 0.15, bump: 0, noCaustic: true }), n);
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), v = V(0, 0, 0), sc3 = V(0, 0, 0), e = new THREE.Euler();
  for (let i = 0; i < n; i++) {
    const t = i / n - 0.5; v.set(cx + t * spread * 2.4 * dir + (R() - 0.5) * 2, cy + Math.sin(t * 5) * 1.4 + (R() - 0.5) * spread * 0.45, cz + (R() - 0.5) * 3);
    e.set(0, (dir > 0 ? 0 : Math.PI) + (R() - 0.5) * 0.3, (R() - 0.5) * 0.2 - Math.cos(t * 5) * 0.2 * dir); q.setFromEuler(e); sc3.setScalar(s * (0.75 + R() * 0.5));
    im.setMatrixAt(i, m.compose(v, q, sc3));
  }
  scene.add(im);
}
school(-12, 17, -18, 60, 0xffa53a, 1, 6, 0.85); school(14, 17.5, -22, 55, 0xbfe9ff, -1, 6, 0.8); school(8.5, 8, -1, 16, 0xffd23a, -1, 2.2, 0.55); school(-7.5, 7.2, -2, 13, 0x4fd8ff, 1, 2, 0.5); school(30, 27, -70, 80, 0x9fd8e8, -1, 12, 1.1);
{ // distant whale
  const g = new THREE.Group(); g.position.set(17, 44.5, -82); g.rotation.set(0, 0.18, 0.08); g.scale.setScalar(1.15); scene.add(g);
  const m = new THREE.MeshStandardMaterial({ color: 0x1a4a66, roughness: 0.8, emissive: 0x0d3450, fog: false });
  const pts = [[0, -9], [0.8, -8.2], [1.6, -6], [2.9, -2], [3.3, 2], [3.0, 5.5], [2.0, 8], [0, 9]].map(p => new THREE.Vector2(...p));
  const b = mesh(new THREE.LatheGeometry(pts, 40), m, g, 0, 0, 0, { cast: false }); b.rotation.z = -Math.PI / 2; b.scale.z = 0.85;
  const fluke = new THREE.Shape(); fluke.moveTo(0, 0); fluke.quadraticCurveTo(-2.4, 0.5, -4.2, 3); fluke.quadraticCurveTo(-3, 0.4, -2.6, 0); fluke.quadraticCurveTo(-3, -0.4, -4.2, -3); fluke.quadraticCurveTo(-2.4, -0.5, 0, 0);
  const f = mesh(new THREE.ExtrudeGeometry(fluke, { depth: 0.3, bevelEnabled: true, bevelSize: 0.15, bevelThickness: 0.15 }), m, g, -8.4, 0, 0, { cast: false }); f.rotation.x = 1.1;
  for (const s of [-1, 1]) { const fin = mesh(new THREE.SphereGeometry(1, 20, 12), m, g, 2.5, -2.2, s * 2.8, { cast: false }); fin.scale.set(1.2, 0.18, 2.8); fin.rotation.set(s * 0.5, s * 0.7, -0.2); }
}
{ // bubbles
  const bm = new THREE.ShaderMaterial({ transparent: true, depthWrite: false,
    vertexShader: `varying vec3 n,v; void main(){ vec4 wp=modelViewMatrix*instanceMatrix*vec4(position,1.0); v=-wp.xyz; n=normalMatrix*mat3(instanceMatrix)*normal; gl_Position=projectionMatrix*wp; }`,
    fragmentShader: `varying vec3 n,v; void main(){ vec3 N=normalize(n),V=normalize(v); float f=pow(1.0-abs(dot(N,V)),2.0); float s=pow(max(dot(N,normalize(vec3(-0.4,0.6,0.7))),0.0),40.0);
      gl_FragColor=vec4(vec3(0.75,0.98,1.0)*(1.0+s*3.0), clamp(f*0.85+s+0.03,0.0,1.0)); }` });
  const n = 260, im = new THREE.InstancedMesh(new THREE.SphereGeometry(1, 16, 12), bm, n); const m = new THREE.Matrix4(), q = new THREE.Quaternion();
  const srcs = [[-0.3, 3.4, 1.3], [-12, 2, 1], [11.5, 2, 2], [-19, 1, -10], [17, 1, -8], [8, 1, -16]];
  for (let i = 0; i < n; i++) { const [x, y, z] = srcs[i % srcs.length]; const t = R(); const hero1 = i % srcs.length === 0;
    const rr = (0.03 + R() * R() * (hero1 ? 0.09 : 0.2)) * (0.6 + t * 0.7); const v = V(x + Math.sin(t * 12 + i % 6) * (0.25 + t * 0.6) + (R() - 0.5) * 0.3, y + t * (hero1 ? 9 : 18), z + (R() - 0.5) * 0.5);
    im.setMatrixAt(i, m.compose(v, q, V(rr, rr, rr))); }
  scene.add(im);
}
function dot() { const c = document.createElement('canvas'); c.width = c.height = 64; const x = c.getContext('2d'); const g = x.createRadialGradient(32, 32, 0, 32, 32, 32); g.addColorStop(0, '#fff'); g.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = g; x.fillRect(0, 0, 64, 64); return new THREE.CanvasTexture(c); }
for (const [n, col, size, op] of [[1500, 0x9fe8ff, 0.09, 0.55], [260, 0x8affc8, 0.24, 0.9], [90, 0xff9ae0, 0.22, 0.85]]) {
  const a = new Float32Array(n * 3); for (let i = 0; i < n; i++) a.set([(R() - 0.5) * 60, R() * R() * 20 + 0.3, 10 - R() * 48], i * 3);
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(a, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ map: dot(), color: col, size, transparent: true, opacity: op, depthWrite: false, blending: THREE.AdditiveBlending })));
}

/* ---------- light shafts from the surface ---------- */
const rayM = seed => new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide, uniforms: { s: { value: seed } },
  vertexShader: `varying vec2 u; void main(){ u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `uniform float s; varying vec2 u; ${GLSL_NOISE} void main(){ float e=smoothstep(0.0,0.5,u.x)*smoothstep(1.0,0.5,u.x);
    float a=e*(0.4+0.6*vn(vec3(u.x*7.0,s,0.0)))*smoothstep(0.02,0.55,u.y)*smoothstep(1.0,0.82,u.y);
    gl_FragColor=vec4(vec3(0.22,0.75,0.95)*a*0.055,1.0); }` });
for (let i = 0; i < 13; i++) {
  const g = new THREE.PlaneGeometry(2.2 + R() * 4, 56);
  const e = new THREE.Mesh(g, rayM(i * 3.7)); e.position.set(-30 + i * 5 + R() * 3, 22, -12 - R() * 26); e.rotation.z = 0.22 + (i - 6) * 0.018; scene.add(e);
}

const sp = V(-0.12, 0.46, -0.88).normalize().multiplyScalar(450).add(camera.position).project(camera);
render(renderer, scene, camera, { rays: { pos: [sp.x * 0.5 + 0.5, sp.y * 0.5 + 0.5], k: 0.16, th: 0.6, color: 0x7fe8ff }, bloom: [0.55, 0.55, 0.92], sat: 1.14, con: 1.08, vig: 0.34, aoRadius: 0.9 });

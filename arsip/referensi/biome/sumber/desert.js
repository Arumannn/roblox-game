import { Reflector } from 'three/addons/objects/Reflector.js';
import { THREE, mergeGeometries, rng, noise3, fbm, clamp, smooth, mat, glow, mesh, rockGeo, glassMat, runeGate, hero, lantern, makeRenderer, render, GLSL_NOISE } from './lib.js';

const R = rng(21);
const renderer = makeRenderer();
renderer.toneMappingExposure = 0.95;
const scene = new THREE.Scene();
scene.fog = new THREE.FogExp2(0xe08a62, 0.0036);
const camera = new THREE.PerspectiveCamera(46, 16 / 9, 0.1, 900);
camera.position.set(0.4, 6.0, 15.5); camera.lookAt(0, 4.9, -20);

/* ---------- sky ---------- */
const sunDir = new THREE.Vector3(-0.55, 0.2, -0.8).normalize();
const sky = new THREE.Mesh(new THREE.SphereGeometry(600, 64, 40), new THREE.ShaderMaterial({
  side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { sun: { value: sunDir } },
  vertexShader: `varying vec3 d; void main(){ d=position; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `uniform vec3 sun; varying vec3 d; ${GLSL_NOISE}
    void main(){ vec3 n=normalize(d); float h=max(n.y,0.0);
      vec3 c=mix(vec3(0.83,0.24,0.09), vec3(0.93,0.36,0.14), smoothstep(0.0,0.06,h));
      c=mix(c, vec3(0.36,0.14,0.29), smoothstep(0.05,0.18,h));
      c=mix(c, vec3(0.022,0.065,0.22), smoothstep(0.14,0.38,h));
      float s=max(dot(n,sun),0.0);
      c+=vec3(0.9,0.45,0.14)*pow(s,14.0)*0.4 + vec3(1.0,0.75,0.4)*pow(s,160.0)*0.7;
      c+=vec3(1.0,0.9,0.66)*smoothstep(0.99925,0.99955,s)*4.0;
      vec2 p=n.xz/(n.y+0.12);
      float cl=fbm3(vec3(p*vec2(0.9,2.6),0.0))+0.35*fbm3(vec3(p*vec2(3.0,9.0),3.0));
      cl=smoothstep(0.72,0.98,cl)*smoothstep(0.03,0.12,n.y)*(1.0-smoothstep(0.3,0.55,n.y));
      vec3 cc=mix(vec3(0.5,0.16,0.26), vec3(1.0,0.56,0.24), clamp(pow(s,3.0)+0.25,0.0,1.0));
      c=mix(c,cc,cl*0.8);
      float st=step(0.9982,h31(floor(n*420.0)))*smoothstep(0.24,0.4,h); c+=vec3(st*0.55);
      gl_FragColor=vec4(c,1.0); }`
}));
scene.add(sky);
const pm = new THREE.PMREMGenerator(renderer);
{ const s2 = new THREE.Scene(); s2.add(sky.clone()); scene.environment = pm.fromScene(s2, 0.02, 0.1, 1000).texture; scene.environmentIntensity = 0.35; }

/* ---------- light ---------- */
const sun = new THREE.DirectionalLight(0xffa257, 3.3);
sun.position.set(-48, 22, -6); sun.target.position.set(0, 0, -20); sun.castShadow = true;
sun.shadow.mapSize.set(4096, 4096); const sc = sun.shadow.camera; sc.left = -60; sc.right = 60; sc.top = 55; sc.bottom = -40; sc.near = 1; sc.far = 160;
sun.shadow.bias = -0.0004; sun.shadow.normalBias = 0.2; sun.shadow.radius = 2;
scene.add(sun, sun.target);
scene.add(new THREE.HemisphereLight(0x7d8fe8, 0xa4502c, 0.95));
const fill = new THREE.DirectionalLight(0xffd9b0, 0.55); fill.position.set(10, 12, 30); scene.add(fill);

/* ---------- ground ---------- */
const OASIS = new THREE.Vector2(-17, -13);
const flat = (x, z) => {
  const path = 1 - smooth(5, 15, Math.abs(x));
  const plaza = 1 - smooth(12, 22, Math.hypot(x, z + 28));
  const oas = 1 - smooth(8, 14, Math.hypot(x - OASIS.x, z - OASIS.y));
  return Math.max(path * smooth(-60, -40, z), plaza, oas);
};
function dune(x, z, wl, ang, warp) {
  const p = (x * Math.cos(ang) + z * Math.sin(ang)) / wl + fbm(x / 38, 0, z / 38, 3) * warp;
  const t = p - Math.floor(p);
  return t < 0.72 ? Math.pow(t / 0.72, 1.7) : Math.pow((1 - t) / 0.28, 1.25);
}
function height(x, z) {
  const far = smooth(20, 110, Math.hypot(x, z + 10));
  let h = dune(x, z, 30, 0.55, 2.4) * (2.6 + far * 8) * (0.5 + fbm(x / 60, 3, z / 60, 3))
        + dune(x, z, 11, 0.95, 1.6) * 0.55 * smooth(12, 40, Math.hypot(x, z - 10));
  h *= 1 - flat(x, z) * 0.97;
  h += (fbm(x / 7, 9, z / 7, 3) - 0.45) * 0.45;
  const od = Math.hypot((x - OASIS.x) / 1.25, z - OASIS.y);
  h -= (1 - smooth(3.6, 7.0, od)) * 1.3;
  return h;
}
{
  const g = new THREE.PlaneGeometry(520, 520, 620, 620); g.rotateX(-Math.PI / 2);
  const p = g.attributes.position, col = new Float32Array(p.count * 3), c = new THREE.Color();
  const sand = new THREE.Color(0xd8904f), pale = new THREE.Color(0xeeb271), wet = new THREE.Color(0x8a6a3c), grass = new THREE.Color(0x6f8a2e);
  for (let i = 0; i < p.count; i++) {
    let x = p.getX(i), z = p.getZ(i) - 60;
    const h = height(x, z); p.setXYZ(i, x, h, z);
    c.copy(sand).lerp(pale, clamp(h / 7 + fbm(x / 12, 0, z / 12) - 0.4, 0, 1));
    const od = Math.hypot((x - OASIS.x) / 1.25, z - OASIS.y);
    c.lerp(grass, (1 - smooth(5.4, 7.8, od + (noise3(x, 0, z) - 0.5) * 2)) * 0.9);
    c.lerp(wet, 1 - smooth(3.8, 5.4, od));
    col.set([c.r, c.g, c.b], i * 3);
  }
  g.setAttribute('color', new THREE.BufferAttribute(col, 3)); g.computeVertexNormals();
  mesh(g, mat(0xffffff, { vc: true, tex: 0.07, scale: 0.8, bump: 1.25, rough: 0.96, ripple: 0.72 }), scene);
}

/* ---------- materials ---------- */
const stone = mat(0xcf9a68, { tex: 0.3, scale: 1.1, bump: 1.7 });
const stone2 = mat(0xb98054, { tex: 0.3, scale: 1.1, bump: 1.7 });
const pale = mat(0xe3bd8c, { tex: 0.25, scale: 1.2, bump: 1.4 });
const gold = mat(0xf0b84a, { metal: 0.75, rough: 0.34, tex: 0.14, scale: 2, bump: 0.3 });
const teal = mat(0x2f8f93, { tex: 0.18, scale: 1.5 });
const box = (w, h, d, m, parent, x, y, z, ry = 0, bevel = 0.08) => {
  const s = new THREE.Shape(); const a = w / 2 - bevel, b = h / 2 - bevel;
  s.moveTo(-a, -b); s.lineTo(a, -b); s.lineTo(a, b); s.lineTo(-a, b); s.closePath();
  const g = new THREE.ExtrudeGeometry(s, { depth: d - bevel * 2, bevelEnabled: true, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 2 });
  g.translate(0, 0, -(d - bevel * 2) / 2);
  const e = mesh(g, m, parent, x, y, z); e.rotation.y = ry; return e;
};

/* ---------- stone path ---------- */
for (let z = 11; z > -13; z -= 1.15) {
  for (let i = -1; i <= 1; i++) {
    const x = i * 1.15 + (R() - 0.5) * 0.3 + Math.sin(z * 0.16) * 0.3, zz = z + (R() - 0.5) * 0.3;
    const s = box(0.98 + R() * 0.14, 0.22, 0.92 + R() * 0.14, i === 0 ? pale : stone, scene, x, height(x, zz) + 0.03, zz, (R() - 0.5) * 0.18);
    s.rotation.z = (R() - 0.5) * 0.05;
  }
}

/* ---------- plaza + giant hourglass ---------- */
const HG = new THREE.Vector3(0, 0, -27);
const baseY = height(0, -27);
[[11.2, 0.7, stone2], [9.4, 0.7, stone], [7.6, 0.8, pale]].forEach(([r, h, m], i) => {
  mesh(new THREE.CylinderGeometry(r, r + 0.15, h, 12), m, scene, 0, baseY + 0.35 + i * 0.7, HG.z).rotation.y = Math.PI / 12;
});
for (let i = 0; i < 6; i++) box(5.2 - i * 0.1, 0.34, 0.72, i % 2 ? pale : stone, scene, 0, baseY + 0.17 + i * 0.34, HG.z + 13.6 - i * 0.72);
const hg = new THREE.Group(); hg.position.set(0, baseY + 2.15, HG.z); scene.add(hg);
const H0 = 1.1, H1 = 12.9, MID = 7.0;
for (const [y, flip] of [[0, 1], [14.0, -1]]) {
  mesh(new THREE.CylinderGeometry(5.3, 5.3, 0.8, 48), stone, hg, 0, y + 0.4 * 1, 0);
  mesh(new THREE.TorusGeometry(5.35, 0.22, 16, 96), gold, hg, 0, y + 0.4, 0).rotation.x = Math.PI / 2;
  mesh(new THREE.CylinderGeometry(3.4, 4.2, 0.45, 48), gold, hg, 0, y + (flip > 0 ? 1.0 : -0.2), 0).scale.y = flip;
}
for (const a of [0.72, -0.72, Math.PI - 0.72, Math.PI + 0.72]) {
  const x = Math.sin(a) * 4.75, z = Math.cos(a) * 4.75;
  const pts = []; for (let i = 0; i <= 26; i++) { const t = i / 26; pts.push(new THREE.Vector2(0.34 + Math.pow(Math.sin(t * Math.PI * 3), 2) * 0.14, 0.8 + t * 13.2)); }
  mesh(new THREE.LatheGeometry(pts, 24), pale, hg, x, 0, z);
  for (const y of [1.2, 7.4, 13.6]) mesh(new THREE.TorusGeometry(0.46, 0.12, 12, 32), gold, hg, x, y, z).rotation.x = Math.PI / 2;
}
const radiusAt = y => { const t = Math.abs(y - MID) / (MID - H0 - 0.0); return 0.34 + 3.5 * Math.pow(Math.sin(clamp(t, 0, 1) * Math.PI * 0.58), 1.25); };
{
  const pts = []; for (let i = 0; i <= 90; i++) { const y = H0 + (H1 - H0) * i / 90; pts.push(new THREE.Vector2(radiusAt(y), y)); }
  mesh(new THREE.LatheGeometry(pts, 72), glassMat(0xcdeeff, 0.04, 0.5), hg, 0, 0, 0, { cast: false, recv: false }).renderOrder = 3;
  mesh(new THREE.TorusGeometry(0.55, 0.18, 14, 36), gold, hg, 0, MID, 0).rotation.x = Math.PI / 2;
}
const sandGlow = mat(0xffc35c, { emissive: 0xff8a18, ei: 0.3, tex: 0.25, scale: 6, bump: 0.8 });
{ // bottom heap
  const pts = [new THREE.Vector2(0, H0 + 0.02)];
  for (let i = 0; i <= 24; i++) { const y = H0 + 0.05 + i / 24 * 1.7; pts.push(new THREE.Vector2(radiusAt(y) - 0.12, y)); }
  const rTop = radiusAt(H0 + 1.75) - 0.12;
  for (let i = 1; i <= 16; i++) { const t = i / 16; pts.push(new THREE.Vector2(rTop * (1 - t), H0 + 1.75 + Math.pow(t, 1.25) * 1.9)); }
  mesh(new THREE.LatheGeometry(pts, 64), sandGlow, hg, 0, 0, 0, { cast: false });
  // top sand with funnel surface
  const up = [new THREE.Vector2(0, MID + 0.55)];
  for (let i = 1; i <= 24; i++) { const y = MID + 0.55 + i / 24 * 2.9; up.push(new THREE.Vector2(radiusAt(y) - 0.12, y)); }
  const rr = radiusAt(MID + 3.45) - 0.12;
  for (let i = 1; i <= 14; i++) { const t = i / 14; up.push(new THREE.Vector2(rr * (1 - t), MID + 3.45 - Math.sin(t * Math.PI / 2) * 0.9)); }
  mesh(new THREE.LatheGeometry(up, 64), sandGlow, hg, 0, 0, 0, { cast: false });
  mesh(new THREE.CylinderGeometry(0.09, 0.14, MID - H0 - 3.4, 12), glow(0xffb24a, 2.0), hg, 0, H0 + 3.55 + (MID - H0 - 3.4) / 2, 0, { cast: false, recv: false });
}
const hl = new THREE.PointLight(0xffa640, 60, 30, 1.8); hl.position.set(0, baseY + 8, HG.z + 5); scene.add(hl);

/* ---------- rune ring gate behind ---------- */
const gate = runeGate({ radius: 13.2, width: 2.1, stone: 0xb07f5c, runeColor: 0xffd27a, k: 2.6, gap: [0.1, 0.24], seed: 9 });
gate.position.set(0, baseY + 9.4, -40); scene.add(gate);
for (const s of [-1, 1]) {
  const x = s * 9.6;
  box(3.4, 3.2, 3.0, stone2, scene, x, height(x, -40) + 1.4, -40);
  box(4.0, 0.6, 3.6, pale, scene, x, height(x, -40) + 3.1, -40);
}

/* ---------- ruins ---------- */
function column(x, z, h, broken, ry = 0) {
  const g = new THREE.Group(); const y = height(x, z); g.position.set(x, y, z); g.rotation.y = ry; scene.add(g);
  box(2.0, 0.55, 2.0, stone2, g, 0, 0.2, 0);
  const cg = new THREE.CylinderGeometry(0.62, 0.74, h, 56, 24);
  const p = cg.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const px = p.getX(i), py = p.getY(i), pz = p.getZ(i); const a = Math.atan2(pz, px), rr = Math.hypot(px, pz);
    if (rr > 0.01) { const f = 1 - 0.07 * Math.pow(Math.abs(Math.sin(a * 8)), 0.5) + 0.05; const joint = Math.abs(((py + h / 2) % 1.6) - 0.8) > 0.76 ? 0.94 : 1; p.setX(i, px * f * joint); p.setZ(i, pz * f * joint); }
    if (broken && py > h / 2 - 0.02) p.setY(i, py + (noise3(px * 3 + x, 0, pz * 3 + z) - 0.55) * 1.4);
  }
  cg.computeVertexNormals();
  mesh(cg, stone, g, 0, 0.45 + h / 2, 0);
  if (!broken) { box(1.7, 0.35, 1.7, pale, g, 0, 0.6 + h, 0); box(2.0, 0.3, 2.0, stone2, g, 0, 0.92 + h, 0); mesh(new THREE.TorusGeometry(0.66, 0.09, 10, 32), teal, g, 0, h + 0.15, 0).rotation.x = Math.PI / 2; }
  return g;
}
column(-6.2, -2, 4.6, true); column(6.4, -2.5, 2.3, true);
column(-7.6, -13, 6.4, false); column(7.6, -13, 6.4, false);
column(13.5, -20, 4.2, true); column(-13.5, -31, 5, false);
// fallen drum
for (const [x, z, ry, l] of [[8.6, 1.2, 0.7, 2.6], [-9.4, 3.5, -0.4, 1.6]]) {
  const d = mesh(new THREE.CylinderGeometry(0.68, 0.68, l, 32), stone, scene, x, height(x, z) + 0.45, z); d.rotation.set(0, ry, Math.PI / 2);
}
for (let i = 0; i < 46; i++) {
  const s = R() > 0.5 ? 1 : -1, x = s * (3.6 + R() * 13), z = 10 - R() * 24;
  if (Math.hypot(x - OASIS.x, z - OASIS.y) < 8) continue;
  const r = 0.1 + R() * R() * 0.6;
  mesh(rockGeo(r, i, 0.45, 2), R() > 0.5 ? stone : stone2, scene, x, height(x, z) + r * 0.3, z).rotation.set(R() * 3, R() * 3, R() * 3);
}

/* obelisk */
function obelisk(x, z, s) {
  const g = new THREE.Group(); g.position.set(x, height(x, z) - 0.3, z); scene.add(g); g.scale.setScalar(s);
  box(3, 0.8, 3, stone2, g, 0, 0.4, 0);
  mesh(new THREE.CylinderGeometry(0.62, 1.05, 10, 4), pale, g, 0, 5.8, 0).rotation.y = Math.PI / 4;
  mesh(new THREE.ConeGeometry(0.64, 1.2, 4), gold, g, 0, 11.4, 0).rotation.y = Math.PI / 4;
  for (let i = 0; i < 5; i++) { const y = 3.2 + i * 1.35; const hw = (1.05 - (y - 0.8) / 10 * 0.43) * 0.707; const q = new THREE.Mesh(new THREE.PlaneGeometry(0.42, 0.42), glow(0x6ee7ff, 2.2)); q.position.set(0, y, hw + 0.02); q.rotation.z = Math.PI / 4; q.scale.set(i % 2 ? 0.35 : 1, i % 2 ? 1 : 0.35, 1); g.add(q); }
}
obelisk(17.5, -24, 1.0); obelisk(22, -40, 1.25);

/* ---------- oasis: water, palms, tent ---------- */
{
  const w = new Reflector(new THREE.CircleGeometry(1, 128), { textureWidth: 1024, textureHeight: 576, clipBias: 0.003, shader: {
    name: 'water', uniforms: { color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null } },
    vertexShader: `uniform mat4 textureMatrix; varying vec4 vUv; varying vec3 wp; varying vec2 lp; void main(){ lp=position.xy; vUv=textureMatrix*vec4(position,1.0); wp=(modelMatrix*vec4(position,1.0)).xyz; gl_Position=projectionMatrix*viewMatrix*vec4(wp,1.0); }`,
    fragmentShader: `uniform sampler2D tDiffuse; uniform vec3 color; varying vec4 vUv; varying vec3 wp; varying vec2 lp; ${GLSL_NOISE}
      float wav(vec2 p){ return vn(vec3(p*vec2(1.1,2.6),0.0))*0.6+vn(vec3(p*vec2(2.7,6.0),3.0))*0.4; }
      void main(){ vec2 p=wp.xz; float e=0.08; vec2 g=vec2(wav(p+vec2(e,0.0))-wav(p-vec2(e,0.0)), wav(p+vec2(0.0,e))-wav(p-vec2(0.0,e)));
        vec4 uv=vUv; uv.xy+=g*0.07*uv.w; vec3 refl=texture2DProj(tDiffuse,uv).rgb;
        vec3 V=normalize(cameraPosition-wp); float f=0.16+0.6*pow(1.0-max(V.y,0.0),3.0);
        float r=length(lp); vec3 deep=mix(vec3(0.004,0.13,0.17), vec3(0.04,0.42,0.38), smoothstep(0.45,1.0,r));
        vec3 c=mix(deep, refl, f);
        c+=vec3(1.0,0.7,0.4)*pow(max(vn(vec3(p*vec2(1.2,4.5),7.0))-0.68,0.0)*3.0,3.0)*0.45;
        float foam=smoothstep(0.93,0.99,r+(vn(vec3(p*3.0,1.0))-0.5)*0.09); c=mix(c, vec3(0.85,0.8,0.66), foam*0.55);
        gl_FragColor=vec4(c,1.0); }` } });
  w.rotation.x = -Math.PI / 2; w.scale.set(6.6, 5.3, 1); w.position.set(OASIS.x, -0.42, OASIS.y); scene.add(w);
}
function leafGeo(len, wid) {
  const geos = []; const N = 22;
  const spine = t => new THREE.Vector3(t * len, Math.sin(t * Math.PI * 0.72) * len * 0.28 - t * t * len * 0.22, 0);
  const sp = new THREE.TubeGeometry(new THREE.CatmullRomCurve3(Array.from({ length: 12 }, (_, i) => spine(i / 11))), 24, 0.045, 5); geos.push(sp.toNonIndexed());
  for (let i = 1; i < N; i++) for (const s of [-1, 1]) {
    const t = i / N, a = spine(t), l = wid * Math.sin(t * Math.PI * 0.9 + 0.25);
    const b = spine(Math.min(1, t + 0.11)); b.z += s * l; b.y -= l * 0.42;
    const c = spine(Math.min(1, t + 0.05));
    const g = new THREE.BufferGeometry(); const v = [a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z];
    g.setAttribute('position', new THREE.Float32BufferAttribute(v, 3)); g.computeVertexNormals();
    g.setAttribute('uv', new THREE.Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2)); geos.push(g);
  }
  return mergeGeometries(geos);
}
const leafM = [mat(0x4f9a35, { side: THREE.DoubleSide, emissive: 0x17350a, tex: 0.2, scale: 4, bump: 0 }), mat(0x6fae2f, { side: THREE.DoubleSide, emissive: 0x233f08, tex: 0.2, scale: 4, bump: 0 })];
const trunkM = mat(0x8b5a34, { tex: 0.35, scale: 3, bump: 1.5 });
function palm(x, z, h, lean, seed) {
  const r = rng(seed); const y = height(x, z) - 0.2;
  const curve = new THREE.QuadraticBezierCurve3(new THREE.Vector3(x, y, z), new THREE.Vector3(x + lean * 0.25, y + h * 0.6, z), new THREE.Vector3(x + lean, y + h, z + lean * 0.2));
  for (let i = 0; i < 24; i++) { const t = i / 24, p = curve.getPoint(t + 0.02), tan = curve.getTangent(t + 0.02); const rr = 0.34 - t * 0.14; const s = mesh(new THREE.CylinderGeometry(rr * 1.12, rr * 0.88, h / 22, 12), trunkM, scene, p.x, p.y, p.z); s.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), tan); }
  const top = curve.getPoint(1);
  for (let i = 0; i < 11; i++) { const l = mesh(leafGeo(3.2 + r() * 1.2, 0.85), leafM[i % 2], scene, top.x, top.y + 0.1, top.z); l.rotation.set((r() - 0.5) * 0.3, i / 11 * Math.PI * 2 + r() * 0.4, 0.05 + r() * 0.4, 'YXZ'); }
  for (let i = 0; i < 4; i++) mesh(new THREE.SphereGeometry(0.24, 16, 12), mat(0x9a5a22), scene, top.x + Math.cos(i * 1.7) * 0.3, top.y - 0.25, top.z + Math.sin(i * 1.7) * 0.3);
}
palm(-23.5, -15, 8.6, 2.0, 2); palm(-20.5, -20.5, 10, -1.2, 3); palm(-16.5, -23, 7, 1.4, 4); palm(-24, -7.5, 6, 1.6, 6); palm(-13.2, -6.5, 4.2, -0.8, 8);
for (let i = 0; i < 90; i++) {
  const a = R() * Math.PI * 2, d = 1.05 + R() * 0.3; const x = OASIS.x + Math.cos(a) * 6.3 * d, z = OASIS.y + Math.sin(a) * 5.1 * d;
  mesh(new THREE.SphereGeometry(0.09, 8, 6), mat([0xff6fa0, 0xfff2e0, 0xffc93c][i % 3], { emissive: [0x501020, 0x444036, 0x503800][i % 3] }), scene, x, height(x, z) + 0.28, z, { cast: false });
}
// instanced grass, dry tufts, flowers
function blades(n, place, color, emissive, h0, h1, wid) {
  const g = new THREE.ConeGeometry(wid, 1, 3, 3); g.translate(0, 0.5, 0);
  const p = g.attributes.position; for (let i = 0; i < p.count; i++) p.setX(i, p.getX(i) + p.getY(i) * p.getY(i) * 0.3); g.computeVertexNormals();
  const im = new THREE.InstancedMesh(g, mat(color, { emissive, tex: 0.25, scale: 2, bump: 0 }), n);
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), s = new THREE.Vector3(), v = new THREE.Vector3(), c = new THREE.Color();
  for (let i = 0; i < n; i++) {
    const [x, z, k = 1] = place(i); const h = (h0 + R() * (h1 - h0)) * k;
    e.set((R() - 0.5) * 0.9, R() * 6.3, (R() - 0.5) * 0.9); q.setFromEuler(e); s.set(k, h, k); v.set(x, height(x, z) - 0.05, z);
    im.setMatrixAt(i, m.compose(v, q, s)); im.setColorAt(i, c.setScalar(0.75 + R() * 0.55));
  }
  im.castShadow = true; im.receiveShadow = true; scene.add(im);
}
const shore = (d0, d1) => () => { const a = R() * Math.PI * 2, d = d0 + Math.pow(R(), 1.6) * (d1 - d0); return [OASIS.x + Math.cos(a) * 6.5 * d, OASIS.y + Math.sin(a) * 5.25 * d]; };
blades(2600, shore(1.03, 1.42), 0x5f9a2c, 0x15300a, 0.25, 0.8, 0.05);
blades(1400, shore(1.05, 1.55), 0x96b23a, 0x283006, 0.15, 0.5, 0.045);
for (let t = 0; t < 130; t++) {
  let x, z; do { x = (R() - 0.5) * 56; z = 12 - R() * 46; } while (Math.abs(x) < 3 || Math.hypot(x, z + 27) < 12.5 || Math.hypot(x - OASIS.x, z - OASIS.y) < 9);
  blades(11, () => [x + (R() - 0.5) * 0.45, z + (R() - 0.5) * 0.45], 0xc89a3e, 0x2c1a02, 0.2, 0.62, 0.03);
}
for (let i = 0; i < 26; i++) { const [x, z] = shore(1.08, 1.4)(); for (let k = 0; k < 7; k++) { const l = mesh(leafGeo(0.9 + R() * 0.6, 0.3), leafM[k % 2], scene, x, height(x, z) + 0.05, z); l.rotation.set(0, k / 7 * 6.3 + R(), 0.45 + R() * 0.45, 'YXZ'); } }
const cactusM = mat(0x4d8a47, { tex: 0.2, scale: 3, bump: 0.8, emissive: 0x0c2410 });
for (const [x, z, s] of [[16, 2, 1], [-19, 6, 0.9], [-12, 8.5, 0.55], [19, -54, 1.4]]) {
  const g = new THREE.Group(); g.position.set(x, height(x, z), z); g.scale.setScalar(s); g.rotation.y = R() * 6.3; scene.add(g);
  mesh(new THREE.CapsuleGeometry(0.42, 2.6, 8, 20), cactusM, g, 0, 1.6, 0);
  for (const [sx, y] of [[1, 1.4], [-1, 1.95]]) { mesh(new THREE.CapsuleGeometry(0.22, 0.6, 6, 14), cactusM, g, sx * 0.62, y, 0).rotation.z = Math.PI / 2; mesh(new THREE.CapsuleGeometry(0.24, 0.9, 6, 14), cactusM, g, sx * 0.95, y + 0.55, 0); }
  mesh(new THREE.SphereGeometry(0.14, 12, 8), mat(0xff5d8f, { emissive: 0x5a1030 }), g, 0, 3.35, 0);
}
// caravan stall with striped awning
{
  const g = new THREE.Group(); const x = 11.4, z = -4.5; g.position.set(x, height(x, z), z); g.rotation.y = -0.35; scene.add(g);
  const wood = mat(0x74482a, { tex: 0.3, scale: 3 });
  for (const sx of [-2, 2]) for (const sz of [-1.3, 1.3]) mesh(new THREE.CylinderGeometry(0.11, 0.13, sz > 0 ? 2.7 : 3.3, 10), wood, g, sx, (sz > 0 ? 2.7 : 3.3) / 2, sz);
  for (let i = 0; i < 8; i++) {
    const c = mat(i % 2 ? 0xf2e2c4 : 0xc8423a, { side: THREE.DoubleSide, tex: 0.1, scale: 4 });
    const a = box(0.57, 0.08, 3.15, c, g, -2.0 + i * 0.57, 3.05, 0, 0, 0.03); a.rotation.x = 0.225;
    mesh(new THREE.CircleGeometry(0.285, 16, Math.PI, Math.PI), c, g, -2.0 + i * 0.57, 2.66, 1.56);
  }
  box(3.6, 0.9, 1.0, wood, g, 0, 0.45, 0.6);
  for (let i = 0; i < 6; i++) { const pts = [[0, 0], [0.22, 0.04], [0.32, 0.3], [0.2, 0.56], [0.11, 0.66], [0.17, 0.76]].map(p => new THREE.Vector2(...p)); mesh(new THREE.LatheGeometry(pts, 24), mat([0xb5562e, 0x2f8f93, 0xd9a23c][i % 3], { rough: 0.45, side: THREE.DoubleSide }), g, -1.4 + i * 0.56, 0.9, 0.6).scale.setScalar(0.75 + R() * 0.3); }
  for (const [px, pz, s] of [[2.8, 0.8, 1.6], [3.4, -0.3, 1.1], [-2.7, 1.1, 1.0]]) { const pts = [[0, 0], [0.22, 0.02], [0.38, 0.34], [0.24, 0.66], [0.13, 0.74], [0.2, 0.86]].map(p => new THREE.Vector2(...p)); mesh(new THREE.LatheGeometry(pts, 32), mat(0xb8653a, { side: THREE.DoubleSide }), g, px, 0, pz).scale.setScalar(s); }
}

/* lantern posts along the path */
for (const [x, z] of [[-3.1, 4], [3.3, -1.5], [-3.2, -8], [3.2, -11]]) {
  const y = height(x, z);
  box(0.5, 0.35, 0.5, stone2, scene, x, y + 0.15, z);
  mesh(new THREE.CylinderGeometry(0.07, 0.09, 1.8, 8), mat(0x4a3322, { metal: 0.4 }), scene, x, y + 1.2, z);
  const l = lantern(0xffc063, 3.2); l.position.set(x, y + 2.3, z); l.scale.setScalar(1.3); scene.add(l);
  const pl = new THREE.PointLight(0xffa640, 7, 7, 2); pl.position.set(x, y + 2.3, z + 0.2); scene.add(pl);
}

/* ---------- floating blocks pouring sand (time magic) ---------- */
const fallMat = new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, side: THREE.DoubleSide,
  vertexShader: `varying vec2 u; void main(){ u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `varying vec2 u; ${GLSL_NOISE} void main(){ float s=vn(vec3(u.x*38.0,u.y*5.0,0.0)); float a=smoothstep(0.0,0.75,u.y)*(0.45+0.55*s);
    gl_FragColor=vec4(mix(vec3(0.75,0.33,0.08),vec3(1.0,0.66,0.25),s), clamp(a*1.25,0.0,1.0)); }`
});
function floater(x, y, z, s, fall) {
  const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = R() * 0.6 - 0.3; scene.add(g);
  const rk = mesh(rockGeo(1.5 * s, x + 7, 0.4, 4), stone2, g, 0, -0.9 * s, 0); rk.scale.set(1.15, 0.9, 1);
  box(3.0 * s, 0.6 * s, 2.4 * s, pale, g, 0, 0.1 * s, 0);
  column2(g, -0.7 * s, 0.4 * s, s);
  box(0.9 * s, 0.55 * s, 0.8 * s, stone, g, 0.7 * s, 0.68 * s, 0.1, 0.4);
  if (fall) { const c = new THREE.CylinderGeometry(0.22 * s, 0.6 * s, fall, 16, 1, true); mesh(c, fallMat, scene, x + 0.9 * s, y - fall / 2 - 0.1, z + 1.0 * s, { cast: false, recv: false }); }
}
function column2(g, x, y, s) { mesh(new THREE.CylinderGeometry(0.28 * s, 0.32 * s, 1.5 * s, 20), stone, g, x, y + 0.65 * s, 0); box(0.8 * s, 0.22 * s, 0.8 * s, pale, g, x, y + 1.5 * s, 0); }
floater(-15.5, 14.2, -36, 1.25, 12); floater(17, 16.5, -40, 1.5, 14); floater(11.6, 10.6, -24, 0.75, 8.4); floater(-22, 21, -52, 1.0, 16);

/* ---------- distant pyramids + mesas ---------- */
for (const [x, z, s] of [[-78, -175, 36], [-40, -205, 24], [95, -185, 30]]) {
  const m = mat(0xc98a62, { tex: 0.18, scale: 0.15, bump: 3 });
  for (let i = 0; i < 14; i++) box(s * (1 - i / 14), s * 0.062, s * (1 - i / 14), m, scene, x, height(x, z) + i * s * 0.06, z, 0.78, s * 0.004);
  mesh(new THREE.ConeGeometry(s * 0.052, s * 0.06, 4), glow(0xffd27a, 1.6), scene, x, height(x, z) + s * 0.86, z).rotation.y = 0.78 + Math.PI / 4;
}
for (const [x, z, s] of [[60, -120, 9], [72, -100, 6], [-100, -110, 11], [-70, -90, 6], [40, -230, 14]]) {
  const m1 = mat(0x9c4f3c, { tex: 0.3, scale: 0.25, bump: 4 }), m2 = mat(0xc07450, { tex: 0.3, scale: 0.25, bump: 4 });
  let y = height(x, z) - 1;
  for (let i = 0; i < 6; i++) { const hh = s * (i === 0 ? 0.7 : 0.3 + R() * 0.12), rr = s * (i === 0 ? 1.15 : 0.82 - i * 0.04 + R() * 0.12);
    const c = new THREE.CylinderGeometry(rr * 0.93, i === 0 ? rr * 1.35 : rr, hh, 40, 6); const p = c.attributes.position;
    for (let k = 0; k < p.count; k++) { const px = p.getX(k), pz = p.getZ(k); const f = 0.78 + 0.45 * fbm(Math.atan2(pz, px) * 2.6 + x, p.getY(k) * 0.3 + i, 0); p.setX(k, px * f); p.setZ(k, pz * f); }
    c.computeVertexNormals(); mesh(c, i % 2 ? m2 : m1, scene, x, y + hh / 2, z); y += hh; }
}

/* ---------- traveller ---------- */
{
  const h = hero({ suit: 0x2c6f86, cape: 0xd9552f, hat: 0xf3e3c3, scarf: 0x1f9a94, skin: 0xd9996c });
  h.position.set(-0.55, height(-0.55, 1.6) + 0.12, 1.6); h.rotation.y = -0.05; h.scale.setScalar(1.12); scene.add(h);
}

/* ---------- motes, birds, glow ---------- */
function dot(color) { const c = document.createElement('canvas'); c.width = c.height = 64; const x = c.getContext('2d'); const g = x.createRadialGradient(32, 32, 0, 32, 32, 32); g.addColorStop(0, color); g.addColorStop(1, 'rgba(0,0,0,0)'); x.fillStyle = g; x.fillRect(0, 0, 64, 64); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; }
function motes(n, fn, size, color, op = 0.8) {
  const a = new Float32Array(n * 3); for (let i = 0; i < n; i++) a.set(fn(i), i * 3);
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(a, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ map: dot(color), size, transparent: true, depthWrite: false, opacity: op, blending: THREE.AdditiveBlending })));
}
motes(700, () => [(R() - 0.5) * 50, R() * R() * 12 + 0.3, 8 - R() * 45], 0.14, 'rgba(255,215,150,1)');
motes(420, i => { const a = i * 0.11, r = 5.6 + Math.sin(i * 0.7) * 0.8 + R(); return [Math.cos(a) * r, baseY + 3 + (i / 420) * 15 + R(), HG.z + Math.sin(a) * r]; }, 0.3, 'rgba(255,200,90,1)', 0.95);
const birdM = new THREE.MeshBasicMaterial({ color: 0x3a2340, side: THREE.DoubleSide, fog: false });
for (let i = 0; i < 9; i++) {
  const s = new THREE.Shape(); s.moveTo(-1, 0.25); s.quadraticCurveTo(-0.5, 0.45, 0, 0); s.quadraticCurveTo(0.5, 0.45, 1, 0.25); s.quadraticCurveTo(0.5, 0.25, 0, -0.18); s.quadraticCurveTo(-0.5, 0.25, -1, 0.25);
  const b = new THREE.Mesh(new THREE.ShapeGeometry(s), birdM); b.position.set(30 + i * 3.4 + R() * 3, 33 + R() * 7, -90); b.scale.setScalar(0.8 + R() * 0.5); b.rotation.z = (R() - 0.5) * 0.4; scene.add(b);
}

const sp = sunDir.clone().multiplyScalar(500).add(camera.position).project(camera);
render(renderer, scene, camera, { rays: { pos: [sp.x * 0.5 + 0.5, sp.y * 0.5 + 0.5], k: 0.8, th: 0.7, color: 0xffc080 }, bloom: [0.42, 0.55, 0.93], sat: 1.05, con: 1.03, vig: 0.22, aoRadius: 0.9 });

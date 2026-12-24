// Shared parts for the "keren dan indah" pictures: atmosphere pass (sky, fog, volumetric clouds), chiselled rock, needles, cloth, capes.
import * as K from './kit.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { GTAOPass } from 'three/addons/postprocessing/GTAOPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { SMAAPass } from 'three/addons/postprocessing/SMAAPass.js';
import { W, H, makeRenderer } from './lib.js';
export * from './kit.js'; export { W, H };
const { THREE, S, V, col, mesh, mat, glow, group, rng, fbm, noise3, clamp, smooth, GLSL_NOISE, mergeGeometries } = K;
const DS = THREE.DoubleSide;

/* ---------- material: lib.mat + a second colour on upward faces (grass, snow) + strata ---------- */
export function kmat(color, o = {}) {
  const m = mat(color, o); const base = m.onBeforeCompile; const { top = null, tk = [0.5, 0.75], strata = 0, ss = 1, rim = 0, rimC = 0xffffff, topRough = null } = o;
  m.onBeforeCompile = sh => { base(sh); sh.uniforms.kTop = { value: col(top ?? 0) }; sh.uniforms.kT = { value: new THREE.Vector3(tk[0], tk[1], top == null ? 0 : 1) }; sh.uniforms.kS = { value: new THREE.Vector2(strata, ss) }; sh.uniforms.kR = { value: col(rimC).multiplyScalar(rim) };
    sh.fragmentShader = sh.fragmentShader.replace('uniform vec3 uCausticColor;', 'uniform vec3 uCausticColor, kTop, kT, kR; uniform vec2 kS;')
      .replace('#include <roughnessmap_fragment>', `{ float s=vn(vec3(vWPos.xz*0.15*kS.y,vWPos.y*2.2*kS.y)); diffuseColor.rgb*=1.0+(s-0.5)*kS.x; float n=vWNor.y+(fbm3(vWPos*1.7*kS.y)-0.5)*0.5; diffuseColor.rgb=mix(diffuseColor.rgb,kTop*(0.82+0.36*fbm3(vWPos*2.3*kS.y)),smoothstep(kT.x,kT.y,n)*kT.z); }
        #include <roughnessmap_fragment>`)
      .replace('#include <opaque_fragment>', `outgoingLight += kR*pow(1.0-abs(dot(normalize(vNormal),normalize(vViewPosition))),3.0);\n#include <opaque_fragment>`); };
  const ck = m.customProgramCacheKey(); m.customProgramCacheKey = () => 'k' + ck; return m;
}
export const metal = (c, o = {}) => mat(c, { metal: 0.9, rough: 0.32, tex: 0.12, scale: 5, bump: 0.25, ...o });
export const GOLD = 0xd9a441;

/* ---------- chiselled geometry ---------- */
// rings: [[y, radius], ...] top to bottom, irregular polygon, flat shaded
export function shardGeo(rings, sides, r, o = {}) {
  const { jit = 0.22, lean = [0, 0], tilt = 0.25 } = o; const a0 = r() * 6.28; const an = Array.from({ length: sides }, (_, i) => a0 + (i + (r() - 0.5) * 0.7) / sides * 6.2832), rr = an.map(() => 1 - r() * jit); const y0 = rings[0][0], y1 = rings[rings.length - 1][0]; const ta = r() * 6.28;
  const P = rings.map(([y, R], k) => an.map((a, i) => { const t = (y0 - y) / (y0 - y1), q = R * rr[i] * (1 + (r() - 0.5) * 0.12); return V(Math.cos(a) * q + lean[0] * t, y + (k < 2 ? Math.cos(a - ta) * R * tilt : (r() - 0.5) * R * 0.5), Math.sin(a) * q + lean[1] * t); }));
  const pos = [], tri = (a, b, c) => pos.push(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z); const ct = P[0].reduce((s, p) => s.add(p), V(0, 0, 0)).multiplyScalar(1 / sides);
  for (let i = 0; i < sides; i++) { const j = (i + 1) % sides; tri(P[0][j], P[0][i], ct); for (let k = 0; k < P.length - 1; k++) { tri(P[k][i], P[k][j], P[k + 1][i]); tri(P[k][j], P[k + 1][j], P[k + 1][i]); } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.computeVertexNormals(); return g;
}
export const moved = (g, x, y, z, ry = 0) => { if (ry) g.rotateY(ry); g.translate(x, y, z); return g; };
// floating island: cluster of long prisms, longest in the middle. h(x,z) = top height
export function crag(parent, x, y, z, R0, L, seed, m, o = {}) {
  const r = rng(seed), { n = 70, sx = 1, sz = 1, h = () => 0, pw = 1.3, top = 0.12 } = o; const gs = [];
  for (let i = 0; i < n; i++) { const q = Math.sqrt((i + 0.5) / n), a = i * 2.39996 + r() * 0.5; const px = Math.cos(a) * q * R0 * sx, pz = Math.sin(a) * q * R0 * sz; const s = R0 / Math.sqrt(n) * (1.5 + r() * 0.7); const l = L * (Math.pow(1 - q * 0.92, pw) * (0.75 + r() * 0.5) + 0.12); const t = h(px, pz) + (r() - 0.5) * R0 * top - q * q * R0 * 0.04; gs.push(moved(shardGeo([[t, s * 0.8], [t - s * 0.25, s], [t - l * 0.45, s * 0.8], [t - l * 0.8, s * 0.42], [t - l, s * 0.05]], 5 + Math.floor(r() * 3), r, { lean: [-px * 0.45, -pz * 0.45], tilt: 0.1 }), px, 0, pz)); }
  const e = mesh(mergeGeometries(gs), m, parent, x, y, z); return e;
}
/* ---------- needle tower: stacked octagons, blade buttresses, slit lights, long spire ---------- */
export function needle(p, x, y, z, h, r, o = {}) {
  const { stone, trim = metal(GOLD), roof, light = 0xffd08a, k = 3, tiers = 4, fins = 4, ry = 0.3927, spire = 1.0, seg = 8, slits = true, tip = true } = o; const g = group(p, x, y, z, ry); const L = glow(light, k); const st = [], tr = [], rf = [], li = []; let yy = 0, rr = r;
  for (let i = 0; i < tiers; i++) { const hh = h * [0.36, 0.27, 0.21, 0.16, 0.1][i] * (tiers < 4 ? 1.25 : 1), r2 = rr * 0.86; st.push(moved(new THREE.CylinderGeometry(r2, rr, hh, seg, 1).toNonIndexed(), 0, yy + hh / 2, 0)); tr.push(moved(new THREE.CylinderGeometry(r2 * 1.16, r2 * 1.02, r * 0.1, seg).toNonIndexed(), 0, yy + hh, 0));
    const ap = Math.cos(Math.PI / seg);
    if (slits) for (let f = 0; f < seg; f++) if ((f + i) % 2 === 0) { const a = (f + 0.5) / seg * 6.2832, d = (rr + r2) / 2 * ap; const b = new THREE.BoxGeometry(r * 0.09, hh * 0.52, r * 0.05); b.translate(0, 0, d); b.rotateY(a); b.translate(0, yy + hh * 0.52, 0); li.push(b); }
    if (i < tiers - 1 || fins > 4) for (let f = 0; f < fins; f++) { const a = f / fins * 6.2832 ; const s = new THREE.Shape(); s.moveTo(rr * 0.9, 0); s.lineTo(rr * 1.42, 0); s.lineTo(rr * 1.36, hh * 0.72); s.lineTo(rr * 1.22, hh * 1.32); s.lineTo(rr * 1.1, hh * 0.86); s.lineTo(r2 * 0.95, hh * 0.8); s.closePath(); const b = new THREE.ExtrudeGeometry(s, { depth: rr * 0.16, bevelEnabled: false }); b.translate(0, yy, -rr * 0.08); b.rotateY(a); st.push(b); }
    yy += hh; rr = r2 * 0.88; }
  const sh = h * 0.62 * spire; const c = new THREE.ConeGeometry(rr * 1.18, sh, seg, 1).toNonIndexed(); c.translate(0, yy + sh / 2, 0); rf.push(c); const u = q => { q.deleteAttribute('uv'); return q; };
  const M = (a, m) => { if (a.length) { const q = mergeGeometries(a.map(b => u(b.index ? b.toNonIndexed() : b))); q.computeVertexNormals(); mesh(q, m, g); } };
  M(st, stone); M(tr, trim); M(rf, roof ?? stone); if (li.length) M(li, L); if (tip) mesh(new THREE.ConeGeometry(rr * 0.12, sh * 0.5, 6), trim, g, 0, yy + sh * 1.12, 0); g.topY = yy + sh * 1.3; return g;
}
/* ---------- broken ring gate, sharper: dark stone, gold edges, slit runes, blade spikes ---------- */
export function bladeGate(p, R0, w, o = {}) {
  const { stone, trim = metal(GOLD), rune = 0x7fe8ff, k = 4, gap = [0.13, 0.2], n = 36, d = w * 0.8, seed = 3, spikes = true } = o; const r = rng(seed), g = group(p); const step = 6.2832 / n;
  for (let i = 0; i < n; i++) { const a = i * step, f = i / n; const inGap = f >= gap[0] && f < gap[1]; const pc = group(g); if (inGap) { if (r() < 0.35) continue; const q = 1 + 0.10 + r() * 0.12; pc.position.set(Math.cos(a) * R0 * (q - 1), Math.sin(a) * R0 * (q - 1), (r() - 0.5) * w); pc.rotation.z = (r() - 0.5) * 0.06; }
    mesh(K.ringSegment(R0 - w / 2, R0 + w / 2, a + 0.006, a + step - 0.006, d), stone, pc); mesh(K.ringSegment(R0 - w * 0.62, R0 - w * 0.5, a + 0.004, a + step - 0.004, d * 1.25), trim, pc);
    const mid = a + step / 2; const s = new THREE.BoxGeometry(w * 0.46, w * 0.09, 0.05); s.translate(R0, 0, d / 2 + 0.17); s.rotateZ(mid); mesh(s, glow(rune, k), pc, 0, 0, 0, { cast: false }); if (i % 3 === 0) for (const q of [-1, 1]) { const c = new THREE.BoxGeometry(w * 0.2, w * 0.07, 0.05); c.rotateZ(q * 0.9); c.translate(R0 + w * 0.12, q * w * 0.13, d / 2 + 0.17); c.rotateZ(mid); mesh(c, glow(rune, k), pc, 0, 0, 0, { cast: false }); }
    if (spikes && i % 6 === 0 && !inGap) { const L = w * (i % 12 === 0 ? 3.2 : 1.9); const c = new THREE.ConeGeometry(w * 0.34, L, 4); c.rotateZ(-Math.PI / 2); c.scale(1, 1, 0.5); c.translate(R0 + w * 0.5 + L / 2, 0, 0); c.rotateZ(a); mesh(c.toNonIndexed(), stone, pc).geometry.computeVertexNormals(); } }
  return g;
}
/* ---------- cloth sheet: f(u,v) -> [x,y,z], u -1..1, v 0..1 ---------- */
export function cloth(p, f, m, o = {}) {
  const { nu = 90, nv = 90, color = null, thick = 0.012 } = o; const pos = [], c = [], ix = [], q = new THREE.Color(); const P = [];
  for (let j = 0; j <= nv; j++) for (let i = 0; i <= nu; i++) P.push(V(...f(i / nu * 2 - 1, j / nv))); const I = (i, j) => j * (nu + 1) + i;
  const put = s => { for (let j = 0; j <= nv; j++) for (let i = 0; i <= nu; i++) { const a = P[I(Math.max(i - 1, 0), j)], b = P[I(Math.min(i + 1, nu), j)], d = P[I(i, Math.max(j - 1, 0))], e = P[I(i, Math.min(j + 1, nv))]; const n = b.clone().sub(a).cross(e.clone().sub(d)).normalize().multiplyScalar(s * thick / 2); const w = P[I(i, j)]; pos.push(w.x + n.x, w.y + n.y, w.z + n.z); if (color) { color(q, i / nu * 2 - 1, j / nv, s); } else q.set(0xffffff); c.push(q.r, q.g, q.b); } };
  put(-1); put(1); const N = (nu + 1) * (nv + 1); for (let j = 0; j < nv; j++) for (let i = 0; i < nu; i++) { const a = I(i, j), b = I(i + 1, j), d = I(i, j + 1), e = I(i + 1, j + 1); ix.push(a, b, d, b, e, d, N + a, N + d, N + b, N + b, N + d, N + e); }
  const edge = (a, b) => ix.push(a, N + a, b, b, N + a, N + b); for (let j = 0; j < nv; j++) { edge(I(0, j), I(0, j + 1)); edge(I(nu, j + 1), I(nu, j)); } for (let i = 0; i < nu; i++) { edge(I(i, nv), I(i + 1, nv)); edge(I(i + 1, 0), I(i, 0)); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(c, 3)); g.setIndex(ix); g.computeVertexNormals(); return mesh(g, m, p);
}
export const clothM = (o = {}) => mat(0xffffff, { vc: true, side: DS, rough: 0.78, tex: 0.1, scale: 9, bump: 0.35, ...o });

/* ---------- sky + stage ---------- */
let T, renderer; const SKYU = {};
export const SKY = {
  dawn: `vec3 sky(vec3 d){ float y=d.y; float s=max(dot(d,uSun),0.0); vec3 k=mix(uC,uB,smoothstep(-0.02,0.22,y)); k=mix(k,uA,smoothstep(0.12,0.62,y)); k+=uSunC*(pow(s,6.0)*0.28+pow(s,40.0)*0.55+pow(s,700.0)*3.0); return k; }
  vec3 skyX(vec3 d){ vec3 k=sky(d); vec2 q=d.xz/max(d.y+0.12,0.05); float n=fbm3(vec3(q*vec2(0.9,2.6)+3.0,1.0)); float m=fbm3(vec3(q*vec2(3.0,9.0),4.0)); float c=smoothstep(0.5,0.85,n*0.75+m*0.35)*smoothstep(0.03,0.2,d.y); float s=max(dot(d,uSun),0.0); k=mix(k,mix(vec3(0.55,0.42,0.55),uSunC*1.15,0.35+0.65*pow(s,3.0)),c*0.7); vec3 g=d*260.0; k+=vec3(0.9,0.95,1.0)*step(0.9985,h31(floor(g)))*smoothstep(0.35,0.8,d.y)*0.7; return k; }`,
  night: `vec3 sky(vec3 d){ float y=d.y; vec3 k=mix(uC,uB,smoothstep(-0.02,0.2,y)); k=mix(k,uA,smoothstep(0.1,0.6,y)); float s=max(dot(d,uSun),0.0); k+=uSunC*(pow(s,8.0)*0.10+pow(s,90.0)*0.35); return k; }
  float cur(float x,float z){ return sin(x*1.9+z)*0.42+sin(x*4.3+1.3+z*2.0)*0.2+(vn(vec3(x*2.6,z,3.0))-0.5)*0.6; }
  vec3 skyX(vec3 d){ vec3 k=sky(d); vec3 g=d*330.0; float st=step(0.9975,h31(floor(g)))*smoothstep(0.5,0.05,length(fract(g)-0.5)); k+=vec3(0.85,0.92,1.0)*st*1.6*smoothstep(0.05,0.3,d.y); vec3 g2=d*150.0; k+=vec3(0.85,0.92,1.0)*step(0.9985,h31(floor(g2)+7.0))*smoothstep(0.45,0.02,length(fract(g2)-0.5))*2.6*smoothstep(0.05,0.3,d.y);
    if(d.y>0.02){ vec3 a=vec3(0.0); for(int i=0;i<44;i++){ float h=0.62+float(i)*0.0225; vec3 p=d*(h/(d.y+0.10)); float e=0.0; for(int j=0;j<2;j++){ float f=float(j); float x=p.x+f*0.4, z=-p.z-1.45-f*1.1-cur(p.x*0.8,f*2.1); e+=exp(-z*z*260.0)*(0.75-f*0.25)*(0.2+0.5*vn(vec3(p.x*11.0,f,0.0))+0.45*vn(vec3(p.x*37.0,f,4.0))); } float t=float(i)/43.0; vec3 c=mix(vec3(0.10,1.0,0.62),vec3(0.42,0.22,1.0),smoothstep(0.12,0.75,t)); a+=c*e*smoothstep(0.0,0.06,t)*pow(1.0-t,1.9)*1.5; } k+=a*uAur*smoothstep(0.02,0.16,d.y); }
    float s=dot(d,uSun); float m=smoothstep(uMoon,uMoon+0.00012,s); k=mix(k,uSunC*(1.5+0.5*fbm3(d*60.0)),m); return k; }`
};
export function begin(t) {
  T = t; renderer = makeRenderer(); renderer.toneMappingExposure = T.ex ?? 1; renderer.shadowMap.type = THREE.PCFShadowMap;
  Object.assign(SKYU, { uA: { value: col(T.a) }, uB: { value: col(T.b) }, uC: { value: col(T.c) }, uSunC: { value: col(T.sunC).multiplyScalar(T.sunK ?? 1) }, uSun: { value: V(...T.sun).normalize() }, uAur: { value: T.aur ?? 0 }, uMoon: { value: T.moon ?? 0.9996 } });
  const UD = `uniform vec3 uA,uB,uC,uSunC,uSun; uniform float uAur,uMoon; ${GLSL_NOISE} ${SKY[T.sky]}`; T.UD = UD;
  const es = new THREE.Scene(); es.add(new THREE.Mesh(new THREE.SphereGeometry(50, 48, 32), new THREE.ShaderMaterial({ side: THREE.BackSide, uniforms: { ...SKYU, gr: { value: col(T.ground ?? 0x222222) } }, vertexShader: `varying vec3 p; void main(){ p=position; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`, fragmentShader: `varying vec3 p; uniform vec3 gr; ${UD} void main(){ vec3 d=normalize(p); vec3 k=sky(d); k=mix(gr,k,smoothstep(-0.12,0.03,d.y)); gl_FragColor=vec4(min(k,vec3(6.0)),1.0); }` })));
  S.environment = new THREE.PMREMGenerator(renderer).fromScene(es, 0.01, 0.1, 200).texture; S.environmentIntensity = T.env ?? 0.6; if (T.hemi) S.add(new THREE.HemisphereLight(...T.hemi));
}
export function sunLight(c, i, dir, ctr, ext, o = {}) { const l = new THREE.DirectionalLight(c, i); const d = V(...dir).normalize(); l.position.set(...ctr).addScaledVector(d, ext * 2); l.target.position.set(...ctr); if (o.shadow ?? true) { l.castShadow = true; l.shadow.mapSize.set(o.map ?? 4096, o.map ?? 4096); const s = l.shadow.camera; s.left = s.bottom = -ext; s.right = s.top = ext; s.near = 0.1; s.far = ext * 4.5; l.shadow.bias = -0.0004; l.shadow.normalBias = ext * (o.nb ?? 0.0012); l.shadow.radius = 2; } S.add(l, l.target); return l; }

/* ---------- final render ---------- */
export function shootCool(cam, o = {}) {
  cam.updateMatrixWorld(true); cam.updateProjectionMatrix(); S.updateMatrixWorld(true); S.traverse(e => { if (e.userData.bill) { e.quaternion.copy(cam.quaternion); if (e.parent !== S) e.quaternion.premultiply(e.parent.getWorldQuaternion(new THREE.Quaternion()).invert()); e.rotateZ(e.userData.bill); } });
  const bg = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({ depthWrite: false, depthTest: false, uniforms: { ...SKYU, iv: { value: cam.projectionMatrixInverse }, cw: { value: cam.matrixWorld } }, vertexShader: `varying vec2 u; void main(){ u=position.xy; gl_Position=vec4(position.xy,1.0,1.0); }`, fragmentShader: `varying vec2 u; uniform mat4 iv,cw; ${T.UD} void main(){ vec4 v=iv*vec4(u,1.0,1.0); vec3 d=normalize((cw*vec4(v.xyz/v.w,0.0)).xyz); gl_FragColor=vec4(skyX(d),1.0); }` })); bg.frustumCulled = false; bg.renderOrder = -1000; S.add(bg);
  const sceneTo = (camera, clip) => { // depth + colour + atmosphere, returns composer up to the atmosphere pass
    const drt = new THREE.WebGLRenderTarget(W, H); drt.depthTexture = new THREE.DepthTexture(W, H, THREE.FloatType); const hid = []; S.traverse(n => { if (n.isMesh && n.visible && (n === bg || n.material.transparent || n.userData.noDepth)) { n.visible = false; hid.push(n); } }); S.overrideMaterial = new THREE.MeshBasicMaterial({ side: DS }); renderer.setRenderTarget(drt); renderer.clear(); renderer.render(S, camera); S.overrideMaterial = null; hid.forEach(n => n.visible = true); renderer.setRenderTarget(null); return drt; };
  const C = o.clouds ?? {}; const atmo = (camera, drt) => { const p = new ShaderPass({ uniforms: { ...SKYU, tDiffuse: { value: null }, tD: { value: null }, iv: { value: camera.projectionMatrixInverse }, cw: { value: camera.matrixWorld }, cp: { value: camera.position }, fg: { value: new THREE.Vector4(...(o.fog ?? [0.004, 0, 0.05, 0])) }, cl: { value: new THREE.Vector4(C.y0 ?? 0, C.y1 ?? 1, C.f ?? 0.05, C.k ?? 0) }, c2: { value: new THREE.Vector4(C.cov ?? 0.5, C.far ?? 300, C.seed ?? 0, C.near ?? 2) }, amb: { value: col(C.amb ?? 0x8899bb) }, lit: { value: col(C.lit ?? 0xffffff).multiplyScalar(C.lk ?? 1) } }, vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
    fragmentShader: `varying vec2 vUv; uniform sampler2D tDiffuse; uniform highp sampler2D tD; uniform mat4 iv,cw; uniform vec3 cp,amb,lit; uniform vec4 fg,cl,c2; ${T.UD}
      float den(vec3 p){ float h=(p.y-cl.x)/(cl.y-cl.x); if(h<0.0||h>1.0) return h<0.0?1.0:0.0; vec3 q=p*cl.z+c2.z; float b=vn(q*0.45)*0.6+vn(q*1.05)*0.4; float n=0.5*vn(q*2.1+b)+0.27*vn(q*4.6)+0.14*vn(q*9.7)+0.09*vn(q*21.0); float d=b*0.62+n*0.55-h*0.62-c2.x; return clamp(d*7.0,0.0,1.0); }
      void main(){ vec4 c=texture2D(tDiffuse,vUv); float z=texture2D(tD,vUv).r; vec4 v=iv*vec4(vUv*2.0-1.0,z*2.0-1.0,1.0); vec3 vp=v.xyz/v.w; vec3 d=normalize((cw*vec4(vp,0.0)).xyz); bool sk=z>=0.999999; float D=sk?1e5:length(vp); vec3 fc=sky(normalize(vec3(d.x,max(d.y,0.015),d.z)));
        if(!sk){ float hh=cp.y+d.y*D; float a=1.0-exp(-pow(D*fg.x,1.35)); float hf=fg.z>0.0?(1.0-exp(-D*fg.z))*exp(-max(hh-fg.y,0.0)*fg.w):0.0; c.rgb=mix(c.rgb,fc,clamp(a+hf*(1.0-a),0.0,1.0)); }
        if(cl.w>0.0){ float t0=c2.w,t1=min(D,c2.y); float ya=(cl.y-cp.y)/d.y; if(cp.y>cl.y){ if(d.y>=0.0) t1=-1.0; else t0=max(t0,ya); }
          if(t1>t0){ float T0=1.0; vec3 L=vec3(0.0); float j=h31(vec3(gl_FragCoord.xy,3.0)); const int N=72; float hg=max(dot(d,uSun),0.0); float ph=0.55+1.5*pow(hg,5.0)+2.2*pow(hg,24.0); float r=pow(t1/t0,1.0/float(N)); float t=t0*pow(r,j);
            for(int i=0;i<N;i++){ float dt=t*(r-1.0); vec3 p=cp+d*t; float de=den(p); if(de>0.01){ float sh=0.0; for(int k=1;k<=4;k++){ sh+=den(p+uSun*float(k)*float(k)*0.22/cl.z*0.35); } float li=exp(-sh*0.95); float h=clamp((p.y-cl.x)/(cl.y-cl.x),0.0,1.0); vec3 cc=amb*(0.45+0.75*h)+lit*li*ph; float f=1.0-exp(-pow(t*fg.x,1.35)); cc=mix(cc,sky(normalize(vec3(d.x,0.02,d.z))),f); float a=1.0-exp(-de*dt*cl.w); L+=cc*a*T0; T0*=1.0-a; if(T0<0.01) break; } t*=r; }
            c.rgb=c.rgb*T0+L; } }
        gl_FragColor=vec4(c.rgb,1.0); }` }); p.uniforms.tD.value = drt.depthTexture; return p; };
  // planar reflection in the plane y = o.mirror.y
  if (o.mirror) { const c2 = cam.clone(); const y = o.mirror.y; c2.position.y = 2 * y - cam.position.y; const e = new THREE.Euler().setFromQuaternion(cam.quaternion, 'YXZ'); e.x *= -1; c2.quaternion.setFromEuler(e); c2.updateMatrixWorld(true); o.mirror.mesh.visible = false; const pl = [new THREE.Plane(V(0, 1, 0), -y - 0.02)]; renderer.clippingPlanes = pl; bg.material.uniforms.cw.value = c2.matrixWorld; const drt = sceneTo(c2); const comp = new EffectComposer(renderer, new THREE.WebGLRenderTarget(W, H, { type: THREE.HalfFloatType, samples: 4 })); comp.renderToScreen = false; comp.addPass(new RenderPass(S, c2)); comp.addPass(atmo(c2, drt)); comp.render(); o.mirror.mesh.material.uniforms.tR.value = comp.readBuffer.texture; o.mirror.mesh.material.uniforms.res.value.set(W, H); renderer.clippingPlanes = []; bg.material.uniforms.cw.value = cam.matrixWorld; o.mirror.mesh.visible = true; }
  const drt = sceneTo(cam); const c = new EffectComposer(renderer, new THREE.WebGLRenderTarget(W, H, { type: THREE.HalfFloatType, samples: 4 })); c.addPass(new RenderPass(S, cam));
  if (o.ao !== 0) { const ao = new GTAOPass(S, cam, W, H); ao.updateGtaoMaterial({ radius: o.ao ?? 0.7, distanceExponent: 1.4, thickness: 1.2, scale: 1.1, samples: 16 }); ao.blendIntensity = 0.85; const orig = ao._overrideVisibility.bind(ao); ao._overrideVisibility = function () { orig(); S.traverse(n => { if (n.isMesh && n.material && (n.material.transparent || n === bg || n.userData.noDepth) && n.visible) { n.visible = false; this._visibilityCache.push(n); } }); }; c.addPass(ao); }
  c.addPass(atmo(cam, drt));
  if (o.dof) c.addPass((() => { const p = new ShaderPass({ uniforms: { tDiffuse: { value: null }, tD: { value: null }, iv: { value: cam.projectionMatrixInverse }, f: { value: new THREE.Vector3(...o.dof) }, px: { value: new THREE.Vector2(1 / W, 1 / H) } }, vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`, fragmentShader: `varying vec2 vUv; uniform sampler2D tDiffuse; uniform highp sampler2D tD; uniform mat4 iv; uniform vec3 f; uniform vec2 px; float dz(vec2 u){ vec4 v=iv*vec4(0.0,0.0,texture2D(tD,u).r*2.0-1.0,1.0); return -v.z/v.w; } float coc(vec2 u){ float z=dz(u); return clamp((abs(z-f.x)-f.y)/f.x*f.z,0.0,f.z); }
    void main(){ float c0=coc(vUv); vec3 a=vec3(0.0); float w=0.0; for(int i=0;i<90;i++){ float r=sqrt((float(i)+0.5)/90.0), t=float(i)*2.39996; vec2 o=vec2(cos(t),sin(t))*r*f.z*px*${(H / 1080).toFixed(3)}; float c=coc(vUv+o); float z=dz(vUv+o); float cc=z>dz(vUv)+0.3?min(c,c0):c; float k=smoothstep(r*f.z-1.0,r*f.z+1.0,cc)+0.0001; vec3 q=min(texture2D(tDiffuse,vUv+o).rgb,vec3(5.0)); a+=q*k; w+=k; } vec3 s=texture2D(tDiffuse,vUv).rgb; gl_FragColor=vec4(mix(s,a/w,smoothstep(0.3,1.5,max(c0,0.0)+0.31)),1.0); }` }); p.uniforms.tD.value = drt.depthTexture; return p; })());
  if (o.rays) { const sp = V(...T.sun).normalize().multiplyScalar(1000).add(cam.position).project(cam); const p = new ShaderPass({ uniforms: { tDiffuse: { value: null }, sun: { value: new THREE.Vector2(sp.x * 0.5 + 0.5, sp.y * 0.5 + 0.5) }, k: { value: o.rays.k }, th: { value: o.rays.th ?? 0.8 }, tint: { value: col(o.rays.c) } }, vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`, fragmentShader: `uniform sampler2D tDiffuse; uniform vec2 sun; uniform float k,th; uniform vec3 tint; varying vec2 vUv; void main(){ vec4 b=texture2D(tDiffuse,vUv); vec2 d=(sun-vUv)/100.0; vec2 p=vUv+d*fract(sin(dot(vUv,vec2(12.9898,78.233)))*43758.5453); float w=1.0,a=0.0,t=0.0; for(int i=0;i<95;i++){ p+=d; vec3 s=texture2D(tDiffuse,clamp(p,0.0,1.0)).rgb; a+=smoothstep(th,th+0.8,dot(s,vec3(.3,.59,.11)))*w; t+=w; w*=0.98; } gl_FragColor=vec4(b.rgb+tint*(a/t)*k,1.0); }` }); c.addPass(p); }
  const [s, rad, th] = o.bloom ?? [0.35, 0.6, 0.95]; c.addPass(new UnrealBloomPass(new THREE.Vector2(W, H), s, rad, th)); c.addPass(new OutputPass());
  c.addPass(new ShaderPass({ uniforms: { tDiffuse: { value: null }, sat: { value: o.sat ?? 1.08 }, con: { value: o.con ?? 1.08 }, vig: { value: o.vig ?? 0.35 }, sh: { value: V(...(o.shTint ?? [0, 0, 0])) }, hi: { value: V(...(o.hiTint ?? [0, 0, 0])) } }, vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`, fragmentShader: `uniform sampler2D tDiffuse; uniform float sat,con,vig; uniform vec3 sh,hi; varying vec2 vUv; void main(){ vec3 c=texture2D(tDiffuse,vUv).rgb; float l=dot(c,vec3(.3,.59,.11)); c+=sh*(1.0-smoothstep(0.0,0.5,l))+hi*smoothstep(0.5,1.0,l); c=mix(vec3(l),c,sat); c=(c-0.45)*con+0.45; c*=1.0-vig*smoothstep(0.3,0.8,length(vUv-0.5)); c+=(fract(sin(dot(vUv*vec2(1920.,1080.),vec2(12.9898,78.233)))*43758.5453)-0.5)/200.0; gl_FragColor=vec4(c,1.0); }` }));
  c.addPass(new SMAAPass(W, H)); c.render();
}
export function camera(pos, tgt, fov, roll = 0) { const q = new URLSearchParams(location.search).get('cam'); if (q) { const a = q.split(',').map(Number); pos = a.slice(0, 3); tgt = a.slice(3, 6); fov = a[6]; } const c = new THREE.PerspectiveCamera(fov, W / H, 0.1, 2000); c.position.set(...pos); c.lookAt(...tgt); if (roll) c.rotateZ(roll); return c; }

/* ---------- tall wanderer seen from behind (faces -z), 1.85 tall ---------- */
export function wanderer(p, x, y, z, ry, o = {}) {
  const { cape = 0x8e1626, capeIn = 0x4c0b16, armor = 0x2a3040, trim = GOLD, wind = 0.75, blade = 0xffd890, s = 1, hair = 0x241a1c } = o; const g = group(p, x, y, z, ry, s); const { cap, ell, blob, tube } = K;
  const am = metal(armor, { rough: 0.38, metal: 0.75 }), gm = metal(trim), lm = { tex: 0.12, scale: 9, bump: 0.4, rough: 0.7 };
  // legs, hips, torso (dark leather), narrow waist, broad shoulders
  blob([[1, -1].map(q => [cap([q * 0.1, 0.92, 0], [q * 0.15, 0.5, q * 0.03], 0.098, 0.066, 0x2b2a33, 0.04), cap([q * 0.15, 0.5, q * 0.03], [q * 0.18, 0.12, q * 0.05], 0.064, 0.045, 0x2b2a33, 0.03), cap([q * 0.18, 0.05, q * 0.05 + 0.03], [q * 0.2, 0.04, q * 0.05 - 0.13], 0.05, 0.036, 0x1d1c22, 0.03)]), ell([0, 0.95, 0], [0.165, 0.13, 0.115], 0x2b2a33, 0.05), ell([0, 1.12, 0], [0.135, 0.17, 0.1], 0x33323d, 0.06), ell([0, 1.33, 0.0], [0.19, 0.17, 0.125], 0x33323d, 0.07), cap([0, 1.45, 0], [0, 1.58, -0.01], 0.055, 0.05, 0xc99a7c, 0.03)], { cell: 0.018, m: lm }, g);
  for (const q of [1, -1]) { K.cyl(0.075, 0.058, 0.3, am, g, q * 0.166, 0.3, q * 0.04, 8).rotation.z = q * -0.07; mesh(new THREE.ConeGeometry(0.06, 0.13, 4), gm, g, q * 0.152, 0.5, q * 0.03 - 0.05).rotation.x = -0.25; }
  // arms
  const aR = [[0.235, 1.42, 0], [0.4, 1.17, -0.03], [0.47, 1.12, -0.27]], aL = [[-0.235, 1.42, 0], [-0.33, 1.14, 0.03], [-0.3, 0.88, -0.05]]; for (const a of [aR, aL]) { blob([cap(a[0], a[1], 0.066, 0.05, 0x33323d, 0.03), cap(a[1], a[2], 0.05, 0.036, 0x33323d, 0.03), ell(a[2], [0.045, 0.045, 0.045], 0x1d1c22, 0.03)], { cell: 0.016, m: lm }, g); const A = V(...a[1]), B = V(...a[2]); const c = mesh(new THREE.CylinderGeometry(0.047, 0.064, A.distanceTo(B) * 0.66, 8), am, g); c.position.copy(A).lerp(B, 0.46); c.quaternion.setFromUnitVectors(V(0, -1, 0), B.clone().sub(A).normalize()); }
  // layered pauldrons
  for (const q of [1, -1]) for (let i = 0; i < 3; i++) { const e = mesh(new THREE.SphereGeometry(0.135 - i * 0.012, 20, 10, 0, 6.2832, 0, 1.25), i ? am : gm, g, q * (0.245 + i * 0.035), 1.43 - i * 0.05, 0); e.scale.set(1, 0.85, 1.05); e.rotation.z = -q * (0.55 + i * 0.22); if (!i) { e.material = am; const c = mesh(new THREE.ConeGeometry(0.028, 0.16, 4), gm, g, q * 0.34, 1.555, 0); c.rotation.z = -q * 0.6; } }
  // hood / hair
  K.ball(0.108, mat(0xc99a7c), g, 0, 1.7, -0.02, 0.9, 1.12, 1);
  const hr = []; const r = rng(5); for (let i = 0; i < 46; i++) { const a = (r() - 0.5) * 3.6, h = 1.8 - r() * 0.16, l = 0.24 + r() * 0.3; const b = V(Math.sin(a) * 0.09, h, Math.cos(a) * 0.09 - 0.02); hr.push(tubeS([b, V(b.x * 1.25 + wind * 0.05, h - l * 0.28, b.z * 1.3 + 0.03), V(b.x + wind * l * 0.75, h - l * 0.55 - r() * 0.06, b.z + 0.09), V(b.x + wind * l * 1.35, h - l * 0.6 + r() * 0.07, b.z + 0.1)], t => 0.026 * (1 - t) + 0.002)); } hr.push((() => { const q = new THREE.SphereGeometry(0.122, 20, 16); q.scale(0.95, 1.1, 1.05); q.translate(0, 1.72, 0); return q; })()); mesh(mergeGeometries(hr.map(q => { q.deleteAttribute('uv'); return q; })), mat(hair, { tex: 0.15, scale: 6, bump: 0, rough: 0.5 }), g);
  // collar + cape, swallow tail, blown to +x
  const cc = col(cape), ci = col(capeIn), gc = col(trim); cloth(g, (u, v) => { const w = 0.27 + 0.34 * v, k = Math.pow(v, 1.5), tail = 0.18 * Math.abs(u) * v; const f = Math.sin(u * 7.5 + v * 3.2) * 0.075 * Math.pow(v, 0.8) + Math.sin(u * 13 - v * 4) * 0.028 * v; return [u * w * (1 - 0.18 * k) + wind * k * (1.05 + 0.2 * u) , 1.5 - Math.abs(u) ** 2 * 0.07 - v * (1.22 + tail) + Math.abs(wind) * k * (0.36 + 0.16 * u * Math.sign(wind)) + Math.sin(v * 7 + u * 2) * 0.05 * v, 0.15 + v * 0.16 + f + (1 - Math.abs(u) ** 2) * 0.05]; }, clothM({ rough: 0.7 }), { color: (c, u, v) => { c.copy(cc).lerp(ci, smooth(0.2, 1, v) * 0.45); if (Math.abs(u) > 0.93 || v > 0.965) c.copy(gc); }, thick: 0.016, nu: 120, nv: 110 });
  K.tube(Array.from({ length: 13 }, (_, i) => { const a = (i / 12 - 0.5) * 3.9; return [Math.sin(a) * 0.17, 1.5 + Math.cos(a) * 0.03, Math.cos(a) * 0.15]; }), 0.04, 0.04, clothM({ vc: false }), g, 40, 8).material = mat(cape, { rough: 0.8 });
  // spear planted beside the right hand
  if (o.spear !== false) { const sx = 0.475, sz = -0.31; K.cyl(0.016, 0.018, 2.0, metal(0x3a3440, { rough: 0.5 }), g, sx, 1.0, sz, 8); const b = new THREE.Shape(); b.moveTo(0, 0); b.lineTo(0.075, 0.12); b.lineTo(0.03, 0.6); b.lineTo(0, 0.72); b.lineTo(-0.045, 0.55); b.lineTo(-0.05, 0.1); b.closePath(); const bg = new THREE.ExtrudeGeometry(b, { depth: 0.012, bevelEnabled: true, bevelSize: 0.01, bevelThickness: 0.01, bevelSegments: 1 }); mesh(bg, metal(0xc9d2e0, { rough: 0.2 }), g, sx, 1.98, sz - 0.006); mesh(new THREE.BoxGeometry(0.012, 0.42, 0.05), glow(blade, 4), g, sx, 2.27, sz, { cast: false }); K.cyl(0.03, 0.022, 0.09, gm, g, sx, 1.95, sz, 8); }
  return g;
}
export function tubeS(pts, r, seg = 12, rs = 6) { return K.tubeGeo(pts, r, 0, seg, rs); }
/* scatter points on the top of meshes by ray */
export function onTop(meshes, x, z, y0 = 30, ny = 0.6) { S.updateMatrixWorld(true); const h = new THREE.Raycaster(V(x, y0, z), V(0, -1, 0)).intersectObjects(meshes, false)[0]; if (!h) return null; const n = h.face.normal.clone().transformDirection(h.object.matrixWorld); return n.y > ny ? h.point : null; }
export function blades(meshes, n, area, o = {}) { const { h0 = 0.1, h1 = 0.3, c = 0x7d9c3c, c2 = 0xc8b060, w = 0.028, bend = [0.35, 0.1], seed = 5, clump = 0, em = 0.08 } = o; const r = rng(seed), g = new THREE.ConeGeometry(w, 1, 3, 4); g.translate(0, 0.5, 0); const p = g.attributes.position; for (let i = 0; i < p.count; i++) p.setX(i, p.getX(i) + p.getY(i) ** 2 * 0.4); g.computeVertexNormals(); const A = col(c), B = col(c2), k = new THREE.Color(); S.updateMatrixWorld(true);
  return K.scatter(g, mat(0xffffff, { tex: 0.1, bump: 0, rough: 0.8, emissive: col(c).multiplyScalar(em) }), n, () => { const x = area[0] + r() * (area[1] - area[0]), z = area[2] + r() * (area[3] - area[2]); if (clump && noise3(x * 1.3, 3, z * 1.3) < clump) return null; const q = onTop(meshes, x, z); if (!q) return null; k.copy(A).lerp(B, r() * r()).multiplyScalar(0.7 + r() * 0.5); return { p: [q.x, q.y - 0.02, q.z], r: [(r() - 0.5) * 0.5, (r() - 0.5) * 1.2, -bend[1] - r() * bend[0]], s: [1, h0 + r() * (h1 - h0), 1], c: k.getHex() }; }, S); }

import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { GTAOPass } from 'three/addons/postprocessing/GTAOPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { SMAAPass } from 'three/addons/postprocessing/SMAAPass.js';
import { mergeGeometries, mergeVertices } from 'three/addons/utils/BufferGeometryUtils.js';
export { THREE, mergeGeometries };

const _q = new URLSearchParams(location.search); export const W = +(_q.get('w') || 1560), H = +(_q.get('h') || 1280);

/* ---------- random + noise ---------- */
export function rng(seed) {
  let s = seed >>> 0;
  return () => { s = (s + 0x6D2B79F5) >>> 0; let t = s; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
const hash3 = (x, y, z) => { let h = Math.imul(x | 0, 374761393) ^ Math.imul(y | 0, 668265263) ^ Math.imul(z | 0, 2147483647); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const sm = t => t * t * (3 - 2 * t);
export function noise3(x, y, z) {
  const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z);
  const u = sm(x - xi), v = sm(y - yi), w = sm(z - zi);
  const L = (a, b, t) => a + (b - a) * t;
  const c = (i, j, k) => hash3(xi + i, yi + j, zi + k);
  return L(L(L(c(0,0,0), c(1,0,0), u), L(c(0,1,0), c(1,1,0), u), v), L(L(c(0,0,1), c(1,0,1), u), L(c(0,1,1), c(1,1,1), u), v), w);
}
export function fbm(x, y, z, oct = 4) { let a = 0.5, f = 1, s = 0; for (let i = 0; i < oct; i++) { s += a * noise3(x * f, y * f, z * f); a *= 0.5; f *= 2.03; } return s; }
export const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
export const smooth = (a, b, x) => sm(clamp((x - a) / (b - a), 0, 1));

export const GLSL_NOISE = `
float h31(vec3 p){ p=fract(p*0.3183099+vec3(.1,.2,.3)); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float vn(vec3 x){ vec3 i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(h31(i+vec3(0,0,0)),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
            mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fbm3(vec3 p){ return 0.55*vn(p)+0.3*vn(p*2.1)+0.15*vn(p*4.3); }
`;

/* ---------- material with procedural world-space detail (+ optional extra glsl) ---------- */
export const shared = { caustic: 0, causticColor: new THREE.Color(0x9ff0ff) };
export function mat(color, o = {}) {
  const { rough = 0.85, metal = 0, tex = 0.22, scale = 1.2, bump = 0.6, emissive = 0x000000, ei = 1, side = THREE.FrontSide, flat = false, ripple = 0 } = o;
  const m = new THREE.MeshStandardMaterial({ color, roughness: rough, metalness: metal, emissive, emissiveIntensity: ei, side, flatShading: flat, vertexColors: !!o.vc });
  const cz = o.noCaustic ? 0 : shared.caustic;
  m.onBeforeCompile = sh => {
    sh.uniforms.uTex = { value: tex }; sh.uniforms.uScale = { value: scale }; sh.uniforms.uBump = { value: bump };
    sh.uniforms.uCaustic = { value: cz }; sh.uniforms.uCausticColor = { value: shared.causticColor }; sh.uniforms.uRipple = { value: ripple };
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vWPos; varying vec3 vWNor;')
      .replace('#include <fog_vertex>', `#include <fog_vertex>
        vec4 wp4 = vec4(transformed,1.0); vec3 wn = objectNormal;
        #ifdef USE_INSTANCING
          wp4 = instanceMatrix*wp4; wn = mat3(instanceMatrix)*wn;
        #endif
        vWPos=(modelMatrix*wp4).xyz; vWNor=normalize(mat3(modelMatrix)*wn);`);
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', `#include <common>
      varying vec3 vWPos; varying vec3 vWNor; uniform float uTex,uScale,uBump,uCaustic,uRipple; uniform vec3 uCausticColor;
      ${GLSL_NOISE}
      float hgt(vec3 p){
        float near = 1.0-smoothstep(25.0,90.0,length(p-cameraPosition));
        float h = fbm3(p*uScale)*0.7 + mix(0.5, vn(p*uScale*5.0), near)*0.16;
        if(uRipple>0.0){ float w = dot(p.xz, vec2(0.35,0.94))*9.0 + vn(vec3(p.xz*0.35,0.0))*9.0 + vn(vec3(p.xz*1.3,2.0))*2.0;
          h = mix(h, pow(0.5+0.5*sin(w),1.6), uRipple*(1.0-smoothstep(40.0,120.0,length(vWPos-cameraPosition)))); }
        return h; }
      float caus(vec2 p){ float a = vn(vec3(p*0.55,1.3)); float b=vn(vec3(p*0.55+vec2(5.2,1.7)+a*1.6,4.1));
        float c = vn(vec3(p*1.1+b*2.0,7.7)); return pow(1.0-abs(b-0.5)*2.0,9.0)+0.6*pow(1.0-abs(c-0.5)*2.0,11.0); }`)
      .replace('#include <color_fragment>', `#include <color_fragment>
        diffuseColor.rgb *= 1.0 + (fbm3(vWPos*uScale*0.7)-0.5)*uTex*2.0 + (vn(vWPos*uScale*6.0)-0.5)*uTex*0.6*(1.0-smoothstep(25.0,90.0,length(vWPos-cameraPosition)));`)
      .replace('#include <normal_fragment_maps>', `#include <normal_fragment_maps>
        { float hh = hgt(vWPos)*uBump*0.08;
          vec3 sx = dFdx(-vViewPosition), sy = dFdy(-vViewPosition);
          vec3 r1 = cross(sy, normal), r2 = cross(normal, sx); float det = dot(sx, r1);
          vec3 grad = sign(det)*(dFdx(hh)*r1 + dFdy(hh)*r2);
          normal = normalize(abs(det)*normal - grad); }`)
      .replace('#include <emissivemap_fragment>', `#include <emissivemap_fragment>
        if(uCaustic>0.0){ float up = clamp(vWNor.y*0.8+0.3,0.0,1.0); totalEmissiveRadiance += uCausticColor*diffuseColor.rgb*caus(vWPos.xz+vWPos.y*0.25)*uCaustic*up; }`);
  };
  m.customProgramCacheKey = () => 'm' + [tex, scale, bump, cz, ripple].join(',');
  return m;
}
export const glow = (color, k = 3, o = {}) => new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(k), fog: o.fog ?? true, side: o.side ?? THREE.FrontSide });

export function mesh(geo, m, parent, x = 0, y = 0, z = 0, o = {}) {
  const e = new THREE.Mesh(geo, m);
  e.position.set(x, y, z);
  e.castShadow = o.cast ?? true; e.receiveShadow = o.recv ?? true;
  parent.add(e); return e;
}

/* noisy rock */
export function rockGeo(r, seed, amp = 0.35, detail = 4) {
  const g0 = new THREE.IcosahedronGeometry(r, detail);
  g0.deleteAttribute('uv'); g0.deleteAttribute('normal');
  const g = mergeVertices(g0);
  const p = g.attributes.position, v = new THREE.Vector3();
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i).normalize();
    const n = fbm(v.x * 1.7 + seed, v.y * 1.7, v.z * 1.7, 4);
    v.multiplyScalar(r * (1 + (n - 0.45) * amp * 2));
    p.setXYZ(i, v.x, v.y, v.z);
  }
  g.computeVertexNormals(); return g;
}

/* ---------- glass shell ---------- */
export function glassMat(color = 0xbfe8ff, base = 0.05, edge = 0.55) {
  return new THREE.ShaderMaterial({
    transparent: true, depthWrite: false,
    uniforms: { c: { value: new THREE.Color(color) }, b: { value: base }, e: { value: edge } },
    vertexShader: `varying vec3 n; varying vec3 v; varying vec3 wn; void main(){ vec4 mv=modelViewMatrix*vec4(position,1.0); v=-mv.xyz; n=normalMatrix*normal; wn=normalize(mat3(modelMatrix)*normal); gl_Position=projectionMatrix*mv; }`,
    fragmentShader: `uniform vec3 c; uniform float b,e; varying vec3 n; varying vec3 v; varying vec3 wn;
      void main(){ vec3 N=normalize(n), V=normalize(v); float f=pow(1.0-abs(dot(N,V)),2.2);
        float s1=pow(max(dot(N,normalize(normalize(vec3(-0.6,0.55,0.6))+V)),0.0),90.0);
        float s2=pow(max(dot(N,normalize(normalize(vec3(0.8,0.2,0.4))+V)),0.0),30.0);
        float streak = smoothstep(0.07,0.0,abs(N.x+0.62))*0.22;
        gl_FragColor=vec4(c*(0.7+f*0.8)+vec3(s1*2.5+s2*0.4+streak), clamp(b+f*e+s1+s2*0.25+streak,0.0,1.0)); }`
  });
}

/* ---------- broken rune ring gate ---------- */
function runeTexture(seed) {
  const c = document.createElement('canvas'); c.width = c.height = 128;
  const x = c.getContext('2d'); const R = rng(seed);
  x.strokeStyle = '#fff'; x.lineWidth = 11; x.lineCap = 'round';
  x.beginPath(); x.moveTo(64, 22); x.lineTo(64, 106); x.stroke();
  const pts = [[34, 30], [94, 30], [34, 64], [94, 64], [34, 98], [94, 98]];
  for (let i = 0; i < 2; i++) { const a = pts[Math.floor(R() * 6)]; x.beginPath(); x.moveTo(64, 36 + Math.floor(R() * 3) * 26); x.lineTo(a[0], a[1]); x.stroke(); }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
export function ringSegment(R0, R1, a0, a1, depth) {
  const s = new THREE.Shape();
  s.absarc(0, 0, R1, a0, a1, false);
  s.absarc(0, 0, R0, a1, a0, true);
  const g = new THREE.ExtrudeGeometry(s, { depth, bevelEnabled: true, bevelThickness: 0.14, bevelSize: 0.14, bevelSegments: 2, curveSegments: 10 });
  g.translate(0, 0, -depth / 2); return g;
}
export function runeGate({ radius = 12, width = 2.0, stone = 0x9b8f7a, runeColor = 0x7fe8ff, k = 3.2, gap = [0.22, 0.34], seed = 5 }) {
  const g = new THREE.Group(); const R = rng(seed);
  const m = mat(stone, { tex: 0.35, scale: 0.9, bump: 1.6, rough: 0.9 });
  const N = 24, step = Math.PI * 2 / N;
  for (let i = 0; i < N; i++) {
    const a = i * step, frac = i / N;
    let piece = new THREE.Group();
    const seg = mesh(ringSegment(radius - width / 2, radius + width / 2, a + 0.008, a + step - 0.008, 1.3), m, piece);
    const mid = a + step / 2;
    const rt = runeTexture(seed * 100 + i);
    const rm = new THREE.MeshBasicMaterial({ map: rt, color: new THREE.Color(runeColor).multiplyScalar(k), transparent: true, depthWrite: false });
    const q = new THREE.Mesh(new THREE.PlaneGeometry(width * 0.6, width * 0.6), rm);
    q.position.set(Math.cos(mid) * radius, Math.sin(mid) * radius, 0.82); q.rotation.z = mid - Math.PI / 2; piece.add(q);
    if (frac >= gap[0] && frac < gap[1]) continue;
    if (Math.abs(frac - gap[1]) < 0.02) { piece.position.set(0, 0.0, R() * 0.2); }
    g.add(piece);
  }
  // one loose floating chunk at the break
  const a = (gap[0] + 0.045) * Math.PI * 2;
  const loose = new THREE.Group();
  mesh(ringSegment(radius - width / 2, radius + width / 2, a, a + step * 0.8, 1.3), m, loose);
  loose.position.set(Math.cos(a) * 0.9, Math.sin(a) * 1.1, 0.2);
  g.add(loose);
  return g;
}

/* ---------- little explorer seen from behind ---------- */
export function hero(o) {
  const { suit, cape, boots = 0x4a2f22, skin = 0xf0c09a, hat, scarf, helmet = false } = o;
  const g = new THREE.Group();
  const ms = mat(suit, { tex: 0.12, scale: 4 }), mc = mat(cape, { tex: 0.14, scale: 4, side: THREE.DoubleSide }), mb = mat(boots), mk = mat(skin, { tex: 0.05 });
  for (const s of [-1, 1]) {
    mesh(new THREE.CapsuleGeometry(0.15, 0.24, 6, 16), ms, g, s * 0.2, 0.42, s * 0.05);
    const bt = mesh(new THREE.SphereGeometry(0.2, 20, 14), mb, g, s * 0.21, 0.17, s * 0.1 - 0.04); bt.scale.set(1, 0.85, 1.25);
    const arm = mesh(new THREE.CapsuleGeometry(0.12, 0.38, 6, 14), ms, g, s * 0.54, 0.93, 0); arm.rotation.z = s * 0.5;
    mesh(new THREE.SphereGeometry(0.13, 16, 12), mk, g, s * 0.68, 0.65, 0);
  }
  const body = mesh(new THREE.CapsuleGeometry(0.34, 0.28, 8, 24), ms, g, 0, 0.92, 0); body.scale.set(1.05, 1, 0.9);
  // cape: flared open cone on the back (camera side = +z)
  const cg = new THREE.CylinderGeometry(0.3, 0.66, 0.95, 40, 12, true, -1.35, 2.7);
  const p = cg.attributes.position;
  for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); const t = clamp(0.5 - y / 0.95, 0, 1); const a = Math.atan2(x, z); const f = 1 + Math.sin(a * 9) * 0.07 * t; p.setXYZ(i, x * f, y, z * f + t * t * 0.18); }
  cg.computeVertexNormals();
  mesh(cg, mc, g, 0, 0.82, 0.06);
  const head = mesh(new THREE.SphereGeometry(0.52, 40, 30), mk, g, 0, 1.78, 0);
  if (!helmet) {
    const hg = new THREE.SphereGeometry(0.56, 40, 30, 0, Math.PI * 2, 0, Math.PI * 0.68);
    const h = mesh(hg, mat(hat, { tex: 0.16, scale: 5, side: THREE.DoubleSide }), g, 0, 1.8, 0.02); h.rotation.x = 0.28;
    for (let i = 0; i < 3; i++) { const t = mesh(new THREE.TorusGeometry(0.535 - i * 0.045, 0.085, 12, 48), mat(hat, { tex: 0.16, scale: 5 }), g, 0, 1.92 + i * 0.13, 0.02); t.rotation.set(Math.PI / 2 + (i - 1) * 0.16, (i - 1) * 0.1, 0); }
    mesh(new THREE.SphereGeometry(0.34, 24, 16), mat(hat, { tex: 0.16, scale: 5 }), g, 0, 2.22, 0.02).scale.y = 0.6;
  } else {
    mesh(new THREE.SphereGeometry(0.535, 40, 30, 0, Math.PI * 2, 0, Math.PI * 0.72), mat(hat, { tex: 0.2, scale: 6 }), g, 0, 1.79, 0.02).rotation.x = 0.35;
    const gl = mesh(new THREE.SphereGeometry(0.72, 48, 32), glassMat(0xbff4ff, 0.04, 0.65), g, 0, 1.79, 0, { cast: false, recv: false });
    const col = mesh(new THREE.TorusGeometry(0.46, 0.11, 16, 40), mat(0xd8a640, { metal: 0.85, rough: 0.3 }), g, 0, 1.2, 0); col.rotation.x = Math.PI / 2;
    for (const s of [-1, 1]) mesh(new THREE.CapsuleGeometry(0.15, 0.48, 8, 18), mat(0x2e6b74, { metal: 0.6, rough: 0.35 }), g, s * 0.17, 0.94, 0.5);
    mesh(new THREE.BoxGeometry(0.66, 0.1, 0.34), mat(0x4a2f22), g, 0, 0.98, 0.5);
  }
  if (scarf) {
    const sc = mat(scarf, { side: THREE.DoubleSide, tex: 0.1, scale: 5 });
    const t = mesh(new THREE.TorusGeometry(0.34, 0.11, 14, 36), sc, g, 0, 1.3, 0.02); t.rotation.x = Math.PI / 2;
    const curve = new THREE.CatmullRomCurve3([new THREE.Vector3(0.22, 1.3, 0.34), new THREE.Vector3(0.7, 1.32, 0.55), new THREE.Vector3(1.12, 1.5, 0.45), new THREE.Vector3(1.5, 1.44, 0.3)]);
    const tg = new THREE.TubeGeometry(curve, 40, 0.09, 10); mesh(tg, sc, g);
    mesh(new THREE.SphereGeometry(0.09, 10, 8), sc, g, 1.5, 1.44, 0.3);
  }
  return g;
}

export function lantern(color = 0xffc46b, k = 4) {
  const g = new THREE.Group(); const m = mat(0x3a2b1c, { metal: 0.6, rough: 0.5 });
  mesh(new THREE.BoxGeometry(0.22, 0.28, 0.22), glow(color, k), g, 0, 0, 0, { cast: false, recv: false });
  mesh(new THREE.ConeGeometry(0.22, 0.16, 4), m, g, 0, 0.22, 0).rotation.y = Math.PI / 4;
  mesh(new THREE.BoxGeometry(0.27, 0.05, 0.27), m, g, 0, -0.17, 0);
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) mesh(new THREE.BoxGeometry(0.03, 0.3, 0.03), m, g, sx * 0.115, 0, sz * 0.115);
  return g;
}

/* ---------- renderer + post ---------- */
export function makeRenderer() {
  const r = new THREE.WebGLRenderer({ antialias: false, preserveDrawingBuffer: true, powerPreference: 'high-performance' });
  r.setPixelRatio(1); r.setSize(W, H);
  r.shadowMap.enabled = true; r.shadowMap.type = THREE.PCFShadowMap;
  r.toneMapping = THREE.ACESFilmicToneMapping;
  document.body.appendChild(r.domElement);
  return r;
}
const Grade = {
  uniforms: { tDiffuse: { value: null }, sat: { value: 1.1 }, con: { value: 1.04 }, vig: { value: 0.22 }, lift: { value: new THREE.Vector3(0, 0, 0) }, gain: { value: new THREE.Vector3(1, 1, 1) } },
  vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
  fragmentShader: `uniform sampler2D tDiffuse; uniform float sat,con,vig; uniform vec3 lift,gain; varying vec2 vUv;
    void main(){ vec3 c=texture2D(tDiffuse,vUv).rgb; c=c*gain+lift*(1.0-c); float l=dot(c,vec3(.299,.587,.114)); c=mix(vec3(l),c,sat); c=(c-0.5)*con+0.5;
      vec2 d=vUv-0.5; c*=1.0-vig*smoothstep(0.25,0.75,length(d));
      c+= (fract(sin(dot(vUv*vec2(1920.,1080.),vec2(12.9898,78.233)))*43758.5453)-0.5)/255.0;
      gl_FragColor=vec4(c,1.0); }`
};
export function render(renderer, scene, camera, o = {}) {
  const rt = new THREE.WebGLRenderTarget(W, H, { type: THREE.HalfFloatType, samples: 4 });
  const c = new EffectComposer(renderer, rt);
  c.addPass(new RenderPass(scene, camera));
  if (o.ao !== false) {
    const ao = new GTAOPass(scene, camera, W, H);
    ao.updateGtaoMaterial({ radius: o.aoRadius ?? 0.9, distanceExponent: 1.4, thickness: 1.2, scale: 1.1, samples: 16 });
    ao.blendIntensity = 0.85;
    // transparent / additive things must not write into the AO depth buffer
    const orig = ao._overrideVisibility.bind(ao);
    ao._overrideVisibility = function () { orig(); scene.traverse(n => { if (n.isMesh && n.material && n.material.transparent && n.visible) { n.visible = false; this._visibilityCache.push(n); } }); };
    c.addPass(ao);
  }
  if (o.rays) {
    const rp = new ShaderPass({
      uniforms: { tDiffuse: { value: null }, sun: { value: new THREE.Vector2(...o.rays.pos) }, k: { value: o.rays.k }, th: { value: o.rays.th ?? 0.75 }, tint: { value: new THREE.Color(o.rays.color) } },
      vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
      fragmentShader: `uniform sampler2D tDiffuse; uniform vec2 sun; uniform float k,th; uniform vec3 tint; varying vec2 vUv;
        void main(){ vec4 base=texture2D(tDiffuse,vUv); vec2 d=(sun-vUv)/90.0; vec2 p=vUv; float w=1.0, acc=0.0, tot=0.0;
          float j=fract(sin(dot(vUv,vec2(12.9898,78.233)))*43758.5453); p+=d*j;
          for(int i=0;i<80;i++){ p+=d; vec3 s=texture2D(tDiffuse,clamp(p,0.0,1.0)).rgb; float l=dot(s,vec3(.299,.587,.114)); acc+=smoothstep(th,th+0.6,l)*w; tot+=w; w*=0.975; }
          gl_FragColor=vec4(base.rgb + tint*(acc/tot)*k, base.a); }`
    });
    c.addPass(rp);
  }
  const [s, rad, th] = o.bloom ?? [0.5, 0.6, 0.9];
  c.addPass(new UnrealBloomPass(new THREE.Vector2(W, H), s, rad, th));
  c.addPass(new OutputPass());
  const g = new ShaderPass(Grade);
  if (o.sat) g.uniforms.sat.value = o.sat; if (o.con) g.uniforms.con.value = o.con;
  if (o.lift) g.uniforms.lift.value.fromArray(o.lift); if (o.gain) g.uniforms.gain.value.fromArray(o.gain);
  c.addPass(g);
  c.addPass(new SMAAPass(W, H));
  c.render();
}

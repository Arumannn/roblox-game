// Muat makhluk halus hasil kit.py ke three.js: satu jala bertulang untuk badan, helai, benda kecil, dan versi jauh.
import * as T from 'three';
const J=async f=>(await fetch(f)).json(),A=(s,C)=>new C(Uint8Array.from(atob(s),c=>c.charCodeAt(0)).buffer),L=new T.TextureLoader(),cache={};
export const M=c=>new T.Matrix4().set(c[3],c[4],c[5],c[0],c[6],c[7],c[8],c[1],c[9],c[10],c[11],c[2],0,0,0,1);
const tex=(n,s)=>cache[n]??=(L.loadAsync(`/halus/out/m/${n}.png?${Date.now()}`).then(t=>{t.anisotropy=8;if(s)t.colorSpace=T.SRGBColorSpace;return t}));
const data={};let shared;
export async function load(kind){return data[kind]??=(async()=>{const d=await J(`/halus/out/m/${kind}.json?${Date.now()}`);const [c,n,m]=await Promise.all([tex(kind+'_color',1),tex(kind+'_normal'),tex(kind+'_mask')]);
shared??=Promise.all([tex('helai_color',1),tex('helai_normal'),tex('kecil_color',1),tex('kecil_glow',1)]);const [fc,fn,dc,dg]=await shared;
const chan=(mat,src,to)=>{};const body=new T.MeshStandardMaterial({map:c,normalMap:n,roughnessMap:m,emissiveMap:m,emissive:d.glow[0],emissiveIntensity:0});
body.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <roughnessmap_fragment>','float roughnessFactor=texture2D(roughnessMap,vRoughnessMapUv).r;').replace('#include <metalnessmap_fragment>','float metalnessFactor=texture2D(roughnessMap,vRoughnessMapUv).b;').replace('#include <emissivemap_fragment>','totalEmissiveRadiance*=texture2D(emissiveMap,vEmissiveMapUv).g;')};const clear=body.clone();clear.onBeforeCompile=body.onBeforeCompile;Object.assign(clear,{transparent:true,opacity:d.bening??.55,depthWrite:false,side:T.DoubleSide});
const fur=new T.MeshStandardMaterial({map:fc,normalMap:fn,roughness:.85,side:T.DoubleSide,alphaTest:.42,vertexColors:true});fur.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <normal_fragment_begin>',T.ShaderChunk.normal_fragment_begin.replace('float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;','float faceDirection = 1.0;'))};
const detail=new T.MeshStandardMaterial({map:dc,emissiveMap:dg,emissive:d.dglow[0],emissiveIntensity:0,roughness:.2,vertexColors:true});
const g={};for(const k of['body','fur','detail','far','clear'])if(d[k]){const o=d[k],q=new T.BufferGeometry();for(const [a,b,C,z] of[['position','p',Float32Array,3],['normal','n',Float32Array,3],['uv','u',Float32Array,2],['skinIndex','si',Uint16Array,4],['skinWeight','sw',Float32Array,4],['color','c',Float32Array,3]])if(o[b])q.setAttribute(a,new T.BufferAttribute(A(o[b],C),z));q.setIndex(new T.BufferAttribute(A(o.i,Uint32Array),1));if(o.c){const c=q.attributes.color;for(let i=0;i<c.count;i++){const x=new T.Color().setRGB(c.getX(i),c.getY(i),c.getZ(i),T.SRGBColorSpace);c.setXYZ(i,x.r,x.g,x.b)}}g[k]=q}
return{d,g,mats:{body,fur,detail,far:body,clear}}})()}
export class Makhluk{
 constructor(R,S,size=1){const{d,g,mats}=R;this.d=d;this.size=size;this.mats=mats;this.group=new T.Group();S.add(this.group);this.bones=d.bones.map(n=>{const b=new T.Bone();b.matrixAutoUpdate=false;this.group.add(b);return b});const inv=d.bones.map(n=>M(d.rest[n]).invert());this.sk=new T.Skeleton(this.bones,inv);this.m={};
  for(const k in g){const m=new T.SkinnedMesh(g[k],mats[k]);m.frustumCulled=false;m.castShadow=k!=='fur'&&k!=='clear';m.receiveShadow=true;m.name=k;this.group.add(m);m.bind(this.sk,new T.Matrix4());this.m[k]=m}if(this.m.far)this.m.far.visible=false;
  if(d.light){this.light=new T.PointLight(d.light[2],0,d.light[4]*d.scale*size,1.6);S.add(this.light)}}
 jauh(v){for(const k in this.m)this.m[k].visible=(k==='far')===v}
 // f: nama tulang -> CFrame dunia (stud); sz: skala tubuh
 pose(f,sz=1){this.d.bones.forEach((n,j)=>{const c=f[n];if(!c)return;this.bones[j].matrix.copy(M(c)).scale(new T.Vector3(sz,sz,sz))});if(this.light){const l=this.d.light;const c=f[l[0]];if(c)this.light.position.set(...l[1]).multiplyScalar(sz).applyMatrix4(M(c))}}
 glow(k){this.mats.clear.emissiveIntensity=this.mats.body.emissiveIntensity=this.d.glow[1]*k;this.mats.detail.emissiveIntensity=this.d.dglow[1]*k;if(this.light)this.light.intensity=this.d.light[3]*k}}

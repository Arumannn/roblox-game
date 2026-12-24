import numpy as np,bpy,sys,time
from skimage.measure import marching_cubes
from sdf import *
import bmesh
t0=time.time();s=.027;lo=V(-.2,-.1,-5.1)
n=(np.array([2.3,5.1,8.6])/s).astype(int)
G=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*s for i in range(3)],indexing='ij'),-1)
from multiprocessing import get_context
J=lambda i:bear(G[i:i+4].reshape(-1,3)).reshape(-1,*n[1:])
def J2(i):return J(i)
with get_context('fork').Pool(4) as po:D=np.concatenate(po.map(J2,range(0,n[0],4)))
v,f,_,_=marching_cubes(D,0,spacing=(s,)*3);v+=lo
f=f[:,::-1] if np.einsum('i,i',np.cross(v[f[0][1]]-v[f[0][0]],v[f[0][2]]-v[f[0][0]]),grad(v[f[0][:1]])[0])<0 else f
bpy.ops.wm.read_factory_settings(use_empty=True)
B=lambda a:np.stack([a[...,0],-a[...,2],a[...,1]],-1);R=lambda a:np.stack([a[...,0],a[...,2],-a[...,1]],-1)
me=bpy.data.meshes.new('b');me.from_pydata(B(v).tolist(),[],f.tolist());ob=bpy.data.objects.new('b',me);bpy.context.collection.objects.link(ob);bpy.context.view_layer.objects.active=ob;ob.select_set(True)
bm=bmesh.new();bm.from_mesh(me)
bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(-1,0,0),clear_outer=True,dist=1e-3)
bm.to_mesh(me)
# kepala dan cakar mendapat titik lebih rapat
vg=ob.vertex_groups.new(name='rapat')
co=np.array([x.co for x in me.vertices]);r=R(co)
hd=np.clip((-3.05-r[:,2])/.4,0,1)
eye=np.clip(1.6-np.linalg.norm(r-SURF,axis=1)/.12,0,1);ear=np.clip((r[:,1]-H[1]-.6)/.1,0,1)*(r[:,2]>H[2]-.6)*(r[:,2]<H[2]+.05)*(r[:,0]>.4);nos=np.clip((H[2]-1.9-r[:,2])/.1,0,1)
W=1-np.maximum.reduce([.72*hd,.97*eye,.9*ear,.88*nos])
for i,w in enumerate(W):vg.add([i],float(w),'REPLACE')
target=int(sys.argv[1]) if len(sys.argv)>1 else 3600
m=ob.modifiers.new('d','DECIMATE');m.vertex_group='rapat';m.ratio=target/len(me.polygons);m.use_collapse_triangulate=True
bpy.ops.object.modifier_apply(modifier='d')
co=R(np.array([x.co for x in me.vertices]));e=np.zeros(len(me.edges)*2,int)
bm=bmesh.new();bm.from_mesh(me);bd={x.index for q in bm.edges if q.is_boundary for x in q.verts}
edge=np.array([i in bd for i in range(len(co))])
for _ in range(4):
    g=grad(co);g[edge,0]=0;co=co-g*bear(co)[:,None]*.9;co[edge,0]=0
me.vertices.foreach_set('co',B(co).ravel())
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=np.radians(60),island_margin=.006,area_weight=.3);
bpy.ops.object.mode_set(mode='OBJECT')
F=np.array([p.vertices[:] for p in me.polygons]);uv=np.zeros(len(me.loops)*2);me.uv_layers.active.data.foreach_get('uv',uv);uv=uv.reshape(-1,3,2)
np.savez('half.npz',v=co,f=F,uv=uv,edge=edge);print('seg',len(F)*2,'titik',len(co),'simpang',abs(bear(co)).max(),'uv',uv.min(),uv.max(),round(time.time()-t0,1))

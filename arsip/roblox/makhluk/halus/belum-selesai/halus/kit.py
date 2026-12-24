# Alat bersama untuk semua makhluk halus. Koordinat Roblox: Y atas, depan = -Z, satuan gambar (belum dikali skala).
import numpy as np,json,base64,sys,time,os,importlib
from multiprocessing import get_context
from scipy.ndimage import map_coordinates,distance_transform_edt,gaussian_filter
V=lambda *a:np.array(a,float)
nm=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
sm=lambda x:(lambda t:t*t*(3-2*t))(np.clip(x,0,1))
mix=lambda a,b,t:a+(b-a)*(t[...,None] if np.ndim(t) and np.ndim(b)==1 or np.ndim(t) and np.ndim(a)>np.ndim(t) else t)
def rgb(*c):return V(*c)/255
HERE='/home/user/halus/'
N3=[np.random.default_rng(i).random((64,64,64)).astype('f4') for i in range(4)]
def noise(p,c,i=0):return map_coordinates(N3[i],(p/c).reshape(-1,3).T,order=1,mode='grid-wrap').reshape(p.shape[:-1])
def fbm(p,c,i=0):return noise(p,c,i)*.55+noise(p,c*.47,i+1)*.3+noise(p,c*.21,(i+2)%4)*.15
def rot(ax,deg):
    a=np.radians(deg);c,s=np.cos(a),np.sin(a)
    return {'x':np.array([[1,0,0],[0,c,-s],[0,s,c]]),'y':np.array([[c,0,s],[0,1,0],[-s,0,c]]),'z':np.array([[c,-s,0],[s,c,0],[0,0,1]])}[ax]
# ---- bentuk medan jarak
def su(a,b,k):h=np.maximum(k-np.abs(a-b),0)/k;return np.minimum(a,b)-h*h*h*k/6
def ss(a,b,k):return -su(-a,b,k)
def ell(p,c,r,R=None):
    q=p-c
    if R is not None:q=q@R
    r=V(*r);k0=np.linalg.norm(q/r,axis=-1);k1=np.linalg.norm(q/(r*r),axis=-1);return k0*(k0-1)/np.maximum(k1,1e-9)
def cone(p,a,b,ra,rb,s=None):
    a,b=V(*a),V(*b)
    if s is not None:p,a,b=p/s,a/s,b/s
    ab=b-a;t=np.clip(((p-a)@ab)/max(ab@ab,1e-9),0,1);t2=t*t*(3-2*t)*.5+t*.5
    d=np.linalg.norm(p-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t2);return d*(min(s) if s is not None else 1)
def cr(P,n):  # lengkung mulus lewat titik P
    P=np.asarray(P,float);t=np.linspace(0,len(P)-1-1e-9,n);i=t.astype(int);f=(t-i)[:,None];g=lambda k:P[np.clip(i+k,0,len(P)-1)]
    return .5*(2*g(0)+(g(1)-g(-1))*f+(2*g(-1)-5*g(0)+4*g(1)-g(2))*f*f+(3*g(0)-g(-1)-3*g(1)+g(2))*f**3)
class Obj:
    def __init__(s,**k):s.__dict__.update(k)
class Spec:
    """Satu makhluk. ops: ('+',tulang,fungsi,k) atau ('-',fungsi,k), berurutan; fungsi menerima titik dunia (x>=0 kalau simetris)."""
    def __init__(s,kind,rest=None,sym=True,mirror=None,fix=None):
        s.kind=kind;d=json.load(open(HERE+f'out/rest/{rest or kind}.json'));s.scale=d['scale'];s.rest={k:s.M(v) for k,v in d['bones'].items()};s.order=sorted(s.rest);s.quills=[]
        if fix:fix(s.rest)
        if sym:s.symrest(mirror or {})
        s.sym=sym;s.mirror=mirror or {};s.ops=[];s.sheets=[];s.dense=[];s.tris=5000;s.step=.05;s.box=None;s.tex=512;s.soft=.12;s.cards=None;s.detail=[];s.glow=(0x8cf4ff,2.6);s.dglow=(0x78d6ff,1.5);s.rough=.85;s.weights=None;s.sdf_=None;s.far=.28;s.light=None
    def symrest(s,mi):
        # pose ikat dibuat simetris persis: tulang kiri cermin tulang kanan, tulang tengah tidak menengok
        X=np.diag([-1.,1,1,1])
        for a,b in mi.items():s.rest[b]=X@s.rest[a]@X
        for b in s.order:
            if b in mi or b in mi.values():continue
            m=s.rest[b];x=1. if m[0,0]>0 else -1.;c=m[1:3,1:3];u=nm(c[:,0]);w=np.array([-u[1],u[0]])*x;q=np.eye(4);q[0,0]=x;q[1:3,1]=u;q[1:3,2]=w;q[1:3,3]=m[1:3,3];s.rest[b]=q
    def pi(s,part):return [x.part for x in s.sheets].index(part)+(1 if s.ops or s.sdf_ else 0)
    def quill(s,bone,p,d,n,l,w,tint,row=1,bend=0.,seg=2,ti=0,mirror=True,sn=None):s.quills.append((bone,V(*p),nm(V(*d)),nm(V(*n)),l,w,V(*tint),row,bend,seg,ti,mirror and s.sym,sn))
    @staticmethod
    def M(c):m=np.eye(4);m[:3,3]=c[:3];m[:3,:3]=np.reshape(c[3:],(3,3));return m
    def L(s,b,*p):  # titik tulang ke dunia
        p=np.asarray(p if len(p)>1 else p[0],float);m=s.rest[b];return p@m[:3,:3].T+m[:3,3]
    def D(s,b,d):return np.asarray(d,float)@s.rest[b][:3,:3].T
    def E(s,b,c,r,k=.2,R=None,bone=None):
        C,Q=s.L(b,*c),s.rest[b][:3,:3]@(R if R is not None else np.eye(3));s.ops.append(('+',bone or b,lambda p:ell(p,C,r,Q),k))
    def C(s,b,a,c,ra,rb,k=.2,bone=None,b2=None):
        A,B=s.L(b,*a),s.L(b2 or b,*c);s.ops.append(('+',bone or b,lambda p:cone(p,A,B,ra,rb),k))
    def F(s,bone,f,k=.2):s.ops.append(('+',bone,f,k))
    def cutE(s,b,c,r,k=.1,R=None):
        C,Q=s.L(b,*c),s.rest[b][:3,:3]@(R if R is not None else np.eye(3));s.ops.append(('-',None,lambda p:ell(p,C,r,Q),k))
    def cut(s,f,k=.1):s.ops.append(('-',None,f,k))
    def surf(s,p0,d,far=.8):  # titik permukaan di sepanjang arah d dari luar ke dalam
        d=nm(V(*d));t=np.linspace(far,-far,3001);c=V(*p0)+t[:,None]*d;return c[np.argmax(s.sdf(c)<0)]
    def eye(s,bone,p0,d,r,tint,sink=.45,lid=1.,sock=1.,tilt=.12,k=.4,look=None,a=9,b=5,shine=True):
        """bola mata setengah tertanam dengan kelopak; mengembalikan pusatnya"""
        d=nm(V(*d))
        if sock:q=s.surf(p0,d);s.cut(lambda p,q=q:np.linalg.norm(p-q-d*r*2.0*1.,axis=-1)-r*2.0-.12*r*sock,r*1.2)
        E=s.surf(p0,d)-d*r*sink;x=nm(np.cross(V(0,1,0),d));u=np.cross(d,x);i=1 if x[2]<0 else -1
        if lid:
            P=lambda a,h,f:tuple(E+r*(x*a*i+u*h+d*f));L=[(P(1.15,tilt*.4,.45),P(.35,.66-tilt,.8),.16,.34),(P(.35,.66-tilt,.8),P(-.5,.74,.7),.34,.31),(P(-.5,.74,.7),P(-1.15,.25,.4),.31,.15),(P(1.1,-.1,.45),P(0,-.85,.6),.12,.19),(P(0,-.85,.6),P(-1.1,-.05,.4),.19,.12)]
            for u0,u1,ra,rb in L:s.ops.append(('+',bone,lambda p,u0=u0,u1=u1,ra=ra*r*lid,rb=rb*r*lid:cone(p,u0,u1,ra,rb),k*r))
        lk=nm(V(*look)) if look is not None else d;small(s,eye(E,r,lk,a,b),bone,tint)
        if shine:small(s,eye(E+nm(lk+V(.16,.32,0))*r*.93,r*.16,lk,5,2),bone);s.detail[-1][0].band=6
        s.dense.append((E,r*2.6,.12));s.EY=E;s.ER=r;return E
    def eye_dark(s,p,w=1.18,soft=.25):return sm((w*s.ER-np.linalg.norm(s.fold(p)-s.EY,axis=1))/(soft*s.ER))
    def fold(s,p):
        if not s.sym:return p
        q=p.copy();q[...,0]=np.abs(q[...,0]);return q
    def sdf(s,p):
        p=s.fold(p)
        if s.sdf_:return s.sdf_(p)
        d=None
        for o,b,f,k in s.ops:
            x=f(p);d=x if d is None else su(d,x,k) if o=='+' else ss(d,x,k)
        return d
    def grad(s,p,e=None):
        e=e or s.step*.35;g=np.stack([s.sdf(p+e*np.eye(3)[i])-s.sdf(p-e*np.eye(3)[i]) for i in range(3)],-1);return nm(g)
    def bone_w(s,p):  # bobot lunak menurut bentuk terdekat; p dunia, sisi kiri memakai tulang cermin
        if s.weights:return s.weights(s,p)
        q=s.fold(p);D={}
        for o,b,f,k in s.ops:
            if o=='+':x=f(q);D[b]=np.minimum(D[b],x) if b in D else x
        W=np.zeros((len(p),len(s.order)));m=np.min(list(D.values()),0)
        for b,x in D.items():
            w=np.exp(-np.minimum((x-m)/s.soft,40))
            if s.sym and b in s.mirror:
                l=p[:,0]<0;W[~l,s.order.index(b)]+=w[~l];W[l,s.order.index(s.mirror[b])]+=w[l]
            else:W[:,s.order.index(b)]+=w
        return W
def top4(W):
    i=np.argsort(-W,1)[:,:4]
    if W.shape[1]<4:i=np.pad(i,((0,0),(0,4-W.shape[1])))
    w=np.take_along_axis(W,i,1)
    if W.shape[1]<4:w[:,W.shape[1]:]=0
    return i,w/np.maximum(w.sum(1,keepdims=True),1e-9)
def chain_w(s,p,bones,ends=None,soft=.35):
    """bobot sepanjang rantai tulang: tiap tulang mulai di titik nolnya; campuran di sekitar sendi"""
    J=np.array([s.rest[b][:3,3] for b in bones]);W=np.zeros((len(p),len(s.order)));u=np.zeros(len(p));best=np.full(len(p),1e9)
    E=np.concatenate([J[1:],[ends if ends is not None else 2*J[-1]-J[-2]]]) if len(J)>1 else np.array([J[0]+V(0,1,0)])
    for i in range(len(J)):
        ab=E[i]-J[i];t=((p-J[i])@ab)/max(ab@ab,1e-9);tc=np.clip(t,0 if i else -9,1 if i<len(J)-1 else 9);d=np.linalg.norm(p-J[i]-np.clip(tc,0,1)[:,None]*ab,axis=1);b=d<best-1e-9;best[b]=d[b];u[b]=i+np.clip(tc[b],0,.999)
    for i,b in enumerate(bones):
        l=sm((u-i)/soft*.5+.5) if i else 1.;r=1-sm((u-i-1)/soft*.5+.5) if i<len(bones)-1 else 1.;W[:,s.order.index(b)]+=l*r
    return W
# ---- lembaran dan tabung: titik, arah, segitiga, dan koordinat (s,t) untuk melukis
def grid_faces(a,b,flip=False):
    f=[t for i in range(a) for j in range(b) for t in((i*(b+1)+j,(i+1)*(b+1)+j,(i+1)*(b+1)+j+1),(i*(b+1)+j,(i+1)*(b+1)+j+1,i*(b+1)+j+1))];f=np.array(f);return f[:,::-1] if flip else f
def sheet(fn,nt,ns,thick=.03,edge=1.,mid=0.,trans=False):
    """fn(s,t) -> titik; s melintang 0..1, t memanjang 0..1. Dua sisi, tertutup di tepi."""
    t,s=np.meshgrid(np.linspace(0,1,nt+1),np.linspace(0,1,ns+1),indexing='ij');s,t=s.ravel(),t.ravel();e=1e-3
    p=fn(s,t);ps=fn(np.minimum(s+e,1),t)-fn(np.maximum(s-e,0),t);pt=fn(s,np.minimum(t+e,1))-fn(s,np.maximum(t-e,0));n=np.cross(ps,pt);bad=np.linalg.norm(n,axis=1)<1e-12
    if bad.any():  # ujung lancip: pinjam arah tetangga
        g=n.reshape(nt+1,ns+1,3)
        for i in range(nt+1):
            if np.linalg.norm(g[i],axis=1).max()<1e-12:g[i]=g[i-1] if i else g[1]
        n=g.reshape(-1,3)
    n=nm(n);th=thick*np.clip(4*s*(1-s)*edge,0,1)**.5*np.clip(1-t**6,0,1)**.5/2+0*t
    f=grid_faces(nt,ns);nv=len(p);P=np.concatenate([p+n*th[:,None],p-n*th[:,None]]);N=np.concatenate([n,-n]) if not trans else np.concatenate([n,n])*(1 if trans is True else trans);Fa=f if (np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]])*n[f].mean(1)).sum()>0 else f[:,::-1]
    return Obj(v=P,n=N,f=np.concatenate([Fa,Fa[:,::-1]+nv]),st=np.tile(np.stack([s,t],1),(2,1)),side=np.repeat([0,1],nv),nuv=nv)
def tube(path,rad,sides=8,up=V(0,0,1),flat=1.,cap=True):
    path=np.asarray(path,float);n=len(path);T=nm(np.gradient(path,axis=0));a=np.cross(up,T[0]);a=nm(a if np.linalg.norm(a)>1e-3 else np.cross(V(1,0,0),T[0]));P,N,st=[],[],[];rad=np.broadcast_to(np.asarray(rad,float),(n,));dr=np.gradient(rad)/np.maximum(np.linalg.norm(np.gradient(path,axis=0),axis=1),1e-9)
    L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(path,axis=0),axis=1))]);L/=L[-1]
    for i in range(n):
        a=nm(a-T[i]*(a@T[i]));b=np.cross(T[i],a)
        for j in range(sides+1):
            w=j/sides*2*np.pi;d=a*np.cos(w)+b*np.sin(w)*flat;P.append(path[i]+d*rad[i]);N.append(nm(a*np.cos(w)*flat+b*np.sin(w)-T[i]*dr[i]));st.append((j/sides,L[i]))
    f=grid_faces(n-1,sides);P,N=np.array(P),np.array(N);c=np.cross(P[f[:,1]]-P[f[:,0]],P[f[:,2]]-P[f[:,0]]);f=f if (c*N[f].mean(1)).sum()>0 else f[:,::-1];f=f[np.linalg.norm(np.cross(P[f[:,1]]-P[f[:,0]],P[f[:,2]]-P[f[:,0]]),axis=1)>1e-10]
    return Obj(v=P,n=N,f=f,st=np.array(st),side=np.zeros(len(P),int),nuv=len(P))
# tambah lembaran ke makhluk: at = daftar tulang (bentuk ditulis di ruang tulang) atau None (ruang dunia); w = fungsi bobot dunia
def put(s,part,mesh,at=None,w=None,mirror=False,loc=None,clear=False):s.sheets.append(Obj(part=part,m=mesh,at=at,w=w,mirror=mirror,loc=loc,clear=clear))
def loc(p=(0,0,0),R=None,k=1.):m=np.eye(4);m[:3,:3]=(R if R is not None else np.eye(3))*k;m[:3,3]=p;return m
def lathe(P,sides=10,wob=None):
    """putaran profil (r,y) dari tengah bawah, lewat bibir, ke puncak"""
    P=np.asarray(P,float);n=len(P);g=np.gradient(P,axis=0);L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]);L/=L[-1];V_,N,st=[],[],[]
    for i in range(n):
        for j in range(sides+1):
            w=j/sides*2*np.pi;c,q=np.cos(w),np.sin(w);r,y=P[i]
            if wob:r,y=wob(r,y,w,L[i])
            V_.append((r*c,y,r*q));N.append(nm(V(g[i,1]*c,-g[i,0],g[i,1]*q)));st.append((j/sides,L[i]))
    f=grid_faces(n-1,sides);p,N=np.array(V_),np.array(N);c=np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]]);f=f if (c*N[f].mean(1)).sum()>0 else f[:,::-1];f=f[np.linalg.norm(np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]]),axis=1)>1e-10]
    return Obj(v=p,n=N,f=f,st=np.array(st),side=np.zeros(len(p),int),nuv=len(p))
def setengah(R,z,sides=8,a0=0.,a1=np.pi):
    """kulit setengah lingkar (x>=0) sepanjang sumbu Z; R(z,a) -> (x,y); a = 0 di punggung sampai pi di perut"""
    z=np.asarray(z,float);A=np.linspace(a0,a1,sides+1);Z,Q=np.meshgrid(z,A,indexing='ij');Z,Q=Z.ravel(),Q.ravel();e=1e-3;f=lambda zz,a:np.stack([*R(zz,a),zz],-1)
    p=f(Z,Q);p[:,0]=np.where((Q<1e-6)|(Q>np.pi-1e-6),0,p[:,0]);n=nm(np.cross(f(Z,Q+e)-f(Z,Q-e),f(Z+e,Q)-f(Z-e,Q)));n=np.where((n[:,:1]*p[:,:1]+n[:,1:2]*(p[:,1:2]-0))<0,-n,n);n[(Q<1e-6)|(Q>np.pi-1e-6),0]=0;n=nm(n)
    F=grid_faces(len(z)-1,sides);c=np.cross(p[F[:,1]]-p[F[:,0]],p[F[:,2]]-p[F[:,0]]);F=F if (c*n[F].mean(1)).sum()>0 else F[:,::-1];F=F[np.linalg.norm(np.cross(p[F[:,1]]-p[F[:,0]],p[F[:,2]]-p[F[:,0]]),axis=1)>1e-10]
    return Obj(v=p,n=n,f=F,st=np.stack([(Q-a0)/(a1-a0),(Z-z[0])/(z[-1]-z[0])],1),side=np.zeros(len(p),int),nuv=len(p))
def ikat(p=(0,0,0),R=None):m=np.eye(4);m[:3,3]=p;m[:3,:3]=R if R is not None else np.eye(3);return m
def leaf(L,w,nt=5,ns=4,thick=.02,wide=.45,fold=.25,curl=.1,root=.12,tip=1.,scal=0,trans=False):
    """daun atau bulu di ruang tulang: Y memanjang, X melintang, Z sisi luar"""
    def f(s,t):
        x=(s-.5)*2;q=np.where(t<wide,root+(1-root)*np.sin(np.pi/2*np.clip(t/wide,0,1))**.8,np.cos(np.pi/2*np.clip((t-wide)/(1-wide),0,1))**tip);b=w/2*q
        return np.stack([x*b,L*t-(scal*b*x*x if scal else 0),-fold*b*x*x+curl*L*t*t],-1)
    return sheet(f,nt,ns,thick,trans=trans)
def scal(u,v):
    """bulu atau sisik bersusun: u melintang, v ke arah ujung; hasil: jarak ke tepi ujung, x di dalam helai, nomor acak"""
    T=np.full(u.shape,np.nan);X=np.zeros(u.shape);I=np.zeros(u.shape);j0=np.floor(v)
    for dj in(-1,0,1,2):
        j=j0+dj;o=np.mod(j,2)*.5;c=np.floor(u-o)+.5+o;x=(u-c)*2;tip=j+.75*(1-x*x);k=np.isnan(T)&(v<tip);T=np.where(k,tip-v,T);X=np.where(k,x,X);I=np.where(k,np.mod(np.sin(c*127.1+j*311.7)*43758.5,1),I)
    return np.nan_to_num(T),X,I
# ---- bulu, sisik
def furh(p,f,L,scale=1.,mixw=(.4,.36,.24)):
    h=0
    for c,l,a,i in((.0145*scale,.2*scale,mixw[0],0),(.038*scale,.3*scale,mixw[1],1),(.1*scale,.42*scale,mixw[2],2)):
        t=np.linspace(0,1,13);q=0
        for x in t:q=q+noise(p-f*(x*l*L)[...,None],c,i)*(1-x*.75)
        q/=(1-t*.75).sum();h=h+a*np.clip((q-.5)*(2.6,2.2,1.8)[i]+.5,0,1)
    return h
def cells(p,c,seed=0):  # jarak ke pusat sel terdekat dan tepi sel, untuk sisik dan bintil
    g=np.floor(p/c).astype(int);b1=np.full(p.shape[:-1],9.);b2=b1.copy();idv=np.zeros(p.shape[:-1])
    for o in np.ndindex(3,3,3):
        q=g+np.array(o)-1;h=(q[...,0]*73856093^q[...,1]*19349663^q[...,2]*83492791^(seed*2654435))&0xffff;r=np.stack([(h*k%1009)/1009 for k in(17,57,131)],-1);d=np.linalg.norm((q+.15+.7*r)-p/c,axis=-1)
        n=d<b1;b2=np.where(n,b1,np.minimum(b2,d));idv=np.where(n,(h%977)/977,idv);b1=np.where(n,d,b1)
    return b1,b2-b1,idv
# ---- bangun
def B(a):return np.stack([a[...,0],-a[...,2],a[...,1]],-1)
def _eval(a):return S_.sdf(a)
def body_mesh(s):
    global S_
    S_=s;lo,hi=V(*s.box[0]),V(*s.box[1])
    if s.sym:lo[0]=-3*s.step
    n=np.ceil((hi-lo)/s.step).astype(int);G=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*s.step for i in range(3)],indexing='ij'),-1)
    from skimage.measure import marching_cubes
    with get_context('fork').Pool(4) as po:D=np.concatenate(po.map(_eval,[G[i:i+4] for i in range(0,n[0],4)]))
    if min(D[-1].min(),D[:,0].min(),D[:,-1].min(),D[:,:,0].min(),D[:,:,-1].min())<0 or (not s.sym and D[0].min()<0):print('  PERINGATAN bentuk menyentuh tepi kotak')
    v,f,_,_=marching_cubes(D,0,spacing=(s.step,)*3);v=v+lo;c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    if (c*s.grad(v[f[:,0]])).sum()<0:f=f[:,::-1]
    return v,f
def blender(s):
    """badan disederhanakan, semua bagian dibentangkan ke satu gambar. Hasil: daftar bagian dengan titik, segitiga, uv per sudut"""
    import bpy,bmesh
    bpy.ops.wm.read_factory_settings(use_empty=True);objs=[]
    def obj(v,f,name):
        me=bpy.data.meshes.new(name);me.from_pydata(B(v).tolist(),[],[list(map(int,x)) for x in f]);o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);return o
    edge=None;sel=lambda o:(bpy.ops.object.select_all(action='DESELECT'),o.select_set(True),setattr(bpy.context.view_layer.objects,'active',o))
    inv=lambda a:np.stack([a[...,0],a[...,2],-a[...,1]],-1)
    if s.ops or s.sdf_:
        v,f=body_mesh(s);o=obj(v,f,'badan');me=o.data;sel(o)
        if s.sym:
            bm=bmesh.new();bm.from_mesh(me);bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(-1,0,0),clear_outer=True,dist=1e-3);bm.to_mesh(me);bm.free()
        r=inv(np.array([x.co for x in me.vertices]));w=np.ones(len(r))
        for c,rad,dens in s.dense:
            q=r.copy();d=np.linalg.norm((q-V(*c))/rad,axis=1);w=np.minimum(w,1-(1-dens)*sm(1.5-d))
        g=o.vertex_groups.new(name='rapat')
        for i,x in enumerate(w):g.add([i],float(x),'REPLACE')
        tgt=s.tris//(2 if s.sym else 1);m=o.modifiers.new('d','DECIMATE');m.vertex_group='rapat';m.ratio=min(1,tgt/len(me.polygons));m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
        r=inv(np.array([x.co for x in me.vertices]));edge=np.zeros(len(r),bool)
        if s.sym:
            bm=bmesh.new();bm.from_mesh(me);edge[list({x.index for q in bm.edges if q.is_boundary for x in q.verts})]=True;bm.free()
        for _ in range(4):
            gr=s.grad(r);gr[edge,0]=0;st=np.clip(s.sdf(r),-s.step,s.step);r=r-gr*st[:,None]*.9;r[edge,0]=0
        me.vertices.foreach_set('co',B(r).ravel());bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=np.radians(60),island_margin=.004,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT');me.uv_layers.active.name='UV'
        if getattr(s,'potong',None):
            for p_ in me.polygons:
                k_=int(np.searchsorted(s.potong,-p_.center[1]))
                for li in p_.loop_indices:me.uv_layers.active.data[li].uv[0]+=10*k_
        objs.append((o,None))
    for sh in s.sheets:
        m=sh.m;keep=m.side[m.f[:,0]]==0;f=m.f[keep];o=obj(m.v,f,'l');u=o.data.uv_layers.new(name='UV')
        # ukuran bentangan mengikuti ukuran nyata
        e=m.v[:m.nuv];g=e.reshape(-1,int(np.sum(m.st[:m.nuv,1]==m.st[0,1])),3) if True else e
        wid=np.linalg.norm(np.diff(g,axis=1),axis=2).sum(1).max();lng=np.linalg.norm(np.diff(g,axis=0),axis=2).sum(0).max()
        uv=m.st[f.ravel()]*[wid,lng]*.1;u.data.foreach_set('uv',uv.ravel());objs.append((o,keep))
    bpy.ops.object.select_all(action='DESELECT')
    for o,_ in objs:o.select_set(True);o['i']=0
    bpy.context.view_layer.objects.active=objs[0][0];bpy.context.scene.tool_settings.use_uv_select_sync=False
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale()
    # wajah lebih rinci: pulau di sana diperbesar lewat s.texel
    bpy.ops.uv.pack_islands(margin=.006,rotate=True);bpy.ops.object.mode_set(mode='OBJECT');out=[]
    for o,_ in objs:
        me=o.data;F=np.array([p.vertices[:] for p in me.polygons]);uv=np.zeros(len(me.loops)*2);me.uv_layers['UV'].data.foreach_get('uv',uv);out.append((inv(np.array([x.co for x in me.vertices])),F,uv.reshape(-1,3,2)))
    return out,edge
def raster(Z,parts):
    K=dict(p=3,n=3,T=3,B=3,st=2);A={k:np.zeros((Z,Z,c),'f4') for k,c in K.items()};A['du']=np.zeros((Z,Z,3),'f4');A['dv']=A['du'].copy();pid=np.full((Z,Z),-1)
    for pi,(v,n,st,F,uv) in enumerate(parts):
        e1,e2=v[F[:,1]]-v[F[:,0]],v[F[:,2]]-v[F[:,0]];d1,d2=uv[:,1]-uv[:,0],uv[:,2]-uv[:,0];det=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1];det=np.where(abs(det)<1e-14,1e-14,det)
        PU=(e1*d2[:,1:2]-e2*d1[:,1:2])/det[:,None]/Z;PV=(e2*d1[:,:1]-e1*d2[:,:1])/det[:,None]/Z
        for k,(f,u) in enumerate(zip(F,uv*Z-.5)):
            a0,b0=np.maximum(np.floor(u.min(0)).astype(int)-1,0);a1,b1=np.minimum(np.ceil(u.max(0)).astype(int)+2,Z)
            if a1<=a0 or b1<=b0:continue
            E=np.array([u[1]-u[0],u[2]-u[0]]).T;dt=E[0,0]*E[1,1]-E[0,1]*E[1,0]
            if abs(dt)<1e-9:continue
            X,Y=np.meshgrid(np.arange(a0,a1),np.arange(b0,b1));qx,qy=X-u[0,0],Y-u[0,1];w1=(qx*E[1,1]-qy*E[0,1])/dt;w2=(qy*E[0,0]-qx*E[1,0])/dt;w=np.stack([1-w1-w2,w1,w2],-1)
            free=pid[b0:b1,a0:a1]<0;ok=((w>-.03).all(-1)&free)|(w>=0).all(-1)
            if not ok.any():continue
            yy,xx=Y[ok],X[ok];w=w[ok];A['p'][yy,xx]=w@v[f];A['n'][yy,xx]=w@n[f];A['st'][yy,xx]=w@st[f];A['du'][yy,xx]=PU[k];A['dv'][yy,xx]=PV[k];pid[yy,xx]=pi
    return A,pid
def _paint(a):
    P=a;return S_.paint(P)
def bake(s,parts):
    """lukis semua titik gambar: warna, kasar, nyala, dan tinggi permukaan menjadi arah permukaan"""
    global S_
    S_=s;Z=s.tex;A,pid=raster(Z,parts);mask=pid>=0;n=nm(A['n'][mask].astype(float));p=A['p'][mask].astype(float);st=A['st'][mask].astype(float);pi=pid[mask];ch=np.array_split(np.arange(len(p)),24)
    with get_context('fork').Pool(4) as po:R=po.map(_paint,[Obj(p=p[c],n=n[c],st=st[c],part=pi[c],N=len(c)) for c in ch])
    g=lambda k,d:np.concatenate([np.broadcast_to(np.asarray(r.get(k,d),float),(len(c),)+np.shape(d)) for r,c in zip(R,ch)])
    col,rough,glow,h=g('col',np.zeros(3)),g('rough',s.rough),g('glow',0.),g('h',0.)
    idx=distance_transform_edt(~mask,return_distances=False,return_indices=True)
    full=lambda a:(lambda o:(o.__setitem__(mask,a),o[idx[0],idx[1]])[1])(np.zeros((Z,Z)+a.shape[1:]))
    H=np.zeros((Z,Z));H[mask]=h;du,dv=np.zeros((Z,Z)),np.zeros((Z,Z));same=lambda ax:(pid==np.roll(pid,-1,ax))&mask&np.roll(mask,-1,ax)
    # beda maju, atau mundur kalau tetangganya bagian lain
    for o,ax in((du,1),(dv,0)):
        f=np.roll(H,-1,ax)-H;ok=same(ax)&(np.linalg.norm(np.roll(A['p'],-1,ax)-A['p'],axis=-1)<8*np.linalg.norm(A['du'] if ax else A['dv'],axis=-1)+1e-6);b=np.roll(f,1,ax);okb=np.roll(ok,1,ax);o[:]=np.where(ok&okb,(f+b)/2,np.where(ok,f,np.where(okb,b,0)))
    U,W=A['du'][mask].astype(float),A['dv'][mask].astype(float);guu,gvv,guv=(U*U).sum(-1),(W*W).sum(-1),(U*W).sum(-1);dt=np.maximum(guu*gvv-guv**2,1e-18);hu,hv=du[mask],dv[mask]
    gr=((gvv*hu-guv*hv)/dt)[:,None]*U+((guu*hv-guv*hu)/dt)[:,None]*W;l=np.linalg.norm(gr,axis=1);gr*=np.minimum(1,1.2/np.maximum(l,1e-9))[:,None]
    T=nm(U-n*(U*n).sum(-1,keepdims=True));Bt=nm(W-n*(W*n).sum(-1,keepdims=True));nn=nm(n-gr);tn=nm(np.stack([(nn*T).sum(-1),(nn*Bt).sum(-1),np.maximum((nn*n).sum(-1),.2)],-1))
    from PIL import Image
    def save(k,a,z=None):
        im=Image.fromarray(np.clip(a*255+.5,0,255).astype('u1')[::-1]);im=im.resize((z,z),Image.LANCZOS) if z and z!=Z else im;im.save(HERE+f'out/m/{s.kind}_{k}.png')
    save('color',full(col));save('normal',full(tn*.5+.5));save('mask',full(np.stack([rough,glow,g('metal',0.)],-1)))
    s.fill=mask.mean();return
def assemble(s):
    t0=time.time();os.makedirs(HERE+'out/m',exist_ok=True);raw,edge=blender(s);parts=[];meshes=[];hasb=bool(s.ops or s.sdf_);src=([None] if hasb else [])+s.sheets
    for (v,F,uv),sh in zip(raw,src):
        if sh is None:
            n=s.grad(v)
            if s.sym:n[edge,0]=0;n=nm(n)
            parts.append((v,n,np.zeros((len(v),2)),F,uv));meshes.append((v,n,F,uv))
        else:
            m=sh.m;A=(s.rest[sh.at[0]] if sh.at else np.eye(4))@(sh.loc[0] if sh.loc else np.eye(4));parts.append((m.v@A[:3,:3].T+A[:3,3],nm(m.n@A[:3,:3].T),m.st,F,uv))
    t1=time.time();bake(s,parts);t2=time.time()
    LA={0:[[],[],[],[],[]],1:[[],[],[],[],[]]};B0={0:0,1:0};VV,NN,UU,FF,WW=LA[0]
    def add(v,n,F,uv,W,ke=0):
        VV,NN,UU,FF,WW=LA[ke];base=B0[ke]
        key=np.concatenate([F.reshape(-1,1),np.round(uv.reshape(-1,2)*1e6)],1).astype(np.int64);uq,ii,iv=np.unique(key,axis=0,return_index=True,return_inverse=True)
        VV.append(v[uq[:,0]]);NN.append(n[uq[:,0]]);UU.append(uv.reshape(-1,2)[ii]);FF.append(iv.reshape(-1,3)+base);WW.append(W[uq[:,0]]);B0[ke]+=len(uq)
    k=0
    if hasb:
        v,F,uv=raw[0];n=meshes[0][1];add(v,n,F,uv,s.bone_w(v));k=1
        if s.sym:
            # titik di garis tengah dipakai bersama lewat arah yang sama, jadi tidak ada garis sambungan
            mv=v*V(-1,1,1);mp=mv.copy();mp[edge,0]=-1e-9;W=s.bone_w(mp);W[edge]=(W[edge]+s.bone_w(np.where(edge[:,None],v+V(1e-9,0,0),v))[edge])/2;WW[0]=WW[0]
            add(mv,n*V(-1,1,1),F[:,::-1],uv[:,::-1],W)
    for (v,F,uv),sh in zip(raw[k:],s.sheets):
        m=sh.m;back=m.f[m.side[m.f[:,0]]==1]
        F2=np.concatenate([F,back]) if len(back) else F
        if len(back):
            lut={tuple(f):u for f,u in zip(map(tuple,F),uv)};nb=m.nuv;uv2=np.concatenate([uv,np.array([lut[tuple(f[::-1]-nb)][::-1] for f in back])])
        else:uv2=uv
        for ib,b in enumerate(sh.at or [None]):
            A=(s.rest[b] if b else np.eye(4))@(sh.loc[ib] if sh.loc else np.eye(4));w=m.v@A[:3,:3].T+A[:3,3];n=nm(m.n@A[:3,:3].T)
            for sg in((1,-1) if sh.mirror else (1,)):
                q=w*V(sg,1,1);
                if callable(sh.w):W=sh.w(q)
                else:
                    W=np.zeros((len(q),len(s.order)));bb=(sh.w or b);bb=s.mirror.get(bb,bb) if sg<0 else bb;W[:,s.order.index(bb)]=1
                add(q,n*V(sg,1,1),F2 if sg>0 else F2[:,::-1],uv2 if sg>0 else uv2[:,::-1],W,int(sh.clear))
    v,n,u,f,W=map(np.concatenate,(VV,NN,UU,FF,WW));s.near=(v,n,u,f,W);out=dict(kind=s.kind,scale=s.scale,bones=s.order,rest={b:s.rest[b][:3,3].tolist()+s.rest[b][:3,:3].ravel().tolist() for b in s.order},glow=s.glow,dglow=s.dglow,rough=s.rough,light=s.light,tex=s.tex,bening=getattr(s,'bening',.55))
    out['body']=pack(v,n,u,f,W)
    if LA[1][0]:
        cl=[*map(np.concatenate,LA[1])];out['clear']=pack(*cl);s.near=(np.concatenate([v,cl[0]]),np.concatenate([n,cl[1]]),np.concatenate([u,cl[2]]),np.concatenate([f,cl[3]+len(v)]),np.concatenate([W,cl[4]]))
    if s.cards or s.quills:out['fur']=cards(s)
    if s.detail:out['detail']=detail(s)
    if s.far:out['far']=far(s)
    c=dict(badan=len(f)+(out['clear']['nf'] if 'clear' in out else 0),helai=out.get('nf',0) or (out['fur']['nf'] if 'fur' in out else 0),kecil=out['detail']['nf'] if 'detail' in out else 0);c['total']=sum(c.values());c['jauh']=out['far']['nf'] if 'far' in out else 0;c['tulang']=len(s.order);c['gambar']=s.tex;c['isi']=round(float(s.fill),2);out['count']=c
    json.dump(out,open(HERE+f'out/m/{s.kind}.json','w'));print(s.kind,c,f'bentuk {t1-t0:.0f}s lukis {t2-t1:.0f}s total {time.time()-t0:.0f}s')
def b64(a):return base64.b64encode(np.ascontiguousarray(a).tobytes()).decode()
def pack(v,n,u,f,W,c=None):
    i,w=top4(W);o=dict(p=b64(v.astype('f4')),n=b64(n.astype('f4')),u=b64(u.astype('f4')),i=b64(f.astype('u4')),si=b64(i.astype('u2')),sw=b64(w.astype('f4')),nf=len(f))
    if c is not None:o['c']=b64(np.clip(c,0,1).astype('f4'))
    return o
def far(s):
    """versi jauh: jala yang sama disederhanakan lagi, gambar yang sama"""
    import bpy
    v,n,u,f,W=s.near;me=bpy.data.meshes.new('j')
    # satukan titik yang tempat dan uv-nya sama supaya sambungan gambar tetap
    me.from_pydata(v.tolist(),[],f.tolist());ul=me.uv_layers.new(name='UV');ul.data.foreach_set('uv',u[f.ravel()].ravel());o=bpy.data.objects.new('j',me);bpy.context.collection.objects.link(o);bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    import bmesh
    bm=bmesh.new();bm.from_mesh(me);bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-5);bm.to_mesh(me);bm.free()
    m=o.modifiers.new('d','DECIMATE');m.ratio=s.far;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
    q=np.array([x.co for x in me.vertices]);F=np.array([p.vertices[:] for p in me.polygons]);uv=np.zeros(len(me.loops)*2);me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,2)
    from scipy.spatial import cKDTree
    j=cKDTree(v).query(q)[1];key=np.concatenate([F.reshape(-1,1),np.round(uv*1e5)],1).astype(np.int64);uq,ii,iv=np.unique(key,axis=0,return_index=True,return_inverse=True);k=uq[:,0]
    return pack(q[k],n[j[k]],uv[ii],iv.reshape(-1,3),W[j[k]])
def cards(s):
    """helai di gambar bersama: baris atas jambul bulu (4), baris bawah helai sayap (4)"""
    P,N,U,FA,C,WQ=[],[],[],[],[],[];o=s.cards;vi=0
    for b,p,d,n,l,w,tint,row,bend,seg,ti,mi,sn in s.quills:
        A=s.rest[b];R=A[:3,:3];r_=nm(np.cross(d,n));n=nm(np.cross(r_,d))
        for sg in((1,-1) if mi else (1,)):
            S=V(sg,1,1);pos=p.copy();dd=d
            for q in range(seg+1):
                t=q/seg
                for x in(-.5,.5):P.append(((pos+r_*x*w)@R.T+A[:3,3])*S);N.append(nm(((nm(V(*sn)) if sn is not None else n)+r_*x*.2)@R.T)*S);U.append(((ti+(x+.5)*.98+.01)/4,(t*.97+.015)/2+(.5 if row==0 else 0)));C.append(tint);z=np.zeros(len(s.order));z[s.order.index(s.mirror.get(b,b) if sg<0 else b)]=1;WQ.append(z)
                dd=nm(d-n*bend*t);pos=pos+dd*l/seg
            for q in range(seg):
                a_=vi+q*2;g=[(a_,a_+1,a_+3),(a_,a_+3,a_+2)];FA+=g if sg>0 else [z[::-1] for z in g]
            vi+=2*(seg+1)
    if o is None:return pack(*map(np.array,(P,N,U,FA,WQ,C)))
    rng=np.random.default_rng(o.get('seed',7));v,F=s.near[0],s.near[3];nb=s.near[1];M=o['n'];a=v[F[:,0]];e1,e2=v[F[:,1]]-a,v[F[:,2]]-a;ar=np.linalg.norm(np.cross(e1,e2),axis=1);k=rng.choice(len(F),M*16,p=ar/ar.sum());r1=np.sqrt(rng.random(len(k)));r2=rng.random(len(k));ba=np.stack([1-r1,r1*(1-r2),r1*r2],-1)
    p=np.einsum('ij,ijk->ik',ba,v[F[k]]);n=nm(np.einsum('ij,ijk->ik',ba,nb[F[k]]))
    if s.sym:p[:,0]=np.abs(p[:,0]);n[:,0]=np.where(v[F[k]].mean(1)[:,0]<0,-n[:,0],n[:,0])
    ok=s.sdf(p)<s.step*.6 if (s.ops or s.sdf_) else np.ones(len(p),bool);p,n=p[ok],n[ok];f,L=s.flow(p,n)[:2];ln=o['len'](p,n)*np.ones(len(p));gap=o['gap']*np.ones(len(p));keep=[];grid={}
    cell=float(gap.max())
    for i in np.where(ln>0)[0]:
        c=tuple((p[i]//cell).astype(int));near=[j for a_ in(-1,0,1) for b_ in(-1,0,1) for d_ in(-1,0,1) for j in grid.get((c[0]+a_,c[1]+b_,c[2]+d_),())]
        if all(np.linalg.norm(p[i]-p[j])>o['gap'] for j in near):grid.setdefault(c,[]).append(i);keep.append(i)
        if len(keep)>=M:break
    RO=[];seg=o.get('seg',2);row=o.get('row',0);tint=o['tint'](p,n) if 'tint' in o else np.clip(s.paint(Obj(p=p,n=n,st=np.zeros((len(p),2)),part=np.zeros(len(p),int),N=len(p)))['col']*o.get('bright',1.06),0,1);wr=o.get('wide',.62);lift=o.get('lift',.34);W0=s.bone_w
    for i in keep:
        r_=nm(np.cross(f[i],n[i]));f_=nm(f[i]+r_*rng.normal(0,.15));r_=nm(np.cross(f_,n[i]));ti=rng.integers(4);l=ln[i];w=l*wr;lf=lift*(.75+.5*rng.random())
        for sg in((1,-1) if s.sym else (1,)):
            S=V(sg,1,1);pos=p[i]-n[i]*.05*l-f_*l*.2
            for q in range(seg+1):
                t=q/seg
                for x in(-.5,.5):P.append((pos+r_*x*w)*S);N.append(nm(n[i]+r_*x*.18+f_*.05)*S);U.append(((ti+(x+.5)*.98+.01)/4,(t*.97+.015)/2+(.5 if row==0 else 0)));RO.append(p[i]*S);C.append(tint[i])
                pos=pos+nm(f_+n[i]*lf*(1-1.1*t)+V(0,-.2,0)*t)*l*1.15/seg
            for q in range(seg):
                a_=vi+q*2;g=[(a_,a_+1,a_+3),(a_,a_+3,a_+2)];FA+=g if sg>0 else [z[::-1] for z in g]
            vi+=2*(seg+1)
    return pack(np.array(P),np.array(N),np.array(U),np.array(FA),np.concatenate([np.reshape(WQ,(-1,len(s.order))),W0(np.array(RO))]) if RO else np.array(WQ),np.array(C))
# ---- benda kecil dari satu gambar bersama (mata, cakar, kristal)
def eye(c,r,look,a=10,b=6):  # setengah bola, warna melingkar dari arah pandang
    look=nm(look);x=nm(np.cross(V(0,1,0),look));y=np.cross(look,x);th,ph=np.meshgrid(np.linspace(0,np.pi*.62,b+1),np.linspace(0,2*np.pi,a+1),indexing='ij');d=(np.sin(th)*np.cos(ph))[...,None]*x+(np.sin(th)*np.sin(ph))[...,None]*y+np.cos(th)[...,None]*look;d=d.reshape(-1,3);f=grid_faces(b,a);v=c+d*r;cc=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);f=f[np.linalg.norm(cc,axis=1)>1e-9];g=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);f=f if (g*d[f[:,0]]).sum()>0 else f[:,::-1]
    return Obj(v=v,n=d,f=f,band=0,t=np.repeat(np.linspace(0,.62,b+1),a+1))
def claw(base,d,l,r,sides=5,rings=2,droop=.25,band=1):
    P=[V(*base)];d=nm(V(*d))
    for i in range(rings):P.append(P[-1]+d*l/rings);d=nm(d+V(0,-droop,0))
    m=tube(P,[r*(1-i/rings)**.7+.003 for i in range(rings+1)],sides,V(0,1,0));return Obj(v=m.v,n=m.n,f=m.f,band=band,t=m.st[:,1])
def crystal(base,d,l,r,band=2,tw=0,sides=6,rng=None):
    d=nm(V(*d));a=nm(np.cross(d,V(0,0,1) if abs(d[2])<.9 else V(1,0,0)));b=np.cross(d,a);P,N,T_,F=[],[],[],[];an=[tw+j*2*np.pi/sides for j in range(sides+1)];rg=[(0,.85),(.72,1.)]
    for j in range(sides):
        pt=[base+d*l*t+(a*np.cos(x)+b*np.sin(x)*.82)*r*q for t,q in rg for x in(an[j],an[j+1])]+[base+d*l]
        for q in([0,1,3,2],[2,3,4]):
            Q=[pt[i] for i in q];n=nm(np.cross(Q[1]-Q[0],Q[2]-Q[0]));mm=a*np.cos((an[j]+an[j+1])/2)+b*np.sin((an[j]+an[j+1])/2);fl=n@mm<0;n=-n if fl else n;o=len(P);P+=Q;N+=[n]*len(Q);T_+=[np.clip(((x-base)@d)/l,0,1) for x in Q];ts=[(o,o+1,o+2)]+([(o,o+2,o+3)] if len(Q)==4 else []);F+=[t[::-1] for t in ts] if fl else ts
    return Obj(v=np.array(P),n=np.array(N),f=np.array(F),band=band,t=np.array(T_))
def ball(c,r,band,a=8,b=5,t=.5):
    m=eye(V(*c),1.,V(0,0,-1),a,b);th=0;d,ph=np.meshgrid(np.linspace(0,np.pi,b+1),np.linspace(0,2*np.pi,a+1),indexing='ij');n=np.stack([np.sin(d)*np.cos(ph),np.cos(d),np.sin(d)*np.sin(ph)],-1).reshape(-1,3);r=np.broadcast_to(np.asarray(r,float),(3,));v=V(*c)+n*r;f=grid_faces(b,a);g=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);k=np.linalg.norm(g,axis=1)>1e-10;f=f if (g*n[f].mean(1)).sum()>0 else f[:,::-1];return Obj(v=v,n=nm(n/r),f=f[k],band=band,t=np.full(len(v),t))
def small(s,m,bone,tint=(1,1,1),mirror=True,local=False,w=None):
    """tambah benda kecil; local = ditulis di ruang tulang"""
    if local:A=s.rest[bone];m=Obj(v=m.v@A[:3,:3].T+A[:3,3],n=m.n@A[:3,:3].T,f=m.f,band=m.band,t=m.t)
    s.detail.append((m,bone,V(*tint),mirror and s.sym,w))
def detail(s):
    P,N,U,F,W,C=[],[],[],[],[],[];o=0
    for m,b,c,mi,w in s.detail:
        for sg in((1,-1) if mi else (1,)):
            v=m.v*V(sg,1,1);P.append(v);N.append(m.n*V(sg,1,1));U.append(np.stack([np.full(len(m.v),(m.band+.5)/8),.01+.98*m.t],1));F.append((m.f if sg>0 else m.f[:,::-1])+o)
            if w is not None:q=w(v)
            else:q=np.zeros((len(m.v),len(s.order)));q[:,s.order.index(s.mirror.get(b,b) if sg<0 else b)]=1
            W.append(q);C.append(np.tile(c,(len(m.v),1)));o+=len(m.v)
    return pack(*map(np.concatenate,(P,N,U,F,W,C)))
if __name__=='__main__':
    for k in sys.argv[1:]:sys.path.insert(0,HERE+'c');assemble(importlib.import_module(k).S)

import numpy as np,json,base64,sys,time
from scipy.ndimage import map_coordinates,distance_transform_edt,gaussian_filter
from multiprocessing import Pool
from PIL import Image
from sdf import *
rng=np.random.default_rng(7);SZ=1024
N3=[np.random.default_rng(i).random((64,64,64)).astype('f4') for i in range(4)]
def noise(p,c,i=0):return map_coordinates(N3[i],(p/c).reshape(-1,3).T,order=1,mode='grid-wrap').reshape(p.shape[:-1])
nm=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
def region(p):
    q=p.copy();q[...,0]=np.abs(q[...,0]);s=parts(q);s['paw']=np.minimum(s.pop('pawf'),s.pop('pawh'))
    k=list(s);w=np.exp(-np.maximum(np.stack([s[i] for i in k],-1),-.3)/.1);w/=w.sum(-1,keepdims=True);return dict(zip(k,np.moveaxis(w,-1,0)))
NOSE=H+V(0,-.05,-2.0-MZ)
def flow(p,n):
    w=region(p);sg=np.sign(p[...,:1]);o=np.ones(p.shape[:-1]+(1,))
    f=w['torso'][...,None]*nm(np.concatenate([sg*0,-.6*np.clip(np.abs(p[...,:1])/1.0,0,1),o],-1))
    f=f+(w['front']+w['hind'])[...,None]*nm(V(0,-1,.35))+w['paw'][...,None]*nm(V(0,-.6,-1))
    f=f+w['head'][...,None]*nm(nm(p-NOSE)+V(0,-.15,.25))
    f=f-n*(f*n).sum(-1,keepdims=True);f=nm(f)
    front=np.clip((-3.5-p[...,2])/.8,0,1)*w['head']
    L=1-.8*front-.5*w['paw']-.3*w['head']*(1-front);return f,np.clip(L,.18,1),w
def furh(p,f,L):
    h=0
    for c,l,a,i in((.017,.2,.4,0),(.045,.3,.36,1),(.12,.42,.24,2)):
        t=np.linspace(0,1,15);s=0
        for x in t:s=s+noise(p-f*(x*l*L)[...,None],c*.85,i)*(1-x*.75)
        s/= (1-t*.75).sum();h=h+a*np.clip((s-.5)*(2.6 if i==0 else 2.2 if i==1 else 1.8)+.5,0,1)
    return h
def job(a):
    p,n,T,Bt=a;f,L,w=flow(p,n);e=.006;h=furh(p,f,L);g=np.stack([(furh(p+T*e,f,L)-h)/e,(furh(p+Bt*e,f,L)-h)/e],-1)
    ao=1
    for d,k in((.08,.5),(.25,.42),(.6,.36)):ao=ao*np.clip(1-k*np.clip((d-bear(p+n*d))/d,0,1),0,1)
    return h,g,ao,L,w['head'],w['paw'],noise(p,.7,3)
def b64(a):return base64.b64encode(np.ascontiguousarray(a).tobytes()).decode()
BONES=['Badan','Kepala']+[f'{b}{i}' for i in range(1,5) for b in('Paha','Betis','Telapak')]
rest={k:np.array(v) for k,v in json.load(open('/home/user/work/out/rest.json'))['rest'].items()}
sm=lambda x:(lambda t:t*t*(3-2*t))(np.clip(x,0,1))
def weights(p):
    W=np.zeros((len(p),14));q=p.copy();q[:,0]=np.abs(q[:,0]);s=parts(q)
    side=np.where(p[:,0]>=0,0,1);taken=np.zeros(len(p))
    # kepala: berpindah halus sepanjang leher
    hw=sm((-2.35-(q[:,2]+(q[:,1]-3.6)*.25))/.95)*sm((q[:,1]-2.0)/.6)
    for base,key,pk in((0,'front','pawf'),(2,'hind','pawh')):
        A=rest[f'Paha{base+1}'][:3];K=rest[f'Betis{base+1}'][:3];F=rest[f'Telapak{base+1}'][:3]+V(0,.3,0)
        near=sm(((s['torso']-np.minimum(s[key],s[pk]))/.55+.45))*sm((2.75-q[:,1])/1.0)
        zs=(q[:,2]<.1) if base==0 else (q[:,2]>=.1);near=near*zs;near=np.maximum(near,zs*sm((1.75-q[:,1])/.4)*(np.minimum(s[key],s[pk])<s['torso']))
        u=nm(nm(K-A)+nm(F-K));k=sm(((q-K)@u)/.62+.5);a=sm((.62-q[:,1])/.4)
        for sd in(0,1):
            m=side==sd;j=2+(base+sd)*3
            W[m,j]=(near*(1-k)*(1-a))[m];W[m,j+1]=(near*k*(1-a))[m];W[m,j+2]=(near*a)[m]
        taken=np.maximum(taken,near)
    W[:,1]=hw*(1-taken);W[:,0]=(1-hw)*(1-taken)
    return top4_(W)
def top4_(W):
    i=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,i,1);return i,w/w.sum(1,keepdims=True)
def weightsW(p):
    global top4_
    keep=top4_;top4_=lambda W:W;r=weights(p);top4_=keep;return r
def pack(v,n,u,f,t=None):
    i,w=weights(v if t is None else t);return dict(p=b64(v.astype('f4')),n=b64(n.astype('f4')),u=b64(u.astype('f4')),i=b64(f.astype('u4')),si=b64(i.astype('u2')),sw=b64(w.astype('f4')))
def save(name,a):Image.fromarray(np.clip(a*255+.5,0,255).astype('u1')[::-1]).save(f'out/{name}.png')
def srgb(*c):return V(*c)/255
if __name__=='__main__':
    t0=time.time();d=np.load('half.npz');v,F,uv,edge=d['v'],d['f'],d['uv'],d['edge'];n=grad(v);n[edge,0]=0;n=nm(n)
    # tangen per titik-uv
    e1,e2=v[F[:,1]]-v[F[:,0]],v[F[:,2]]-v[F[:,0]];d1,d2=uv[:,1]-uv[:,0],uv[:,2]-uv[:,0];det=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1];det=np.where(abs(det)<1e-12,1e-12,det)
    T=nm((e1*d2[:,1:2]-e2*d1[:,1:2])/det[:,None]);Bt=nm((e2*d1[:,:1]-e1*d2[:,:1])/det[:,None])
    P=np.zeros((SZ,SZ,3),'f4');Nn=P.copy();TT=P.copy();BB=P.copy();mask=np.zeros((SZ,SZ),bool)
    for k,(f,u) in enumerate(zip(F,uv*SZ-.5)):
        a0,b0=np.maximum(np.floor(u.min(0)).astype(int)-1,0);a1,b1=np.minimum(np.ceil(u.max(0)).astype(int)+2,SZ)
        X,Y=np.meshgrid(np.arange(a0,a1),np.arange(b0,b1));M=np.linalg.pinv(np.array([u[1]-u[0],u[2]-u[0]]).T);q=np.stack([X-u[0,0],Y-u[0,1]],-1)@M.T
        w=np.stack([1-q.sum(-1),q[...,0],q[...,1]],-1);ok=(w>-.02).all(-1)&(~mask[b0:b1,a0:a1]|(w>=0).all(-1));yy,xx=Y[ok],X[ok];w=w[ok]
        P[yy,xx]=w@v[f];Nn[yy,xx]=w@n[f];TT[yy,xx]=T[k];BB[yy,xx]=Bt[k];mask[yy,xx]=1
    p=P[mask].astype(float);nn=nm(Nn[mask].astype(float));t=TT[mask];b=BB[mask];t=nm(t-nn*(t*nn).sum(-1,keepdims=True));b=nm(b-nn*(b*nn).sum(-1,keepdims=True))
    ch=np.array_split(np.arange(len(p)),32)
    with Pool(4) as po:r=po.map(job,[(p[c],nn[c],t[c],b[c]) for c in ch])
    h,g,ao,L,wh,wp,big=[np.concatenate([x[i] for x in r]) for i in range(7)]
    print('bulu',round(time.time()-t0,1))
    q=p-H
    nose=ell(q,V(0,-.04,-1.86-MZ),(.195,.14,.14));dk=sm(.5-nose/.03)
    ym=np.interp(q[:,2],[-1.98-MZ,-1.6-MZ,-1.45,-1.12],[-.335,-.365,-.385,-.435]);mk=sm(1.2-np.abs(q[:,1]-ym)/(.017*np.clip((-1.12-q[:,2])/.25,.3,1)))*sm((-1.24-q[:,2])/.16)*(q[:,1]<-.2)*(nn[:,1]>-.9);mk=np.maximum(mk,sm(1.25-np.abs(q[:,0])/.016)*(q[:,1]<-.12)*(q[:,1]>-.35)*(q[:,2]<-1.7-MZ))
    ey=np.linalg.norm(p-EYE-EDIR*.03,axis=-1);ek=sm((.078-ey)/.016)
    bare=np.clip(dk+mk+ek,0,1)
    amp=.030*(.35+.65*L)*(1-bare);nx,ny=-g[:,0]*amp,-g[:,1]*amp
    m=np.hypot(nx,ny);lim=np.minimum(1,1.15/np.maximum(m,1e-6));nx,ny=nx*lim,ny*lim
    nrm=nm(np.stack([nx,ny,np.ones_like(nx)],-1))
    white,cream,shade,root=srgb(236,241,248),srgb(240,236,226),srgb(150,176,214),srgb(170,188,216)
    col=white+(cream-white)*sm((big-.42)*3)[:,None]*.7
    col=col+(root-col)*(np.clip(.72-h,0,1)*.95*(.4+.6*L))[:,None]
    col=col+(shade*col-col)*((1-ao)*1.0)[:,None]
    skin=srgb(34,36,48);col=col+(skin-col)*np.maximum(dk,np.maximum(mk*.72,ek*.9))[:,None]
    muzzle=sm((-1.45-q[:,2])/.35)*wh*(1-bare);col=col*(1-.10*muzzle[:,None])
    # tanda di dahi: ceruk biru pucat, menyala lewat peta emissive saat malam
    def stroke(pts,w):
        dd=9
        for a,c in zip(pts[:-1],pts[1:]):
            a,c=V(*a),V(*c);ab=c-a;tt=np.clip(((q[:,:2]-a[:2])@ab[:2])/(ab[:2]@ab[:2]),0,1);r=a[2]+(c[2]-a[2])*tt
            dd=np.minimum(dd,np.linalg.norm(q[:,:2]-a[:2]-tt[:,None]*ab[:2],axis=-1)-r)
        return dd
    ru=np.minimum(stroke([(0,.36,.006),(0,.52,.034),(0,.78,.008)],0),stroke([(.17,.47,.006),(.25,.56,.03),(.36,.62,.022),(.43,.75,.006)],0))
    rk=sm(.5-ru/.02)*(q[:,2]<-.25)*(q[:,1]>.2);col=col+(srgb(150,190,226)-col)*(rk*.85)[:,None];nrm=nm(nrm*np.stack([1-.7*rk,1-.7*rk,1+0*rk],-1))
    rough=.86-.1*h;rough=rough+(.22-rough)*dk+(.7-rough)*np.maximum(ek,mk)*(1-dk);rough=rough+(.4-rough)*rk
    idx=distance_transform_edt(~mask,return_distances=False,return_indices=True)
    def full(a):o=np.zeros((SZ,SZ)+a.shape[1:]);o[mask]=a;return o[idx[0],idx[1]]
    save('body_color',full(col));save('body_normal',full(nrm*.5+.5));save('body_rough',full(np.stack([rough]*3,-1)));save('body_glow',full(np.stack([rk]*3,-1)))
    # tubuh utuh: cermin setengahnya, titik di garis tengah menyatu
    nv=len(v);mir=np.arange(nv)+nv;mir[edge]=np.arange(nv)[edge];av=np.concatenate([v,v*V(-1,1,1)]);an=np.concatenate([n,n*V(-1,1,1)])
    AF=np.concatenate([F,mir[F][:,::-1]]);AU=np.concatenate([uv,uv[:,::-1]])
    key=np.concatenate([AF.reshape(-1,1),np.round(AU.reshape(-1,2)*1e6)],1).astype(np.int64);uq,ii,inv=np.unique(key,axis=0,return_index=True,return_inverse=True)
    out=dict(bones=BONES,body=pack(av[uq[:,0]],an[uq[:,0]],AU.reshape(-1,2)[ii],inv.reshape(-1,3)),nbody=len(AF))
    # helai bulu: tersebar menurut luas, lebih panjang di leher, perut, dan belakang kaki
    ar=np.linalg.norm(np.cross(e1,e2),axis=1);cand=[];M=int(sys.argv[2]) if len(sys.argv)>2 else 760
    k=rng.choice(len(F),M*14,p=ar/ar.sum());r1=np.sqrt(rng.random(len(k)));r2=rng.random(len(k));ba=np.stack([1-r1,r1*(1-r2),r1*r2],-1)
    cp=np.einsum('ij,ijk->ik',ba,v[F[k]]);cn=nm(np.einsum('ij,ijk->ik',ba,n[F[k]]));cf,cL,cw=flow(cp,cn)
    cq=cp-H;front_=(cq[:,2]<-.95)&(cw['head']>.4);ear=(cq[:,1]>.62)&(cw['head']>.6)
    bad=front_|ear|(cp[:,1]<.55)|((cw['paw']>.5)&(cp[:,1]<.5));okc=~bad
    rad=np.where(ear,.1,np.where(cw['head']>.6,.13,.16));keep=[];pts=[]
    from scipy.spatial import cKDTree
    grid={}
    for i in np.where(okc)[0]:
        c=tuple((cp[i]//.3).astype(int));near=[j for a in(-1,0,1) for b_ in(-1,0,1) for d_ in(-1,0,1) for j in grid.get((c[0]+a,c[1]+b_,c[2]+d_),())]
        if all(np.linalg.norm(cp[i]-cp[j])>min(rad[i],rad[j]) for j in near):grid.setdefault(c,[]).append(i);keep.append(i)
        if len(keep)>=M:break
    keep=np.array(keep);cp,cn,cf,cL,ear,cw_=cp[keep],cn[keep],cf[keep],cL[keep],ear[keep],{a:b_[keep] for a,b_ in cw.items()}
    under=np.clip(-cn[:,1],0,1);back=np.clip(cn[:,2],0,1)*(cw_['front']+cw_['hind'])
    ramp=np.where(cw_['head']>.4,np.clip((cp[:,2]-H[2]+1.05)/1.1,.22,1),1);ln=ramp*np.where(ear,.27,(.44+.2*under+.18*back+.12*rng.random(len(cp)))*np.where(cw_['head']>.5,.75,1)*(1-.6*np.clip((1.7-cp[:,1])/1.1,0,1)));wd=ln*np.where(ear,.55,.56)
    cs,ns,us,fs,ro=[],[],[],[],[];SEG=2;vi=0
    for sgn in(1,-1):
        S=V(sgn,1,1)
        for i in range(len(cp)):
            jit=rng.normal(0,.16);r_=nm(np.cross(cf[i],cn[i]));f_=nm(cf[i]+r_*jit);r_=nm(np.cross(f_,cn[i]));ti=rng.integers(4);o=cp[i]-cn[i]*.05-f_*ln[i]*.2
            pos=o.copy();lift=(.55 if ear[i] else .34)*(.75+.5*rng.random())
            for sg in range(SEG+1):
                tt=sg/SEG
                for x in(-.5,.5):
                    cs.append((pos+r_*x*wd[i]*(1+.1*tt))*S);ns.append(nm(cn[i]+r_*x*.18+f_*.05)*S);us.append(((ti+(x+.5)*.98+.01)/4,tt*.98+.01));ro.append(cp[i]*S)
                dr=nm(f_+cn[i]*lift*(1-1.1*tt)+V(0,-.2,0)*tt);pos=pos+dr*ln[i]*1.15/SEG
            for sg in range(SEG):
                a=vi+sg*2;q4=[(a,a+1,a+3),(a,a+3,a+2)];fs+=q4 if sgn>0 else [x[::-1] for x in q4]
            vi+=2*(SEG+1)
    out['fur']=pack(np.array(cs),np.array(ns),np.array(us),np.array(fs),np.array(ro));out['nfur']=len(fs)
    # gambar helai: empat jambul berujung runcing
    A=512;al=np.zeros((A,A));hh=np.zeros((A,A));yy,xx=np.mgrid[0:A,0:A]/A
    for ti in range(4):
        for s_ in range(150):
            x0=np.clip(rng.normal(.5,.17),.07,.93);x1=np.clip(.5+(x0-.5)*rng.uniform(.55,1.1)+rng.normal(0,.06),.05,.95);b0=max(0,rng.uniform(-.1,.2)+.9*abs(x0-.5)**1.3);top=np.clip(rng.normal(.74,.19)-1.2*abs(x0-.5)**1.5,b0+.3,.985);bend=rng.normal(0,.05)
            t_=(yy[:,0]-b0)/(top-b0);c=(x0+(x1-x0)*t_+bend*np.sin(np.clip(t_,0,1)*np.pi))/4+ti/4;wv=.019/4*np.clip(1-t_,0,1)**.7*np.clip(t_*6+.25,0,1)*(1+.4*rng.random())
            dd=1-np.abs(xx-c[:,None])/np.maximum(wv[:,None],1e-6);cov=np.clip(dd*np.maximum(wv[:,None]*A,1e-6),0,1)*((t_<1)&(t_>0))[:,None]*(np.floor(xx*4)==ti)
            z=.35+.65*rng.random();hh=np.where(cov>.35,z*(.55+.45*np.clip(dd,0,1)),hh);al=np.maximum(al,cov)
    base=np.clip(yy/.75,0,1);c3=root*.97+(white-root*.97)*np.clip(.42+.36*base+.75*(hh-.5),0,1)[...,None]
    idx=distance_transform_edt(al<.4,return_distances=False,return_indices=True);c3=c3[idx[0],idx[1]]
    gx=np.gradient(gaussian_filter(hh,.6),axis=1)*3.0;fn=nm(np.stack([-gx,0*gx,np.ones_like(gx)],-1));save('fur_color',np.concatenate([c3,al[...,None]],-1));save('fur_normal',fn*.5+.5)
    # mata, cakar, kristal: satu gambar kecil gradasi
    PAL=np.zeros((128,128,3));gy=np.mgrid[0:128,0:128][0]/127
    def band(i,a,b):x=slice(i*16,(i+1)*16);PAL[:,x]=(srgb(*a)+(srgb(*b)-srgb(*a))*gy[:,x,None])
    band(0,(24,28,40),(24,28,40));band(1,(30,34,46),(62,68,84));band(2,(58,132,196),(150,212,242));band(3,(80,156,212),(190,232,250));band(4,(150,198,232),(150,198,232));band(5,(62,120,170),(120,186,224))
    band(7,(250,252,255),(250,252,255))
    for y_ in range(128):
        a_=y_/127;c_=srgb(10,12,18) if a_<.15 else srgb(66,116,150)*(.95-.6*(a_-.15)/.21) if a_<.36 else srgb(20,23,33);PAL[y_,96:112]=c_
    save('detail_color',PAL);GL=np.zeros((128,128,3));GL[0:46,96:112]=1;GL[:,48:64]=(.15+.85*gy[:,48:64,None]);GL[:,32:48]=.35*gy[:,32:48,None];GL[:,80:96]=.3;save('detail_glow',GL)
    dv,dn,du,df,dr=[],[],[],[],[]
    def add(v_,n_,band_,h_,f_,root_,m=1):
        for sgn in((1,-1) if m else (1,)):
            o=len(dv);dv.extend(np.asarray(v_)*V(sgn,1,1));dn.extend(np.asarray(n_)*V(sgn,1,1));du.extend([((band_+.5)/8,.02+.96*x) for x in h_]);df.extend([tuple(o+j for j in(t if sgn>0 else t[::-1])) for t in f_]);dr.extend([np.asarray(root_)*V(sgn,1,1)]*len(v_))
    def sphere(c,r,band_,a=16,b=10,fr=None):
        th,ph=np.meshgrid(np.linspace(0,np.pi,b+1),np.linspace(0,2*np.pi,a+1),indexing='ij');d_=np.stack([np.sin(th)*np.cos(ph),np.sin(th)*np.sin(ph),np.cos(th)],-1).reshape(-1,3)
        if fr is not None:d_=d_@fr.T
        f=[t for i in range(b) for j in range(a) for t in((i*(a+1)+j,(i+1)*(a+1)+j,(i+1)*(a+1)+j+1),(i*(a+1)+j,(i+1)*(a+1)+j+1,i*(a+1)+j+1))];return c+d_*r,d_,band_,np.full(len(d_),.5),f
    root_=EYE;look=nm(EDIR+V(-.12,-.06,0));sx=nm(np.cross(V(0,1,0),look));FR=np.stack([sx,np.cross(look,sx),look],-1);sp=list(sphere(EYE,EYER,6,18,14,FR));sp[3]=np.repeat(np.linspace(0,1,15),19);add(*sp,root_);add(*sphere(EYE+nm(look+V(.16,.3,0))*(EYER-.004),.0125,7,8,5),root_)
    def claw(base,dirn,l,r):
        R_,S_=5,6;pv,pn,hs=[],[],[];p_=V(*base);d_=nm(V(*dirn));u=V(0,1,0)
        for i in range(R_+1):
            t_=i/R_;rr=r*(1-t_)**.7+.004;a_=nm(np.cross(d_,u));b_=nm(np.cross(a_,d_))
            for j in range(S_+1):
                an_=j/S_*2*np.pi;nn_=a_*np.cos(an_)+b_*np.sin(an_)*1.25;pv.append(p_+nn_*rr);pn.append(nm(nn_));hs.append(t_)
            p_=p_+d_*l/R_;d_=nm(d_+V(0,-.2,0))
        f=[t for i in range(R_) for j in range(S_) for t in((i*(S_+1)+j,i*(S_+1)+j+1,(i+1)*(S_+1)+j+1),(i*(S_+1)+j,(i+1)*(S_+1)+j+1,(i+1)*(S_+1)+j))];return pv,pn,1,hs,f
    for x,z,l in(PAWF,PAWH):
        for tx,tz in TOES:add(*claw((x+tx,.27,z-l*.72+tz-.18),(tx*.25,.12,-1),.27 if l==PAWF[2] else .22,.052),V(x,.2,z))
    # kristal: prisma enam sisi berujung runcing, tepinya memang bersegi
    def crystal(base,dirn,l,r,band_,tw):
        d_=nm(V(*dirn));a_=nm(np.cross(d_,V(0,0,1) if abs(d_[2])<.9 else V(1,0,0)));b_=np.cross(d_,a_);pv,pn,hs,f=[],[],[],[]
        rg=[(0,.78),(.3,1),(.76,.86)];an_=[tw+j*np.pi/3 for j in range(7)]
        for j in range(6):
            pts=[base+d_*l*t_+(a_*np.cos(x)+b_*np.sin(x)*.8)*r*s_ for t_,s_ in rg for x in(an_[j],an_[j+1])]+[base+d_*l]
            for q_ in([0,1,3,2],[2,3,5,4],[4,5,6]):
                Q=[pts[i] for i in q_];nn_=nm(np.cross(Q[1]-Q[0],Q[2]-Q[0]));m_=np.mean([a_*np.cos(x)+b_*np.sin(x) for x in(an_[j],an_[j+1])],0);fl=nn_@m_<0;nn_=-nn_ if fl else nn_
                o=len(pv);pv+=Q;pn+=[nn_]*len(Q);hs+=[np.clip(((x-base)@d_)/l,0,1) for x in Q];ts=[(o,o+1,o+2)]+([(o,o+2,o+3)] if len(Q)==4 else []);f+=[t[::-1] for t in ts] if fl else ts
        return pv,pn,band_,hs,f
    cr=np.random.default_rng(3);out['cr']=[]
    for z,big_ in((-1.95,1.35),(-1.45,2.0),(-.95,2.15),(-.45,1.75),(.1,1.35),(.65,1.05),(1.2,.8),(1.7,.55)):
        for side_,sc in((0,1),(1,.74),(-1,.68)):
            zz=z+(.16 if side_ else 0)+cr.normal(0,.04);x=side_*.2*(.75+big_*.25);yy_=np.linspace(5.6,2,400);c_=np.stack([np.full(400,x),yy_,np.full(400,zz)],-1);y=yy_[np.argmax(bear(c_)<0)]
            l=big_*sc*cr.uniform(.92,1.08);add(*crystal(V(x,y-.22,zz),(side_*.34+cr.normal(0,.05),1,.42+z*.07+cr.normal(0,.05)),l+.22,.13+.1*min(big_,1.6)*sc,[2,3,5][cr.integers(3)] if side_ else 3,cr.random()),V(x*.2,y-.3,zz),0)
    out['detail']=pack(np.array(dv),nm(np.array(dn)),np.array(du),np.array(df),np.array(dr));out['ndetail']=len(df)
    json.dump(out,open('out/bear.json','w'));print('seg',out['nbody'],out['nfur'],out['ndetail'],round(time.time()-t0,1))

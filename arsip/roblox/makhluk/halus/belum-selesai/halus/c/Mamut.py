from kit import *
S=Spec('Mamut',mirror={**{f'{b}{i}':f'{b}{i+1}' for b in('Paha','Betis','Telapak') for i in(1,3)},'TelingaKanan':'TelingaKiri'})
S.box=((0,-.1,-5.6),(2.2,7.0,3.9));S.step=.06;S.tris=5000;S.tex=1024;S.soft=.16
b='Badan';S.E(b,(0,3.75,1.55),(1.3,1.5,1.5));S.E(b,(0,3.95,.1),(1.45,1.6,1.8),.9);S.E(b,(0,4.35,-1.5),(1.42,1.75,1.35),.9);S.E(b,(0,5.7,-1.25),(.72,.8,1.1),.8);S.C(b,(0,4.7,-1.9),(0,.1,0),1.15,.85,.7,b2='Kepala')
h='Kepala';S.E(h,(0,.5,-.4),(.84,1.0,.85),.45);S.E(h,(0,1.25,-.2),(.52,.55,.55),.45);S.E(h,(0,-.05,-.95),(.62,.72,.55),.35);S.C(h,(.38,0,-.95),(.53,-.55,-1.32),.34,.27,.25);S.E(h,(0,-.72,-.75),(.32,.24,.5),.2);S.E(h,(.46,.42,-1.0),(.2,.12,.22),.2)
T=['Belalai%d'%i for i in range(1,7)]
S.C(h,(0,.15,-1.05),(0,-.05,0),.5,.44,.3,b2=T[0])
for i,t in enumerate(T):S.C(t,(0,0,0),(0,-.62,0),.44-.052*i,.39-.052*i,.12)
S.cutE(T[5],(0,-.66,0),(.07,.12,.07),.05)
for i in(1,3):
    S.C(f'Paha{i}',(0,-.25,0),(0,1.35,0),.86 if i==3 else .74,.56,.5);S.C(f'Betis{i}',(0,0,0),(0,1.35,0),.56,.5,.25);S.E(f'Telapak{i}',(0,.22,0),(.6,.34,.62),.2)
S.E('Ekor',(0,.1,-.1),(.3,.3,.3),.3);S.C('Ekor',(0,0,0),(0,-1.2,.1),.17,.1,.2);S.C('Ekor',(0,-1.1,.1),(0,-1.75,.1),.15,.05,.1)
S.cut(lambda p:p[...,1]-.012,.05)
EY=S.eye(h,S.L(h,.45,.32,-1.0),(.8,.05,-.62),.1,(.62,.46,.28),tilt=.3);S.dense+=[(S.L(h,0,0,-1),(1,1.4,.8),.6)]+[(S.L(t,0,-.3,0),.5,.45) for t in T]
# telinga
def ear(s,t):
    w=np.sin(np.pi*np.clip(t*.9+.08,0,1))**.55*.44;x=(s-.5)*2;y=-1.0*t;z=x*w+.12*t;return np.stack([.1+.42*t-.16*x*x*np.sin(t*np.pi)+.08*np.sin(t*6+x*2),y+.12*(1-x*x)*(1-t),z],-1)
put(S,'telinga',sheet(ear,6,4,.09),['TelingaKanan'],mirror=True)
C_=cr([(.44,-.3,-1.1),(.6,-.75,-1.45),(.92,-1.35,-2.0),(1.18,-1.72,-2.75),(1.24,-1.75,-3.55),(1.05,-1.4,-4.2),(.72,-.8,-4.55),(.45,-.25,-4.6)],14);put(S,'gading',tube(C_,.21*(1-np.linspace(0,1,14)**2.2)**.75+.012,8,V(1,0,0)),[h],mirror=True)
IB=S.order.index
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);hd=W[:,IB(h)];tr=sum(W[:,IB(t)] for t in T);bd=W[:,IB(b)]
    f=bd[:,None]*nm(V(0,-1,.55))+hd[:,None]*nm(np.stack([p[:,0]*.35,-np.ones(len(p)),0*p[:,0]+.12],-1))+(1-hd-bd)[:,None]*nm(V(0,-1,.12));f=nm(f-n*(f*n).sum(-1,keepdims=True));L=np.clip(1-.8*tr-.35*hd*(p[:,2]<EY[2]+.3),.15,1);return f,L,(hd,tr,bd,W)
S.flow=flow
def stroke(a,b_,pts):
    dd=np.full(len(a),9.)
    for (x0,y0,r0),(x1,y1,r1) in zip(pts[:-1],pts[1:]):
        d=V(x1-x0,y1-y0);q=np.stack([a-x0,b_-y0],-1);t=np.clip((q@d)/(d@d),0,1);dd=np.minimum(dd,np.linalg.norm(q-t[:,None]*d,axis=-1)-(r0+(r1-r0)*t))
    return dd
SH=[[(-1.75+i*.52,5.35-i*.1,.012),(-1.6+i*.52,4.95-i*.1,.06),(-1.42+i*.52,4.45-i*.1,.012)] for i in range(3)]
def marks(p):
    q=(p-S.rest[h][:3,3])@S.rest[h][:3,:3];m=9
    f=np.minimum(stroke(q[:,0],q[:,1],[(0,.55,.01),(0,.85,.05),(0,1.3,.01)]),stroke(q[:,0],q[:,1],[(.22,.6,.01),(.3,.88,.045),(.42,1.15,.01)]))+np.where((q[:,2]>-.45)|(q[:,1]<.4),9,0);return np.minimum(m,f)
def paint(P):
    p,n=P.p,P.n;N=P.N;col=np.zeros((N,3));h_=np.zeros(N);ro=np.full(N,.85);gl=np.zeros(N);k=P.part==0
    if k.any():
        q,m=p[k],n[k];f,L,(hd,tr,bd,W)=flow(q,m);fu=furh(q,f,L,2.);big=fbm(q,1.1,1);ao=1
        for d,a in((.15,.5),(.5,.42)):ao=ao*np.clip(1-a*np.clip((d-S.sdf(q+m*d))/d,0,1),0,1)
        c=mix(rgb(104,58,42),rgb(138,82,58),sm((big-.35)*3));c=mix(c,rgb(172,120,84),np.clip(fu-.62,0,1)*1.6*L);c=mix(c,rgb(52,28,30),np.clip(.6-fu,0,1)*(.5+.8*L));low=sm((1.6-q[:,1])/1.4);c=c*(1-.35*low[:,None])
        # belalai: kulit berkerut
        al=np.zeros(len(q))
        for i,t in enumerate(T):y=-((q-S.rest[t][:3,3])@S.rest[t][:3,1]);al+=W[:,IB(t)]*(i*.62+y)
        wr=np.sin(al*2*np.pi/.19+noise(q,.4)*7)*.5+.5;t_=sm((tr-.35)*2.2);c=mix(c,mix(rgb(100,62,54),rgb(134,88,72),wr*.4+.6*noise(q,.3,1)),t_*.85)
        qh=(q-S.rest[h][:3,3])@S.rest[h][:3,:3];mo=sm(1.2-np.abs(qh[:,1]+.62+.1*np.abs(qh[:,0]))/.035)*(qh[:,2]<-.75)*(tr<.2)*(np.abs(qh[:,0])<.4);c=mix(c,rgb(40,22,26),mo*.8)
        ek=S.eye_dark(q);c=mix(c,rgb(44,28,32),ek*.85)
        # kuku kaki
        nail=np.zeros(len(q))
        for i in(1,3):
            F=S.rest[f'Telapak{i}'][:3,3]
            for a in(-.75,0,.75):
                z=q-F-V(np.sin(a)*.56,.12,-np.cos(a)*.58);nail=np.maximum(nail,sm((.15-np.linalg.norm(z/V(1,.9,1),axis=1))/.03))
        c=mix(c,rgb(150,128,112),nail);ro_=.88-.45*nail-.15*t_;mk=sm(.5-marks(q)/.03);c=mix(c,rgb(150,190,222),mk*.9);snow=sm((m[:,1]-.62)*3+(noise(q,.5,2)-.5)*2.2)*sm((q[:,1]-5.0)*1.4)*bd;c=mix(c,rgb(226,234,246),snow*.8);c=mix(c,c*rgb(120,120,165),1-ao)
        col[k]=c;ro[k]=ro_;gl[k]=mk;h_[k]=(fu*.055*(.3+.7*L)*(1-t_)+wr*.02*t_)*(1-nail)*(1-.7*mk)
    k=P.part==1
    if k.any():
        s,t=P.st[k].T;q=p[k];v=noise(np.stack([s*3,t*.8,0*s],-1),.35);c=mix(rgb(112,66,52),rgb(70,40,38),sm(np.abs(s-.5)*2.6-.4));col[k]=c*(.8+.4*v)[:,None];h_[k]=v*.03
    k=P.part==2
    if k.any():
        s,t=P.st[k].T;v=noise(np.stack([s*6,t*1.2,0*s],-1),.4,1);c=mix(rgb(178,150,112),rgb(243,236,220),sm(t*3.2));c=c*(.9+.14*v)[:,None];rg=np.maximum(sm(1-np.abs(t-.2)/.016),sm(1-np.abs(t-.27)/.012));c=mix(c,rgb(130,180,216),rg);col[k]=c;ro[k]=.38;gl[k]=rg;h_[k]=v*.012+rg*.02
    return dict(col=col,rough=ro,glow=gl,h=h_)
S.paint=paint
def ln(p,n):
    f,L,(hd,tr,bd,W)=flow(p,n);un=np.clip(-n[:,1],0,1);l=(1.15+.45*un+.35*noise(p,.6,1))*(1-.5*hd)*(1-.5*np.clip((2-p[:,1])/1.5,0,1));qh=p-S.rest[h][:3,3]
    return np.where((tr>.12)|(p[:,1]<.75)|((hd>.4)&((qh[:,2]<-.62)&(qh[:,1]<1.15)))|(marks(p)<.18),0,l)
def tint(p,n):
    r=noise(p,.33,3);c=mix(rgb(110,64,48),rgb(158,102,70),sm((r-.3)*2.4));c=mix(c,rgb(78,46,40),sm((2.6-p[:,1])/2)*.7);sn=sm((n[:,1]-.55)*3)*sm((p[:,1]-5.1)*2);return mix(c,rgb(232,238,248),sn*.85)
S.cards=dict(n=360,gap=.36,len=ln,wide=.5,lift=.24,tint=tint,seed=4)
S.glow=(0xa8ecff,2.4);S.dglow=(0xa8ecff,1.4)

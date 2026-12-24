from kit import *
import build as b0,sdf as g
S=Spec('BeruangKutub',mirror={f'{b}{i}':f'{b}{i+1}' for b in('Paha','Betis','Telapak') for i in(1,3)})
S.sdf_=g.bear;S.box=((0,-.1,-5.35),(2.2,4.9,3.6));S.step=.03;S.tris=5200;S.tex=1024
P_=[S.order.index(x) for x in b0.BONES]
def W(s,p):
    w=b0.weightsW(p);o=np.zeros_like(w);o[:,P_]=w;return o
S.weights=W;H=g.H
S.dense=[(g.SURF,.13,.06),(H+V(.6,.8,-.25),.42,.16),(H+V(0,-.05,-2.05),(.3,.3,.3),.2),(H+V(0,-.1,-.9),(1.2,1.1,1.6),.42),(V(1.08,.2,-2.0),(.6,.4,.6),.5),(V(1.06,.2,1.2),(.6,.4,.6),.55)]
S.flow=lambda p,n:b0.flow(p,n)
def tail_h(P):
    p,n=P.p,P.n;f,L,w=b0.flow(p,n);h=furh(p,f,L);ch=noise(p+f*.0,.3,1);return f,L,w,h
def paint(P):
    p,n=P.p,P.n;f,L,w,h=tail_h(P);q=p-H;wh=w['head'];MZ=g.MZ;ao=1
    for d,k in((.08,.5),(.25,.42),(.6,.36)):ao=ao*np.clip(1-k*np.clip((d-g.bear(p+n*d))/d,0,1),0,1)
    dk=sm(.5-ell(q,V(0,-.04,-1.86-MZ),(.195,.14,.14))/.03)
    ym=np.interp(q[:,2],[-1.98-MZ,-1.6-MZ,-1.45,-1.12],[-.335,-.365,-.385,-.435]);mk=sm(1.2-np.abs(q[:,1]-ym)/(.02*np.clip((-1.12-q[:,2])/.25,.3,1)))*sm((-1.24-q[:,2])/.16)*(q[:,1]<-.2)*(n[:,1]>-.9)
    mk=np.maximum(mk,sm(1.25-np.abs(q[:,0])/.018)*(q[:,1]<-.12)*(q[:,1]>-.35)*(q[:,2]<-1.7-MZ));ek=sm((.082-np.linalg.norm(p-g.EYE-g.EDIR*.03,axis=-1))/.02);bare=np.clip(dk+mk+ek,0,1)
    # jambul besar yang dulu dibuat dari helai, sekarang dilukis: tepi jambul berundak searah bulu
    tu=noise(p-f*.0,.17,2);
    big=noise(p,.7,3);col=mix(rgb(238,242,249),rgb(241,237,228),sm((big-.42)*3)*.7);col=mix(col,rgb(158,180,212),np.clip(.7-h,0,1)*(.45+.75*L));col=mix(col,col*rgb(150,176,214),1-ao)
    col=mix(col,rgb(34,36,48),np.maximum(dk,np.maximum(mk*.72,ek*.9)));mz=sm((-1.45-q[:,2])/.35)*wh*(1-bare);col=col*(1-.1*mz[:,None])
    def st(pts):
        dd=9
        for a,c in zip(pts[:-1],pts[1:]):
            a,c=V(*a),V(*c);ab=c-a;t=np.clip(((q[:,:2]-a[:2])@ab[:2])/(ab[:2]@ab[:2]),0,1);dd=np.minimum(dd,np.linalg.norm(q[:,:2]-a[:2]-t[:,None]*ab[:2],axis=-1)-(a[2]+(c[2]-a[2])*t))
        return dd
    ru=np.minimum(st([(0,.36,.006),(0,.52,.034),(0,.78,.008)]),st([(.17,.47,.006),(.25,.56,.03),(.36,.62,.022),(.43,.75,.006)]));rk=sm(.5-ru/.02)*(q[:,2]<-.25)*(q[:,1]>.2);col=mix(col,rgb(150,190,226),rk*.85)
    rough=.86-.1*h;rough=rough+(.22-rough)*dk;rough=rough+(.4-rough)*rk
    return dict(col=col,rough=rough,glow=rk,h=h*.034*(.35+.65*L)*(1-bare)*(1-.6*rk))
S.paint=paint
def ln(p,n):
    f,L,w=b0.flow(p,n);q=p-H;w_=w['head'];un=np.clip(-n[:,1],0,1)
    l=(.62+.2*un+.2*noise(p,.31,1))*np.where(w_>.4,np.clip((q[:,2]+.75)/.8,.5,1),1)*(1-.6*np.clip((1.7-p[:,1])/1.1,0,1))
    return np.where(((q[:,2]<-.32)&(w_>.4)&(q[:,1]>-.9))|((q[:,1]>.62)&(w_>.6))|(p[:,1]<.62)|((w['paw']>.5)&(p[:,1]<.5)),0,l)
S.cards=dict(n=330,gap=.27,len=ln,wide=.66,lift=.3,tint=lambda p,n:np.tile(rgb(234,241,251),(len(p),1))*(.93+.07*noise(p,.5,2))[:,None])
E1=eye(g.EYE,g.EYER,nm(g.EDIR+V(-.12,-.06,0)),12,7);small(S,E1,'Kepala',(.33,.56,.72))
lk=nm(g.EDIR+V(-.12,-.06,0));small(S,eye(g.EYE+nm(lk+V(.16,.3,0))*(g.EYER-.006),.0135,lk,6,2),'Kepala');S.detail[-1][0].band=6
for (x,z,l),b in((g.PAWF,'Telapak1'),(g.PAWH,'Telapak3')):
    for tx,tz in g.TOES:small(S,claw((x+tx,.27,z-l*.72+tz-.18),(tx*.25,.12,-1),.27 if b[-1]=='1' else .22,.05,4,2),b)
cr_=np.random.default_rng(3)
for z,big in((-1.95,1.35),(-1.4,2.05),(-.85,2.1),(-.3,1.7),(.35,1.3),(.95,.95),(1.55,.65)):
    for sd,sc in((0,1),(1,.72),(-1,.66)):
        zz=z+(.18 if sd else 0)+cr_.normal(0,.04);x=sd*.21*(.75+big*.25);yy=np.linspace(5.6,2,400);y=yy[np.argmax(g.bear(np.stack([np.full(400,x),yy,np.full(400,zz)],-1))<0)];l=big*sc*cr_.uniform(.92,1.08)
        small(S,crystal(V(x,y-.22,zz),(sd*.34+cr_.normal(0,.05),1,.42+z*.07+cr_.normal(0,.05)),l+.22,.14+.105*min(big,1.6)*sc,[2,3][cr_.integers(2)] if sd else 3,cr_.random()),'Badan',mirror=False)
S.light=('Badan',(0,5.0,.9),0x6fd0ff,4.5,9)

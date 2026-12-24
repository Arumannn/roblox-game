from kit import *
S=Spec('BungaEs',sym=False);S.tex=512;S.far=.35
LY=[(1.5,.42),(1.8,.66),(2.05,.92),(2.3,1.14)];TG=['Tangkai1','Tangkai2','Tangkai3'];top=S.rest['Bunga'][:3,3]
def petal(L,w,i):
    def f(s,t):
        x=(s-.5)*2;wd=w/2*np.sin(np.pi*np.clip(t*.86+.1,0,1))**.75*np.clip((1-t)/.22,0,1)**.6;z=-.42*wd*x*x+.1*t*t*L*.5-.05*(1-t)+.02*np.sin(t*9+x*2)*t*wd;return np.stack([x*wd,t*L+.05*wd*(x*x)*-1,z],-1)
    return f
for i,(L,w) in enumerate(LY):put(S,f'k{i}',sheet(petal(L,w,i),7,4,.05,trans=-1),[f'Kelopak{i*4+j}' for j in range(1,5)])
P=np.concatenate([[S.rest[t][:3,3]] for t in TG]+[[top+V(0,.12,0)]]);PA=cr(P,11);put(S,'tangkai',tube(PA,np.linspace(.2,.14,11)+.05*np.exp(-np.linspace(0,1,11)*12),8,V(0,0,1)),None,w=lambda p:chain_w(S,p,TG,top,.4))
cup=tube([(0,-.3,0),(0,-.16,0),(0,0,0),(0,.13,0),(0,.2,0)],[.14,.4,.62,.5,.02],12);put(S,'dasar',cup,['Bunga'])
def leaf(L,w,d):
    d=nm(V(*d));sd=nm(np.cross(d,V(0,1,0)));up=np.cross(sd,d)
    def f(s,t):
        x=(s-.5)*2;wd=w*np.sin(np.pi*np.clip(t*.9+.07,0,1))**.8;return t[:,None]*L*d+(x*wd)[:,None]*sd+(-.55*t*t*L*.6+.35*wd*x*x)[:,None]*up*1.
    return f
for i,(t,y,d) in enumerate((('Tangkai1',.75,(1,1.5,.3)),('Tangkai2',.7,(-1,1.4,-.35)))):
    A=S.rest[t];m=sheet(leaf(1.5,.27,d),6,3,.05,trans=True);m.v=m.v+V(0,y,0);put(S,f'daun{i}',m,[t])
core=sheet(lambda s,t:np.stack([(s-.5)*.3*np.sin(np.pi*np.clip(t*.9+.08,0,1)),t*1.1,-.12*(s-.5)**2*4*0-.02+0*s],-1),4,2,.12);
for a in range(3):
    R=rot('y',a*60);m=Obj(**{**core.__dict__,'v':core.v@R.T+V(0,.1,0),'n':core.n@R.T});put(S,'inti',m,['Bunga'])
def paint(P):
    p,n,N=P.p,P.n,P.N;s,t=P.st.T;x=np.abs(s-.5)*2;col=np.zeros((N,3));gl=np.zeros(N);h=np.zeros(N);ro=np.full(N,.3);cr1=noise(p,.16,1);cr2=noise(p,.5,2)
    base=[rgb(150,122,240),rgb(136,156,248),rgb(140,192,248),rgb(158,212,248)];tip=[rgb(226,206,255),rgb(206,222,255),rgb(214,238,255),rgb(236,249,255)];g0=[.8,.42,.16,.1]
    vein=np.maximum(np.exp(-(x/.07)**2),np.exp(-((np.mod(t*7-x*2.2,1)-.5)/.1)**2)*.55*(1-x)*(t>.06));rimm=sm((x-.8)/.18)*(t<.97)
    for i in range(4):
        k=P.part==i
        if k.any():c=mix(base[i],tip[i],sm(t[k]*1.15-.1));c=mix(c,V(1,1,1),(vein[k]*.35+rimm[k]*.45));c=c*(.88+.2*cr1[k])[:,None];col[k]=c;gl[k]=g0[i]*(.25+.75*sm(1.1-t[k]*1.1))+.4*vein[k]*g0[i]+.22*rimm[k];h[k]=vein[k]*.03+cr1[k]*.012
    k=P.part==4;c=mix(rgb(58,118,184),rgb(120,190,234),sm(cr2*1.6-.3+.3*np.sin(s*2*np.pi*4)*.5));col[k]=c[k];h[k]=((np.sin(s*2*np.pi*6)*.5+.5)*.02+cr1*.01)[k];gl[k]=.05
    k=P.part==5;col[k]=mix(rgb(70,130,196),rgb(160,206,244),sm(t*1.4))[k];gl[k]=.12;h[k]=(np.sin(s*2*np.pi*12)*.012)[k]
    k=(P.part==6)|(P.part==7);c=mix(rgb(70,140,204),rgb(190,230,250),sm(t));c=mix(c,V(1,1,1),vein*.4);col[k]=c[k];h[k]=(vein*.025)[k];gl[k]=(.12*vein)[k]
    k=P.part>=8;col[k]=mix(rgb(200,180,255),rgb(250,244,255),t)[k];gl[k]=1.
    return dict(col=np.clip(col,0,1),rough=ro,glow=np.clip(gl,0,1),h=h)
S.paint=paint;S.glow=(0xa6b8ff,.75);S.dglow=(0x78d6ff,.8);S.light=('Bunga',(0,.9,0),0xa8c4ff,2,12)
rg=np.random.default_rng(1)
for i in range(6):
    a=i/6*2*np.pi+.3;o=V(np.sin(a),0,np.cos(a));small(S,crystal(o*.34-V(0,.12,0),o*.32+V(0,1,0),.75+(i%2)*.55+rg.random()*.2,.15,[2,3][i%2],rg.random()),'Badan',local=True)

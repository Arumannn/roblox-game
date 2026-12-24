from kit import *
S=Spec('DandelionRaksasa',sym=False);S.tex=512;S.far=.4;RD=2.1;TG=[f'Tangkai{i}' for i in(1,2,3,4)]
top=S.rest['Bunga'][:3,3];J=np.concatenate([[S.rest[t][:3,3]] for t in TG]+[[top]]);PA=cr(J,14);u=np.linspace(0,1,14)
put(S,'tangkai',tube(PA,.2-.07*u+.12*np.exp(-u*14),9,V(0,0,1)),None,w=lambda p:chain_w(S,p,TG,top,.5))
lf=leaf(2.6,.95,9,4,.06,.55,.45,-.02,.22,.8)
# tepi daun bergerigi seperti dandelion asli
def jag(m):
    t=m.st[:,1];e=np.abs(m.st[:,0]-.5)*2;z=1-.3*(np.mod(t*4.5,1))*(e>.6)*(t<.9);m.v[:,0]*=z;m.v[:,2]+=.55*np.sin(np.clip(t,0,1)*np.pi*.9)*.0;return m
lf=jag(lf);LO=[]
for i in range(10):
    inn=i%2==0;a=i/10*2*np.pi;d=nm(V(np.sin(a),.62 if inn else .16,np.cos(a)));z=nm(V(0,1,0)-d*d[1]);LO.append(loc(V(np.sin(a),0,np.cos(a))*.12+V(0,.06+.05*inn,0),np.stack([np.cross(d,z),d,z],1),.78 if inn else 1.02))
# ujung daun melengkung turun
lf.v[:,2]-=.5*np.clip(lf.st[:,1]-.25,0,1)**2;put(S,'daun',lf,['Badan']*10,loc=LO)
put(S,'pangkal',lathe([(.02,-.1),(.4,-.02),(.42,.1),(.3,.26),(.18,.34)],10),['Badan'])
put(S,'inti',lathe([(.03,-.5),(.2,-.46),(.34,-.3),(.45,-.05),(.42,.2),(.27,.38),(.02,.45)],12),['Bunga'])
sp=leaf(.62,.2,3,2,.02,.4,.5,.1,.6,.9);put(S,'kelopak',sp,['Bunga']*8,loc=[(lambda d,z:loc(V(np.sin(a),0,np.cos(a))*.13+V(0,-.45,0),np.stack([np.cross(d,z),d,z],1)))(nm(V(np.sin(a),-.75,np.cos(a))),nm(V(np.sin(a)*.75,1,np.cos(a)*.75))) for a in np.arange(8)/8*2*np.pi])
def arah(i,n):y=1-(i-.5)/n*1.86;a=i*np.pi*(3-np.sqrt(5));w=np.sqrt(max(0,1-y*y));return V(np.cos(a)*w,y,np.sin(a)*w)
def basis(d):x=nm(np.cross(V(.31,.9,.29),d));return x,np.cross(d,x)
LS=[arah(i,40) for i in(5,12,18,23,30,9)];rg=np.random.default_rng(4);ST=[]
def payung(bone,p,d,sc,tw,n=6):
    x,y=basis(d)
    for j in range(n):
        a=tw+j/n*2*np.pi;o=x*np.cos(a)+y*np.sin(a);S.quill(bone,p-d*.06,o*.86+d*.62,d*.8-o*.45,.64*sc,.36*sc,(.985,.98,1.) if j%2 else (.86,.88,1.),0,-.25,1,int(rg.integers(4)),sn=d*.8+o*.35+V(0,.25,0))
M=96
for i in range(1,M+1):
    d=arah(i,M)
    if min(np.linalg.norm(d-l) for l in LS)<.2:continue
    R_=RD*(.96+.08*rg.random());x,y=basis(d);ST.append(loc(d*.4,np.stack([x,d,np.cross(x,d)],1)@np.diag([1,1,1.]),1.));payung('Bunga',d*(R_-.1),d,1.,rg.random()*3,7)
    if i%2:small(S,ball(d*(R_+.02),.055,5,5,3),'Bunga',(1,.96,.86),local=True)
stk=tube([(0,0,0),(0,.85,0),(0,1.62,0)],[.022,.016,.02],3);put(S,'galah',stk,['Bunga']*len(ST),loc=ST)
for k_ in range(1,7):
    small(S,crystal(V(0,-.16,0),V(0,1,0),.36,.085,7,.3,5),f'Biji{k_}',(.78,.42,.26),local=True);payung(f'Biji{k_}',V(0,RD-.72,0),V(0,1,0),1.12,k_,9);small(S,ball((0,RD-.6,0),.07,5,6,4),f'Biji{k_}',(1,.96,.86),local=True)
put(S,'galah2',tube([(0,0,0),(0,.75,0),(0,RD-.7,0)],[.026,.018,.024],4),[f'Biji{i}' for i in range(1,7)])
def paint(P):
    p,n,N=P.p,P.n,P.N;s,t=P.st.T;o=dict(col=np.zeros((N,3)),rough=np.full(N,.6),glow=np.zeros(N),h=np.zeros(N));nz=noise(p,.3,1);j=S.pi
    k=P.part==j('tangkai');f=np.sin(s*2*np.pi*9)*.5+.5;o['col'][k]=(mix(rgb(112,150,74),rgb(176,206,126),np.clip(t*.8+f*.25,0,1))*(.88+.2*nz)[:,None])[k];o['col'][k]=mix(o['col'][k],rgb(170,110,96),(sm((.12-t)/.12)*.6)[k]);o['h'][k]=(f*.02)[k]
    k=P.part==j('daun');x=np.abs(s-.5)*2;ve=np.maximum(np.exp(-(x/.08)**2),np.exp(-((np.mod(t*4.5-x*.7,1)-.5)/.08)**2)*.6*(1-x*.7));c=mix(rgb(46,104,50),rgb(120,172,78),np.clip(t*.5+nz*.6-.05,0,1));c=mix(c,rgb(206,222,150),ve*.55);o['col'][k]=(c*(.95-.15*sm((x-.8)/.2))[:,None])[k];o['h'][k]=(-ve*.03+.02*(1-x*x))[k];o['rough'][k]=.5
    k=P.part==j('pangkal');o['col'][k]=mix(rgb(70,116,56),rgb(132,168,92),t)[k]
    k=P.part==j('inti');d1,d2,_=cells(p,.1);o['col'][k]=mix(rgb(196,140,60),rgb(255,232,160),np.clip(1-d1*1.4,0,1))[k];o['h'][k]=(.03*np.clip(1-d1*1.4,0,1))[k];o['glow'][k]=(.35+.65*np.clip(1-d1*1.5,0,1))[k]
    k=P.part==j('kelopak');o['col'][k]=mix(rgb(84,132,62),rgb(150,186,104),t)[k]
    k=P.part==j('galah');o['col'][k]=mix(rgb(238,220,180),rgb(250,248,255),sm(t*1.6))[k];o['glow'][k]=(.5*sm((.35-t)/.35)+.12)[k]
    k=P.part==j('galah2');o['col'][k]=mix(rgb(226,190,150),rgb(250,248,255),sm(t*1.6))[k];o['glow'][k]=.12
    return o
S.paint=paint;S.glow=(0xffd078,1.7);S.dglow=(0xbcc8ff,1.8);S.light=('Bunga',(0,0,0),0xd8d4ff,2.6,16)

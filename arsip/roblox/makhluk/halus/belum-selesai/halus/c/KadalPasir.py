from kit import *
A6=(.09,.09,-.04,-.04,-.1,-.1);TW=[.36*(1-(i-1)/6*.86) for i in range(1,8)]
def fix(r):
    m=ikat((0,.76,1.85))
    for i,a in enumerate(A6,1):m=m@ikat((0,0,0),rot('x',np.degrees(a)));r[f'Ekor{i}']=m;m=m@ikat((0,0,.72))
S=Spec('KadalPasir',mirror={f'{k}{i}':f'{k}{i+1}' for k in('Paha','Betis','Telapak') for i in(1,3)},fix=fix);b,h='Badan','Kepala'
S.box=((0,-.05,-3.05),(2.25,1.85,6.4));S.step=.046;S.tris=4200;S.tex=1024;S.soft=.08;S.potong=[-1.4,1.7,4.]
S.E(b,(0,.02,-.25),(.66,.44,1.0));S.C(b,(0,.08,-.9),(0,.05,.15),.4,.3,.35,b2=h);S.E('Pinggul',(0,-.01,.45),(.54,.39,.95),.35)
for i in range(1,7):S.C(f'Ekor{i}',(0,0,0),(0,0,.72 if i<6 else .8),TW[i-1]*.95,TW[i]*.95 if i<6 else .012,.1)
S.E(h,(0,.06,-.28),(.43,.33,.5),.15);S.C(h,(0,.03,-.6),(0,-.03,-1.24),.28,.13,.2);S.C(h,(.2,.26,-.72),(.4,.3,-.3),.07,.09,.08);S.E(h,(.24,-.04,-.3),(.24,.22,.36),.12)
for i,(L1,L2,r0) in((1,(.8,.95,.2)),(3,(.85,.95,.23))):
    S.C(f'Paha{i}',(0,-.08,0),(0,L1,0),r0,.135,.18);S.C(f'Betis{i}',(0,0,0),(0,L2*.5,0),.145,.12,.06);S.C(f'Betis{i}',(0,L2*.5,0),(0,L2,0),.12,.085,.06);f=f'Telapak{i}';S.E(f,(0,.07,0),(.13,.07,.14),.06)
    for a in(-1.05,-.35,.35,1.05):
        d=V(np.sin(a),0,-np.cos(a));l=.42-.05*abs(a);S.C(f,(0,.07,0),d*l+V(0,.05,0),.055,.035,.03);small(S,claw(d*(l-.03)+V(0,.055,0),d+V(0,.15,0),.19,.034,5,2,.5,1),f,(.62,.42,.42),local=True)
    S.dense.append((S.L(f,0,0,-.2),.5,.5))
S.cut(lambda p:p[...,1]-.01,.02);S.eye(h,S.L(h,.12,.2,-.52),(.92,.16,-.36),.105,(1.,.88,.3),sink=.34,lid=.85,sock=.3,tilt=.3,k=.5,a=12,b=5);S.dense+=[(S.L(h,0,.05,-.8),(.5,.5,.7),.4)]
def arah(p,d,up,k=1.):y=nm(V(*d));z=nm(V(*up)-y*(V(*up)@y));return loc(p,np.stack([np.cross(y,z),y,z],1),k)
fin=leaf(.46,.36,3,2,.05,.12,.1,.12,.9,1.05);AT,LC=[],[];AR,LR=[],[]
for j,z in enumerate(np.linspace(-1.05,.42,6)):AT.append(b);LC.append(arah((.14,.42-.1*max(0,-z-.4),z),(.32,1,.55),(1,-.25,0),.72+.28*np.sin((j+1)/6*1.6)))
for z in(.05,.36,.68,1.0):AT.append('Pinggul');LC.append(arah((.13,.36-.06*max(0,z-.5),z),(.32,1,.55),(1,-.25,0),.98))
for i in range(1,6):
    for z in(.06,.42):AT.append(f'Ekor{i}');w=TW[i-1]+(TW[i]-TW[i-1])*z/.72;LC.append(arah((.3*w,w*.86,z),(.3,1,.6),(1,-.25,0),.9-.12*i))
put(S,'sirip',fin,AT,mirror=True,loc=LC)
fr=leaf(.24,.2,2,2,.04,.15,.1,.05,.9,1.05)
for z in np.linspace(-.9,.35,5):AR.append(b);LR.append(arah((.52-.12*(z+.3)**2,.24,z),(1,.35,.55),(0,1,0),1.))
for z in(.1,.5,.9):AR.append('Pinggul');LR.append(arah((.47-.1*z*z,.18,z),(1,.35,.55),(0,1,0),1.))
for i in range(1,5):AR.append(f'Ekor{i}');LR.append(arah((TW[i-1]*.78,TW[i-1]*.42,.25),(1,.35,.6),(0,1,0),.95-.14*i))
put(S,'gerigi',fr,AR,mirror=True,loc=LR)
for j,(p0,d,l,r0) in enumerate((((.14,.3,-.05),(.2,.5,1),1.1,.065),((.27,.2,-.02),(.46,.3,1),.98,.06),((.37,.06,0),(.72,.08,1),.78,.055))):
    d=nm(V(*d));pp=[V(*p0)-d*.1+d*l*x+V(0,.3*x*x*(1-.4*j),0) for x in np.linspace(0,1,6)];put(S,f'tanduk{j}',tube(pp,[r0,r0,r0*.85,r0*.62,r0*.36,.004],7),[h],mirror=True)
I=S.order.index;HC=S.rest[h][:3,3]
SA,SL,SD,RE,TE,TD,CR,GL=rgb(238,160,88),rgb(252,204,142),rgb(198,104,56),rgb(176,64,50),rgb(64,196,186),rgb(24,104,112),rgb(252,236,210),rgb(170,250,242)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.62),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);hd=W[:,I(h)];qh=q-HC;lg=sum(W[:,I(f'{a}{i}')] for a in('Paha','Betis','Telapak') for i in(1,3));ao=np.clip(1-.6*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1);d1,d2,id_=cells(q,.115);e1,_,_=cells(q,.05,2);nz=fbm(q,.7);up=m[:,1]
        c=mix(SA,SL,np.clip(nz*.9-.1+.25*(1-d1),0,1));c=mix(c,SD,sm((up-.25+(nz-.5)*.8)/.5)*.75);c=mix(c,RE*1.1,sm((up-.75)/.25)*sm((.2-np.abs(q[:,0]))/.1)*(1-hd)*.6);sp=(id_>.8)*sm((.42-d1)/.12)*sm((up+.2)/.3);c=mix(c,RE,sp*.55);be=sm((-.3-up+(id_-.5)*.2)/.25)*(1-lg);sg=np.sin(q[:,2]*2*np.pi/.2)*.5+.5;c=mix(c,CR*(.84+.16*sg)[:,None],be);c=c*(1-.28*sm((.1-d2)/.08)*(1-be))[:,None]
        yb=q[:,1]-.78;gl=np.zeros(len(q))
        for i in range(4):zz=-.62+i*.46;d=np.abs(q[:,2]-zz-.6*np.abs(yb-.02))-.035*np.clip(1-np.abs(yb-.02)/.23,0,1)**.6;gl=np.maximum(gl,sm(.6-d/.024)*(np.abs(yb-.02)<.23)*(np.abs(q[:,0])>.3)*(1-hd)*(1-sm((lg-.3)*4)))
        c=mix(c,GL,gl*.85);mo=np.exp(-((qh[:,1]+.085-.03*np.sin((qh[:,2]+.5)*5))/.013)**2)*sm((-.36-qh[:,2])/.06)*hd;c=mix(c,rgb(84,34,34),mo*.9);nr=sm((.028-np.linalg.norm(np.stack([np.abs(qh[:,0])-.07,qh[:,1]-.05,(qh[:,2]+1.33)*.7],1),axis=1))/.012);c=mix(c,rgb(64,28,28),nr);ek=S.eye_dark(q,1.2,.18);c=mix(c,rgb(70,30,30),ek)
        c=mix(c,RE*.9,sm((W[:,I('Telapak1')]+W[:,I('Telapak3')]-.5)*4)*.35);o['col'][k]=mix(c,c*rgb(150,90,110),1-ao);o['glow'][k]=gl;o['h'][k]=(.022*np.clip(1-d1*1.4,0,1)+.006*np.clip(1-e1*1.4,0,1))*(1-be*.7)+be*.012*sg-.02*mo;o['rough'][k]=.6+.2*nz-.2*gl
    for q_,(cA,cB) in(('sirip',(TD,TE)),('gerigi',(RE*.7,rgb(222,96,66)))):
        k=P.part==S.pi(q_);x=np.abs(s[k]*2-1);f=np.sin(t[k]*22+x*4)*.5+.5;o['col'][k]=mix(cA,cB,np.clip(t[k]*1.1+.12*f,0,1));o['h'][k]=f*.006;o['rough'][k]=.45
        if q_=='sirip':o['glow'][k]=.55*sm((t[k]-.45)/.5)
    for j in range(3):
        k=P.part==S.pi(f'tanduk{j}');r_=np.sin(t[k]*40)*.5+.5;cA,cB=((TD,TE),(rgb(206,170,136),CR),(TD,TE))[j];o['col'][k]=mix(cA,cB,t[k])*(.88+.14*r_)[:,None];o['h'][k]=r_*.006;o['rough'][k]=.4;o['glow'][k]=0 if j==1 else .3*t[k]
    return o
S.paint=paint;S.glow=(0x6cf4e6,2.0);S.dglow=(0xffe070,1.3)

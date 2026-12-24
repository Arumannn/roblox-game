from kit import *
S=Spec('KaktusKecil',mirror={'LenganKanan':'LenganKiri','Paha1':'Paha3'});b='Badan'
S.box=((0,-.03,-.95),(1.6,3.95,.95));S.step=.036;S.tris=3000;S.tex=1024;S.soft=.05;Y0=.72;S.far=.3
def tiang(p):
    q=p-V(0,Y0,0);a=np.arctan2(q[...,0],-q[...,2]);r=np.hypot(q[...,0],q[...,2]);w=np.interp(q[...,1],[-.1,.25,1.2,2.2,2.9],[.47,.58,.62,.56,.5]);cp=np.maximum(np.abs(q[...,1]-1.22)-1.2,0);k=1+.085*(1-np.abs(np.sin(a*4))**.75*1.7)*np.clip(1-cp/.55,0.15,1);d=np.hypot(r/k,cp*.98)-w;bt=.04-q[...,1];return np.maximum(d*.85,bt)
S.F(b,tiang)
S.C('LenganKanan',(-.12,0,0),(.42,.0,0),.2,.2,.1);S.C('LenganKanan',(.42,.0,0),(.6,.2,0),.2,.21,.08);S.C('LenganKanan',(.6,.2,0),(.61,.92,0),.21,.17,.1)
S.C('Paha1',(0,.03,0),(0,.3,0),.045,.075,.03);S.C('Paha1',(0,.3,0),(0,.92,0),.075,.17,.04);S.C('Paha2',(0,.03,0),(0,.3,0),.045,.075,.03);S.C('Paha2',(0,.3,0),(0,.92,0),.075,.17,.04)
S.dense.append((V(0,2.5,-.5),(.6,.6,.4),.5));LOOK=V(.08,.0,-1)
small(S,eye(S.L('Mata',.25,.0,.1),.165,LOOK,12,6),'Mata',(1.,.9,.42));small(S,eye(S.L('Mata',.25,.0,.1)+nm(LOOK+V(.2,.4,0))*.155,.028,LOOK,5,2),'Mata');S.detail[-1][0].band=6
pt=leaf(.72,.3,4,2,.025,.55,.4,.16,.4,.75,trans=-1);LO=[];LK=[]
for ring,(m_,til,r0,k) in enumerate(((6,.25,.05,.8),(7,.75,.1,1.),(8,1.2,.14,1.05))):
    for i in range(m_):
        a=(i+.5*ring)/m_*2*np.pi;o_=V(np.sin(a),0,np.cos(a));y=nm(o_*np.sin(til)+V(0,np.cos(til),0));z=nm(-V(0,1,0)+y*y[1]) if til>.5 else nm(o_-y*(o_@y));L_=loc(o_*r0+V(0,-.03,0),np.stack([np.cross(y,z),y,z],1),k);LO.append(L_)
put(S,'bunga',pt,['Bunga']*len(LO),loc=LO)
for i in range(5):
    a=i/5*2*np.pi;o_=V(np.sin(a),0,np.cos(a));y=nm(o_*.45+V(0,.9,0));z=nm(o_-y*(o_@y));LK.append(loc(V(.61,1.05,0)+o_*.03,np.stack([np.cross(y,z),y,z],1),.42))
put(S,'kuncup',pt,['LenganKanan']*5,loc=LK,mirror=True)
for i in range(6):
    a=i/6*2*np.pi;small(S,ball((np.sin(a)*.09,.16+.03*(i%2),np.cos(a)*.09),.04,5,5,3),'Bunga',(1,.86,.4),mirror=False,local=True)
rg=np.random.default_rng(8)
for r_ in range(5):  # duri di punggung rusuk
    a=r_*np.pi/4
    for y in np.arange(.4+.18*(r_%2),2.6,.42):
        if a<.1 and abs(y-1.85)<.35 or abs(a-np.pi/4)<.1 and abs(y-1.85)<.3:continue
        o_=V(np.sin(a),0,-np.cos(a));q=S.surf(V(0,Y0+y,0),o_,1.2)
        for e in(-1,0,1):small(S,claw(q-o_*.02,o_+V(0,.35*e+.12,0)+np.cross(o_,V(0,1,0))*(.45*(e if e else .4)),.2+.05*rg.random(),.014,3,1,0,4),b,mirror=a>.05 and a<3.1)
for y in(.35,.7):
    for sd in(-1,0,1):o_=nm(V(.8 if sd==0 else .2,.15,sd));small(S,claw(V(.61,y,0)+o_*V(1,0,1)*.17,o_,.17,.013,3,1,0,4),'LenganKanan',local=True)
I=S.order.index;GR,GD,GB=rgb(66,152,112),rgb(24,82,76),rgb(126,196,134);PK,PL=rgb(224,44,120),rgb(255,150,188)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.6),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);ar=W[:,I('LenganKanan')];ft=W[:,I('Paha1')]+W[:,I('Paha2')];a=np.arctan2(q[:,0],-q[:,2]);nz=noise(q,.35,1);fi=noise(q*V(1,.25,1),.05,2);ao=np.clip(1-.7*np.clip((.14-S.sdf(q+m*.14))/.14,0,1),0,1)
        ri=1-np.abs(np.sin(a*4))**.75;la=(q-S.rest['LenganKanan'][:3,3])@S.rest['LenganKanan'][:3,:3];aa=np.where(la[:,1]>.2,np.arctan2(la[:,2],la[:,0]-.6),np.arctan2(la[:,2],la[:,1]));ra=np.abs(np.cos(aa*3));ri=ri*(1-ar)+ra*ar;ri=np.where(ft>.5,.35+.3*fi,ri)
        c=mix(GD,GR,np.clip(ri*1.3+.1+(nz-.5)*.4,0,1));c=mix(c,GB,sm((ri-.72)/.25)*.65);c=c*(.88+.2*fi)[:,None];c=mix(c,GD*.8,sm((ft-.4)*4)*sm((.35-q[:,1])/.3)*.7);y=q[:,1]-Y0
        ar_=np.exp(-((np.mod(y/.42+.5*np.floor(np.mod(a/(np.pi/4)+.5,2)),1)-.95)/.05)**2)*sm((ri-.8)/.1)*(1-ar)*(1-sm((ft-.3)*5));c=mix(c,rgb(238,232,196),ar_*.8);ck=np.exp(-((np.abs(q[:,0])-.36)**2+(q[:,1]-S.L('Mata',0,0,0)[1]+.24)**2)/.006)*(q[:,2]<0)*(1-ar);c=mix(c,rgb(250,150,150),ck*.55)
        o['col'][k]=mix(c,c*rgb(70,110,130),1-ao);o['h'][k]=fi*.008+.012*ar_;o['rough'][k]=.5+.2*nz
    for q_ in('bunga','kuncup'):
        k=P.part==S.pi(q_);x=np.abs(s[k]*2-1);ve=np.exp(-(x/.07)**2)+.5*np.exp(-((np.mod(x*3,1)-.5)/.15)**2)*(1-t[k]);c=mix(rgb(255,214,170),PK,sm(t[k]/.3));c=mix(c,PL,sm((t[k]-.45)/.5)*.8);c=mix(c,PK*.8,ve*.3);o['col'][k]=c;o['glow'][k]=.55*sm((.5-t[k])/.5)+.22;o['h'][k]=-ve*.008;o['rough'][k]=.5
    return o
S.paint=paint;S.glow=(0xff8ac0,1.7);S.dglow=(0xffe47a,1.7);S.light=('Bunga',(0,.4,0),0xff9ccc,1.8,8)

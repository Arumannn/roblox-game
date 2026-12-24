from kit import *
S=Spec('NgengatRaksasa',mirror={'SayapBelakangKanan':'SayapBelakangKiri','SayapDepanKanan':'SayapDepanKiri','SungutKanan':'SungutKiri'});b,h='Badan','Kepala'
S.box=((0,-1.7,-1.6),(.95,1.75,2.7));S.step=.045;S.tris=1500;S.tex=1024;S.soft=.12;S.far=.32
S.E(b,(0,0,-.2),(.5,.47,.78));S.E(h,(0,0,-.26),(.34,.31,.34),.12)
for i in(1,2,3):S.E(f'Perut{i}',(0,0,.4),(.38-.065*i,.36-.065*i,.56),.14)
S.C('Perut3',(0,0,.7),(0,0,1.05),.16,.03,.1)
S.eye(h,S.L(h,.18,.03,-.3),(.85,.12,-.5),.19,(.42,.95,.95),sink=.3,lid=0,sock=0,a=12,b=5)
def wing(an,ln,ext):
    A=np.radians(an);L=np.asarray(ln,float)
    def f(s,t):
        u=s*(len(A)-1);a=np.interp(s,np.linspace(0,1,41),cr(np.stack([A,L],1),41)[:,0])+np.radians(ext)*(1-2*s)*np.sin(np.pi*np.minimum(t*.85,1));l=np.interp(s,np.linspace(0,1,41),cr(np.stack([A,L],1),41)[:,1]);sc=1-.028*np.sin(np.pi*np.mod(s*6,1))*sm((t-.7)/.3)
        r=.12+(l*sc-.12)*t;tc=1-.17*(np.abs(2*s-1)**4)*t**3;r=r*tc;return np.stack([r*np.cos(a),.14*np.sin(np.pi*t)*(1-(2*s-1)**2)-.05*t*t,-r*np.sin(a)],-1)
    return f
put(S,'depan',sheet(wing((58,42,22,2),(5.6,6.3,5.6,4.6),12),8,18,.05,trans=True),['SayapDepanKanan'],mirror=True)
put(S,'belakang',sheet(wing((-8,-32,-54,-74),(4.4,4.6,4.6,6.4),12),8,18,.05,trans=True),['SayapBelakangKanan'],mirror=True)
A=cr([(0,0,0),(.3,.3,-.85),(.62,.5,-1.6),(1.05,.55,-2.2)],9);put(S,'sungut',tube(A,np.linspace(.05,.014,9),5),['SungutKanan'],mirror=True)
for i,(z,l) in enumerate(((-.62,1.),(-.3,1.1),(.05,1.2))):put(S,f'kaki{i}',tube(cr([(.2,-.3,z),(.5,-.55*l,z-.18),(.62,-.85*l,z+.1),(.5,-1.2*l,z+.02)],7),[.06,.055,.045,.04,.03,.025,.012],5),[b],mirror=True)
# sisir sungut dari helai bersama
for i in range(1,17):
    t=i/17*8;j=int(t);p=A[j]+(A[min(j+1,8)]-A[j])*(t-j);d=nm(A[min(j+1,8)]-A[max(j-1,0)]);x=nm(np.cross(d,V(0,1,0)));l=.44*np.sin(np.pi*(.12+.86*i/17))**.8
    for sg in(1,-1):S.quill('SungutKanan',p,x*sg+d*.55,V(0,1,0),l,.085,(.72,.84,.72),1,.15,1,i%4)
I=S.order.index
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);R=S.rest[b][:3,:3];f=np.tile(R@nm(V(0,-.1,1)),(len(p),1));f=nm(f-n*(f*n).sum(-1,keepdims=True)+1e-6);return f,np.full(len(p),.5),W
S.flow=flow
PA,PB,NV,TE,PU,GN,GL=rgb(228,238,244),rgb(150,178,212),rgb(28,36,104),rgb(44,150,190),rgb(126,86,214),rgb(168,204,150),rgb(134,250,240)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.8),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];fl,L,W=flow(q,m);fu=furh(q,fl,L,1.);ab=sum(W[:,I(f'Perut{i}')] for i in(1,2,3));z=(q-S.rest['Perut1'][:3,3])@S.rest['Perut1'][:3,:3][:,2];ri=np.sin(z*2*np.pi/.42)*.5+.5;c=mix(PB,PA,np.clip(fu*1.3-.2,0,1));c=mix(c,mix(rgb(58,84,150),PB,ri**1.5)*(.75+.4*fu)[:,None],ab);dot=np.exp(-((ri-0)/.35)**2)*sm((.12-np.abs(q[:,0]))/.05)*ab*(m[:,1]>0);o['glow'][k]=.7*dot;c=mix(c,GL,dot*.6);ek=S.eye_dark(q,1.12,.12);c=mix(c,rgb(30,46,90),ek);o['col'][k]=c;o['h'][k]=fu*.02+ab*ri*.03
    for j,part in enumerate(('depan','belakang')):
        k=P.part==S.pi(part);a,r=s[k],t[k]
        if not k.any():continue
        q=p[k];nz=noise(q,.5,1);fi=noise(np.stack([a*60,r*7,a*0],1),1.,2)*.5+noise(np.stack([a*130,r*11,a*0],1),1.,3)*.5;w=.03*np.sin(a*19)+.05*(nz-.5)
        c=mix(mix(TE*.55,TE*1.25,np.clip(r*1.5+(fi-.5)*.6,0,1)),rgb(44,92,176),sm((r-.3)/.25)*.7);c=mix(c,PU*(.75+.5*fi)[:,None],sm((r+w-.56)/.07)*sm((.86-r-w)/.07)*(.55+.45*np.sin(a*np.pi)));c=mix(c,NV*(.7+.7*fi)[:,None],sm((r+w-.83)/.05))
        band=np.exp(-((r+w-.565)/.016)**2);c=mix(c,rgb(170,210,240),band*.55);b2=np.exp(-((r+w-.84)/.012)**2);c=mix(c,rgb(196,160,250),b2*.6)
        v=np.abs(np.mod(a*6+.5,1)-.5)*2*(r*1.+.02)*6;ve=np.exp(-(v/.2)**2)*sm((.965-r)/.02);ve=np.maximum(ve,np.exp(-(np.minimum(a,1-a)*r*60/1.1)**2)*.9);c=mix(c,GN*.95,ve*.75)
        # mata sayap
        X=(a-.5)*2.6*r*2.2;Y=(r-.69)*5.6;d=np.hypot(X*1.05,Y);c=mix(c,NV*.7,sm((.52-d)/.05));c=mix(c,rgb(210,226,150),np.exp(-((d-.42)/.045)**2)*.9);c=mix(c,rgb(70,160,220),sm((.34-d)/.05));dm=np.abs(X)*1.5+np.abs(Y);co=sm((.24-dm)/.05);c=mix(c,rgb(226,255,250),co)
        u=np.abs(np.mod(a*6+.5,1)-.5)/6*2.6*r*5.6*.8;de=np.hypot(u,(r-.925)*5.6);dt=sm((.075-de)/.025);c=mix(c,rgb(214,252,248),dt);ed=sm((r-.975)/.015);c=mix(c,rgb(206,220,240)*(.6+.6*fi)[:,None],ed*.8)
        fz=sm((.16-r)/.12);c=mix(c,PA*(.7+.4*fi)[:,None],fz);o['col'][k]=c;o['glow'][k]=np.clip(co+dt+.26*np.exp(-((d-.42)/.045)**2)+.2*ve*sm((r-.2)/.2)+.12*band,0,1);o['h'][k]=ve*.03+fi*.02+co*.02;o['rough'][k]=.55
    j=S.pi('sungut');k=P.part==j;o['col'][k]=GN*.9;k=P.part>j;o['col'][k]=mix(PB,rgb(70,84,130),t[k])*(.8+.4*noise(p[k],.08))[:,None]
    return o
S.paint=paint;S.glow=(0x82faf0,2.3);S.dglow=(0x82faf0,1.5);S.light=('Badan',(0,1.,0),0x82faf0,2.4,14)
S.cards=dict(n=110,gap=.15,len=lambda p,n:np.where(((p-S.rest[b][:3,3])@S.rest[b][:3,:3][:,2]>.55)|(np.linalg.norm(p-S.EY,axis=1)<.34),0,.46),wide=.62,lift=.4,seg=2,tint=lambda p,n:mix(PB*1.05,V(1,1,1)*.97,np.random.default_rng(1).random(len(p))))

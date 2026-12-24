from kit import *
NS,LG=16,.95;RU=['Badan' if i==3 else f'Ruas{i}' for i in range(1,NS+1)]
wd=lambda i:.52+i*.06 if i<=2 else .66*(1-((i-3)/NS)**1.6*.95)
def fix(r):
    for i,n in enumerate(RU):r[n]=ikat((0,0,i*LG))
    r['Kepala']=ikat((0,.08,-.32));r['Rahang']=ikat((0,-.22,-.62),rot('x',-7))
    for sd,nm_ in((1,'Kanan'),(-1,'Kiri')):
        R=rot('y',np.degrees(sd*1.0));p=V(sd*.32,.1,-1.77)
        for i in range(1,6):r[f'Kumis{nm_}{i}']=ikat(p,R);p=p+R@V(0,0,.53)
        for pl in(3,9):
            w=wd(pl);A=ikat((sd*w*.86,-w*.5,(pl-1)*LG+.45),rot('z',np.degrees(sd*.95))@rot('x',np.degrees(np.pi-.75)));r[f'Lengan{nm_}{pl}']=A;r[f'Cakar{nm_}{pl}']=A@ikat((0,.72,0),rot('x',np.degrees(-.35))@rot('z',np.degrees(sd*.35)))
S=Spec('NagaAwan',mirror={**{f'KumisKanan{i}':f'KumisKiri{i}' for i in range(1,6)},**{f'{k}Kanan{p}':f'{k}Kiri{p}' for k in('Lengan','Cakar') for p in(3,9)}},fix=fix);b,h,j_='Badan','Kepala','Rahang'
S.box=((0,-.85,-2.4),(.95,1.0,.9));S.step=.036;S.tris=2700;S.tex=1024;S.soft=.05
S.E(h,(0,.14,-.08),(.5,.44,.56));S.C(h,(0,.1,-.3),(0,.04,-1.45),.42,.25,.3);S.E(h,(0,.1,-1.5),(.31,.2,.27),.12);S.E(h,(.17,.2,-1.55),(.12,.11,.15),.08);S.C(h,(0,.24,-.5),(0,.2,-1.35),.16,.1,.12)
S.C(h,(.2,.36,-.78),(.5,.5,-.2),.09,.1,.08);S.C(h,(.5,.5,-.2),(.62,.62,.12),.1,.04,.1);S.E(h,(.42,.02,-.2),(.2,.24,.34),.16)
S.C('Ruas1',(0,.0,-.35),(0,0,.4),.44,.53,.2)
S.cut(lambda p:np.maximum(np.maximum(np.abs(p[...,1]+.155+.12*(p[...,2]+1.2)*.35)-.055,p[...,2]+.62),-9),.04)
S.C(j_,(0,-.03,.1),(0,-.05,-1.0),.3,.17,.05);S.E(j_,(0,-.08,-1.05),(.2,.13,.17),.08)
S.eye(h,S.L(h,.2,.27,-.5),(.86,.16,-.52),.125,(1.,.76,.28),sink=.32,lid=.95,sock=.3,tilt=.34,k=.5,a=12,b=5);S.dense+=[(S.L(h,.05,.05,-1.2),(.45,.5,.6),.4)]
def rad(z):
    i=np.clip(z/LG+.5,.5,16.4);w=np.interp(i,range(1,17),[wd(k) for k in range(1,17)]);return w*np.sqrt(np.clip((15.35-z)/.35,0.02,1))
R=lambda z,a:(rad(z)*np.sin(a)*(1-.06*np.cos(a)),rad(z)*(np.cos(a)*1.06)+0*z)
cw=lambda p:chain_w(S,p,RU,V(0,0,NS*LG),.5);cuts=[.1,3.9,7.7,11.5,15.33]
for i in range(4):put(S,f'badan{i}',setengah(R,np.linspace(cuts[i],cuts[i+1],11),8),None,w=cw,mirror=True)
am=tube([(0,-.12,0),(0,.02,0),(0,.3,.02),(0,.62,0),(0,.78,0),(0,.84,0)],[.06,.2,.2,.13,.12,.03],8,V(0,0,1));put(S,'lengan',am,['LenganKanan3','LenganKanan9'],mirror=True,loc=[loc(),loc(k=.92)])
cl=tube([(0,-.12,0),(0,-.02,0),(0,.28,0),(0,.52,0),(0,.66,0),(0,.74,0)],[.03,.125,.12,.085,.12,.03],8,V(0,0,1));put(S,'cakar',cl,['CakarKanan3','CakarKanan9'],mirror=True,loc=[loc(),loc(k=.92)])
GO=(.93,.7,.3)
for pl in(3,9):
    for q in(-1,0,1):small(S,claw((q*.07,.62,.02),(q*.45,1,.35),.42,.06,5,3,-.35,7),f'CakarKanan{pl}',GO,local=True)
    small(S,claw((0,.6,-.06),(0,.55,-1),.26,.05,5,2,-.4,7),f'CakarKanan{pl}',GO,local=True)
KM=[f'KumisKanan{i}' for i in range(1,6)];KL=[f'KumisKiri{i}' for i in range(1,6)];K0=[S.rest[n][:3,3] for n in KM];KE=K0[-1]+(K0[-1]-K0[-2])*1.1
def kw(p):
    neg=p[:,0].mean()<0;W=chain_w(S,p*V(-1 if neg else 1,1,1),KM,KE,.5)
    if neg:
        Q=np.zeros_like(W)
        for a,c in zip(KM,KL):Q[:,S.order.index(c)]=W[:,S.order.index(a)]
        return Q
    return W
put(S,'kumis',tube(np.linspace(K0[0]-V(.06,0,0),KE,12),np.linspace(.05,.012,12),5),None,w=kw,mirror=True)
HO=cr([(.3,.42,.08),(.5,1.1,.42),(.72,1.65,.58),(.78,2.3,.95)],9);put(S,'tanduk',tube(HO,[.13,.12,.105,.095,.085,.07,.055,.035,.008],8),[h],mirror=True)
for q,(a,d,l) in enumerate((((.49,1.06,.4),(.12,.5,-.38),.62),((.7,1.6,.56),(.42,.42,-.12),.56),((.76,2.0,.76),(-.1,.5,-.1),.36))):
    d=nm(V(*d));put(S,f'cabang{q}',tube([V(*a),V(*a)+d*l*.5+V(0,.02,0),V(*a)+d*l+V(0,.08,0)],[.075,.05,.006],6),[h],mirror=True)
for z,l,sd in((-1.62,.15,.1),(-1.5,.17,.2),(-1.3,.12,.27),(-1.1,.1,.3),(-.92,.09,.33)):small(S,claw((sd,-.04-.0*z,z),(0.05,-1,-.05),l,.035,5,2,0,4),h,local=True)
for z,l,sd in((-.98,.15,.11),(-.8,.11,.17),(-.62,.09,.2)):small(S,claw((sd,.08,z),(.05,1,0),l,.032,5,2,0,4),j_,local=True)
rg=np.random.default_rng(3);WH,BU=(.97,.97,1.),(.74,.8,.98)
# surai: dua lapis helai melingkar di belakang kepala, jenggot, punggung, dan ujung ekor
for ly,(nq,L0,z0,r0,ot) in enumerate(((9,1.9,.18,.5,.62),(9,2.3,-.05,.46,.42),(7,1.3,.3,.52,.95))):
    for i in range(nq):
        a=-1.05+i*(2.55/(nq-1))+rg.normal(0,.05);o=V(np.cos(a),np.sin(a),0);S.quill(h,o*r0+V(0,.1,z0),o*ot+V(0,.05,1),o,L0*(.85+.3*rg.random()),.72,WH if (i+ly)%3 else BU,0,.22,3,int(rg.integers(4)))
for i in range(4):S.quill(j_,V(.1+.05*i,-.12,-.85+.24*i),V(.12,-1,.55),V(.6,0,-1),.62+.08*i,.36,WH if i%2 else BU,0,-.2,2,i)
for i in range(3):S.quill(h,V(.44,.32-.2*i,-.02),V(.9,.25-.25*i,.8),V(.3,1,0),.7,.34,BU,0,.1,2,i)
for i in range(46):
    z=.55+i*.31
    if z>14.9:break
    k=min(int(z//LG),15);w=float(rad(np.array(z)));S.quill(RU[k],V(0,w*1.0,z-k*LG),V(0,.75,1),V(rg.choice([-1,1])*1.,.0,0),(.95-.02*i)*(.85+.3*rg.random()),.62,WH if i%3 else BU,0,rg.normal(0,.12),1,int(rg.integers(4)),False,sn=(0,1,.15))
for i in range(9):
    a=i/9*2*np.pi;o=V(np.cos(a),np.sin(a),0);S.quill('Ruas16',o*.05+V(0,0,.85),o*.3+V(0,0,1),o,1.7-.35*(i%2),.62,WH if i%2 else BU,0,.12,2,i%4,False)
I=S.order.index;HC=S.rest[h][:3,3]
PU,PD,PL,CR,GG=rgb(112,76,220),rgb(58,36,140),rgb(166,132,250),rgb(244,232,206),rgb(236,184,84)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.45),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);jw=W[:,I(j_)];qh=q-HC;ao=np.clip(1-.6*np.clip((.15-S.sdf(q+m*.15))/.15,0,1),0,1);d1,d2,id_=cells(q,.12);e1,_,_=cells(q,.05,2);nz=noise(q,.4,1)
        c=mix(PD,PU,np.clip(.35+.5*nz+.3*(1-d1)-.1,0,1));c=mix(c,PL,sm((.4-d1)/.3)*.45*sm((m[:,1]+.2)/.5));c=mix(c,PD*.8,sm((.09-d2)/.08)*.5);top=sm((qh[:,1]-.28)/.12)*sm((-.3-qh[:,2])/.3)*sm((.14-np.abs(qh[:,0]))/.06);c=mix(c,PL*1.05,top*.5)
        lo=np.clip(sm((-.12-qh[:,1])/.05)*sm((.0-m[:,1]+.35)/.3)*(1-jw),0,1);c=mix(c,CR*.95,lo*.8);ji=jw*sm((m[:,1]-.35)/.3)*(q[:,1]>-.42);mu=np.maximum(ji,(1-jw)*sm((-.35-m[:,1])/.3)*sm((-.6-qh[:,2])/.1)*sm((.0-qh[:,1])/.1));cj=mix(CR,CR*.8,nz);c=mix(c,cj,jw*(1-ji));c=mix(c,rgb(150,44,60),mu)
        nr=sm((.05-np.linalg.norm(np.stack([np.abs(qh[:,0])-.18,qh[:,1]-.22,(qh[:,2]+1.68)],1),axis=1))/.02);c=mix(c,rgb(30,16,60),nr);ek=S.eye_dark(q,1.14,.16);c=mix(c,rgb(26,14,54),ek);o['col'][k]=mix(c,c*rgb(110,90,170),1-ao);o['h'][k]=(.03*np.clip(1-d1*1.3,0,1)+.006*np.clip(1-e1*1.4,0,1))*(1-mu)-.03*nr;o['rough'][k]=.4+.2*nz-.15*mu
    for i in range(4):
        k=P.part==S.pi(f'badan{i}')
        if not k.any():continue
        q,m=p[k],n[k];a=s[k];z=q[:,2];w=rad(z);T,X,ID=scal(a*9,z/(.17+.13*w));ed=sm(T/.3);c=mix(PU*.82,PU*1.12,ID);c=mix(c,PL,np.clip(sm((.42-T)/.35)*.55,0,1));c=c*(.62+.38*ed)[:,None];c=mix(c,PD*(.7+.4*ID)[:,None],sm((.2-a)/.12)*.75)
        be=sm((a-.735)/.02);pl=np.mod(z/.24,1);c2=CR*(.72+.34*sm(pl/.35))[:,None]*(.94+.1*noise(q,.12))[:,None];c=mix(c,c2,be);c=mix(c,GG,np.exp(-((a-.725)/.012)**2)*.9);gl=np.exp(-((a-.44)/.035)**2)*sm((ID-.62)/.1)*sm((.7-np.abs(T-.45)*2)/.3)
        gl=np.maximum(gl,.5*sm((ID-.9)/.04)*(a<.68)*(a>.15));c=mix(c,rgb(190,190,255),gl*.6);o['col'][k]=c;o['glow'][k]=gl*.38;o['h'][k]=np.where(be>.5,.03*sm(pl/.3),.035*(1-np.clip(T,0,1))-.008*X*X);o['rough'][k]=.42+.25*be
    for q_ in('lengan','cakar'):
        k=P.part==S.pi(q_);T,X,ID=scal(s[k]*8,t[k]*7);c=mix(PU*.85,PU*1.1,ID)*(.65+.35*sm(T/.3))[:,None];o['col'][k]=mix(c,PD,sm((t[k]-.7)/.3)*(.6 if q_=='cakar' else .1));o['h'][k]=.018*(1-np.clip(T,0,1))
    k=P.part>=S.pi('kumis');g=noise(np.stack([s[k]*6,t[k]*18,s[k]*0],1),1.);o['col'][k]=mix(GG*.72,rgb(255,224,140),np.clip(g*.9+.25*t[k],0,1));o['rough'][k]=.32;o['h'][k]=g*.012;o['glow'][k]=.1*t[k]
    return o
S.paint=paint;S.glow=(0x9aa8ff,2.2);S.dglow=(0xffc860,1.3)

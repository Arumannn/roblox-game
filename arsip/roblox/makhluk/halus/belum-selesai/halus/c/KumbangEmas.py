from kit import *
S=Spec('KumbangEmas',mirror={'TutupKanan':'TutupKiri','SungutKanan':'SungutKiri',**{f'SayapKanan{i}':f'SayapKiri{i}' for i in range(1,6)},**{f'{k}{i}':f'{k}{i+3}' for k in('Paha','Betis') for i in(1,2,3)}});b,h,pr='Badan','Kepala','Perut'
S.box=((0,-.05,-1.75),(1.45,1.6,1.9));S.step=.03;S.tris=3400;S.tex=1024;S.soft=.03
S.E(b,(0,.04,-.62),(.66,.5,.52));S.E(b,(0,.05,-.22),(.62,.49,.22),.08);S.E(pr,(0,.03,.66),(.57,.42,1.0),.05)
S.E(h,(0,0,0),(.3,.25,.29),.04);S.E(h,(0,-.05,-.22),(.23,.09,.2),.05);S.C(h,(.1,-.08,-.36),(.05,-.1,-.5),.05,.02,.04)
for i in(1,2,3):S.C(f'Paha{i}',(0,-.05,0),(0,.55,0),.085,.07,.04);S.E(f'Betis{i}',(0,0,0),(.1,.1,.1),.03);S.C(f'Betis{i}',(0,0,0),(0,.72,0),.075,.045,.02);S.C(f'Betis{i}',(0,.72,0),(0,.99,0),.045,.012,.03)
S.eye(h,S.L(h,.1,.03,-.08),(.86,.2,-.5),.07,(.5,.98,.92),sink=.3,lid=.5,sock=0,tilt=.3,a=10,b=4)
HO=cr([(0,.08,-.12),(0,.36,-.37),(0,.68,-.52),(0,1.02,-.55),(0,1.34,-.45)],9);put(S,'tanduk',tube(HO,[.13,.115,.105,.095,.085,.078,.07,.065,.03],9),[h]);put(S,'cabang',tube(cr([(.0,1.28,-.46),(.13,1.48,-.45),(.25,1.68,-.4),(.27,1.84,-.36)],6),[.055,.05,.042,.032,.02,.003],7),[h],mirror=True)
put(S,'taring',tube(cr([(0,.4,-.8),(0,.62,-.98),(0,.84,-1.04)],5),[.1,.085,.06,.035,.004],7),[b])
small(S,crystal(V(0,1.56,-.45),V(0,1,0),.17,.065,3,.2,6),h,mirror=False,local=True);small(S,crystal(V(0,1.58,-.45),V(0,-1,0),.1,.064,3,-.2,6),h,mirror=False,local=True)
HG=V(.16,.46,0);RW=[(0.,(.02,.57),(.34,.55),(.62,.1)),(.75,(.02,.66),(.5,.58),(.78,.0)),(1.85,(.02,.52),(.42,.47),(.6,-.04)),(2.5,(.03,.2),(.05,.19),(.08,.1))]
ZZ=[r[0] for r in RW];tt=np.linspace(0,1,81)
def cover(s,t):
    u=np.interp(t*2.5,ZZ,range(4));out=[]
    for c in(1,2,3):
        q=cr([r[c] for r in RW],81);out.append(np.stack([np.interp(u/3,tt,q[:,0]),np.interp(u/3,tt,q[:,1])],-1))
    a,m_,c_=out;w=np.sin(np.pi*np.clip(t,0,1));k=s[:,None];P2=2*m_-(a+c_)/2;xy=a*(1-k)**2+2*P2*k*(1-k)+c_*k*k;return np.stack([xy[:,0],xy[:,1],t*2.58-.08],-1)-HG
put(S,'tutup',sheet(cover,9,6,.05),['TutupKanan'],mirror=True)
PA=np.radians(13.5);WL=[1.6,1.8,1.88,1.88,1.82,1.68]
pan=sheet(lambda s,t:np.stack([np.sin(s*PA)*t,.012*np.sin(np.pi*s)*t,np.cos(s*PA)*t*(1-.02*np.sin(np.pi*s))],-1),5,2,.012);put(S,'sayap',pan,[f'SayapKanan{i}' for i in range(1,6)],mirror=True,loc=[loc(k=(WL[i-1]+WL[i])/2) for i in range(1,6)],clear=True)
rib=tube([(0,0,0),(np.sin(PA)*.5,.004,np.cos(PA)*.5),(np.sin(PA),0,np.cos(PA))],[.016,.011,.004],4);put(S,'rusuk',rib,[f'SayapKanan{i}' for i in range(1,6)],mirror=True,loc=[loc(k=WL[i]) for i in range(1,6)])
put(S,'sungut',tube([(0,0,0),(.02,.24,0),(0,.48,0)],[.028,.02,.018],5),['SungutKanan'],mirror=True);put(S,'gada',leaf(.24,.09,3,2,.03,.5,.2,.0,.3,.7),['SungutKanan']*3,mirror=True,loc=[loc((0,.45,0),rot('z',a)) for a in(-32,0,32)])
I=S.order.index;GO,GD,GL_,DK,CY=rgb(250,186,66),rgb(178,98,28),rgb(255,232,150),rgb(58,34,54),rgb(120,255,236)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.34),glow=np.zeros(N),h=np.zeros(N),metal=np.full(N,.5));k=P.part==0;s,t=P.st.T
    def emas(q,m,f=0):nz=fbm(q,.3);pi_=cells(q,.05)[0];return mix(mix(GD,GO,np.clip(.35+.6*nz+.35*m[:,1]+f,0,1)),GL_,sm((m[:,1]-.6)/.4)*.35),np.clip(1-pi_*2.4,0,1)
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);hd,pe=W[:,I(h)],W[:,I(pr)];th=sum(W[:,I(f'Paha{i}')] for i in(1,2,3));sh=sum(W[:,I(f'Betis{i}')] for i in(1,2,3));ao=np.clip(1-.7*np.clip((.12-S.sdf(q+m*.12))/.12,0,1),0,1);g,pt=emas(q,m);z=q[:,2]
        c=g.copy();h_=-.006*pt;gr=np.exp(-((z+.36)/.018)**2)*(1-pe)*(1-hd);c=mix(c,GD*.4,gr);h_-=.02*gr;md=np.exp(-(q[:,0]/.012)**2)*sm((m[:,1]-.2)/.3)*(z<-.36)*(1-hd);c=mix(c,GD*.5,md*.7);h_-=.012*md
        rm_=np.exp(-((z+.17)/.03)**2)*(1-pe);c=mix(c,CY,rm_*.0);sg=np.mod((z-.05)/.27,1);cb=mix(mix(DK,GD*.8,sm((sg-.55)/.2)),DK*.6,sm((sg-.92)/.06));c=mix(c,cb,pe);h_=h_*(1-pe)+pe*.02*np.sin(np.pi*sg)
        ch=mix(DK,DK*1.8,np.clip(m[:,1]*.6+.3,0,1));ch=mix(ch,g,sm((-.03-(q-S.rest[h][:3,3])[:,1])/.03)*sm((-.12-(q-S.rest[h][:3,3])[:,2])/.04));c=mix(c,ch,sm((hd-.45)*5));c=mix(c,DK*(.9+.8*np.clip(m[:,1],0,1))[:,None],sm((th-.45)*5));yb=np.zeros(len(q))
        for i in(1,2,3):yb=np.maximum(yb,((q-S.rest[f'Betis{i}'][:3,3])@S.rest[f'Betis{i}'][:3,:3])[:,1]*W[:,I(f'Betis{i}')])
        c=mix(c,mix(mix(GO,GD,sm(yb/.5)),DK,sm((yb-.66)/.08)),sm((sh-.45)*5));ek=S.eye_dark(q,1.25,.2);c=mix(c,rgb(20,12,24),ek);o['col'][k]=mix(c,c*rgb(120,70,80),1-ao);o['h'][k]=h_;o['rough'][k]=.32+.15*pe;o['metal'][k]=.5*(1-ek)
    k=P.part==S.pi('tutup');g,pt=emas(p[k],n[k]);a,b_=s[k],t[k];st=np.abs(np.sin(a*np.pi*7));gr=sm((.16-st)/.12)*sm((b_-.04)/.06)*sm((.93-b_)/.08);c=mix(g,GD*.55,gr*.8);ed=sm((a-.93)/.04)+sm((.03-a)/.02);c=mix(c,GL_,np.clip(ed,0,1)*.6);sd=np.abs(a-.5-.05*np.sin(b_*5))-.022*np.sin(np.pi*np.clip((b_-.06)/.8,0,1))**.7;gl=sm(.5-sd/.012)*(b_>.06)*(b_<.86);c=mix(c,CY*.95,gl*.9);un=n[k][:,1]<-.2;o['col'][k]=c;o['glow'][k]=gl;o['h'][k]=-.014*gr-.004*pt;o['metal'][k]=.5*(1-gl)
    k=P.part==S.pi('sayap');a,b_=s[k],t[k];ve=np.exp(-((np.mod(b_*6+a*1.2,1)-.5)/.06)**2)*.8+np.exp(-((a-.5)/.03)**2);c=mix(rgb(120,226,220),rgb(214,250,250),np.clip(b_*.7+.3*np.sin(a*5+b_*6),0,1));c=mix(c,rgb(190,160,240),sm(np.sin(b_*9+a*4)-.4)*.35);o['col'][k]=mix(c,rgb(130,110,70),np.clip(ve,0,1)*.6);o['glow'][k]=.3+.3*np.clip(ve,0,1);o['rough'][k]=.15;o['metal'][k]=0
    for q_,(cA,cB) in(('tanduk',(GD,GO)),('cabang',(GO,GL_)),('taring',(GD,GO)),('rusuk',(GD*.8,GO)),('sungut',(DK*1.5,GD)),('gada',(GD,GL_))):
        k=P.part==S.pi(q_);r_=np.sin(t[k]*34)*.5+.5;o['col'][k]=mix(cA,cB,np.clip(t[k]*1.1+.15*r_,0,1));o['h'][k]=r_*.004*(q_ in('tanduk','taring'))
    k=P.part==S.pi('tanduk');o['col'][k]=mix(o['col'][k],DK,sm((.12-t[k])/.08)*.6)
    return o
S.paint=paint;S.glow=(0x78fff0,2.0);S.dglow=(0x9cfff2,1.8);S.bening=.5

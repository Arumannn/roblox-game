from kit import *
import sayap
N7=range(1,8);LG=.62*.97
def fix(r):
    for i in N7:
        for sd,nm_ in((1,'Kanan'),(-1,'Kiri')):r[f'Pita{nm_}{i}']=ikat((sd*.22,-.05,1+(i-1)*LG))
S=Spec('BurungLayang',mirror={**sayap.WM(6),**{f'PitaKanan{i}':f'PitaKiri{i}' for i in N7}},fix=fix);b,h='Badan','Kepala'
S.box=((0,-.62,-2.55),(.75,.8,1.6));S.step=.03;S.tris=1900;S.tex=1024;S.soft=.07
S.E(b,(0,-.01,-.35),(.41,.35,.82));S.C(b,(0,0,.3),(0,.05,1.2),.3,.07,.3);S.C(b,(0,.05,-.95),(0,-.04,.15),.3,.27,.2,b2=h);S.E(h,(0,.04,-.24),(.28,.265,.36),.1);S.C(h,(0,.0,-.5),(0,-.02,-.8),.16,.075,.1);S.C(h,(0,-.02,-.8),(0,-.07,-1.3),.075,.014,.05)
S.E(b,(.34,.12,-.5),(.18,.13,.3),.15)
S.eye(h,S.L(h,.08,.06,-.36),(.92,.1,-.42),.075,(.95,.82,.42),sink=.35,lid=.6,sock=.3,tilt=.3,a=8,b=4);S.dense+=[(S.L(h,0,0,-.5),(.4,.4,.7),.4)]
sayap.wing(S,1.35,2.3,4,6,1.05,1.4,.44,.1)
rb=lambda s,t:np.stack([(s-.5)*np.where(t<.86,.27-.07*t,(.19+.24*np.sin(np.pi*np.clip((t-.86)/.14*.88+.12,0,1)))*np.clip((1-t)/.05,0,1)**.7),.012*np.sin((s-.5)*3),t*(6*LG+.62+.72)],-1)
CH=[f'PitaKanan{i}' for i in N7];CL=[f'PitaKiri{i}' for i in N7]
def rw(p):
    W=chain_w(S,np.abs(p)*V(1,0,0)+p*V(0,1,1),CH,S.rest[CH[-1]][:3,3]+V(0,0,.62),.5)
    if p[:,0].mean()<0:
        Q=np.zeros_like(W)
        for a,c in zip(CH,CL):Q[:,S.order.index(c)]=W[:,S.order.index(a)]
        return Q
    return W
rm_=sheet(rb,26,2,.03);rm_.v=rm_.v+S.rest[CH[0]][:3,3];put(S,'pita',rm_,None,w=rw,mirror=True)
tl=leaf(1.15,.3,4,2,.03,.6,.15,.02,.5,.7);X90=rot('x',90);put(S,'ekor',tl,['Ekor']*3,loc=[loc((i*.07,.02*abs(i),0),rot('y',i*17)@X90,1-.18*abs(i)) for i in(0,1,-1)])
cr_=leaf(1.05,.24,5,2,.03,.35,.3,-.12,.5,.9)
def at(p,d,up):y=nm(V(*d));z=nm(V(*up)-y*(V(*up)@y));return loc(p,np.stack([np.cross(y,z),y,z],1))
put(S,'jambul',cr_,[h]*5,loc=[at((0,.27,-.38),(0,.45,1),(0,1,0)),at((.09,.25,-.3),(.13,.32,1),(.5,1,0)),at((-.09,.25,-.3),(-.13,.32,1),(-.5,1,0)),at((.17,.18,-.22),(.2,.15,1),(1,.8,0)),at((-.17,.18,-.22),(-.2,.15,1),(-1,.8,0))])
I=S.order.index;HC=S.rest[h][:3,3]
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);f=np.tile(V(0,.02,1),(len(p),1));f=nm(f-n*(f*n).sum(-1,keepdims=True)+1e-6);return f,np.full(len(p),.4),W
S.flow=flow
RD,RK,OR,GO,TE,BR,TG=rgb(214,58,40),rgb(140,32,38),rgb(244,146,58),rgb(255,212,122),rgb(24,100,128),rgb(74,46,50),rgb(80,232,236)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.6),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];fl,L,W=flow(q,m);hd=W[:,I(h)];qh=q-HC;fu=furh(q,fl,L,.8);a=np.arctan2(np.abs(q[:,0]),q[:,1]+.02);T,X,ID=scal(a/np.pi*7,q[:,2]/.15);ed=sm(T/.25);sh=np.exp(-(X/.1)**2)
        c=mix(RK,RD,np.clip(a/1.2+(ID-.5)*.5,0,1));be=sm((a-1.95+(ID-.5)*.3)/.35);c=mix(c,mix(OR,GO,ID),be);ch=sm((a-1.6)/.3)*sm((-.55-q[:,2])/.2)*(1-be*.3)*sm((q[:,2]+1.2)/.2);c=mix(c,OR,ch*.6);c=c*(.7+.3*ed)[:,None]*(1+.12*sh)[:,None]
        cap=sm((.05-(-qh[:,1]+.03+.12*sm((qh[:,2]+.1)/.4)))/.05)*sm((hd-.4)*4);hc=mix(RD*.95,RD*1.05,fu);hc=mix(hc,GO,sm((-.06-qh[:,1])/.06));hc=mix(hc,TE*(.7+.6*fu)[:,None],cap);ms=np.exp(-((qh[:,1]-.03)/.045)**2)*sm((-.05-qh[:,2]-0)/.1)*(qh[:,2]>-.62);hc=mix(hc,BR*.6,ms*.85)
        c=mix(c,hc*(.75+.35*fu)[:,None],sm((hd-.45)*5));bk=sm((-.66-qh[:,2]+.4*np.abs(qh[:,1]+.02))/.04)*hd;ln=np.exp(-((qh[:,1]+.028+.09*(-.8-qh[:,2]))/.01)**2);c=mix(c,mix(rgb(255,206,110),rgb(120,70,40),sm((-1.0-qh[:,2])/.3))*(1-.5*ln)[:,None],bk);ek=S.eye_dark(q,1.3,.3);c=mix(c,rgb(30,18,22),ek)
        o['col'][k]=c;o['h'][k]=(.016*(1-np.clip(T,0,1))+.006*sh+fu*.004)*(1-bk);o['rough'][k]=.6-.3*bk
    sayap.paint(S,P,o,GO,BR*1.3,RD,None,0.,OR,.6)
    k=P.part==S.pi('bulu');c=mix(mix(GO,OR,sm((t[k]-.25)/.35)),BR,sm((t[k]-.6)/.25));x=np.abs(s[k]*2-1);sh=np.exp(-(x/.08)**2);ba=np.sin((t[k]*46-x*3.4)*4.8)*.5+.5;o['col'][k]=c*(.9+.14*ba)[:,None]*(1-.25*sm((x-.7)/.3))[:,None]*(1-.25*sh)[:,None]
    k=P.part==S.pi('pita');tt=t[k];x=np.abs(s[k]*2-1);c=mix(mix(rgb(232,84,44),OR,sm(tt/.25)),GO,sm((tt-.22)/.25));c=mix(c,rgb(52,170,176),sm((tt-.5)/.25));c=mix(c,rgb(22,84,112),sm((tt-.86)/.03));c=mix(c,GO,np.exp(-((x-.72)/.07)**2)*.7*(tt<.86));gem=sm((.16-np.hypot((tt-.93)*5.5,x*.5))/.04);c=mix(c,rgb(200,250,250),gem);o['col'][k]=c*(.94+.1*noise(p[k],.08))[:,None];o['glow'][k]=gem+.45*sm((tt-.45)/.25)*np.exp(-((x-.72)/.1)**2)+.25*sm((tt-.4)/.3)*(tt<.86);o['h'][k]=.008*np.cos(x*3)+.006*(np.exp(-((x-.72)/.1)**2));o['rough'][k]=.42
    for q_,(cA,cB) in(('ekor',(RK,RD)),('jambul',(TE*.75,rgb(50,150,176)))):
        k=P.part==S.pi(q_);x=np.abs(s[k]*2-1);b_=t[k];sh=np.exp(-(x/.08)**2);ba=np.sin((b_*22-x*3)*6.28)*.5+.5;o['col'][k]=mix(cA,cB,b_)*(.88+.16*ba)[:,None];o['h'][k]=.008*(1-x*x)+.004*ba+.008*sh
    return o
S.paint=paint;S.glow=(0x46e6ee,2.0);S.dglow=(0xffe08a,1.2)

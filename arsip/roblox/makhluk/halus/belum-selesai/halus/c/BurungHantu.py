from kit import *
import sayap
S=Spec('BurungHantu',mirror={**sayap.WM(6),'KakiKanan':'KakiKiri'});b,h='Badan','Kepala'
S.box=((0,-.05,-1.1),(1.2,3.95,1.3));S.step=.04;S.tris=3000;S.tex=1024;S.soft=.09
S.E(b,(0,1.35,.02),(.8,1.0,.72));S.E(b,(0,2.0,0),(.86,.72,.74),.4);S.C(b,(0,.75,.3),(0,.5,.62),.4,.16,.3);S.C(b,(0,2.4,0),(0,.3,0),.6,.6,.3,b2=h);S.E(h,(0,.5,.02),(.8,.62,.7),.2);S.E(h,(.3,.42,-.42),(.34,.36,.24),.2)
S.cutE(h,(.31,.5,-.82),(.32,.34,.2),.16)
S.C(h,(.05,.6,-.66),(.4,.8,-.62),.05,.09,.1);S.C(h,(.4,.8,-.62),(.72,1.0,-.3),.09,.05,.12)
S.C(h,(0,.46,-.64),(0,.3,-.82),.12,.085,.08);S.C(h,(0,.3,-.82),(0,.1,-.86),.085,.02,.04)
S.C('KakiKanan',(0,.1,0),(0,-.34,0),.27,.1,.2)
S.eye(h,S.L(h,.31,.47,-.3),(.24,.0,-1),.165,(.3,.92,.86),lid=.62,sock=.4,tilt=.42,a=12,b=5)
S.dense+=[(S.L(h,.1,.4,-.7),.55,.25)]
sayap.wing(S,1.25,1.7,4,6,1.45,1.75,.4)
# ekor kipas
tl=leaf(1.25,.32,5,2,.03,.75,.12,.06,.55,.6);R=lambda i:rot('z',np.degrees(np.pi+i*.13));put(S,'ekor',tl,['Ekor']*5,loc=[loc((i*.12,0,abs(i)*.03+(.0 if i%2 else .015)),R(i),1-abs(i)*.08) for i in(0,1,-1,2,-2)])
# jambul
for j,(p,d,L,w) in enumerate((((.44,.86,-.3),(.42,1,.28),1.0,.34),((.36,.88,-.12),(.2,1,.55),.72,.28))):
    d=nm(V(*d));z=nm(np.cross(np.cross(d,V(.5,.2,-1)),d));x=np.cross(d,z);m=leaf(L,w,6,2,.035,.3,.5,-.1,.5,.9);put(S,f'jambul{j}',m,[h],mirror=True,loc=[loc(p,np.stack([x,d,z],1))])
GOLD=(.86,.74,.42)
for a,l in((-.62,.34),(0,.4),(.62,.34),(2.6,.26)):small(S,claw((np.sin(a)*.05,-.37,-np.cos(a)*.05),(np.sin(a),-.12,-np.cos(a)),l,.075,6,3,.55,7),'KakiKanan',GOLD,local=True)
I=S.order.index;HC=S.rest[h][:3,3]
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);hd=W[:,I(h)];q=p-(HC+V(0,.42,-.75));f=(1-hd)[:,None]*V(0,-1,.12)+hd[:,None]*nm(nm(q)+V(0,-.1,.5));f=nm(f-n*(f*n).sum(-1,keepdims=True));return f,np.full(len(p),.45),W
S.flow=flow
DK,BL,PA,PB,TE=rgb(26,44,92),rgb(52,94,164),rgb(222,238,246),rgb(142,186,220),rgb(120,246,236)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.75),glow=np.zeros(N),h=np.zeros(N));k=P.part==0
    if k.any():
        q,m=p[k],n[k];fl,L,W=flow(q,m);hd,ft=W[:,I(h)],W[:,I('KakiKanan')];qh=q-HC;a=np.arctan2(np.abs(q[:,0]),-q[:,2]);fu=furh(q,fl,L,1.);ao=np.clip(1-.55*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1)
        r=.27;T,X,ID=scal(a/np.pi*11.99/1.0*.5,(3-q[:,1])/r);fr=sm((1.18-a+(ID-.5)*.3)/.3)
        shaft=np.exp(-(X/.09)**2);ed=sm(T/.22);barb=np.sin((T*7-np.abs(X)*2.6)*6.28)*.5+.5
        cb=mix(BL*.72,BL*1.15,ID);cf=mix(PB,PA,sm(ID*.7+.35));bar=sm((.3-np.abs(np.mod(T*1.55,1)-.5))/.1)*.22;c=mix(cb,cf*(1-.5*bar)[:,None],fr);c=c*(.66+.34*ed)[:,None]*(.94+.1*barb)[:,None];c=mix(c,c*1.15,shaft*.6)
        # muka: dua piringan pucat dengan jari-jari halus, pinggirnya gelap
        dx=np.abs(qh[:,0])-.31;dy=qh[:,1]-.47;rd=np.hypot(dx*(1.0),dy*.95);fc=sm((-.18-qh[:,2])/.12)*hd;an=np.arctan2(dy,dx);ray=np.sin(an*26+noise(q,.1)*5)*.5+.5;disc=sm((.4-rd)/.05)*fc;c2=mix(cb*(.8+.4*fu)[:,None],PB,.0);top=mix(BL*.8,DK,sm(noise(q,.16,1)*2-.6));ch=top*(.75+.5*fu)[:,None]
        ch=mix(ch,mix(PA,PB,sm((rd-.18)/.24)*.8)*(.86+.18*ray)[:,None],disc);rim=np.exp(-((rd-.41)/.035)**2)*fc;ch=mix(ch,DK*.7,rim*.85);chin=sm((.16-qh[:,1])/.12)*sm((1.2-a)/.3);ch=mix(ch,PA*(.8+.3*fu)[:,None],chin*(1-disc)*(1-rim))
        by=qh[:,1]-(.6+.0*qh[:,0])-np.clip(np.abs(qh[:,0])-.05,0,1)*.6;br=sm((.085-np.abs(by-.02))/.04)*sm((-.2-qh[:,2])/.1)*hd;ch=mix(ch,DK*(.8+.5*fu)[:,None],br)
        c=mix(c,ch,sm((hd-.4)*5));lg=sm((ft-.35)*4);c=mix(c,PB*(.75+.4*fu)[:,None],lg)
        zz=np.clip((-.6-qh[:,2])/.25,0,1);bk=sm((.115-np.hypot(qh[:,0],0*zz)-.0)/.025)*sm((-.66-qh[:,2]-(qh[:,1]-.3)*.25)/.03)*sm((.5-qh[:,1])/.04)*hd;c=mix(c,rgb(206,186,112)*(.7+.5*sm((qh[:,1]-.05)/.3))[:,None],bk)
        ek=S.eye_dark(q,1.25,.2);c=mix(c,rgb(12,18,40),ek*.95);dots=sm((.1-T)/.08)*sm((.3-np.abs(X))/.15)*(ID>.45)*fr*(1-hd)*(1-lg);dots*=(q[:,1]<2.3)
        o['glow'][k]=.55*dots;c=mix(c,rgb(170,236,240),dots*.7);o['col'][k]=mix(c,c*rgb(110,130,200),1-ao);sk=sm((hd-.4)*5);o['h'][k]=((.03*(1-np.clip(T,0,1))+.01*shaft+.004*barb)*(1-sk)*(1-lg)+fu*.016*np.maximum(sk,lg)+disc*ray*.006)*(1-bk);o['rough'][k]=.78-.4*bk
    sayap.paint(S,P,o,BL,DK,mix(DK,BL,.35),TE,1.,PB)
    j=S.pi('ekor');s,t=P.st.T
    for i,(cA,cB) in enumerate(((DK,BL),(DK,BL*1.1),(DK*.8,BL*.9))):
        k=P.part==j+i;x=np.abs(s[k]*2-1);b_=t[k];sh=np.exp(-(x/.08)**2);ba=np.sin((b_*26-x*3)*6.28)*.5+.5;bar=sm((.22-np.abs(np.mod(b_*4,1)-.5))/.08)*(i==0);c=mix(cB,cA,np.clip(bar+.55*(1-b_)*(i>0),0,1));c=c*(.9+.14*ba)[:,None]*(1-.3*sm((x-.7)/.3))[:,None];c=mix(c,TE,sh*.3*(i==0));o['col'][k]=c;o['h'][k]=.012*(1-x*x)+.005*ba+.01*sh;o['glow'][k]=sh*.5*(i==0)*sm((b_-.35)/.15)
    return o
S.paint=paint;S.glow=(0x6cf6ea,2.6);S.dglow=(0x5cf0e4,1.3)
S.cards=dict(n=150,gap=.17,len=lambda p,n:np.where((p[:,1]>2.75)|(p[:,1]<.55)|(np.abs(p[:,0])>.74),0,.36),wide=.6,lift=.2,seg=1,row=1)

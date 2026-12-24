from kit import *
def fix(r):
    m=ikat((0,2.17,1.5))
    for i in range(1,5):m=m@ikat((0,0,0),rot('x',np.degrees(-.15 if i==1 else -.26)));r[f'Ekor{i}']=m;m=m@ikat((0,0,.62))
S=Spec('RubahTelinga',mirror={'TelingaKanan':'TelingaKiri',**{f'{k}{i}':f'{k}{i+1}' for k in('Paha','Betis','Telapak') for i in(1,3)}},fix=fix);b,h='Badan','Kepala'
S.box=((0,-.05,-2.85),(.85,4.4,4.6));S.step=.042;S.tris=3500;S.tex=1024;S.soft=.08
S.E(b,(0,2.24,.8),(.4,.45,.78));S.E(b,(0,2.4,-.65),(.43,.55,.68),.4);S.C(b,(0,2.55,-.95),(0,3.0,-1.45),.36,.25,.3);S.E(h,(0,.14,-.04),(.41,.36,.42),.16);S.C(h,(0,.05,-.35),(0,-.05,-1.02),.22,.075,.16);S.E(h,(.18,.02,-.16),(.2,.2,.26),.12)
S.C('Paha1',(0,-.05,0),(0,1.0,0),.21,.1,.2);S.C('Betis1',(0,0,0),(0,.96,0),.1,.072,.06);S.E('Telapak1',(0,.09,-.08),(.11,.09,.2),.06)
S.E('Paha3',(0,.28,.02),(.19,.5,.31),.22);S.C('Paha3',(0,.3,0),(0,1.05,0),.2,.11,.12);S.C('Betis3',(0,0,0),(0,.98,0),.11,.075,.07);S.E('Telapak3',(0,.09,-.09),(.115,.09,.22),.06)
for i,(r0,r1) in enumerate(((.14,.24),(.24,.32),(.32,.3)),1):S.C(f'Ekor{i}',(0,0,0),(0,0,.62),r0,r1,.12)
S.C('Ekor4',(0,0,0),(0,0,1.0),.3,.05,.12);S.cut(lambda p:p[...,1]-.012,.02)
S.eye(h,S.L(h,.12,.19,-.2),(.8,.12,-.62),.105,(.86,.92,.36),sink=.36,lid=.78,sock=.4,tilt=.22,a=12,b=5);S.dense+=[(S.L(h,0,.05,-.5),(.45,.45,.7),.35)]
small(S,ball((0,-.015,-1.09),(.085,.07,.065),6,8,5),h,(.13,.1,.13),mirror=False,local=True)
el=leaf(1.95,1.0,7,4,.06,.4,.4,-.03,.36,.8);put(S,'telinga',el,['TelingaKanan'],mirror=True);ei=leaf(1.62,.74,6,3,.02,.4,.38,-.03,.32,.85);ei.v=ei.v+V(0,.12,-.045);put(S,'dalamtelinga',ei,['TelingaKanan'],mirror=True)
for i in range(3):S.quill('TelingaKanan',V(-.1+.1*i,.1,-.1),V(-.25+.25*i,1,-.12),V(0,0,-1),.75,.34,(1.,.93,.84),0,.05,1,i,sn=(0,.2,-1))
I=S.order.index;HC=S.rest[h][:3,3];EK=[f'Ekor{i}' for i in(1,2,3,4)]
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);hd=W[:,I(h)];tl=sum(W[:,I(e)] for e in EK);lg=sum(W[:,I(f'{k}{i}')] for k in('Betis','Telapak','Paha') for i in(1,3));q=p-(HC+V(0,0,-1.0));f=np.clip(1-hd-lg-tl,0,1)[:,None]*V(0,-.4,1)+hd[:,None]*nm(nm(q)+V(0,.05,.4))+lg[:,None]*V(0,-1,.2)+tl[:,None]*V(0,.5,.85);f=nm(f-n*(f*n).sum(-1,keepdims=True)+1e-6);return f,np.interp(hd+lg,[0,1],[.5,.28]),W
S.flow=flow
FU,FD,CR,SO,IN,TI,GL=rgb(246,190,120),rgb(206,128,68),rgb(255,240,220),rgb(74,42,44),rgb(158,54,58),rgb(74,42,58),rgb(170,250,240)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.85),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];fl,L,W=flow(q,m);fu=furh(q,fl,L,.95);hd=W[:,I(h)];qh=q-HC;tl=sum(W[:,I(e)] for e in EK);sk=sum(W[:,I(f'{a}{i}')] for a in('Betis','Telapak') for i in(1,3));ao=np.clip(1-.6*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1);nz=noise(q,.5,1)
        c=mix(FD,FU,np.clip(fu*1.1+.1,0,1));bk=sm((m[:,1]-.55)/.3)*(1-hd)*(1-tl);c=mix(c,FD*(.8+.3*fu)[:,None],bk*.6);be=np.clip(sm((-.25-m[:,1]+(fu-.5)*.4)/.3)*(1-tl)*(1-sk)+sm((-1.0-q[:,2]+(fu-.5)*.2)/.2)*sm((-.1-m[:,2])/.4)*(1-hd),0,1);c=mix(c,CR*(.86+.16*fu)[:,None],be)
        mz=np.clip(sm((.06-qh[:,1]+.12*np.clip(-.3-qh[:,2],0,1)+(fu-.5)*.06)/.05)+sm((.13-np.hypot(np.abs(qh[:,0])-.2,(qh[:,1]-.36)*1.4))/.05)*.6*(qh[:,2]<-.05),0,1)*hd;c=mix(c,CR*(.9+.12*fu)[:,None],mz)
        z=(q-S.rest['Ekor1'][:3,3])@S.rest['Ekor3'][:3,:3][:,2];c=mix(c,FD*(.7+.6*fu)[:,None],tl*sm((noise(q,.3)-.55)/.2)*.5);c=mix(c,TI*(.75+.5*fu)[:,None],sm((W[:,I('Ekor4')]-.3+(fu-.5)*.3)/.25));c=mix(c,SO*(.8+.4*fu)[:,None],sm((sk-.45+(fu-.5)*.25)/.2))
        # tiga garis di rusuk dan garis di dahi
        gl=np.zeros(len(q));qb=q-V(0,-.05,0)
        for i in range(3):zz=-.2+i*.4;d=np.abs(qb[:,2]-zz-.55*np.abs(qb[:,1]-2.32))-.03*np.clip(1-np.abs(qb[:,1]-2.32)/.24,0,1)**.6;gl=np.maximum(gl,sm(.6-d/.022)*(np.abs(qb[:,1]-2.32)<.24)*(np.abs(q[:,0])>.15)*(1-hd)*(1-tl))
        for x0 in(0,.13):gl=np.maximum(gl,sm(.6-(np.abs(np.abs(qh[:,0])-x0)-.02*np.sin(np.pi*np.clip((-qh[:,2]-.02+x0)/.5,0,1)))/.014)*(qh[:,1]>.2)*sm((-.02+x0-qh[:,2])/.03)*sm((qh[:,2]+.5+x0*.5)/.05)*hd)
        c=mix(c,GL,gl*.85);ek=S.eye_dark(q,1.22,.18);lnr=sm((.03-np.abs(qh[:,1]-.13+.35*(qh[:,2]+.42)+.0))/.015)*sm((-.44-qh[:,2])/.04)*sm((qh[:,2]+.72)/.1)*hd;c=mix(c,rgb(48,28,34),np.clip(ek+lnr*.0,0,1));mo=np.exp(-((qh[:,1]+.055-.02*(qh[:,2]+1))/.01)**2)*sm((-.55-qh[:,2])/.06)*hd;c=mix(c,rgb(70,38,40),mo*.8)
        o['col'][k]=mix(c,c*rgb(150,110,130),1-ao);o['glow'][k]=gl;o['h'][k]=fu*.018*(1-gl)-.012*mo
    k=P.part==S.pi('telinga')
    if k.any():fu=furh(p[k],np.tile(nm(V(.35,.93,.1)),(k.sum(),1)),np.full(k.sum(),.4),1.);e=np.abs(s[k]*2-1);o['col'][k]=mix(mix(FD,FU,np.clip(fu*1.1+.1,0,1)),CR,sm((e-.8)/.15)*.7);o['col'][k]=mix(o['col'][k],TI,sm((t[k]-.86)/.1)*.8);o['h'][k]=fu*.012
    k=P.part==S.pi('dalamtelinga');x=np.abs(s[k]*2-1);ve=np.exp(-((np.mod(t[k]*5-x*1.6,1)-.5)/.1)**2)*(1-x)+np.exp(-(x/.06)**2)*.6;o['col'][k]=mix(mix(IN*.72,rgb(206,96,84),x**1.5),IN*.55,np.clip(ve,0,1)*.5+.2*(1-t[k]));o['rough'][k]=.6
    return o
S.paint=paint;S.glow=(0xaef8ec,2.2);S.dglow=(0xe2f070,1.3)
S.cards=dict(n=420,gap=.15,len=lambda p,n:(lambda z,tz:np.where(np.linalg.norm(p-HC-V(0,.1,-.4),axis=1)<.62,0,np.where(p[:,2]<-1.95,0,np.where(p[:,2]>1.62,np.interp(tz,[1.6,2.4,4.2],[.36,.72,.62]),np.where((p[:,2]<-.8)&(p[:,1]>1.75),.52,np.where(p[:,1]<1.75,0,.27))))))(0,p[:,2]),wide=.56,lift=.3,seg=1)

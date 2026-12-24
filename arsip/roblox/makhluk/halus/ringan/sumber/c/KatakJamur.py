from kit import *
S=Spec('KatakJamur',mirror={**{f'{k}{i}':f'{k}{i+1}' for k in('Paha','Betis','Telapak') for i in(1,3)}});b='Badan';del_=None
S.box=((0,-.06,-2.1),(2.0,1.95,1.75));S.step=.032;S.tris=3700;S.tex=1024;S.soft=.07
S.E(b,(0,1.0,-.25),(.82,.44,1.15));S.C(b,(0,.98,.35),(0,.78,1.2),.5,.2,.35);S.E(b,(0,1.1,-1.15),(.72,.34,.6),.3);S.E(b,(0,1.04,-1.42),(.52,.25,.42),.2)
S.E(b,(.46,1.36,-1.1),(.25,.23,.27),.2);S.E('Tenggorokan',(0,0,0),(.5,.23,.42),.22)
for i,(r0,r1,r2,L1,L2,lg) in((1,(.2,.13,.075,.62,.66,.5)),(3,(.34,.17,.085,1.,1.05,.85))):
    S.C(f'Paha{i}',(0,-.04,0),(0,L1,0),r0,r1,.16);S.C(f'Betis{i}',(0,0,0),(0,L2*.45,0),r1*1.02,r1*.92,.08);S.C(f'Betis{i}',(0,L2*.45,0),(0,L2,0),r1*.92,r2,.08);f=f'Telapak{i}';S.E(f,(0,.05,-.05),(.13,.08,.17),.07)
    for t in((-1,0,1) if i==3 else (-1.5,-.5,.5,1.5)):
        d=V(np.sin(t*.42),0,-np.cos(t*.42));l=lg*(1-.06*abs(t));S.C(f,(0,.06,0),d*l+V(0,.045,0),.065,.035,.04);S.E(f,d*l+V(0,.045,0),(.08,.05,.08),.03);S.dense.append((S.L(f,*(d*l*.7)),.28,.5))
S.cut(lambda p:-p[...,1]*-1-.004,.02)
S.eye(b,(.45,1.38,-1.1),(.8,.2,-.56),.175,(1.0,.74,.24),sink=.3,lid=1.05,sock=0,tilt=.1,k=.6,a=14,b=5)
S.dense+=[((.2,1.05,-1.5),(.6,.35,.6),.45)]
# jamur di punggung: satu bentuk, empat ukuran
T_=1.75;w=.8;cap=[(.1,T_-.03),(.32,T_-.05),(.6,T_-.12),(w*.97,T_-.2),(w,T_-.15),(w*.93,T_-.05),(.6,T_+.18),(.36,T_+.42),(.2,T_+.72),(.09,T_+.98),(.012,T_+1.1)]
wob=lambda r,y,a,t:(r*(1+.04*np.sin(a*3+1)*t*(t<.7)),y+.035*np.sin(a*3+.6)*(r/w)**2)
JM=[f'Jamur{i}' for i in range(1,5)];K=[1,.64,.72,.45];LC=[loc(k=k) for k in K]
put(S,'batang',tube(cr([(0,-.32,0),(.02,.3,0),(-.03,1.0,.02),(0,T_+.02,0)],7),[.17,.15,.125,.115,.11,.11,.12],8,V(0,0,1)),JM,loc=LC);put(S,'tudung',lathe(cap,18,wob),JM,loc=LC)
put(S,'cincin',lathe([(.11,1.2),(.2,1.14),(.24,1.08),(.22,1.12),(.12,1.27)],12),JM[:3],loc=LC[:3])
I=S.order.index
TE,TL,BE,DK,GL=rgb(38,128,120),rgb(88,196,168),rgb(206,236,196),rgb(16,62,72),rgb(140,252,228)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.42),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);bd=W[:,I(b)]+W[:,I('Tenggorokan')];ao=np.clip(1-.6*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1);d1,d2,id_=cells(q,.13);e1,e2,_=cells(q,.045,3);nz=fbm(q,.5)
        c=mix(TE*.72,TL,np.clip(nz*1.5-.25+.25*m[:,1],0,1));sp=sm((.36-d1)/.1)*(id_>.55)*sm((m[:,1]+.1)/.4);c=mix(c,DK,sp*.6)
        # pita gelap di punggung dan garis cahaya di lambung
        ax=np.abs(q[:,0]);st=np.exp(-((ax-.3-.06*np.sin(q[:,2]*3))/.05)**2)*sm((m[:,1]-.3)/.3)*bd;c=mix(c,rgb(150,226,190),st*.55)
        bl=sm((-.05-m[:,1]+(nz-.5)*.3)/.35)*bd+sm((.9-q[:,1])/.12)*sm((-.95-q[:,2])/.2)*bd;bl=np.clip(bl,0,1);c=mix(c,BE*(.86+.2*nz)[:,None],bl)
        yl=1.12-.1*(q[:,2]+.2)*1.;u=np.clip((q[:,2]+.45)/1.1,0,1);sd=np.abs(q[:,1]-yl-.02*np.sin(q[:,2]*7))-.034*np.sin(np.pi*u)**.6;gl=sm(-sd/.02+.2)*(q[:,2]>-.45)*(q[:,2]<.65)*(ax>.55)*bd
        # mulut lebar
        my=1.0+.1*sm((-1.05-q[:,2])/-.35)-.02*np.cos(ax*5);mo=np.exp(-((q[:,1]-my)/.012)**2)*sm((-.86-q[:,2])/.06)*bd;c=mix(c,DK*.6,mo*.9);nr=sm((.03-np.linalg.norm(np.stack([ax-.16,q[:,1]-1.16,(q[:,2]+1.74)*.6],1),axis=1))/.012);c=mix(c,DK*.5,nr)
        for i in(1,3):
            f=S.rest[f'Telapak{i}'];lo=(q-f[:3,3])@f[:3,:3]
            for a in((-1,0,1) if i==3 else (-1.5,-.5,.5,1.5)):
                l=(.85 if i==3 else .5)*(1-.06*abs(a));g=sm((.115-np.linalg.norm(lo-V(np.sin(a*.42)*l,.045,-np.cos(a*.42)*l),axis=1))/.04);gl=np.maximum(gl,g*.4)
        band=(1-bd)*sm(np.sin(np.linalg.norm(q-V(.6,.9,0),axis=1)*13)*2-1.1)*.4;c=mix(c,DK,band);c=mix(c,GL*.95,np.clip(gl*.8,0,1));ek=S.eye_dark(q,1.16,.2);c=mix(c,rgb(16,40,44),ek*.95)
        o['col'][k]=mix(c,c*rgb(90,130,150),1-ao);o['glow'][k]=gl+.12*sp*0;o['h'][k]=.022*np.clip(1-d1*1.5,0,1)*(1-bl)+.006*np.clip(1-e1*1.4,0,1)-.03*mo;o['rough'][k]=.4+.18*nz-.08*bl
    j=S.pi('batang');k=P.part==j;a=s[k]*2*np.pi;fi=np.sin(a*11+noise(p[k],.2)*3)*.5+.5;o['col'][k]=mix(rgb(214,224,226),rgb(150,170,196),fi*.5+.3*(1-t[k]));o['h'][k]=fi*.012;o['glow'][k]=.18*sm((t[k]-.45)/.4);o['rough'][k]=.6
    k=P.part==j+1;a=s[k]*2*np.pi;tt=t[k];un=tt<.335;gi=np.abs(np.sin(a*20));q=p[k];c=mix(rgb(96,58,190),rgb(196,120,246),sm((.62-tt)/.3));c=mix(c,rgb(72,44,150),sm((tt-.66)/.3));d1,_,id_=cells(np.stack([np.cos(a),np.sin(a),tt*4.5],1)*.5,.23);wt=sm((.3-d1)/.06)*(id_>.4)*(tt>.42)*(tt<.88);c=mix(c,rgb(246,236,255),wt);ri=np.exp(-((tt-.36)/.02)**2);c=mix(c,rgb(224,170,255),ri*.7);cu=mix(rgb(176,240,226),rgb(96,176,186),(1-gi)*.8);o['col'][k]=np.where(un[:,None],cu,c*(.92+.14*noise(q,.08))[:,None]);o['glow'][k]=np.where(un,.85*gi+.1,.5*wt+.1*ri);o['h'][k]=np.where(un,gi*.02,.02*wt+.006*noise(q,.06));o['rough'][k]=np.where(un,.7,.32)
    k=P.part==j+2;fi=np.sin(s[k]*2*np.pi*14)*.5+.5;o['col'][k]=mix(rgb(226,226,236),rgb(176,170,206),fi);o['h'][k]=fi*.008;o['glow'][k]=.25
    return o
S.paint=paint;S.glow=(0x82fae2,1.6);S.dglow=(0xffb838,1.4);S.light=('Jamur1',(0,1.5,0),0x7ef0dc,2.2,9)

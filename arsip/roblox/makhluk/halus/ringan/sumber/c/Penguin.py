from kit import *
def make(young):
    S=Spec('PenguinAnak' if young else 'Penguin',mirror={'Paha1':'Paha2','Telapak1':'Telapak2','SiripKanan':'SiripKiri'})
    S.box=((0,-.05,-1.4),(1.2,4.3,1.6));S.step=.034;S.tris=1500 if young else 2100;S.tex=256 if young else 512;S.soft=.07;b,h='Badan','Kepala';f=1.12 if young else 1
    S.E(b,(0,1.15,.02),(.82*f,1.02,.76*f));S.E(b,(0,2.05,-.02),(.7*f,.95,.66*f),.5);S.C(b,(0,2.6,0),(0,.25,0),.5,.36,.35,b2=h);S.E(h,(0,.46,-.02),(.4*f,.4*f,.45*f),.15)
    if young:S.C(h,(0,.42,-.38),(0,.34,-.74),.12,.03,.06);S.E(b,(0,.4,.62),(.2,.14,.22),.25)
    else:S.C(h,(0,.44,-.36),(0,.37,-.72),.13,.075,.08);S.C(h,(0,.37,-.72),(0,.26,-1.08),.075,.018,.05);S.C(b,(0,.62,.5),(0,.16,1.05),.24,.05,.25)
    S.C('Paha1',(0,-.75,0),(0,-.05,0),.3,.17,.25);F=S.rest['Telapak1'];S.E('Telapak1',(0,.1,-.08),(.2,.11,.32),.1)
    for t in(-1,0,1):S.C('Telapak1',(t*.04,.11,.05),(np.sin(t*.45)*.62,.06,-np.cos(t*.45)*.62),.11,.05,.09)
    S.cut(lambda p:p[...,1]-.01,.03);EY=S.L(h,.3*f,.53,-.27);lk=nm(V(.85,.03,-.6));EY=S.eye(h,S.L(h,.1,.53,-.12),lk,.09 if young else .072,(.3,.24,.22) if young else (.62,.86,.95),lid=.7,sock=.6,tilt=0 if young else .25,a=8,b=4);S.dense+=[(S.L(h,0,.4,-.35),(.7,.6,.9),.35),(S.L('Telapak1',0,.05,-.25),.5,.5)]
    # sirip pipih menempel di pundak
    P=cr([(-.16,.12,0),(.02,-.2,.0),(.05,-.75,.05),(.05,-1.3,.14),(.03,-1.72,.26)],9);R=np.array([.1,.27,.32,.33,.31,.27,.2,.12,.02]);m=tube(P,R,8,V(1,0,0),.24);put(S,'sirip',m,['SiripKanan'],mirror=True)
    I=S.order.index
    def flow(p,n):
        W=S.bone_w(p);W/=W.sum(1,keepdims=True);hd=W[:,I(h)];q=p-S.L(h,0,.42,-1.1);fl=(1-hd)[:,None]*nm(V(0,-1,.12))+hd[:,None]*nm(nm(q)+V(0,-.35,.3));fl=nm(fl-n*(fl*n).sum(-1,keepdims=True));return fl,np.full(len(p),.9 if young else .38),W
    S.flow=flow
    NAVY,NL,WH,AM,GR=rgb(26,38,74),rgb(56,80,134),rgb(238,243,250),rgb(246,170,66),rgb(136,150,178)
    def paint(P):
        p,n,N=P.p,P.n,P.N;col=np.zeros((N,3));hh=np.zeros(N);ro=np.full(N,.7);gl=np.zeros(N);k=P.part==0
        if k.any():
            q,m=p[k],n[k];fl,L,W=flow(q,m);fu=furh(q,fl,L,1.5 if young else 1.05);hd=W[:,I(h)];ft=W[:,I('Telapak1')];lg=W[:,I('Paha1')];qh=q-S.rest[h][:3,3];ao=np.clip(1-.5*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1)
            back=mix(NAVY if not young else rgb(112,126,156),NL if not young else rgb(158,172,200),np.clip(fu*1.1-.2,0,1)*.8);y=q[:,1];a=np.arctan2(np.abs(q[:,0]),-q[:,2])
            # batas perut putih: melebar di bawah, menyempit di leher, tepinya berbulu
            lim=np.interp(y,[.2,.7,1.4,2.1,2.7,3.05],[1.15,1.3,1.32,1.12,.72,.5]);wh=sm((lim-a+(fu-.5)*.22)/.09)*(1-sm((hd-.45)*4));c=mix(back,WH*(.88+.14*fu)[:,None],wh)
            if young:
                fc=sm((.95-np.arctan2(np.abs(qh[:,0]),-qh[:,2]))/.15)*hd*sm((qh[:,1]-.12)/.15)*sm((.8-qh[:,1])/.1);c=mix(c,rgb(236,240,248),fc)
            else:
                edge=np.exp(-((a-lim-.06)/.07)**2)*sm((y-1.2)/.6)*(1-sm((hd-.5)*4));c=mix(c,rgb(18,24,48),edge*.6);c=mix(c,AM,wh*sm((y-2.02)/.8)*.95)
                ck=sm((.2-np.linalg.norm((qh-V(.33,.32,.08))*V(.6,.75,.85),axis=1)+(fu-.5)*.05)/.05);c=mix(c,rgb(250,186,84),ck)
                dd=np.full(len(q),9.)
                for i in range(3):
                    yy=2.02-i*.3;d=V(.26-.03*i,.17);r=np.stack([q[:,0],y-yy],-1);t=np.clip((r@d)/(d@d),0,1);dd=np.minimum(dd,np.linalg.norm(r-t[:,None]*d,axis=1)-.034*(1-.6*t))
                mk=sm(.5-dd/.02)*(q[:,2]<-.2);c=mix(c,rgb(150,196,226),mk*.9);gl[k]=mk;fu=fu*(1-.7*mk)
            zz=np.clip((-.3-qh[:,2])/.5,0,1);bk=sm(((.14 if young else .17)-np.hypot(qh[:,0],(qh[:,1]-.43+.1*zz)*1.1)+(fu-.5)*.03)/.035)*sm((-.3-qh[:,2])/.05)*hd;line=sm(1-np.abs(qh[:,1]-(.385+.12*(qh[:,2]+.5)))/.012);bc=mix(rgb(34,36,52),rgb(232,142,60),sm((.33-qh[:,1]-.25*(qh[:,2]+.6))/.05)*(0 if young else 1));c=mix(c,bc*(1-.5*line)[:,None],bk)
            leg=sm((ft-.4)*3);pad=noise(q,.06,1);c=mix(c,rgb(44,46,64)*(.8+.5*pad)[:,None],leg);c=mix(c,back,lg*.9);ek=S.eye_dark(q);c=mix(c,rgb(14,16,28),ek)
            col[k]=mix(c,c*rgb(130,146,196),1-ao);ro[k]=.72-.35*bk-.2*leg;hh[k]=(fu*(.034 if young else .013))*(1-bk)*(1-leg)+leg*pad*.012
        k=P.part==1
        if k.any():
            q,m=p[k],n[k];s,t=P.st[k].T;inn=(m[:,0]<-.25)&(t>.16);fu=furh(q,nm(np.tile(V(0,-1,.1),(len(q),1))),np.full(len(q),.5),1.1);row=(np.sin(t*70+np.abs(s-.5)*3)*.5+.5)*.5;c=np.where(inn[:,None],WH*.88 if not young else rgb(190,200,220),NAVY if not young else rgb(116,130,160))*(.75+.45*fu)[:,None];c=np.where(inn[:,None]&(t[:,None]>.93),NAVY,c);col[k]=c+.0;hh[k]=fu*.012+row*.008;ro[k]=.65
        return dict(col=col,rough=ro,glow=gl,h=hh)
    S.paint=paint
    if young:
        S.cards=dict(n=60,gap=.2,len=lambda p,n:np.where((p[:,1]<.4)|(np.arctan2(np.abs(p[:,0]),-p[:,2])<1.25)|(p[:,1]>3.1),0,.36),wide=.6,lift=.3,seg=1)
        S.dglow=(0xffffff,0)
    else:
        rg=np.random.default_rng(2)
        for i in range(-3,4):
            for z in(0,1):
                if z and abs(i)>2:continue
                bs=V(i*.055,.8-.012*i*i,.02+z*.1+abs(i)*.02);small(S,crystal(bs-V(0,.03,0),V(i*.11,.62-.05*abs(i)-.1*z,.42+.25*z),(.72-.06*abs(i))*(1-.2*z),.03,3,rg.random(),4),h,mirror=False,local=True)
        S.dglow=(0x9ce8ff,.9)
    S.glow=(0xa0f0ff,2.4);return S
S=make(False)

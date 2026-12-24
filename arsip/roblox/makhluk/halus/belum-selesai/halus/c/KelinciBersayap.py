from kit import *
import sayap
S=Spec('KelinciBersayap',mirror={**sayap.WM(6),'TelingaKanan':'TelingaKiri',**{f'{k}{i}':f'{k}{i+1}' for k in('Paha','Betis','Telapak') for i in(1,3)}});b,h='Badan','Kepala'
S.box=((0,-.05,-2.1),(1.25,3.1,1.95));S.step=.036;S.tris=3400;S.tex=1024;S.soft=.09
S.E(b,(0,1.12,.55),(.66,.68,.8));S.E(b,(0,1.45,-.28),(.56,.62,.68),.35);S.C(b,(0,1.6,-.5),(0,1.98,-.92),.46,.33,.3);S.E(h,(0,.34,.0),(.47,.46,.5),.16);S.E(h,(0,.2,-.42),(.25,.22,.32),.18);S.E(h,(.15,.15,-.42),(.17,.15,.2),.1)
S.C('Paha1',(0,-.05,0),(0,.78,0),.22,.13,.2);S.C('Betis1',(0,0,0),(0,.74,0),.135,.1,.08);S.E('Telapak1',(0,.1,-.12),(.15,.11,.27),.07)
S.E('Paha3',(0,.28,.02),(.25,.52,.4),.22);S.C('Paha3',(0,.3,0),(0,.85,0),.26,.16,.12);S.C('Betis3',(0,0,0),(0,.78,0),.165,.11,.1);S.E('Telapak3',(0,.1,-.28),(.155,.105,.55),.08);S.E('Ekor',(0,.06,.22),(.28,.3,.3),.08)
S.cut(lambda p:p[...,1]-.012,.02)
S.eye(h,S.L(h,.12,.4,-.12),(.9,.04,-.52),.15,(.98,.68,.26),sink=.4,lid=.6,sock=.5,tilt=-.08,a=12,b=5);S.dense+=[(S.L(h,0,.25,-.4),(.45,.45,.5),.4)]
sayap.wing(S,.85,1.75,3,6,1.25,1.6,.42,.12)
el=leaf(1.75,.52,7,4,.075,.5,.35,-.03,.42,.75);put(S,'telinga',el,['TelingaKanan'],mirror=True);ei=leaf(1.48,.34,6,2,.02,.5,.3,-.03,.35,.8);ei.v=ei.v+V(0,.1,-.05);put(S,'dalamtelinga',ei,['TelingaKanan'],mirror=True)
I=S.order.index;HC=S.rest[h][:3,3]
def flow(p,n):
    W=S.bone_w(p);W/=W.sum(1,keepdims=True);hd=W[:,I(h)];lg=sum(W[:,I(f'{k}{i}')] for k in('Betis','Telapak','Paha') for i in(1,3));q=p-(HC+V(0,.2,-.75));f=(1-hd-lg)[:,None]*V(0,-.45,1)+hd[:,None]*nm(nm(q)+V(0,-.05,.5))+lg[:,None]*V(0,-1,.25);f=nm(f-n*(f*n).sum(-1,keepdims=True)+1e-6);return f,np.interp(hd+lg,[0,1],[.55,.3]),W
S.flow=flow
WH,LI,SH,PK,BL,BK,LN=rgb(252,250,255),rgb(214,210,238),rgb(172,170,214),rgb(240,166,164),rgb(116,146,226),rgb(66,86,182),rgb(150,200,255)
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.85),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];fl,L,W=flow(q,m);fu=furh(q,fl,L,1.);hd=W[:,I(h)];qh=q-HC;ao=np.clip(1-.6*np.clip((.2-S.sdf(q+m*.2))/.2,0,1),0,1);nz=noise(q,.6,1)
        c=mix(LI*.96,WH,np.clip(fu*1.15-.05,0,1));c=mix(c,SH*(.8+.3*fu)[:,None],np.clip(sm((-.1-m[:,1])/.6)*.45+sm((nz-.62)/.2)*.25*(m[:,1]>.1),0,1));bck=sm((m[:,1]-.45)/.35)*sm((q[:,2]+.3)/.6)*(1-hd);c=mix(c,rgb(190,200,242)*(.85+.25*fu)[:,None],bck*.55)
        nr=sm((.085-np.hypot(np.abs(qh[:,0])*.8,(qh[:,1]-.27)*1.35))/.02)*sm((-.66-qh[:,2])/.03);c=mix(c,PK,nr);mo=np.exp(-((qh[:,1]-.12-.5*np.abs(np.abs(qh[:,0])-.07))/.012)**2)*(np.abs(qh[:,0])<.12)*sm((-.5-qh[:,2])/.05)+np.exp(-(qh[:,0]/.01)**2)*(qh[:,1]>.12)*(qh[:,1]<.2)*sm((-.6-qh[:,2])/.05);c=mix(c,rgb(120,80,104),np.clip(mo,0,1)*.8)
        ck=np.exp(-(np.linalg.norm(qh-V(0,.16,-.36)-np.stack([np.sign(qh[:,0])*.3,0*qh[:,0],0*qh[:,0]],1),axis=1)/.13)**2);c=mix(c,rgb(250,204,206),ck*.35);ek=S.eye_dark(q,1.2,.18);c=mix(c,rgb(52,34,58),ek)
        toe=np.zeros(len(q))
        for i,zz in((1,-.34),(3,-.8)):
            f=S.rest[f'Telapak{i}'];lo=(q-f[:3,3])@f[:3,:3];toe=np.maximum(toe,np.exp(-(np.minimum(np.abs(lo[:,0]-.045),np.abs(lo[:,0]+.045))/.012)**2)*sm((zz+.18-lo[:,2])/.08)*sm((.2-lo[:,1])/.05)*W[:,I(f'Telapak{i}')])
        c=mix(c,SH*.7,toe*.8);o['col'][k]=mix(c,c*rgb(140,136,200),1-ao);o['h'][k]=fu*.022*(1-nr)-.015*toe;o['rough'][k]=.88-.5*nr
    sayap.paint(S,P,o,BL,BK,WH*.95,LN,.9,rgb(196,212,250),.7)
    k=P.part==S.pi('telinga');fu=furh(p[k],np.tile(nm(V(.4,.9,.2)),(k.sum(),1)),np.full(k.sum(),.4),1.) if k.any() else 0
    if k.any():o['col'][k]=mix(LI*.94,WH,np.clip(fu*1.1,0,1));o['h'][k]=fu*.015
    k=P.part==S.pi('dalamtelinga');x=np.abs(s[k]*2-1);ve=np.exp(-((np.mod(t[k]*5-x*1.5,1)-.5)/.1)**2)*(1-x);o['col'][k]=mix(mix(rgb(250,206,204),PK,1-x),rgb(214,128,140),ve*.35+.25*(1-t[k]));o['rough'][k]=.6
    return o
S.paint=paint;S.glow=(0x96c4ff,2.2);S.dglow=(0xffbc5c,1.3)
S.cards=dict(n=230,gap=.17,len=lambda p,n:np.where((p[:,1]<.45)|(np.linalg.norm(p-HC-V(0,.3,-.2),axis=1)<.62),0,np.where((p[:,2]>1.05)|((p[:,2]<-.75)&(p[:,1]>1.2)&(p[:,1]<2.1)),.44,.34)),wide=.6,lift=.36,seg=1)

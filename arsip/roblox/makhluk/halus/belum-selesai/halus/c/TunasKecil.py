from kit import *
S=Spec('TunasKecil',mirror={'Atas0':'Atas5','Atas1':'Atas4','Atas2':'Atas3','Bawah1':'Bawah5','Bawah2':'Bawah4','Tudung1':'Tudung2','Tudung3':'Tudung4','Kerah1':'Kerah2',**{f'{k}{i}':f'{k}{i+1}' for k in('Paha','Betis','Telapak') for i in(1,3)}});b,h='Badan','Kepala'
S.box=((0,-.03,-.62),(.5,1.78,.62));S.step=.016;S.tris=1700;S.tex=512;S.soft=.02;S.far=.34
S.E(b,(0,.28,0),(.115,.32,.115));S.E(b,(0,.0,0),(.11,.1,.11),.06);S.C(h,(0,-.24,0),(0,-.12,0),.05,.09,.04);S.E(h,(0,-.02,-.004),(.182,.165,.175),.05);S.C(h,(0,.05,0),(0,.36,0),.145,.024,.07)
for i in(1,3):
    S.C(f'Paha{i}',(0,-.02,0),(0,.27,0),.045,.036,.03);S.C(f'Betis{i}',(0,0,0),(0,.3,0),.04,.03,.02);S.C(f'Betis{i}',(0,.3,0),(0,.51,0),.03,.022,.02);f=f'Telapak{i}'
    for t in(-1.2,0,1.2):S.C(f,(0,.025,0),(np.sin(t*.7)*.15,.014,-np.cos(t*.7)*.15),.024,.009,.02)
S.eye(h,S.L(h,.07,.0,-.05),(.42,-.03,-1),.06,(.98,.93,.45),sink=.35,lid=.55,sock=.3,tilt=.0,a=10,b=4);S.dense+=[(S.L(h,0,-.02,-.12),.2,.4)]
put(S,'bawah',leaf(.57,.2,5,4,.014,.42,.5,.07,.35,.85),[f'Bawah{i}' for i in range(6)]);put(S,'atas',leaf(.44,.25,5,4,.014,.45,.55,.08,.5,.85),[f'Atas{i}' for i in range(6)],loc=[loc((0,-.03,0))]*6)
put(S,'tudung',leaf(.56,.26,6,4,.014,.36,.5,.1,.5,.9),[f'Tudung{i}' for i in(1,2,3,4,5)],loc=[loc(k=k) for k in(.93,.93,1.03,1.03,.97)]);put(S,'kerah',leaf(.2,.18,4,4,.012,.45,.5,.04,.5,.8),['Kerah1'],mirror=True)
TG=[f'Tangkai{i}' for i in(1,2,3,4)];top=S.rest['Pucuk'][:3,3];J=np.concatenate([[S.rest[t][:3,3]] for t in TG]+[[top]]);PA=cr(J,10);put(S,'tangkai',tube(PA,np.linspace(.03,.015,10),6,V(1,0,0)),None,w=lambda p:chain_w(S,p,TG,top,.5))
put(S,'kuncup',lathe([(.004,-.2),(.03,-.165),(.056,-.115),(.06,-.07),(.045,-.015),(.022,.03),(.008,.045)],8),['Pucuk'])
sp=[]
for i in range(3):
    a=i*2*np.pi/3+np.pi;out=V(np.sin(a),0,-np.cos(a));y=nm(out-V(0,.5,0));z=nm(V(0,1,0)-y*y[1]);sp.append(loc((0,.045,0),np.stack([np.cross(y,z),y,z],1)))
put(S,'mahkota',leaf(.19,.085,4,2,.01,.4,.5,-.15,.3,.9),['Pucuk']*3,loc=sp)
I=S.order.index
def paint(P):
    p,n,N=P.p,P.n,P.N;o=dict(col=np.zeros((N,3)),rough=np.full(N,.6),glow=np.zeros(N),h=np.zeros(N));k=P.part==0;s,t=P.st.T
    if k.any():
        q,m=p[k],n[k];W=S.bone_w(q);W/=W.sum(1,keepdims=True);hd,bd=W[:,I(h)],W[:,I(b)];wd=1-hd-bd*sm((q[:,1]-.52)/.1);nz=fbm(q,.09);ao=np.clip(1-.6*np.clip((.05-S.sdf(q+m*.05))/.05,0,1),0,1);qh=q-S.rest[h][:3,3];a=np.arctan2(q[:,0],-q[:,2])
        ru=np.abs(np.sin(a*4))**.6;c=mix(rgb(150,192,104),rgb(212,232,160),np.clip(nz*.7+.35*sm((.12-qh[:,1])/.2)+.12*ru,0,1));c=mix(c,rgb(126,186,84),sm((qh[:,1]-.12)/.2)*.8);ck=np.exp(-(np.linalg.norm(np.stack([np.abs(qh[:,0])-.115,qh[:,1]+.065,(qh[:,2]+.13)*.6],1),axis=1)/.03)**2);c=mix(c,rgb(246,176,120),ck*.55)
        mo=np.exp(-((qh[:,1]+.078-6*qh[:,0]**2)/.006)**2)*(np.abs(qh[:,0])<.03)*(qh[:,2]<0);c=mix(c,rgb(56,74,36),mo*.9);ek=S.eye_dark(q,1.16,.16);c=mix(c,rgb(36,62,34),ek)
        ax=(q*V(1,.25,1));ba=noise(q*V(1,.3,1),.016)*.6+noise(q,.05,1)*.4;w=mix(rgb(84,56,42),rgb(164,120,88),np.clip(ba*1.6-.3,0,1));c=mix(c,mix(rgb(60,112,58),rgb(96,150,72),nz),sm((bd-.4)*4)*(1-sm((wd-.4)*4)));c=mix(c,w,sm((wd-.4)*4));o['col'][k]=mix(c,c*rgb(110,120,110),1-ao);zw=sm((wd-.4)*4);o['h'][k]=(nz*.004+ru*.004*hd)*(1-zw)+ba*.009*zw-.004*mo;o['rough'][k]=.6+.25*wd
    j=S.pi('bawah')
    for i,(cA,cB,g) in enumerate(((rgb(26,92,58),rgb(74,152,82),0),(rgb(72,152,58),rgb(158,220,104),0),(rgb(56,136,56),rgb(150,214,98),0),(rgb(84,164,64),rgb(170,226,112),0))):
        k=P.part==j+i;x=np.abs(s[k]*2-1);b_=t[k];ve=np.maximum(np.exp(-(x/.06)**2),np.exp(-((np.mod(b_*6-x*1.6,1)-.5)/.09)**2)*.6*(1-x*.6)*(b_>.06));nz=noise(p[k],.05,1);c=mix(cA,cB,np.clip(b_*.8+(nz-.5)*.4+.1,0,1));c=mix(c,cB*1.15,ve*.55);c=mix(c,rgb(214,240,150),sm((x-.86)/.12)*.35);o['col'][k]=c*(.92+.1*nz)[:,None];o['h'][k]=-ve*.006+(1-x*x)*.004;o['rough'][k]=.5;o['glow'][k]=.06*ve
    j=S.pi('tangkai');k=P.part==j;o['col'][k]=mix(rgb(108,176,76),rgb(176,224,118),t[k]);o['glow'][k]=.05*t[k]
    k=P.part==j+1;r_=np.abs(np.sin(s[k]*np.pi*4));o['col'][k]=mix(rgb(236,206,84),rgb(255,244,160),r_*.6);o['glow'][k]=1-.35*(1-r_);o['h'][k]=r_*.004;o['rough'][k]=.35
    k=P.part==j+2;o['col'][k]=mix(rgb(90,168,72),rgb(170,222,110),t[k]);o['glow'][k]=.1
    return o
S.paint=paint;S.glow=(0xe2ff70,2.0);S.dglow=(0xf2ff9a,1.6);S.light=('Pucuk',(0,-.08,0),0xe6ff96,2.6,6)

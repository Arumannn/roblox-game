# sayap berbulu dua ruas: lengan (bulu dalam), tangan, dan enam bulu ujung. Ruang tulang: X ke luar, Z ke ujung bulu, Y atas.
from kit import *
def wing(S,arm,hand,nin,nout,Li,Lo,w,r=.13,cov=.5):
    KN='Kanan'
    def sec(L,n,x0,x1,z0,y,amp,cam,grow=.18):
        def f(s,t):
            u=np.mod(s*n,1);u=np.where(s>=1,1,u);q=1-amp+amp*np.sqrt(np.clip(1-(2*u-1)**2,0,1));x=x0+(x1-x0)*s;return np.stack([x,y+cam*np.sin(np.pi*t*.8)*.1-.02*t,z0+t*(L*(1-grow+grow*s)*q-z0)],-1)
        return f
    put(S,'dalam',sheet(sec(Li,nin,-.06,arm*1.04,-.02,0,.13,.5),3,nin*4,.035),[KN+'Lengan'],mirror=True)
    put(S,'tutup',sheet(sec(Li*cov,nin+1,-.08,arm*1.05,-.08,r*.45,.22,.3),2,(nin+1)*3,.04),[KN+'Lengan'],mirror=True)
    put(S,'tulang1',tube([(-.2,0,.02),(-.14,0,.01),(.02,.01,-.01),(arm*.5,.02,-.03),(arm,0,0),(arm+.07,0,.01),(arm+.12,0,.02)],[.015,r*.8,r*1.15,r,r*.95,r*.7,.012],7,V(0,1,0),.8),[KN+'Lengan'],mirror=True)
    put(S,'tulang2',tube([(-.05,0,.02),(.03,0,0),(hand*.5,0,-.02),(hand*.98,-.03,.05)],[.04,r*.85,r*.6,.02],7,V(0,1,0),1.),[KN+'Tangan'],mirror=True)
    def fe(s,t):
        x=(s-.5)*2;q=np.clip(t*4+.5,0,1)*np.clip((1-t)/.3,0,1)**.55;b=w*.58*q;return np.stack([x*b+.05*t*t,-.18*b*x*x-.05*t*t*Lo*.4,t*Lo],-1)
    ln=[.84+.16*np.sin((i-.5)/nout*np.pi) for i in range(1,nout+1)]
    def ct(s,t):
        x=(s-.5)*2;q=np.clip(t*4+.7,0,1)*np.clip((1-t)/.4,0,1)**.55;b=w*.66*q;return np.stack([x*b,.045-.18*b*x*x-.045*t,-.05+t*Lo*.42],-1)
    put(S,'tangan',sheet(ct,3,2,.022),[f'{KN}Bulu{i}' for i in range(1,nout+1)],mirror=True)
    put(S,'bulu',sheet(fe,6,2,.022),[f'{KN}Bulu{i}' for i in range(1,nout+1)],mirror=True,loc=[loc(k=x) for x in ln]);S.nin=nin
WM=lambda a:{f'Kanan{x}':f'Kiri{x}' for x in['Lengan','Tangan']+[f'Bulu{i}' for i in range(1,a+1)]}
def paint(S,P,out,top,tip,cover,line=None,glow=0.,pale=None,rough=.62):
    """isi out untuk semua bagian sayap; top/tip/cover warna, line warna garis tulang bulu, pale warna ujung"""
    n0=S.pi('dalam');s,t=P.st.T;F=lambda x:.5+.5*np.sin(x)
    for j,nm_ in enumerate(['dalam','tutup','tulang1','tulang2','tangan','bulu']):
        k=P.part==n0+j
        if not k.any():continue
        a,b=s[k],t[k];q=P.p[k];under=P.n[k][:,1]*0
        if j in(0,1):n=(S.nin,S.nin+1)[j];x=np.abs(np.mod(a*n,1)*2-1);id_=np.floor(a*n)
        elif j>=4:x=np.abs(a*2-1);id_=a*0
        else:
            c=cover*(.85+.3*noise(q,.07))[:,None];out['col'][k]=c;out['h'][k]=.004*noise(q,.05,1);out['rough'][k]=rough;continue
        shaft=np.exp(-(x/.07)**2);barb=F((b*(30,16,0,0,18,46)[j]-x*3.4)*2*np.pi/1.3)*(1-shaft);edge=sm((x-.72)/.28);nz=noise(q,.12,2)
        base=[top,cover,0,0,cover,top][j];c=mix(base*.8,base*1.12,np.clip(b*.7+nz*.5,0,1));c=mix(c,tip,sm((b-.62)/.3)*(.8 if j in(0,5) else .35));c=c*(1-.32*edge)[:,None]*(.93+.12*barb)[:,None]
        if pale is not None and j in(1,4):c=mix(c,pale,sm((b-.72)/.2)*(1-edge)*.7)
        ln=shaft*sm((b-.25)/.12)*sm((.86-b)/.12) if j in(0,5) else shaft*0
        if line is not None:c=mix(c,line,ln*.75);out['glow'][k]=ln*glow
        out['col'][k]=c;out['h'][k]=.016*(1-x**2)+.006*barb+.012*shaft;out['rough'][k]=rough-.1*shaft

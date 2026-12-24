# Bentuk beruang sebagai medan jarak (koordinat Roblox: Y atas, depan = -Z). Simetris: x dipakai |x|.
import numpy as np
V=lambda *a:np.array(a,float)
def ell(p,c,r,R=None):
    q=p-c
    if R is not None:q=q@R
    r=V(*r);k0=np.linalg.norm(q/r,axis=-1);k1=np.linalg.norm(q/(r*r),axis=-1)
    return k0*(k0-1)/np.maximum(k1,1e-9)
def cone(p,a,b,ra,rb,s=None):  # kapsul berjari-jari berubah halus
    a,b=V(*a),V(*b)
    if s is not None:p,a,b=p/s,a/s,b/s
    ab=b-a;t=np.clip(((p-a)@ab)/(ab@ab),0,1);t2=t*t*(3-2*t)*.5+t*.5
    d=np.linalg.norm(p-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t2)
    return d*(min(s) if s is not None else 1)
def su(a,b,k):h=np.maximum(k-np.abs(a-b),0)/k;return np.minimum(a,b)-h*h*h*k/6
def ss(a,b,k):return -su(-a,b,k)
def rot(ax,deg):
    a=np.radians(deg);c,s=np.cos(a),np.sin(a)
    return {'x':np.array([[1,0,0],[0,c,-s],[0,s,c]]),'y':np.array([[c,0,s],[0,1,0],[-s,0,c]]),'z':np.array([[c,-s,0],[s,c,0],[0,0,1]])}[ax]
H=V(0,3.65,-2.85)            # sendi kepala, sama dengan kode gerak
E0=H+V(.318,.175,-1.2);EDIR=V(.62,.1,-1.);EDIR/=np.linalg.norm(EDIR);EYER=.086
LID=None;SOCK=None
MZ=.24  # panjang tambahan moncong
FRONT=dict(hip=V(1,2.45,-1.45),foot=V(1.08,.3,-1.6));HIND=dict(hip=V(1,2.4,1.6),foot=V(1.06,.3,1.6))
def torso(p):
    d=ell(p,V(0,2.98,1.75),(1.24,1.22,1.35))                       # pinggul
    d=su(d,ell(p,V(0,2.98,.2),(1.24,1.27,1.75)),.8)                 # perut
    d=su(d,ell(p,V(0,3.08,-1.35),(1.26,1.32,1.25)),.8)            # dada
    d=su(d,ell(p,V(0,3.85,-1.35),(.72,.72,1.0)),.7)               # punuk
    d=su(d,ell(p,V(.62,3.2,-1.5),(.72,.95,.8)),.5)                # bahu
    d=su(d,cone(p,(0,3.35,-1.9),(0,3.6,-3.0),1.08,.78),.7)        # leher
    d=su(d,ell(p,V(0,3.0,3.0),(.22,.3,.17)),.25)                 # ekor
    return d
def front(p):
    d=cone(p,(.92,2.95,-1.5),(1.03,1.5,-1.12),.72,.5)
    return su(d,cone(p,(1.03,1.5,-1.12),(1.07,.42,-1.55),.5,.4),.3)
def hind(p):
    d=cone(p,(.82,2.7,1.75),(1.18,1.42,1.12),.98,.6)
    d=su(d,cone(p,(1.18,1.42,1.12),(1.06,.5,1.78),.56,.37),.35)
    return su(d,cone(p,(1.06,.5,1.8),(1.06,.32,1.5),.36,.36),.2)
TOES=[(-.36,-.02),(-.19,-.13),(0,-.17),(.19,-.13),(.36,-.02)]
def paw(p,c,l):
    d=ell(p,V(c[0],.3,c[1]),(.5,.3,l))
    for x,z in TOES:d=su(d,ell(p,V(c[0]+x,.2,c[1]-l*.72+z),(.145,.19,.25)),.09)
    return np.maximum(d,.015-p[...,1])
PAWF=(1.08,-1.78,.62);PAWH=(1.06,1.42,.64)
def head(p):
    q=p-H
    d=ell(q,V(0,.1,-.5),(.8,.68,.9))
    d=su(d,ell(q,V(.44,-.14,-.5),(.44,.5,.5)),.35)
    d=su(d,cone(q,(0,-.06,-.98),(0,-.15,-1.62-MZ),.47,.29,V(1.05,1,1)),.36)
    d=su(d,ell(q,V(.125,-.27,-1.6-MZ),(.18,.17,.3)),.12)
    d=su(d,cone(q,(0,-.4,-.7),(0,-.46,-1.5-MZ),.33,.165,V(1.2,1,1)),.16)
    d=su(d,ell(q,V(.35,.345,-1.07),(.23,.105,.2),rot('z',14)),.16)
    if SOCK is not None:d=ss(d,np.linalg.norm(p-SOCK,axis=-1)-.21,.12)                 # rongga mata dangkal
    if LID is not None:
        for a,b,ra,rb in LID:d=su(d,cone(p,a,b,ra,rb),.035)
    R=rot('y',-28)@rot('z',-22)
    e=ell(q,V(.6,.8,-.22),(.27,.29,.13),R);e=ss(e,ell(q,V(.61,.82,-.37),(.17,.19,.14),R),.07)
    d=su(d,e,.17)
    m=np.minimum(cone(q,(0,-.34,-1.95-MZ),(.2,-.375,-1.6-MZ),.018,.018),cone(q,(.2,-.375,-1.6-MZ),(.36,-.43,-1.15),.018,.01))
    d=ss(d,m+.012,.05)
    n=ell(q,V(0,-.04,-1.86-MZ),(.185,.13,.13));n=ss(n,ell(q,V(.085,-.045,-1.99-MZ),(.042,.036,.06)),.04)
    d=su(d,n,.035)
    return ss(d,cone(q,(0,-.17,-2.0-MZ),(0,-.33,-1.95-MZ),.012,.012),.03)
def parts(p):
    return dict(torso=torso(p),head=head(p),front=front(p),hind=hind(p),pawf=paw(p,PAWF[:2],PAWF[2]),pawh=paw(p,PAWH[:2],PAWH[2]))
def bear(p):
    p=p.copy();p[...,0]=np.abs(p[...,0]);s=parts(p)
    d=su(s['torso'],s['head'],.35);d=su(d,s['front'],.42);d=su(d,s['hind'],.45);d=su(d,s['pawf'],.18);d=su(d,s['pawh'],.18)
    return np.maximum(d,.012-p[...,1])
def grad(p,e=.012,f=None):
    f=f or bear;g=np.stack([f(p+V(*(e*np.eye(3)[i])))-f(p-V(*(e*np.eye(3)[i]))) for i in range(3)],-1)
    return g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9)

# mata: bola setengah tertanam di permukaan, dengan kelopak di atas dan bawahnya
_t=np.linspace(.45,-.45,3601);_c=E0+_t[:,None]*EDIR;SOCK=_c[np.argmax(head(_c)<0)]+EDIR*.175;SURF=_c[np.argmax(head(_c)<0)]
EYE=SURF-EDIR*.04
_s=np.cross(V(0,1,0),EDIR);_s/=np.linalg.norm(_s);_u=np.cross(EDIR,_s)
def _p(a,h,f):return tuple(EYE+EYER*(1.0*_s*a+_u*h+EDIR*f))
# _s menunjuk ke arah hidung: sudut dalam lebih rendah, tatapan lebih tegas
_i=1 if _s[2]<0 else -1
LID=[(_p(1.15*_i,.12,.5),_p(.35*_i,.62,.82),.014,.03),(_p(.35*_i,.62,.82),_p(-.5*_i,.72,.72),.03,.028),(_p(-.5*_i,.72,.72),_p(-1.15*_i,.2,.42),.028,.013),
     (_p(1.1*_i,-.1,.5),_p(0,-.82,.62),.01,.017),(_p(0,-.82,.62),_p(-1.1*_i,-.05,.42),.017,.01)]

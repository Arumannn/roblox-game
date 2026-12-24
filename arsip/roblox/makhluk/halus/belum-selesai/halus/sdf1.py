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
EYE=H+V(.335,.17,-1.22);EYER=.088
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
    d=ell(q,V(0,.13,-.5),(.8,.72,.86))
    d=su(d,ell(q,V(.44,-.14,-.5),(.44,.5,.5)),.35)
    d=su(d,cone(q,(0,-.08,-.98),(0,-.15,-1.62),.47,.3,V(1.05,.95,1)),.38)
    d=su(d,ell(q,V(.13,-.27,-1.62),(.19,.17,.25)),.12)
    d=su(d,cone(q,(0,-.4,-.7),(0,-.44,-1.52),.32,.17,V(1.2,1,1)),.16)
    d=su(d,ell(q,V(.33,.33,-1.03),(.2,.12,.22)),.22)
    d=ss(d,ell(q,EYE-H+V(.02,0,-.06),(.12,.09,.12)),.1)
    d=su(d,ell(q,EYE-H,(.115,.115,.115)),.05)                     # kelopak
    d=ss(d,ell(q,EYE-H+V(.05,-.012,-.085),(.08,.052,.075)),.025)  # bukaan mata
    R=rot('y',-28)@rot('z',-22)
    e=ell(q,V(.6,.8,-.22),(.27,.29,.13),R);e=ss(e,ell(q,V(.61,.82,-.37),(.17,.19,.14),R),.07)
    d=su(d,e,.17)
    m=np.minimum(cone(q,(0,-.35,-1.95),(.2,-.375,-1.6),.018,.018),cone(q,(.2,-.375,-1.6),(.36,-.32,-1.12),.018,.01))
    d=ss(d,m+.012,.05)
    n=ell(q,V(0,-.04,-1.87),(.19,.135,.13));n=ss(n,ell(q,V(.085,-.045,-2.0),(.042,.036,.06)),.04)
    d=su(d,n,.035)
    return ss(d,cone(q,(0,-.17,-2.0),(0,-.33,-1.95),.012,.012),.03)
def parts(p):
    return dict(torso=torso(p),head=head(p),front=front(p),hind=hind(p),pawf=paw(p,PAWF[:2],PAWF[2]),pawh=paw(p,PAWH[:2],PAWH[2]))
def bear(p):
    p=p.copy();p[...,0]=np.abs(p[...,0]);s=parts(p)
    d=su(s['torso'],s['head'],.35);d=su(d,s['front'],.42);d=su(d,s['hind'],.45);d=su(d,s['pawf'],.18);d=su(d,s['pawh'],.18)
    return np.maximum(d,.012-p[...,1])
def grad(p,e=.012,f=None):
    f=f or bear;g=np.stack([f(p+V(*(e*np.eye(3)[i])))-f(p-V(*(e*np.eye(3)[i]))) for i in range(3)],-1)
    return g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9)

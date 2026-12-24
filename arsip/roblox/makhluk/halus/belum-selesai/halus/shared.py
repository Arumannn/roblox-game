# gambar bersama: helai (jambul bulu + helai sayap) dan benda kecil
import numpy as np
from kit import *
from PIL import Image
rng=np.random.default_rng(5);A=512;H=A//2
def tuft(ti):
    al=np.zeros((H,A//4));hh=al.copy();yy,xx=np.mgrid[0:H,0:A//4];yy=yy/H;xx=xx/(A//4)
    for _ in range(85):
        x0=np.clip(rng.normal(.5,.18),.06,.94);x1=np.clip(.5+(x0-.5)*rng.uniform(.5,1.1)+rng.normal(0,.06),.05,.95);b0=max(0,rng.uniform(-.1,.2)+.9*abs(x0-.5)**1.3);top=np.clip(rng.normal(.76,.17)-1.2*abs(x0-.5)**1.5,b0+.3,.98);bend=rng.normal(0,.05);t=(yy[:,0]-b0)/(top-b0)
        c=x0+(x1-x0)*t+bend*np.sin(np.clip(t,0,1)*np.pi);w=.034*np.clip(1-t,0,1)**.7*np.clip(t*6+.25,0,1)*(1+.4*rng.random());d=1-np.abs(xx-c[:,None])/np.maximum(w[:,None],1e-6);cov=np.clip(d*np.maximum(w[:,None]*A/4,1e-6),0,1)*((t<1)&(t>0))[:,None];z=.35+.65*rng.random();hh=np.where(cov>.35,z*(.55+.45*np.clip(d,0,1)),hh);al=np.maximum(al,cov)
    return al,hh,np.clip(.9+.07*yy+.2*(hh-.62),0,1)
def feather(ti):
    yy,xx=np.mgrid[0:H,0:A//4];t=yy/H;x=(xx/(A//4)-.5)*2;w=.86*np.clip(t*5+.35,0,1)*np.clip((.97-t)/.34,0,1)**.55*(1-.1*ti);al=np.clip((w-np.abs(x))*20,0,1);barb=np.sin((t*46-np.abs(x)*15+ti)*2*np.pi/2)*.5+.5;notch=noise(np.stack([x*0+t*9-np.abs(x)*3,np.sign(x)*3+ti*7,t*0],-1),1.)>.8;al=al*np.where(notch&(np.abs(x)>w*.55),0,1);sh=np.exp(-(x/.07)**2);return al,.35+.25*barb+.4*sh,np.clip(.82+.1*barb-.25*sh+.12*t,0,1)
al,hh,c=[np.zeros((A,A)) for _ in range(3)]
for i in range(4):
    for r,f in((1,tuft),(0,feather)):
        a,h,q=f(i);y=slice(r*H,(r+1)*H);x=slice(i*A//4,(i+1)*A//4);al[y,x],hh[y,x],c[y,x]=a,h,q
idx=distance_transform_edt(al<.4,return_distances=False,return_indices=True);c=c[idx[0],idx[1]];gx=np.gradient(gaussian_filter(hh,.6),axis=1)*3;gy=np.gradient(gaussian_filter(hh,.6),axis=0)*1.2;n=nm(np.stack([-gx,-gy,np.ones_like(gx)],-1))
sv=lambda k,a:Image.fromarray(np.clip(a*255+.5,0,255).astype('u1')[::-1]).save(HERE+f'out/m/{k}.png')
import os;os.makedirs(HERE+'out/m',exist_ok=True);sv('helai_color',np.concatenate([np.stack([c]*3,-1),al[...,None]],-1));sv('helai_normal',n*.5+.5)
# lajur: 0 mata, 1 cakar, 2 kristal tua, 3 kristal terang, 4 gading, 5 polos menyala, 6 polos, 7 logam/tulang
Z=128;P=np.zeros((Z,Z,3));G=np.zeros((Z,Z));y=np.arange(Z)/(Z-1);b=lambda i:slice(i*16,(i+1)*16)
def band(i,f,g=None):
    for k in range(Z):P[k,b(i)]=f(y[k]);G[k,b(i)]=g(y[k]) if g else 0
g2=lambda a,c:(lambda t:rgb(*a)+(rgb(*c)-rgb(*a))*t)
band(0,lambda a:rgb(10,12,18) if a<.15 else rgb(255,255,255)*(.95-.6*(a-.15)/.21) if a<.36 else rgb(24,26,34),lambda a:0 if a<.15 else 1 if a<.36 else 0)
band(1,g2((40,44,56),(92,98,112)));band(2,g2((58,132,196),(150,212,242)),lambda t:.4*t);band(3,g2((80,156,212),(190,232,250)),lambda t:.15+.85*t);band(4,g2((206,190,160),(246,240,226)));band(5,g2((235,235,235),(255,255,255)),lambda t:1);band(6,g2((225,225,225),(255,255,255)));band(7,g2((150,150,150),(240,240,240)))
sv('kecil_color',P);sv('kecil_glow',np.stack([G]*3,-1));print('gambar bersama jadi')

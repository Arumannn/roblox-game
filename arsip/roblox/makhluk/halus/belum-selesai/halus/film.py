import json,numpy as np
from scipy.ndimage import gaussian_filter1d as G
d=json.load(open('/home/user/work/out/rekam-5.json'));AL=d['frames']
nz=lambda a:a/np.linalg.norm(a,axis=-1,keepdims=True)
# potongan: frame awal, akhir, kamera awal, kamera akhir, tinggi bidik, fov, arah kamera tetap?
sh=[(170,345,(-7.6,3.3,-13.8),(-11.5,3.0,-9.3),2.95,32,0),(345,482,(-6.2,4.1,-11.8),(-3.6,3.9,-11.4),3.65,30,1),(548,775,(8.2,2.6,-14),(11.6,3.1,-8.2),3.0,33,0)]
FR,cams,moon,PP=[],[],[],[]
al=np.concatenate([[f['Badan'][0],0,f['Badan'][2]] for f in AL[170:775]]).reshape(-1,3);P0=(al.min(0)+al.max(0))/2
for a,b,o1,o2,ty,fov,fix in sh:
    F=[json.loads(json.dumps(f)) for f in AL[a:b]];n=len(F)
    for fr in F:
        for k in fr:fr[k][0]-=P0[0];fr[k][2]-=P0[2]
    P=np.array([f['Badan'][:3] for f in F]);R=np.array([f['Badan'][3:] for f in F]).reshape(-1,3,3);f=-R[:,:,2];f[:,1]=0
    pos=G(P,14,axis=0,mode='nearest');h=G(f,38,axis=0,mode='nearest')
    if fix:h=np.repeat(h[n//2:n//2+1],n,0)
    h=nz(h);cc=[]
    for k in range(n):
        u=k/n;u=u*u*(3-2*u);o=np.array(o1)*(1-u)+np.array(o2)*u;fw=h[k];rt=np.array([-fw[2],0,fw[0]]);c=pos[k]+rt*o[0]-fw*o[2];c[1]=o[1];cc.append([*c,pos[k][0],ty,pos[k][2],fov])
    # cahaya utama dari sisi kamera, agak ke depan makhluk
    q=n//2;v=np.array(cc[q][:3])-pos[q];v[1]=0;v=nz(v);w=np.array([-v[2],0,v[0]]);fd=h[q];w=w if w@fd>0 else -w;m=nz(v*.62+w*(.5 if not fix else -.75)+np.array([0,.8,0])).tolist()
    FR+=F;cams+=cc;moon+=[m]*n;PP+=P[::8].tolist()
n=len(FR);t=np.arange(n)/30;s=lambda x:np.clip(x,0,1)**2*(3-2*np.clip(x,0,1))
json.dump(dict(frames=FR,cams=cams,moon=moon,lamp=s((t-6.9)/2.0).tolist(),night=s((t-6.3)/2.6).tolist(),path=[[x,z] for x,_,z in PP]),open('out/film.json','w'));print(n,'frame',round(n/30,1),'detik')

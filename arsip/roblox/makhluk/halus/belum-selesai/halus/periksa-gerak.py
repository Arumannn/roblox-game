# sendi, tanah, dan bulu di semua frame klip
import json,base64,numpy as np
d=json.load(open('out/bear.json'));P=json.load(open('/home/user/work/out/rest.json'))['rest'];F=json.load(open('out/film.json'))['frames'];A=lambda s,t:np.frombuffer(base64.b64decode(s),t)
def M(c):m=np.eye(4);m[:3,3]=c[:3];m[:3,:3]=np.reshape(c[3:],(3,3));return m
Bi=np.stack([np.linalg.inv(M(P[b])) for b in d['bones']]);D={}
for k in('body','fur','detail'):
    o=d[k];D[k]=[A(o['p'],'f4').reshape(-1,3).astype(float),A(o['n'],'f4').reshape(-1,3).astype(float),A(o['i'],'u4').reshape(-1,3),A(o['si'],'u2').reshape(-1,4),A(o['sw'],'f4').reshape(-1,4)]
res={k:[] for k in D};prev=None;jump=[]
for t in range(0,len(F),3):
    B=np.stack([M(F[t][b]) for b in d['bones']])@Bi
    for k,(p,n,f,si,w) in D.items():
        S=np.einsum('ij,ijkl->ikl',w,B[si]);x=np.einsum('ikl,il->ik',S[:,:3],np.c_[p,np.ones(len(p))]);nn=np.einsum('ikl,il->ik',S[:,:3,:3],n)
        c=np.cross(x[f[:,1]]-x[f[:,0]],x[f[:,2]]-x[f[:,0]]);a0=np.linalg.norm(np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]]),axis=1);r=np.linalg.norm(c,axis=1)/np.maximum(a0,1e-9);g=a0>2e-4
        res[k].append([((c*nn[f].mean(1)).sum(1)<0)[g].sum() if k=='body' else 0,np.percentile(r[g],.1),np.percentile(r[g],99.9),x[:,1].min()])
for k,v in res.items():v=np.array(v);print(k,'terbalik maks',v[:,0].max(),'luas 0.1%..99.9%',v[:,1].min().round(2),v[:,2].max().round(2),'titik terendah',v[:,3].min().round(3))
p,n,f,si,w=D['body'];tot=np.zeros(len(f))
for t in range(0,len(F),3):
    B=np.stack([M(F[t][b]) for b in d['bones']])@Bi;S=np.einsum('ij,ijkl->ikl',w,B[si]);x=np.einsum('ikl,il->ik',S[:,:3],np.c_[p,np.ones(len(p))]);nn=np.einsum('ikl,il->ik',S[:,:3,:3],n);c=np.cross(x[f[:,1]]-x[f[:,0]],x[f[:,2]]-x[f[:,0]]);tot+=(c*nn[f].mean(1)).sum(1)<0
b=np.where(tot>0)[0];ce=p[f[b]].mean(1);print(len(b),'segitiga pernah terbalik; tempat (rata, min, maks):',ce.mean(0).round(2),ce.min(0).round(2),ce.max(0).round(2));print(np.histogram(ce[:,2],8),np.histogram(ce[:,1],6))

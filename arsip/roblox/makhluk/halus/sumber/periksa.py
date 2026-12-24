import json,base64,numpy as np
d=json.load(open('out/bear.json'));P=json.load(open('/home/user/work/out/rest.json'));A=lambda s,t:np.frombuffer(base64.b64decode(s),t)
def M(c):m=np.eye(4);m[:3,3]=c[:3];m[:3,:3]=np.reshape(c[3:],(3,3));return m
for k in('body','fur','detail'):
    o=d[k];p=A(o['p'],'f4').reshape(-1,3);n=A(o['n'],'f4').reshape(-1,3);f=A(o['i'],'u4').reshape(-1,3);si=A(o['si'],'u2').reshape(-1,4);w=A(o['sw'],'f4').reshape(-1,4);u=A(o['u'],'f4')
    print(k,'segitiga',len(f),'titik',len(p),'uv',u.min().round(3),u.max().round(3),'bobot',w.sum(1).min().round(4),'nan',np.isnan(p).any()|np.isnan(n).any())
    if k!='body':continue
    a0=np.linalg.norm(np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]]),axis=1)
    for q in('jalan','jalan2','toleh'):
        B=np.stack([M(P[q][b])@np.linalg.inv(M(P['rest'][b])) for b in d['bones']]);S=np.einsum('ij,ijkl->ikl',w,B[si]);x=np.einsum('ikl,il->ik',S[:,:3],np.c_[p,np.ones(len(p))]);nn=np.einsum('ikl,il->ik',S[:,:3,:3],n)
        c=np.cross(x[f[:,1]]-x[f[:,0]],x[f[:,2]]-x[f[:,0]]);r=np.linalg.norm(c,axis=1)/np.maximum(a0,1e-9);big=a0>1e-4;flip=((c*nn[f].mean(1)).sum(1)<0)&big
        print(' pose',q,'terbalik',flip.sum(),'luas min/maks',r[big].min().round(2),r[big].max().round(2),'di bawah tanah',x[:,1].min().round(3))

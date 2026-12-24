import json,numpy as np,sys
d=json.load(open('/home/user/halus/out/film-%s.json'%sys.argv[1]))
L=[x[0] for x in d['labels']]+[len(d['frames'])]
for i,c in enumerate(d['creatures']):
    F=[f[i] for f in d['frames']]
    ks=[k for k in F[0] if k.startswith('Telapak')]
    if not ks:continue
    bad=tot=0;mx=0
    for a,b in zip(L,L[1:]):
        for k in ks:
            q=np.array([f[k][:3] for f in F[a:b]]);v=np.linalg.norm(np.diff(q[:,[0,2]],axis=0),axis=1);m=q[:,1].min()+.004*c['scale'];st=(q[1:,1]<m)&(q[:-1,1]<m);bad+=(st&(v>.02*c['scale'])).sum();tot+=st.sum();mx=max(mx,v.max()/c['scale'])
    print(c['name'],'geser',round(100*bad/max(tot,1),1),'% dari',tot,'ayun maks',round(mx,2))

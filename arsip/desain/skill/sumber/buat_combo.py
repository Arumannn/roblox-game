# Memeriksa data_combo.py lalu menulis ../combo-elemen.json
import json, os, sys
from itertools import combinations, permutations, product
from math import comb
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data_combo import *
EL=[e[0] for e in ELEMEN]; BIT={e[0]:e[2] for e in ELEMEN}; NAMA={e[0]:e[1] for e in ELEMEN}
key=lambda s:sum(BIT[x] for x in s)
urut=lambda s:sorted(s.split() if isinstance(s,str) else s,key=EL.index)
D={d[2]:d for d in DASAR}
gerak=lambda b:BENTUK[b][1]
def bentuk_hasil(daftar):               # daftar bentuk sesuai urutan tekan
    return next((b for b in daftar if gerak(b)), daftar[0])
# --- cakupan
for n,L in ((2,DUA),(3,TIGA)):
    k=[key(urut(r[0])) for r in L]
    assert sorted(k)==sorted(key(c) for c in combinations(EL,n)),n
for n,L in ((4,EMPAT),(5,LIMA)):
    k=[key(urut(r[0])) for r in L]; assert len(set(k))==len(k) and all(len(r[0].split())==n for r in L)
assert len(DASAR)==28 and len({(d[0],d[1]) for d in DASAR})==28
# --- contoh Arman
b=lambda *n:bentuk_hasil([D[x][3] for x in n])
assert b("Tembok Api","Slash Angin")=="slash"==b("Slash Angin","Tembok Api")
for es in [d[2] for d in DASAR if d[0]=="es"]: assert b("Tornado",es)=="tornado"
assert next(r for r in TIGA if key(urut(r[0]))==key(["angin","tanah","api"]))[1]=="Meteor"
met={}
for a in DASAR:
    for c in DASAR:
        if a[0]=="angin" and c[0]=="api": met.setdefault(bentuk_hasil([a[3],"bola",c[3]]),[]).append(a[2])
print("bentuk Meteor kalau pakai aturan bentuk (bukan resep):",{k:sorted(set(v)) for k,v in met.items()})
# --- resep dua: bentuk utama tercapai, varian
varian={}
stat={"satu bergerak":0,"dua bergerak":0,"dua diam":0}; seri=0
for r in DUA:
    s=urut(r[0]); a=[d for d in DASAR if d[0]==s[0]]; c=[d for d in DASAR if d[0]==s[1]]
    H=set()
    for x,y in product(a,c):
        g=gerak(x[3])+gerak(y[3]); stat[["dua diam","satu bergerak","dua bergerak"][g]]+=1
        h1,h2=bentuk_hasil([x[3],y[3]]),bentuk_hasil([y[3],x[3]]); H|={h1,h2}; seri+=h1!=h2
    varian[key(s)]=[k for k in BENTUK if k in H]
    assert r[2] in H,r[1]
    assert bentuk_hasil([D[n][3] for n in r[4]])==r[2],("contoh racikan",r[1])
    assert {D[n][0] for n in r[4]}==set(s),r[1]
    assert set(r[7])<=set(STATUS)
for r in TIGA: assert r[2] in KERANGKA and set(r[5])<=set(STATUS),r[1]
print("pasangan skill (tanpa urutan):",stat,"total",sum(stat.values()),"| hasil beda kalau urutan dibalik:",seri)
nv=sum(map(len,varian.values())); print("varian bentuk combo dua elemen:",nv)
# --- nama unik
def nama_bentuk(r,bn): return r[1] if bn==r[2] else f"{BENTUK[bn][2]} {r[3]}"
semua=[d[2] for d in DASAR]+[nama_bentuk(r,x) for r in DUA for x in varian[key(urut(r[0]))]]+[r[1] for r in TIGA+EMPAT+LIMA]
dup={x for x in semua if semua.count(x)>1}; assert not dup,dup
# --- kelemahan
lawan={v[0]:k for k,v in KALAHKAN.items()}
x,seen="air",[]
while x not in seen: seen.append(x); x=KALAHKAN[x][0]
assert len(seen)==7
def lemah(s): return urut([lawan[e] for e in s if lawan[e] not in s])
assert all(lemah(c) for n in range(1,6) for c in combinations(EL,n))
# --- resep
R=[]
def add(s,**k): R.append(dict(kunci=key(s),elemen=urut(s),jumlah=len(s),**k,dikalahkan_oleh=lemah(s)))
for r in DUA:
    s=urut(r[0]); add(s,nama=r[1],asal="tangan",bentuk_utama=r[2],contoh_racikan=list(r[4]),wujud=r[5],efek=r[6],status=r[7],dunia=r[8],
      varian=[{"bentuk":v,"nama":nama_bentuk(r,v)} for v in varian[key(s)]])
for r in TIGA: add(urut(r[0]),nama=r[1],asal="tangan",kerangka=r[2],wujud=r[3],efek=r[4],status=r[5],dunia=r[6])
H4={key(urut(r[0])):r for r in EMPAT}; H5={key(urut(r[0])):r for r in LIMA}
for n,H in ((4,H4),(5,H5)):
    for c in combinations(EL,n):
        r=H.get(key(c))
        if r: add(c,nama=r[1],asal="tangan",wujud=r[2],efek=r[3])
        else: add(c,nama=None,asal="aturan",cara="tiga elemen pertama = jurusnya, keempat = medannya"+(", kelima = langitnya" if n==5 else ""))
hit={n:sum(1 for r in R if r["jumlah"]==n) for n in range(2,6)}
assert hit=={n:comb(7,n) for n in range(2,6)} and len({r["kunci"] for r in R})==len(R)==112
tangan=sum(r["asal"]=="tangan" for r in R); print("resep:",hit,"total",len(R),"| tangan",tangan,"aturan",len(R)-tangan)
print("versi dari aturan: 4 elemen",(35-len(EMPAT))*4,"| 5 elemen",(21-len(LIMA))*comb(5,3)*2)
print("kalau nanti 8 elemen:",sum(comb(8,n) for n in range(2,6)),"10 elemen:",sum(comb(10,n) for n in range(2,6)))
print("rata2 kelemahan per jumlah elemen:",{n:round(sum(len(lemah(c)) for c in combinations(EL,n))/comb(7,n),2) for n in range(1,6)})
# --- keseimbangan: 5 elemen dibawa, semua kena, hitung luka PvP per detik
def rencana(pola,detik=300,kena=1.0):
    t=0; siap=[0]*5; luka=0; gema=0; pakai={}; puncak=[]
    while t<detik:
        for n in pola:
            idx=[i for i in range(5) if siap[i]<=t+1e-9]
            if gema<ATURAN["gema_perlu"].get(n,0): continue
            if len(idx)<n:
                if n>3: t+=.05; break      # Gema penuh: tunggu elemennya siap
                continue
            t+=ATURAN["cast_min"][n]
            for i in idx[:n]: siap[i]=t+ATURAN["isi_ulang"][n]
            luka+=ATURAN["luka_pvp_persen"][n]*kena; pakai[n]=pakai.get(n,0)+1
            if n>3: gema=0; puncak.append(t)
            else: gema=min(100,gema+ATURAN["gema_dapat"].get(n,0)*kena)
            break
        else: t+=.05
    jeda=round((puncak[-1]-puncak[0])/(len(puncak)-1)) if len(puncak)>1 else None
    return round(luka/t,1),pakai,jeda
P={"satu-satu saja":[1],"dua elemen dulu":[2,1],"tiga elemen dulu":[3,2],"tiga, tanpa sisa":[3],"empat kalau siap":[4,2,1],"lima kalau siap":[5,2,1]}
hasil={k:rencana(v) for k,v in P.items()}
for k,v in hasil.items(): print(f"  {k:18} {v[0]} % darah/detik",v[1],"jeda jurus besar",v[2])
for k in ("satu-satu saja","dua elemen dulu","tiga elemen dulu","empat kalau siap","lima kalau siap"): v=rencana(P[k],kena=.5); print(f"  setengah kena: {k:18} {v[0]} %/detik, tumbang {100/v[0]:.0f} detik, jeda jurus besar",v[2])
# --- rincian set uji
tot=lambda x:sum(a*b for a,b in x["luka"])
assert set(RINCI_DASAR)==set(UJI_AWAL["dasar"]) and len(RINCI_DASAR)==12
for n,x in RINCI_DASAR.items():
    m=ATURAN["luka_pvp_persen"][1]; peran=D[n][1]; assert (tot(x)==m if peran in("serang","area") else tot(x)<m),(n,tot(x))
for n,x in RINCI_COMBO.items(): assert tot(x)==ATURAN["luka_pvp_persen"][x["jumlah"]],n
for x in list(RINCI_DASAR.values())+list(RINCI_COMBO.values()):
    assert all(a in STATUS for a,_ in x["status"]) and all(t<=ATURAN["maks_kontrol"] for a,t in x["status"] if a in("Beku","Terjerat","Tidur","Tersetrum"))
out={"versi":1,"catatan":"Rancangan di atas kertas, 25 Des 2026. Semua angka adalah titik awal dan belum diuji di Roblox. Kunci = jumlah bit elemen.",
 "elemen":[dict(id=e[0],nama=e[1],bit=e[2],watak=e[3],warna=e[4],warna_nama=e[5],tanda=e[6],siang=e[7],malam=e[8],rumah=e[9],mengalahkan=KALAHKAN[e[0]][0]) for e in ELEMEN],
 "bentuk":[dict(id=k,nama=v[0],bergerak=v[1],arti=v[3]) for k,v in BENTUK.items()],
 "aturan_bentuk":"Dua elemen: skill bergerak yang pertama menentukan bentuk; kalau semua diam, skill pertama. Tiga elemen ke atas: satu resep satu jurus, bentuknya tetap.",
 "skill_dasar":[dict(elemen=d[0],peran=d[1],nama=d[2],bentuk=d[3],fungsi=d[4]) for d in DASAR],
 "status":STATUS,"kerangka":KERANGKA,"resep":R,
 "medan":{k:dict(nama=v[0],efek=v[1]) for k,v in MEDAN.items()},"langit":{k:dict(nama=v[0],efek=v[1]) for k,v in LANGIT.items()},
 "aturan_main":ATURAN,"uji_awal":dict(UJI_AWAL,rinci_dasar=RINCI_DASAR,rinci_combo=RINCI_COMBO)}
p=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","combo-elemen.json")
json.dump(out,open(p,"w"),ensure_ascii=False,indent=1); print("tulis",os.path.getsize(p),"byte")
# --- set uji: semua hasil yang bisa keluar dari api, angin, es
ut=[(r,varian[key(urut(r[0]))]) for r in DUA if set(r[0].split())<=set(UJI_AWAL["elemen"])]
for r,v in ut: print("uji",r[1],[nama_bentuk(r,x) for x in v])
print("varian di set uji:",sum(len(v) for _,v in ut))

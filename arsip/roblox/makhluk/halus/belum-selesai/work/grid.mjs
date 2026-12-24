// node grid.mjs file.json out.png W H fov ty dist el  az,az,az : baris = frame, kolom = sudut
import {open,srv} from './shot.mjs'; import {execSync} from 'child_process'; import fs from 'fs';
const [,,f,o,W,H,fov,ty,d,el,azs,frs]=process.argv; const {b,p}=await open(f,+W,+H,fov); const N=await p.evaluate('data.frames.length'); const fr=frs?frs.split(',').map(Number):[...Array(N).keys()]; const A=azs.split(',').map(Number); let n=0; const t=o.replace('.png','_g'); 
for(const i of fr)for(const a of A){const r=a*Math.PI/180,e=el*Math.PI/180;await p.evaluate(([i,c])=>draw(i,c),[i,[Math.sin(r)*Math.cos(e)*d,+ty+Math.sin(e)*d,-Math.cos(r)*Math.cos(e)*d,0,+ty,0]]);await p.screenshot({path:`${t}${String(n++).padStart(3,'0')}.png`})}
await b.close();srv.close();execSync(`ffmpeg -v error -y -i ${t}%03d.png -vf tile=${A.length}x${fr.length} -frames:v 1 ${o}; rm ${t}*.png`);

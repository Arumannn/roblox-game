// Gerak yang bisa diputar ulang di mana saja: posisi(t) dihitung dari daftar gerak per bagian. Dipakai peninjau, pemeriksa, dan (rumus sama) Roblox.
// putar{s,d} ayun{s,a,d,f} geser{v,d,f} denyut{a,d,f,v} jalur{p,d,f,h,m,tutup} riak{a,b,d,f}
const TAU = Math.PI * 2, fr = x => x - Math.floor(x);
export function titik(p, u, tutup) { // Catmull-Rom seragam
  const n = p.length, k = tutup ? n : n - 1, w = Math.min(k - 1e-6, Math.max(0, u * k)), i = Math.floor(w), f = w - i, g = j => tutup ? p[((j % n) + n) % n] : p[Math.max(0, Math.min(n - 1, j))]; const a = g(i - 1), b = g(i), c = g(i + 1), d = g(i + 2);
  return [0, 1, 2].map(q => 0.5 * (2 * b[q] + (c[q] - a[q]) * f + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * f * f + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * f * f * f));
}
// THREE disuntik supaya berkas ini jalan di node maupun peramban. maju = +1 (desain) atau -1 (hasil ekspor)
export function pose(THREE, dasar, gerak, t, maju) {
  const p = dasar.p.clone(), q = dasar.q.clone(), s = dasar.s.clone(), ax = { x: new THREE.Vector3(1, 0, 0), y: new THREE.Vector3(0, 1, 0), z: new THREE.Vector3(0, 0, 1) };
  for (const g of gerak) { const w = TAU * (t / g.d + (g.f || 0));
    if (g.j === 'putar') q.multiply(new THREE.Quaternion().setFromAxisAngle(ax[g.s], w));
    else if (g.j === 'ayun') q.multiply(new THREE.Quaternion().setFromAxisAngle(ax[g.s], g.a * Math.PI / 180 * Math.sin(w)));
    else if (g.j === 'geser') { const k = Math.sin(w); p.x += g.v[0] * k; p.y += g.v[1] * k; p.z += g.v[2] * k; }
    else if (g.j === 'denyut') { const k = g.a * Math.sin(w), v = g.v || [1, 1, 1]; s.x *= 1 + k * v[0]; s.y *= 1 + k * v[1]; s.z *= 1 + k * v[2]; }
    else if (g.j === 'riak') { const u = fr(t / g.d + (g.f || 0)), k = g.a + (g.b - g.a) * u; s.x *= k; s.z *= k; s.y *= Math.max(0.02, Math.sin(Math.PI * u)); }
    else if (g.j === 'jalur') { const u = fr(t / g.d + (g.f || 0)), a = titik(g.p, u, g.tutup); p.x += a[0]; p.y += a[1]; p.z += a[2];
      if (g.h) { const e = 0.004, b = titik(g.p, Math.min(0.9999, u + e), g.tutup), c = titik(g.p, Math.max(0, u - e), g.tutup), d = new THREE.Vector3(b[0] - c[0], b[1] - c[1], b[2] - c[2]).normalize(); if (g.h === 2) q.premultiply(new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0, -1, 0), d)); else { const yaw = Math.atan2(d.x * maju, d.z * maju), pit = -Math.asin(Math.max(-1, Math.min(1, d.y))) * maju; q.multiply(new THREE.Quaternion().setFromEuler(new THREE.Euler(pit, yaw, 0, 'YXZ'))); } }
      if (g.m) { const k = Math.max(0.02, Math.min(1, u / g.m, (1 - u) / g.m)); s.multiplyScalar(k); } } }
  return { p, q, s };
}

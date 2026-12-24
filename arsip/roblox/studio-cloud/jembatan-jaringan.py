#!/usr/bin/env python3
"""Jembatan untuk program yang tidak membaca HTTPS_PROXY.
DNS kecil di 127.0.0.2:53 menjawab nama yang diizinkan dengan 127.0.0.2; TCP 127.0.0.2:443
membaca nama host dari TLS ClientHello (SNI) lalu meneruskan byte apa adanya lewat CONNECT ke
proxy sesi. Semua lalu lintas tetap lewat proxy sesi dan aturannya. Isi tidak dibaca/dicatat."""
import asyncio, os, socket, struct, sys, time
IP = "127.0.0.2"
SUF = (".roblox.com", ".rbxcdn.com", ".tuxblox.net")
PH, PP = os.environ["HTTPS_PROXY"].split("//")[1].rstrip("/").split(":")
LOG = open("/tmp/studio-log/jembatan.log", "a", buffering=1)
def log(*a): print(time.strftime("%H:%M:%S"), *a, file=LOG)
def ok(h): return ("." + h.lower()).endswith(SUF)

class DNS(asyncio.DatagramProtocol):
    def connection_made(self, t): self.t = t
    def datagram_received(self, d, addr):
        try:
            i, lab = 12, []
            while d[i]:
                lab.append(d[i+1:i+1+d[i]].decode("ascii")); i += d[i] + 1
            i += 1; qt = struct.unpack(">H", d[i:i+2])[0]; q = d[12:i+4]; h = ".".join(lab)
        except Exception: return
        a = b""; rc = 0
        if ok(h):
            if qt == 1: a = b"\xc0\x0c" + struct.pack(">HHIH", 1, 1, 60, 4) + socket.inet_aton(IP)
        else: rc = 3; log("dns-tolak", h)
        self.t.sendto(d[:2] + struct.pack(">HHHHH", 0x8180 | rc, 1, 1 if a else 0, 0, 0) + q + a, addr)

def sni(b):
    # TLS record -> ClientHello -> extension 0
    p = 5 + 4 + 2 + 32; p += 1 + b[p]; p += 2 + int.from_bytes(b[p:p+2], "big"); p += 1 + b[p]
    e = p + 2 + int.from_bytes(b[p:p+2], "big"); p += 2
    while p < e:
        t, l = struct.unpack(">HH", b[p:p+4]); p += 4
        if t == 0: n = int.from_bytes(b[p+3:p+5], "big"); return b[p+5:p+5+n].decode("ascii")
        p += l

async def pump(r, w):
    try:
        while (x := await r.read(65536)): w.write(x); await w.drain()
    except (ConnectionError, OSError): pass
    finally:
        try: w.close()
        except Exception: pass

async def tcp(r, w):
    try:
        b = await asyncio.wait_for(r.readexactly(5), 30)
        b += await asyncio.wait_for(r.readexactly(int.from_bytes(b[3:5], "big")), 30)
        h = sni(b)
        if not h or not ok(h): log("tcp-tolak", h); w.close(); return
        pr, pw = await asyncio.open_connection(PH, int(PP))
        pw.write(f"CONNECT {h}:443 HTTP/1.1\r\nHost: {h}:443\r\n\r\n".encode())
        head = await asyncio.wait_for(pr.readuntil(b"\r\n\r\n"), 60)
        st = head.split()[1].decode()
        log("buka", h, st)
        if st != "200": pw.close(); w.close(); return
        pw.write(b); await pw.drain()
        await asyncio.gather(pump(r, pw), pump(pr, w))
    except Exception as e: log("gagal", type(e).__name__); w.close()

async def main():
    l = asyncio.get_running_loop()
    await l.create_datagram_endpoint(DNS, local_addr=(IP, 53))
    s = await asyncio.start_server(tcp, IP, 443)
    async with s: await s.serve_forever()
asyncio.run(main())

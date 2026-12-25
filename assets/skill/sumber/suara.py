#!/usr/bin/env python3
"""Membuat semua suara skill dari rumus (tanpa rekaman orang lain). Pakai: python3 suara.py <folder repo>  (butuh ffmpeg)"""
import subprocess, sys, wave
from pathlib import Path
import numpy as np

SR = 44100
rng = np.random.default_rng(11)


def saring(x, lo, hi):
    """Saringan pita yang batasnya boleh berubah sepanjang waktu (lo, hi bisa larik)."""
    n = 2048; h = n // 4; w = np.hanning(n); pad = np.concatenate([np.zeros(n), x, np.zeros(n)]); out = np.zeros(len(pad)); f = np.fft.rfftfreq(n, 1 / SR)
    L, H = (np.broadcast_to(np.asarray(v, float), len(x)) for v in (lo, hi))
    for i in range(0, len(pad) - n, h):
        k = min(max(i - n // 2, 0), len(x) - 1); g = 1 / (1 + (L[k] / np.maximum(f, 1)) ** 4) / (1 + (f / H[k]) ** 4)
        out[i:i + n] += np.fft.irfft(np.fft.rfft(pad[i:i + n] * w) * g) * w
    return out[n:n + len(x)] / 1.5


T = lambda s: np.arange(int(s * SR)) / SR
bising = lambda n: rng.standard_normal(n)
turun = lambda t, k: np.exp(-t * k)
naik = lambda t, s: np.clip(t / s, 0, 1)


def denting(t, f, k): return sum(np.sin(2 * np.pi * f * m * t) * turun(t, k * (1 + i * 0.7)) / (1 + i) for i, m in enumerate((1, 2.76, 5.4, 8.93)))


def racik():
    t = T(0.55); return 0.5 * denting(t, 660, 9) + 0.35 * np.roll(denting(t, 990, 8), int(.06 * SR)) * (t > .06) + 0.10 * saring(bising(len(t)), 3000, 9000) * naik(t, .1) * turun(t, 7)
def api():
    t = T(0.9); s = saring(bising(len(t)), 90, 500 + 2600 * np.exp(-((t - .16) / .14) ** 2)); k = (rng.random(len(t)) > .9994) * bising(len(t)); return s * naik(t, .08) * turun(t, 4) + 1.4 * saring(k, 800, 6000) * turun(t, 2)
def ledak():
    t = T(1.1); f = 95 * np.exp(-t * 5) + 34; return np.sin(2 * np.pi * np.cumsum(f) / SR) * turun(t, 5) * 1.1 + saring(bising(len(t)), 60, 300 + 5000 * turun(t, 9)) * turun(t, 5.5) * .9
def angin():
    t = T(0.6); c = 900 + 3800 * np.exp(-((t - .17) / .11) ** 2); return saring(bising(len(t)), c * .55, c * 1.5) * np.exp(-((t - .19) / .13) ** 2)
def pusar():
    t = T(3.0); c = 420 + 170 * np.sin(2 * np.pi * t * 2 / 3) + 90 * np.sin(2 * np.pi * t * 5 / 3); s = saring(bising(len(t)), c * .5, c * 2.1) * (.8 + .2 * np.sin(2 * np.pi * t * 4 / 3)); n = int(.4 * SR); w = np.linspace(0, 1, n); s[:n] = s[:n] * w + s[-n:] * (1 - w); return s[:-n]
def es():
    t = T(0.7); s = np.zeros(len(t))
    for i, f in enumerate((1900, 2500, 3150, 4200, 2800)): k = int((.025 * i + .01 * rng.random()) * SR); s[k:] += .3 * denting(t[:len(t) - k], f, 16)
    return s + saring(bising(len(t)), 2500, 11000) * turun(t, 26) * .8
def pecah():
    t = T(1.0); s = saring(bising(len(t)), 1800, 12000) * turun(t, 12)
    for _ in range(22): k = int(rng.random() ** 1.7 * .45 * SR); s[k:] += .16 * denting(t[:len(t) - k], rng.uniform(1700, 5200), rng.uniform(18, 34))
    return s
def kena():
    t = T(0.25); return np.sin(2 * np.pi * np.cumsum(210 * np.exp(-t * 26) + 95) / SR) * turun(t, 22) + saring(bising(len(t)), 700, 3500) * turun(t, 60) * .8
def petir():
    t = T(1.0); s = saring(bising(len(t)), 1200, 13000) * turun(t, 34) * 1.6
    for k0 in (0, .035, .06, .11, .19): k = int(k0 * SR); s[k:] += saring(bising(len(t) - k), 500, 8000) * turun(t[:len(t) - k], 48) * (1 - 3 * k0)
    dengung = np.sign(np.sin(2 * np.pi * 118 * t)) * (rng.random(len(t)) > .25) * turun(t, 9) * .20
    return s + saring(dengung, 200, 5000) + saring(bising(len(t)), 50, 260) * naik(t, .05) * turun(t, 4.5) * 1.1
def tanah():
    t = T(1.1); f = 74 * np.exp(-t * 4) + 30; s = np.sin(2 * np.pi * np.cumsum(f) / SR) * turun(t, 5.5) * 1.2 + saring(bising(len(t)), 40, 420) * naik(t, .02) * turun(t, 5)
    for _ in range(30): k = int(rng.random() ** 1.4 * .6 * SR); s[k:] += saring(bising(len(t) - k), 300, 1900) * turun(t[:len(t) - k], rng.uniform(60, 120)) * .35 * rng.random()
    return s
def gabung():
    t = T(1.1); s = saring(bising(len(t)), 300 + 4000 * t, 900 + 9000 * t) * naik(t, .25) * (t < .27) * .5; k = int(.24 * SR); d = t[:len(t) - k]
    s[k:] += .42 * (denting(d, 523, 5) + denting(d, 784, 5) + .7 * denting(d, 1046, 6)) + np.sin(2 * np.pi * np.cumsum(120 * np.exp(-d * 9) + 45) / SR) * turun(d, 6) * .8; return s


def main(repo, pilih):
    t = repo / "assets/skill"
    for nama, fn in dict(racik=racik, gabung=gabung, api=api, ledak=ledak, angin=angin, pusar=pusar, es=es, pecah=pecah, kena=kena, petir=petir, tanah=tanah).items():
        if pilih and nama not in pilih: continue
        s = fn(); s = s / np.abs(s).max() * 0.82
        if nama != "pusar": n = min(len(s), int(.04 * SR)); s[-n:] *= np.linspace(1, 0, n)
        p = Path("/tmp") / f"{nama}.wav"
        with wave.open(str(p), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((s * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(p), "-c:a", "libvorbis", "-q:a", "3", str(t / f"{nama}.ogg")], check=True); print(nama, round(len(s) / SR, 2), "detik")


main(Path(sys.argv[1]), sys.argv[2:])

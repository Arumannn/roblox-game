#!/usr/bin/env python3
"""Unggah aset yang belum pernah diunggah ke Roblox (Open Cloud), lalu catat nomornya di id.json.

Pakai: unggah-aset.py assets/hutan
Berkas yang isinya sama dengan catatan terakhir dilewati, jadi menjalankan ulang tidak mengunggah dua kali.
Suara yang ditolak hanya jadi peringatan: Roblox membatasi jumlah suara per bulan, dan game tetap jalan tanpanya.
"""
import hashlib, json, os, sys, time, urllib.error, urllib.request, uuid
from pathlib import Path

API = os.environ.get("ROBLOX_API_BASE", "https://apis.roblox.com")
KEY = os.environ.get("ROBLOX_API_KEY", "")
JENIS = {".glb": "model/gltf-binary", ".png": "image/png", ".ogg": "audio/ogg"}
JEDA = float(os.environ.get("JEDA_CEK", "4"))


class Tolak(Exception):
    """Satu berkas tidak bisa diunggah."""


def gagal(pesan):
    print(f"::error::{' '.join(str(pesan).split())}")
    sys.exit(1)


def kirim(metode, jalur, data=None, tipe=None, ulang=5):
    """Permintaan ke Roblox. Hanya 429 yang diulang: ulang setelah 5xx bisa membuat aset ganda."""
    for coba in range(ulang):
        kepala = {"x-api-key": KEY}
        if tipe:
            kepala["Content-Type"] = tipe
        try:
            with urllib.request.urlopen(urllib.request.Request(API + jalur, data=data, method=metode, headers=kepala), timeout=120) as r:
                return json.loads(r.read() or b"{}")
        except urllib.error.HTTPError as e:
            isi = e.read().decode(errors="replace")[:500]
            if e.code == 429 and coba < ulang - 1:
                time.sleep(float(e.headers.get("retry-after") or 2 ** coba * JEDA))
                continue
            if e.code in (401, 403):
                raise Tolak(f"Roblox menolak kunci ({e.code}). Pastikan API key punya izin Assets dengan Read dan Write. {isi}")
            raise Tolak(f"Roblox menjawab {e.code} untuk {jalur}: {isi}")
        except urllib.error.URLError as e:
            gagal(f"Tidak bisa menghubungi Roblox: {e.reason}")


def pemilik():
    data = json.dumps({"apiKey": KEY}).encode()
    info = kirim("POST", "/api-keys/v1/introspect", data, "application/json")
    izin = {s.get("name"): set(s.get("operations") or []) for s in info.get("scopes") or []}
    if not {"read", "write"} <= izin.get("asset", set()):
        # hanya peringatan: kalau memang kurang, pengunggahan di bawah ditolak dengan pesan yang jelas
        print("::warning::API key sepertinya belum punya izin Assets dengan Read dan Write.")
    if not info.get("authorizedUserId"):
        gagal("Roblox tidak menyebut pemilik API key.")
    return str(info["authorizedUserId"])


def badan(permintaan, berkas):
    batas = uuid.uuid4().hex
    garis = f"--{batas}\r\n".encode()
    isi = garis + b'Content-Disposition: form-data; name="request"\r\n\r\n' + json.dumps(permintaan).encode() + b"\r\n"
    isi += garis + f'Content-Disposition: form-data; name="fileContent"; filename="{berkas.name}"\r\nContent-Type: {JENIS[berkas.suffix]}\r\n\r\n'.encode()
    return isi + berkas.read_bytes() + f"\r\n--{batas}--\r\n".encode(), f"multipart/form-data; boundary={batas}"


def tunggu(operasi):
    for _ in range(90):
        hasil = kirim("GET", f"/assets/v1/{operasi}")
        if hasil.get("done"):
            return hasil
        time.sleep(JEDA)
    raise Tolak(f"Belum selesai diproses Roblox. Jalankan lagi nanti; operasinya {operasi}.")


def main(folder):
    if not KEY:
        gagal("Secret ROBLOX_API_KEY belum diisi.")
    daftar = json.loads((folder / "daftar.json").read_text())
    catatan = folder / "id.json"
    id_ = json.loads(catatan.read_text()) if catatan.exists() else {}

    def simpan():
        catatan.write_text(json.dumps(id_, indent=2, sort_keys=True) + "\n")

    pengguna = None

    def unggah(nama, jenis):
        nonlocal pengguna
        berkas = folder / nama
        sidik = hashlib.sha256(berkas.read_bytes()).hexdigest()
        lama = id_.get(nama)
        if lama and lama["sha256"] == sidik and lama.get("id"):
            return
        pengguna = pengguna or pemilik()
        operasi = lama.get("operasi") if lama and lama["sha256"] == sidik else None
        if not operasi:
            permintaan = {
                "assetType": jenis,
                "displayName": f"{daftar['nama']} {berkas.stem}"[:50],
                "description": "Aset buatan sendiri untuk game",
                "creationContext": {"creator": {"userId": pengguna}},
            }
            isi, tipe = badan(permintaan, berkas)
            jawab = kirim("POST", "/assets/v1/assets", isi, tipe)
            operasi = jawab.get("path") or f"operations/{jawab.get('operationId')}"
            # dicatat sebelum menunggu, supaya kalau terputus tidak diunggah dua kali
            id_[nama] = {"sha256": sidik, "operasi": operasi}
            simpan()
        hasil = tunggu(operasi)
        if hasil.get("error"):
            # dilupakan supaya jalan berikutnya mencoba mengunggah lagi
            del id_[nama]
            simpan()
            raise Tolak(f"{nama} gagal diproses Roblox: {hasil['error']}")
        hasil = hasil["response"]
        status = (hasil.get("moderationResult") or {}).get("moderationState", "?")
        id_[nama] = {"sha256": sidik, "id": int(hasil["assetId"]), "moderasi": status}
        simpan()
        print(f"{nama}: {hasil['assetId']} ({status})")
        if "reject" in status.lower():
            raise Tolak(f"{nama} ditolak moderasi Roblox.")

    for nama, jenis in daftar["berkas"].items():
        try:
            unggah(nama, jenis)
        except Tolak as e:
            if jenis != "Audio":
                gagal(e)
            print(f"::warning::{nama} dilewati, game jalan tanpa suara ini. {' '.join(str(e).split())}")
    siap = sum(1 for v in id_.values() if v.get("id"))
    print(f"::notice::{daftar['nama']}: {siap} dari {len(daftar['berkas'])} aset siap.")


if __name__ == "__main__":
    main(Path(sys.argv[1]))

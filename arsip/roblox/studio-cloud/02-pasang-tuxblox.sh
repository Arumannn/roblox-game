#!/usr/bin/env bash
# Pasang TuxBlox sebagai user biasa "studio". Jalankan sebagai root. Berkas install.sh dibaca dulu sebelum dipakai.
# Memasang = setuju syarat TuxBlox (Arman setuju 23 Des 2026).
set -euo pipefail
id studio >/dev/null 2>&1 || useradd -m -s /bin/bash studio
install -d -o studio -g studio /home/studio/dl
install -o studio -g studio -m 644 "${1:?path install.sh yang sudah dibaca}" /home/studio/dl/install.sh
runuser -u studio -- env -i HOME=/home/studio USER=studio PATH=/usr/bin:/bin LANG=C.UTF-8 \
  HTTPS_PROXY="$HTTPS_PROXY" https_proxy="$HTTPS_PROXY" SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
  bash /home/studio/dl/install.sh

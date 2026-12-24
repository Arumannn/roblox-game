#!/usr/bin/env bash
# Layar virtual :7 + openbox + Studio. Jalankan sebagai root. Argumen tambahan diteruskan ke launcher.
set -euo pipefail
P="${HTTPS_PROXY:-}"
RUN=/run/user/$(id -u studio); install -d -o studio -g studio -m 700 "$RUN"
run() { runuser -u studio -- env -i HOME=/home/studio USER=studio PATH=/usr/bin:/bin LANG=C.UTF-8 DISPLAY=:7 \
  XDG_RUNTIME_DIR="$RUN" XDG_SESSION_TYPE=x11 HTTPS_PROXY="$P" https_proxy="$P" http_proxy="$P" \
  NO_PROXY=localhost,127.0.0.1 no_proxy=localhost,127.0.0.1 SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
  VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json LIBGL_ALWAYS_SOFTWARE=1 "$@"; }
mkdir -p /tmp/studio-log; chmod 777 /tmp/studio-log
# Studio tidak membaca HTTPS_PROXY: nama host diarahkan ke jembatan lokal, hanya untuk proses Studio.
if ! pgrep -f jembatan-jaringan.py >/dev/null; then
  setsid python3 -I "$(dirname "$(readlink -f "$0")")/jembatan-jaringan.py" >/tmp/studio-log/jembatan.err 2>&1 &
fi
printf 'nameserver 127.0.0.2\noptions timeout:2 attempts:2\n' > /tmp/studio-log/resolv.conf
if [ -z "${DI_NS:-}" ] ; then
  exec env DI_NS=1 unshare -m bash -c 'mount --bind /tmp/studio-log/resolv.conf /etc/resolv.conf; exec bash "$@"' _ "$(readlink -f "$0")" "$@"
fi
if ! xdpyinfo -display :7 >/dev/null 2>&1; then
  run setsid Xvfb :7 -screen 0 1440x900x24 +extension GLX -nolisten tcp >/tmp/studio-log/xvfb.log 2>&1 &
  sleep 2
  run setsid openbox >/tmp/studio-log/openbox.log 2>&1 &
fi
run setsid dbus-run-session -- /home/studio/.tuxblox/TuxBloxLauncher "${@:---launch-studio}" >/tmp/studio-log/launcher.log 2>&1 &
sleep 1

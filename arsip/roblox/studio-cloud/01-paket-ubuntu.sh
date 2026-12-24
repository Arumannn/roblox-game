#!/usr/bin/env bash
# Paket resmi Ubuntu untuk layar virtual + Vulkan software (tanpa GPU). Jalankan sebagai root.
set -euo pipefail
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq mesa-vulkan-drivers libgl1-mesa-dri \
  vulkan-tools xvfb xdotool openbox imagemagick x11-utils dbus-x11 scrot

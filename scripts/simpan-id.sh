#!/usr/bin/env bash
# Simpan nomor aset yang baru diunggah ke repo, dan tampilkan di ringkasan Actions sebagai cadangan.
set -euo pipefail

file=${1:?pakai: simpan-id.sh assets/hutan/id.json}
[[ -f "$file" ]] || { echo "Belum ada nomor aset."; exit 0; }
[[ -n "$(git status --porcelain -- "$file")" ]] || { echo "Nomor aset tidak berubah."; exit 0; }

{ echo "### Nomor aset"; echo '```json'; cat "$file"; echo '```'; } >>"${GITHUB_STEP_SUMMARY:-/dev/null}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -- "$file"
git commit -m "Simpan nomor aset di Roblox: $(basename "$(dirname "$file")")"
git push origin "HEAD:${GITHUB_REF_NAME:?}" ||
  echo "::warning::Nomor aset tidak tersimpan ke repo. Salin dari ringkasan ini sebelum menjalankan lagi."

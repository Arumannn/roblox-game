#!/usr/bin/env bash
# Kirim file place ke Roblox (Open Cloud), lalu tunggu sampai selesai diproses.
set -euo pipefail

file=${1:?pakai: publish.sh game.rbxl}
api=https://apis.roblox.com/assets/v1

fail() { echo "::error::$(tr '\n' ' ' <<<"$*")"; exit 1; }

[[ -n "${ROBLOX_API_KEY:-}" ]] || fail "Secret ROBLOX_API_KEY belum diisi."
[[ "${ROBLOX_PLACE_ID:-}" =~ ^[0-9]+$ ]] || fail "ROBLOX_PLACE_ID belum diisi atau bukan angka."

request="{\"assetId\": $ROBLOX_PLACE_ID, \"assetType\": \"Place\", \"published\": true}"
response=$(curl -sS --fail-with-body -X PATCH "$api/assets/$ROBLOX_PLACE_ID" \
  -H "x-api-key: $ROBLOX_API_KEY" \
  --form-string "request=$request" \
  -F "fileContent=@$file;type=application/octet-stream") || fail "Roblox menolak kiriman: $response"

operation=$(jq -r '.path // empty' <<<"$response")
[[ "$operation" == operations/* ]] || fail "Jawaban Roblox tidak dikenali: $response"

for _ in $(seq 1 30); do
  result=$(curl -sS --fail-with-body "$api/$operation" -H "x-api-key: $ROBLOX_API_KEY") ||
    fail "Gagal mengecek status kiriman: $result"
  if [[ $(jq -r '.done // false' <<<"$result") == true ]]; then
    [[ $(jq -r '.error // empty' <<<"$result") == "" ]] || fail "Roblox gagal memproses: $result"
    [[ $(jq -r '.response.isPublished // false' <<<"$result") == true ]] ||
      fail "Terkirim tapi tidak dipublish: $result"
    revision=$(jq -r '.response.revisionId // "?"' <<<"$result")
    echo "::notice::Terkirim ke place $ROBLOX_PLACE_ID (universe ${ROBLOX_UNIVERSE_ID:-?}), versi Roblox $revision."
    exit 0
  fi
  sleep 5
done

fail "Roblox belum selesai memproses setelah 150 detik: $operation"

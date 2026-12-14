#!/usr/bin/env bash
set -euo pipefail
# 20 MB is interpreted conservatively as 20,000,000 bytes (not 20 MiB).
limit=20000000
if (($# == 0)); then echo 'Usage: check_apk_size.sh APK...' >&2; exit 2; fi
for apk in "$@"; do
  test -f "$apk" || { echo "APK introuvable : $apk" >&2; exit 1; }
  size=$(wc -c < "$apk")
  echo "$apk: $size / $limit octets"
  if ((size > limit)); then echo "Limite dépassée : $apk" >&2; exit 1; fi
done

#!/usr/bin/env bash
set -euo pipefail
# 20 MB limit (20 * 1024 * 1024 bytes).
limit=20971520
if (($# == 0)); then echo 'Usage: check_apk_size.sh APK...' >&2; exit 2; fi
for apk in "$@"; do
  test -f "$apk" || { echo "APK introuvable : $apk" >&2; exit 1; }
  size=$(wc -c < "$apk")
  echo "$apk: $size / $limit octets"
  if ((size > limit)); then echo "Limite dépassée : $apk" >&2; exit 1; fi
done

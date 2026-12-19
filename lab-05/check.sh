#!/usr/bin/env bash
set -euo pipefail
url="${1%/}"
digest="$2"

for _ in $(seq 1 45); do
  copies=$(for _ in 1 2 3 4; do curl -s -m 5 "$url/whoami" | jq -r '.host // empty' 2>/dev/null || true; done | sort -u | grep -c . || true)
  running=$(curl -s -m 5 "$url/version" | jq -r '.digest // empty' 2>/dev/null || true)
  ready=$(curl -s -m 5 "$url/ready" | jq -r '.ready // empty' 2>/dev/null || true)
  if [ "$ready" = true ] && [ "$running" = "$digest" ] && [ "$copies" -ge 2 ]; then
    echo "ok: $copies copies of $digest"
    curl -s "$url/ready"
    exit 0
  fi
  sleep 2
done

echo "::error::$url did not become ready: ready=$ready copies=$copies digest=$running, expected $digest"
exit 1

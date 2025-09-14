#!/usr/bin/env bash
set -euo pipefail

URLS=("$AWS_APP_URL/health" "$GCP_APP_URL/health")
for u in "${URLS[@]}"; do
  if [ -n "$u" ]; then
    echo "Checking $u"
    curl -fsS "$u" >/dev/null && echo "OK: $u" || echo "WARN: $u failed"
  fi
done


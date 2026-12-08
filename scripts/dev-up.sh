#!/usr/bin/env bash
# Start the whole stack locally: Postgres, ClickHouse, Go ingest (seeds demo data), Next.js app with the Vue panel.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT"
load_env
dc up -d --build
for i in $(seq 1 60); do
  curl -fsS http://localhost:3000/api/healthz >/dev/null 2>&1 && curl -fsS http://localhost:8081/healthz >/dev/null 2>&1 \
    && curl -fsS http://localhost:3000/api/series 2>/dev/null | grep -q '"total":[1-9]' && break
  sleep 3
done
echo "Up: dashboard http://localhost:3000  ingest http://localhost:8081  clickhouse http://localhost:8123"

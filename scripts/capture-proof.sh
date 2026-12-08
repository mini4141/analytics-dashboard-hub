#!/usr/bin/env bash
# Capture proof for a phase. Usage: capture-proof.sh phase1 | phase2
# phase1 needs the local stack (scripts/dev-up.sh). phase2 needs the cloud stack (scripts/deploy.sh writes .local/cloud.env).
set -euo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT"
export PW_CHANNEL="${PW_CHANNEL-chrome}"
case "${1:?phase1|phase2}" in
  phase1) P=proof/phase1-local; PFX=""; WEB=http://localhost:3000; ING=http://localhost:8081
          (cd web && [ -d storybook-static ] || npm run build-storybook >/dev/null 2>&1)
          SB=http://localhost:6006 ;;
  phase2) P=proof/phase2-cloud; PFX="cloud-"; . .local/cloud.env; WEB="$WEB_URL"; ING="$INGEST_URL"; SB="$STORYBOOK_URL" ;;
  *) echo "phase1|phase2"; exit 2 ;;
esac
mkdir -p "$P/logs" "$P/screenshots" "$P/tests" .local

# the incident rule looks at the last 60 s, so wait until the earlier runs have resolved
wait_quiet() { for i in $(seq 1 40); do curl -fsS "$WEB/api/incidents" | grep -q '"status":"open"' || return 0; sleep 3; done; }
wait_quiet
if [ "$1" = phase1 ]; then
  (cd web && npx http-server storybook-static -p 6006 -s >/dev/null 2>&1 & echo $! > .local/sb.pid)
  sleep 3
fi
echo "== screenshots"
(cd web && node tests/capture.mjs "$(winpath "$ROOT")/$P/screenshots" "$PFX" "$WEB" "$SB")
[ -f .local/sb.pid ] && { kill "$(cat .local/sb.pid)" 2>/dev/null || true; taskkill //F //PID "$(cat .local/sb.pid)" >/dev/null 2>&1 || true; rm -f .local/sb.pid; }
wait_quiet
echo "== headline: 1,000 events to the Go ingest service"
"$ROOT/scripts/smoke.sh" "$WEB" "$ING" 2>&1 | tee "$P/logs/${PFX}headline.txt"; [ "${PIPESTATUS[0]}" = 0 ] || echo "SMOKE FAILED"

echo "== REST APIs"
{
  for u in /api/healthz /api/rules /api/incidents /api/stats "/api/series?name=error&range=15"; do
    echo "# curl $WEB$u"; curl -fsS "$WEB$u" | head -c 700; echo; echo
  done
} > "$P/logs/${PFX}api.txt"

if [ "$1" = phase1 ]; then
  echo "== ClickHouse query (clickhouse-client inside the container)"
  {
    echo "# SELECT name, count() FROM events GROUP BY name"
    docker exec adh-clickhouse-1 clickhouse-client --user adh --password adh_dev -q "SELECT name, count() AS events FROM events GROUP BY name ORDER BY name FORMAT PrettyCompact"
    echo; echo "# events per minute, last 5 minutes"
    docker exec adh-clickhouse-1 clickhouse-client --user adh --password adh_dev -q "SELECT toStartOfMinute(ts) AS minute, count() AS events FROM events WHERE ts > now() - INTERVAL 5 MINUTE GROUP BY minute ORDER BY minute FORMAT PrettyCompact"
    echo; echo "# Postgres: rules and incidents"
    docker exec adh-postgres-1 psql -U adh -d adh -c "SELECT * FROM rules" -c "SELECT id, rule, opened_at, status, count FROM incidents ORDER BY id DESC LIMIT 5"
  } > "$P/logs/clickhouse-query.txt" 2>&1
  { echo "# ingest service logs (structured JSON)"; dc logs --no-color --no-log-prefix ingest 2>&1 | grep -E 'batch ingested|incident opened' | tail -8; } > "$P/logs/ingest.txt"
fi
if [ "$1" = phase2 ]; then scripts/redact.sh "$P"/logs/* "$P"/*.txt 2>/dev/null || true; fi
ls "$P/screenshots"

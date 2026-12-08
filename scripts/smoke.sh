#!/usr/bin/env bash
# Headline check: post 1,000 events to the Go ingest service, then watch the chart total and the incident list change.
# Usage: smoke.sh <web url> <ingest url>
set -uo pipefail
WEB="${1:?web url}"; ING="${2:?ingest url}"
now() { date +%s.%N; }
total() { curl -fsS "$WEB/api/series?name=all&range=15" | sed -E 's/.*"total":([0-9]+).*/\1/'; }
open_count() { curl -fsS "$WEB/api/incidents" | grep -o '"status":"open"' | wc -l; }
echo "web:    $(curl -fsS "$WEB/api/healthz")"
echo "ingest: $(curl -fsS "$ING/healthz")"
before="$(total)"; echo "chart total before: $before (last 15 min), open incidents: $(open_count)"
t0="$(now)"
echo "POST /events (1,000 events): $(awk 'BEGIN{printf "{\"events\":["; for(i=0;i<1000;i++){printf "%s{\"source\":\"smoke\",\"name\":\"error\",\"value\":1}", (i?",":"")} printf "]}"}' | curl -fsS -X POST -H 'Content-Type: application/json' --data-binary @- "$ING/events")"
ok=0
for i in $(seq 1 50); do
  t="$(total)"; o="$(open_count)"
  if [ "$t" -ge $((before + 900)) ] && [ "$o" -ge 1 ]; then ok=1; break; fi
  sleep 0.2
done
t1="$(now)"
echo "chart total after:  $(total), open incidents: $(open_count)"
printf 'seconds from POST to chart update and incident card: %.1f\n' "$(echo "$t1 - $t0" | bc -l 2>/dev/null || python -c "print($t1-$t0)")"
curl -fsS "$WEB/api/incidents"; echo
if [ "$ok" = 1 ]; then echo "RESULT: chart and incident updated within 10 s"; else echo "RESULT: FAILED"; exit 1; fi

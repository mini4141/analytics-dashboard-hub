#!/usr/bin/env bash
# Run every local test layer. Reports go to $TEST_OUT (default proof/phase1-local/tests). Exits non-zero on the first failure.
#   1 type check and Vitest   2 Go unit test   3 Storybook visual snapshots   4 Playwright dashboard flow (needs the stack)
set -euo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT"
load_env
OUT="${TEST_OUT:-proof/phase1-local/tests}"
mkdir -p "$OUT"
export PW_CHANNEL="${PW_CHANNEL-chrome}" PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
[ -d web/node_modules ] || (cd web && npm ci --no-audit --no-fund >/dev/null)

echo "== layer 1: tsc and Vitest component tests (Redux slice, Zustand store, shared components)"
(cd web && npm run lint && npm test) 2>&1 | tee "$OUT/vitest.txt" | tail -8

echo "== layer 2: Go vet and unit test (threshold rule)"
go_c sh -c "go vet ./... && go test ./... -v" 2>&1 | tee "$OUT/go-test.txt" | tail -4

echo "== layer 3: Storybook build and visual snapshots"
(cd web && npm run build-storybook >/dev/null 2>&1 && JUNIT_OUT="$(winpath "$ROOT")/$OUT/storybook-junit.xml" npm run test:visual) 2>&1 | tee "$OUT/storybook.txt" | tail -4

echo "== stack"
"$ROOT/scripts/dev-up.sh"

echo "== layer 4: Playwright (1,000 events to the Go ingest service, chart and incident card, filter refetch)"
(cd web && JUNIT_OUT="$(winpath "$ROOT")/$OUT/e2e-junit.xml" npm run test:e2e) 2>&1 | tee "$OUT/e2e.txt" | tail -5
echo "ALL LAYERS GREEN"

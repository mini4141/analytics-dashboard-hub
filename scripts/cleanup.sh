#!/usr/bin/env bash
# Remove everything this project created on the machine (matched by the compose project and label `adh`). Keeps source, proof and docs.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT"
dc down -v --remove-orphans 2>/dev/null
docker ps -aq --filter label=project=adh | xargs -r docker rm -f
docker volume rm adh-gomod 2>/dev/null
for i in $(docker image ls --format '{{.Repository}}:{{.Tag}}' | grep -E '^(adh-|analytics-dashboard-hub|[a-z0-9.-]+\.azurecr\.io/adh-)'); do docker rmi -f "$i"; done
for i in postgres:16.4-alpine clickhouse/clickhouse-server:24.8-alpine golang:1.23-alpine alpine:3.20 node:20-alpine; do docker rmi "$i" 2>/dev/null; done
docker builder prune -f
rm -rf web/node_modules web/.next web/storybook-static web/test-results web/tsconfig.tsbuildinfo web/next-env.d.ts panel/node_modules panel/dist infra/.terraform infra/terraform.tfstate* infra/.terraform.lock.hcl.bak .local
rm -f web/public/incident-panel.js
echo cleaned

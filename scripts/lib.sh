#!/usr/bin/env bash
# Shared settings. Source this file.
export MSYS_NO_PATHCONV=1
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
winpath() { cygpath -m "$1" 2>/dev/null || echo "$1"; }  # native Windows tools need C:/ paths
export COMPOSE_PROJECT_NAME=adh
SLUG=analytics-dashboard-hub
RG=rg-$SLUG
LOCATION=southeastasia
export TF_IN_AUTOMATION=1
# npm and the Terraform plugin cache live inside the repo (.local, gitignored) so a run leaves nothing behind on the machine.
export npm_config_cache="$(winpath "$ROOT")/.local/npm-cache"
export TF_PLUGIN_CACHE_DIR="$(winpath "$ROOT")/.local/tf-plugin-cache"
mkdir -p "$ROOT/.local/tf-plugin-cache"
tf() { terraform -chdir="$(winpath "$ROOT")/infra" "$@"; }
tfout() { tf output -raw "$1"; }
dc() { docker compose -f "$(winpath "$ROOT")/docker-compose.yml" --env-file "$(winpath "$ROOT")/.env" "$@"; }
# Go in a Linux container; the module cache is the named volume adh-gomod, removed by scripts/cleanup.sh.
go_c() { docker run --rm --label project=adh -v "$(winpath "$ROOT")/ingest:/src" -v adh-gomod:/go/pkg/mod -w //src golang:1.23-alpine "$@"; }
load_env() { [ -f "$ROOT/.env" ] || cp "$ROOT/.env.example" "$ROOT/.env"; }
az_sub() { az account show --query id -o tsv; }

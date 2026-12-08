#!/usr/bin/env bash
# Phase 2: deploy to Azure from this PC. terraform (registry first), push images, terraform (rest), Storybook to Blob, smoke test.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT"
load_env
mkdir -p .local
az account show >/dev/null || { echo "az login needed"; exit 1; }
SUB="$(az_sub)"
export ARM_SUBSCRIPTION_ID="$SUB" TF_VAR_subscription_id="$SUB"
[ -f .local/cloud-start.txt ] || date -u +%Y-%m-%dT%H:%M:%SZ > .local/cloud-start.txt
echo "cloud window started $(cat .local/cloud-start.txt)"

echo "== 1. terraform: resource group and registry"
tf init -input=false >/dev/null
tf apply -auto-approve -input=false -target=azurerm_container_registry.acr

ACR="$(tfout acr_name)"; LOGIN="$(tfout acr_login_server)"
TAG="${IMAGE_TAG:-v1}"
echo "== 2. images to $LOGIN"
dc build web ingest
az acr login --name "$ACR" --subscription "$SUB" >/dev/null
for img in adh-web adh-ingest; do
  docker tag "$img:local" "$LOGIN/$img:$TAG"
  docker push "$LOGIN/$img:$TAG" | tail -1
done

echo "== 3. terraform: everything else (network, Postgres, storage, Container Apps)"
tf apply -auto-approve -input=false -var "image_tag=$TAG"

WEB="$(tfout web_url)"; ING="$(tfout ingest_url)"; SB="$(tfout storybook_url)"; ST="$(tfout storage_account)"
echo "== 4. Storybook static build to Blob static website"
[ -d web/storybook-static ] || (cd web && npm ci --no-audit --no-fund >/dev/null && npm run build-storybook >/dev/null 2>&1)
KEY="$(az storage account keys list -n "$ST" -g "$RG" --subscription "$SUB" --query '[0].value' -o tsv)"
az storage blob upload-batch -s "$(winpath "$ROOT")/web/storybook-static" -d '$web' --account-name "$ST" --account-key "$KEY" --overwrite -o none
unset KEY
cat > .local/cloud.env <<ENV
WEB_URL=$WEB
INGEST_URL=$ING
STORYBOOK_URL=$SB
ENV

echo "== 5. wait for the apps (ingest migrates and seeds on start)"
for i in $(seq 1 90); do
  curl -fsS "$ING/healthz" >/dev/null 2>&1 && curl -fsS "$WEB/api/series" 2>/dev/null | grep -q '"total":[1-9]' && break; sleep 5
done
curl -fsS "$WEB/api/series" | grep -q '"total":[1-9]' || { echo "stack did not come up"; exit 1; }
echo "== 6. smoke test: 1,000 events on Azure"
scripts/smoke.sh "$WEB" "$ING" | tee .local/smoke.txt
echo "deployed: $WEB  storybook: $SB"

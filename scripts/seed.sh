#!/usr/bin/env bash
# The Go ingest service seeds three hours of demo events on start (SEED=true). Run this to restart it and re-check.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
dc restart ingest

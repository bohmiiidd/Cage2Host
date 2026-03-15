#!/usr/bin/env bash

set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$BASE_DIR/core/utils.sh"

reset_routes_conf
scan_auto_scripts
scan_modules
scan_exploits

echo "[DONE] Routing table is ready in config/routes.conf"

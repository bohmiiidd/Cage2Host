#!/usr/bin/env bash

set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME_FILE="$BASE_DIR/themes/theme.sh"
ROUTES_FILE="$BASE_DIR/config/routes.conf"

if [[ ! -f "$ROUTES_FILE" ]]; then
    error "Missing routing table: $ROUTES_FILE"
    hint "Please run: make install"
    hint "Or:   ./start.sh --reset-modules"
    exit 1
fi

if [[ ! -f "$THEME_FILE" ]]; then
    error "Missing theme script: $THEME_FILE"
    hint "verify that the theme.sh script exists."
    exit 1
fi
source "$THEME_FILE"

MODULES=()
AUTO_MODE=()
EXPLOITS_ROUTES=()
ROUTES=()

load_routes() {
    while read -r type name route; do
        [[ -z "$type" || "$type" =~ ^# ]] && continue

        case "$type" in
            MODULE) MODULES+=("$name:$route") ;;
            AUTO)   AUTO_MODE+=("$name:$route") ;;
            XPL)    EXPLOITS_ROUTES+=("$name:$route") ;;
        esac
    done < "$ROUTES_FILE"

    ROUTES=("${MODULES[@]}" "${EXPLOITS_ROUTES[@]}" "${AUTO_MODE[@]}")
}

resolve_route() {
    local name="$1"
    local entry key value candidate resolved

    for entry in "${ROUTES[@]}"; do
        key="${entry%%:*}"
        value="${entry#*:}"

        if [[ "$key" != "$name" ]]; then
            continue
        fi

        candidate="$BASE_DIR/$value"
        resolved=""

        if command -v realpath >/dev/null 2>&1; then
            resolved=$(realpath -m -- "$candidate" 2>/dev/null || true)
        elif command -v readlink >/dev/null 2>&1; then
            resolved=$(readlink -f -- "$candidate" 2>/dev/null || true)
        else
            resolved="$candidate"
        fi

        if [[ -n "$resolved" && ( "$resolved" == "$BASE_DIR" || "$resolved" == "$BASE_DIR/"* ) && -f "$resolved" ]]; then
            echo "$resolved"
            return 0
        fi
    done

    return 1
}

load_routes

#!/usr/bin/env bash

set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN="$BASE_DIR/core/main.sh"
UTILITY="$BASE_DIR/utility/utility.sh"

RED="\033[1;31m"
GRN="\033[1;32m"
YLW="\033[1;33m"
RST="\033[0m"
ORG="\033[1;33m"

error()   { echo -e "${RED}[✖ ERROR]${RST} $1"; }
info()    { echo -e "${YLW}[ℹ INFO]${RST} $1"; }
warning() { echo -e "${ORG}[⚠ WARNING]${RST} $1"; }

show_help() {
    cat <<EOF_HELP
Usage:
  start.sh [MODE] [OPTIONS]

Modes:
  --random-mode           Run the core exploitation engine (core/main.sh)
  --utility-mode          Launch utility tools (utility/utility.sh)

Core mode options (forwarded to core/main.sh):
  --auto
  --list-modules
  --list-exploits
  --list-all
  --reset-modules
  --module <module-ID>
  --exploit <exploit-ID> --confirm

Examples:
  start.sh --random-mode --list-modules
  start.sh --auto
  start.sh --utility-mode --vuln socket --cmd "id"
EOF_HELP
}

run_main() {
    if [[ ! -x "$MAIN" ]]; then
        error "main.sh not found or not executable: $MAIN"
        exit 1
    fi
    "$MAIN" "$@"
}

run_utility() {
    if [[ ! -x "$UTILITY" ]]; then
        error "utility.sh not found or not executable: $UTILITY"
        exit 1
    fi
    "$UTILITY" "$@"
}

if [[ $# -lt 1 ]]; then
    show_help
    exit 1
fi

MODE="$1"
shift || true

case "$MODE" in
    --random-mode)
        info "Launching RANDOM MODE (core/main.sh)"
        run_main "$@"
        ;;

    --utility-mode)
        info "Launching UTILITY MODE (utility/utility.sh)"
        run_utility "$@"
        ;;

    --auto|--list-modules|--list-exploits|--list-all|--reset-modules|--module|--exploit)
        warning "Using direct core option '$MODE'. Consider '--random-mode $MODE ...' for clarity."
        info "Launching RANDOM MODE (core/main.sh)"
        run_main "$MODE" "$@"
        ;;

    -h|--help)
        show_help
        ;;

    *)
        error "Unknown mode: $MODE"
        show_help
        exit 1
        ;;
esac

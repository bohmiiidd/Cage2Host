#!/usr/bin/env bash
# Backward-compat wrapper (legacy typo name)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/check-proc-sys-escape.sh" "$@"

#!/usr/bin/env bash
# Backward-compat wrapper (legacy mixed-case name)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/namespace-mapping.sh" "$@"

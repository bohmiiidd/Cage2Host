#!/usr/bin/env bash

set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROUTES_FILE="$BASE_DIR/config/routes.conf"

generate_xpl_id() {
    local last_id
    local next

    last_id=$(grep '^XPL' "$ROUTES_FILE" | tail -n1 | awk '{print $2}' | sed 's/XPL-//' || true)

    if [[ -z "$last_id" ]]; then
        echo "XPL-001"
    else
        next=$(printf "%03d" $((10#$last_id + 1)))
        echo "XPL-$next"
    fi
}

generate_mod_id() {
    local last_id
    local next

    last_id=$(grep -E '^(MODULE|AUTO)' "$ROUTES_FILE" | tail -n1 | awk '{print $2}' | sed 's/^[A-Z]*-//' || true)

    if [[ -z "$last_id" ]]; then
        echo "MOD-001"
    else
        next=$(printf "%03d" $((10#$last_id + 1)))
        echo "MOD-$next"
    fi
}

scan_auto_scripts() {
    local auto_dir="$BASE_DIR/modules/auto-mode"
    local auto_id
    local rel_path

    echo "[INFO] Scanning auto-mode/ ..."
    [[ -d "$auto_dir" ]] || { echo "[WARN] no auto-mode directory."; return; }

    while IFS= read -r file; do
        local name
        name=$(basename "$file")

        case "$name" in
            check_proc_sys_scape.sh|nameSPACE-mapping.sh)
                echo "[SKIP] Ignoring legacy alias: $name"
                continue
                ;;
        esac

        auto_id=$(generate_mod_id)
        rel_path="modules/auto-mode/$name"

        echo "AUTO $auto_id $rel_path" >> "$ROUTES_FILE"
        echo "[OK] Added AUTO ($auto_id): $rel_path"
    done < <(
        find "$auto_dir" -maxdepth 1 -type f             ! -path '*/bin/*'             \( -name '*.sh' -o -name '*.py' -o -name '*.pl'             -o -name '*.rb' -o -name '*.php' -o -name '*.js'             -o -name '*.go' -o -perm -111 \) | sort
    )
}


scan_modules() {
    local filename
    local module_id
    local rel_path
    local module_name

    echo "[INFO] Scanning modules/ ..."

    echo "[INFO] Scanning modules/ for standalone scripts ..."
    while IFS= read -r file; do
        filename=$(basename "$file")
        [[ "$filename" == "bin" ]] && continue

        module_id=$(generate_mod_id)
        rel_path="modules/$filename"

        echo "MODULE $module_id $rel_path" >> "$ROUTES_FILE"
        echo "[OK] Added MODULE ($module_id): $rel_path"
    done < <(
        find "$BASE_DIR/modules" -maxdepth 1 -type f \
            \( -name '*.sh' -o -name '*.py' -o -name '*.pl' \
            -o -name '*.rb' -o -name '*.php' -o -name '*.js' \
            -o -name '*.go' -o -perm -111 \)
    )

    echo "[INFO] Scanning modules/* directories ..."
    for dir in "$BASE_DIR/modules/"*; do
        [[ -d "$dir" ]] || continue

        module_name=$(basename "$dir")

        if [[ "$module_name" == "bin" ]]; then
            echo "[SKIP] Ignoring modules/bin/"
            continue
        fi

        if [[ "$module_name" == "auto-mode" ]]; then
            echo "[SKIP] Ignoring modules/auto-mode/ (handled by scan_auto_scripts)"
            continue
        fi

        while IFS= read -r file; do
            module_id=$(generate_mod_id)
            rel_path="modules/$module_name/$(basename "$file")"

            echo "MODULE $module_id $rel_path" >> "$ROUTES_FILE"
            echo "[OK] Added MODULE ($module_id): $rel_path"
        done < <(
            find "$dir" -maxdepth 1 -type f \
                \( -name '*.sh' -o -name '*.py' -o -name '*.pl' \
                -o -name '*.rb' -o -name '*.php' -o -name '*.js' \
                -o -name '*.go' -o -perm -111 \)
        )
    done
}

scan_exploits() {
    local filename
    local xpl_id

    echo "[INFO] Scanning bin/ for exploits ..."

    for file in "$BASE_DIR/bin/"*.sh; do
        [[ -f "$file" ]] || continue

        filename=$(basename "$file")
        xpl_id=$(generate_xpl_id)

        echo "XPL $xpl_id bin/$filename" >> "$ROUTES_FILE"
        echo "[OK] Added EXPLOIT: $xpl_id ($filename)"
    done
}

reset_routes_conf() {
    cat > "$ROUTES_FILE" <<EOF_ROUTES
# Auto-generated routing table
# DO NOT EDIT MANUALLY

EOF_ROUTES
    echo "[INFO] Reset routes.conf"
}

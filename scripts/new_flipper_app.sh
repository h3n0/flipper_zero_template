#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  ./scripts/new_flipper_app.sh [--no-bootstrap] [--skip-update] DEST_DIR APP_ID "Display Name"

Examples:
  ./scripts/new_flipper_app.sh ../flipper_signal_lab signal_lab "Signal Lab"
  ./scripts/new_flipper_app.sh --no-bootstrap ../flipper_notes notes_tool "Notes Tool"

Options:
  --no-bootstrap  Skip local .venv creation and ufbt installation.
  --skip-update   Skip `ufbt update` after bootstrap.
  -h, --help      Show this help.
EOF
}

fail() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}

escape_sed_replacement() {
    printf '%s' "$1" | sed 's/[\\/&]/\\&/g'
}

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
template_dir="$repo_root/template"

bootstrap=true
run_update=true

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-bootstrap)
            bootstrap=false
            shift
            ;;
        --skip-update)
            run_update=false
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -* )
            fail "Unknown option: $1"
            ;;
        *)
            break
            ;;
    esac
done

[[ $# -eq 3 ]] || {
    usage >&2
    exit 1
}

dest_dir="$1"
requested_app_id="$2"
display_name="$3"

app_id="$(printf '%s' "$requested_app_id" | tr '[:upper:]- ' '[:lower:]__' | tr -cd 'a-z0-9_')"
[[ -n "$app_id" ]] || fail "APP_ID must contain at least one letter or number"
[[ "$app_id" =~ ^[a-z][a-z0-9_]*$ ]] || fail "APP_ID must start with a letter and only contain lowercase letters, digits, or underscores"

if [[ "$app_id" != "$requested_app_id" ]]; then
    printf 'Normalized APP_ID from "%s" to "%s"\n' "$requested_app_id" "$app_id"
fi

[[ -d "$template_dir" ]] || fail "Template directory not found: $template_dir"
[[ ! -e "$dest_dir" ]] || fail "Destination already exists: $dest_dir"

mkdir -p "$dest_dir"

app_id_escaped="$(escape_sed_replacement "$app_id")"
display_name_escaped="$(escape_sed_replacement "$display_name")"
entry_point_escaped="$(escape_sed_replacement "${app_id}_app")"

render_template() {
    local src="$1"
    local dst="$2"

    sed \
        -e "s/__APP_ID__/$app_id_escaped/g" \
        -e "s/__APP_NAME__/$display_name_escaped/g" \
        -e "s/__APP_ENTRY_POINT__/$entry_point_escaped/g" \
        "$src" > "$dst"
}

render_template "$template_dir/application.fam.in" "$dest_dir/application.fam"
render_template "$template_dir/app.c.in" "$dest_dir/${app_id}.c"
render_template "$template_dir/README.md.in" "$dest_dir/README.md"
cp "$template_dir/gitignore.in" "$dest_dir/.gitignore"

if "$bootstrap"; then
    command -v python3 >/dev/null 2>&1 || fail "python3 is required for bootstrap"

    python3 -m venv "$dest_dir/.venv"
    "$dest_dir/.venv/bin/pip" install --upgrade pip ufbt

    if "$run_update"; then
        "$dest_dir/.venv/bin/ufbt" update
    fi
fi

printf '\nCreated Flipper Zero project at %s\n' "$dest_dir"
printf 'App ID: %s\n' "$app_id"
printf 'Display name: %s\n' "$display_name"

if "$bootstrap"; then
    printf 'Build with: %s\n' "$dest_dir/.venv/bin/ufbt"
else
    printf 'Bootstrap skipped. Create a local environment later with python3 -m venv .venv and pip install ufbt.\n'
fi

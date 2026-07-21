#!/usr/bin/env bash

set -euo pipefail

APP_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 &&
    pwd -P
)"
MARKER="$APP_ROOT/.open360-installation"
VERSION_FILE="$APP_ROOT/VERSION"
OPEN360_VERSION="development"

if [[ -r "$VERSION_FILE" ]]; then
    OPEN360_VERSION="$(<"$VERSION_FILE")"
fi

usage() {
    cat <<USAGE
Usage: $(basename "$0")

Remove the installed Open360 application and command launchers.
Configuration and user data are deliberately preserved.

Options:
  --version    Show the Open360 version
  -h, --help   Show this help
USAGE
}

case "${1:-}" in
    "")
        ;;
    --version)
        printf 'Open360 %s\n' "$OPEN360_VERSION"
        exit 0
        ;;
    -h|--help)
        usage
        exit 0
        ;;
    *)
        echo "Open360 uninstaller: unknown option: $1" >&2
        exit 1
        ;;
esac

[[ -f "$MARKER" ]] || {
    echo "Open360 uninstaller: installation marker is missing: $MARKER" >&2
    echo "Refusing to remove an unrecognised directory." >&2
    exit 1
}

metadata_value() {
    local key="$1"
    awk -F '\t' -v wanted="$key" '$1 == wanted { print $2; exit }' "$MARKER"
}

BIN_DIR="$(metadata_value bin_dir)"
CONFIG_PATH="$(metadata_value config_path)"
DATA_ROOT="$(metadata_value data_root)"

[[ -n "$BIN_DIR" ]] || {
    echo "Open360 uninstaller: installation metadata is incomplete." >&2
    exit 1
}

commands=(
    open360
    open360-config
    open360-gallery
    open360-mount
    open360-status
    open360-stitch
    open360-sync
    open360-view
    open360-uninstall
)

for command_name in "${commands[@]}"; do
    launcher="$BIN_DIR/$command_name"

    if [[ -f "$launcher" ]] &&
       grep -Fqx "# Open360 launcher: $APP_ROOT" "$launcher"
    then
        rm -f -- "$launcher"
    fi
done

rm -rf -- "$APP_ROOT"

printf 'Open360 %s uninstalled.\n' "$OPEN360_VERSION"
printf 'Preserved configuration: %s\n' "${CONFIG_PATH:-unknown}"
printf 'Preserved user data:     %s\n' "${DATA_ROOT:-unknown}"

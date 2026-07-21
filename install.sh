#!/usr/bin/env bash

set -euo pipefail

SOURCE_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 &&
    pwd -P
)"
VERSION_FILE="$SOURCE_ROOT/VERSION"

[[ -r "$VERSION_FILE" ]] || {
    echo "Open360 installer: VERSION file is missing." >&2
    exit 1
}

OPEN360_VERSION="$(<"$VERSION_FILE")"

XDG_DATA_BASE="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_CONFIG_BASE="${XDG_CONFIG_HOME:-$HOME/.config}"

APP_ROOT="$XDG_DATA_BASE/open360/app"
BIN_DIR="$HOME/.local/bin"
DATA_ROOT="$HOME/Pictures/Open360"
CONFIG_PATH="$XDG_CONFIG_BASE/open360/config.toml"
CREATE_CONFIG="yes"

usage() {
    cat <<USAGE
Usage: $(basename "$0") [options]

Install Open360 for the current user.

Options:
  --app-root DIR   Application installation directory
                   (default: $APP_ROOT)
  --bin-dir DIR    Command-launcher directory
                   (default: $BIN_DIR)
  --data-root DIR  Originals, panoramas, logs and gallery directory
                   (default: $DATA_ROOT)
  --config FILE    Configuration file written or reused by launchers
                   (default: $CONFIG_PATH)
  --no-config      Do not create a configuration file
  --version        Show the Open360 version
  -h, --help       Show this help

Existing Open360 data and configuration are preserved during upgrades.
USAGE
}

fail() {
    echo "Open360 installer: $*" >&2
    exit 1
}

resolve_paths() {
    python3 - "$@" <<'PYEOF'
import os
import sys
from pathlib import Path

for argument in sys.argv[1:]:
    value = os.path.expandvars(os.path.expanduser(argument))
    print(Path(value).resolve())
PYEOF
}

toml_quote() {
    local value="$1"
    value="${value//\\/\\\\}"
    value="${value//\"/\\\"}"
    printf '"%s"' "$value"
}

path_is_within() {
    local child="$1"
    local parent="$2"

    if [[ "$parent" == "/" ]]; then
        [[ "$child" == /* ]]
    else
        [[ "$child" == "$parent" || "$child" == "$parent/"* ]]
    fi
}

paths_overlap() {
    path_is_within "$1" "$2" || path_is_within "$2" "$1"
}

reject_control_characters() {
    local label="$1"
    local value="$2"

    case "$value" in
        *$'\n'*|*$'\r'*|*$'\t'*)
            fail "$label cannot contain tabs or newlines"
            ;;
    esac
}


while [[ $# -gt 0 ]]; do
    case "$1" in
        --app-root)
            [[ $# -ge 2 ]] || fail "--app-root requires a directory"
            APP_ROOT="$2"
            shift 2
            ;;
        --bin-dir)
            [[ $# -ge 2 ]] || fail "--bin-dir requires a directory"
            BIN_DIR="$2"
            shift 2
            ;;
        --data-root)
            [[ $# -ge 2 ]] || fail "--data-root requires a directory"
            DATA_ROOT="$2"
            shift 2
            ;;
        --config)
            [[ $# -ge 2 ]] || fail "--config requires a file"
            CONFIG_PATH="$2"
            shift 2
            ;;
        --no-config)
            CREATE_CONFIG="no"
            shift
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
            fail "unknown option: $1"
            ;;
    esac
done

command -v python3 >/dev/null 2>&1 ||
    fail "Python 3.11 or newer is required"

python3 -c 'import sys; raise SystemExit(sys.version_info < (3, 11))' ||
    fail "Python 3.11 or newer is required"

reject_control_characters "application root" "$APP_ROOT"
reject_control_characters "launcher directory" "$BIN_DIR"
reject_control_characters "data root" "$DATA_ROOT"
reject_control_characters "configuration path" "$CONFIG_PATH"

mapfile -t resolved_paths < <(
    resolve_paths "$APP_ROOT" "$BIN_DIR" "$DATA_ROOT" "$CONFIG_PATH"
)

(( ${#resolved_paths[@]} == 4 )) ||
    fail "could not resolve installation paths"

APP_ROOT="${resolved_paths[0]}"
BIN_DIR="${resolved_paths[1]}"
DATA_ROOT="${resolved_paths[2]}"
CONFIG_PATH="${resolved_paths[3]}"

reject_control_characters "resolved application root" "$APP_ROOT"
reject_control_characters "resolved launcher directory" "$BIN_DIR"
reject_control_characters "resolved data root" "$DATA_ROOT"
reject_control_characters "resolved configuration path" "$CONFIG_PATH"

[[ "$APP_ROOT" != "/" ]] || fail "refusing to install into /"
[[ "$APP_ROOT" != "$HOME" ]] || fail "refusing to replace the home directory"

paths_overlap "$APP_ROOT" "$SOURCE_ROOT" &&
    fail "application root must not overlap the source directory"

paths_overlap "$APP_ROOT" "$DATA_ROOT" &&
    fail "application root and data root must not overlap"

path_is_within "$CONFIG_PATH" "$APP_ROOT" &&
    fail "configuration file must not be inside the application root"

path_is_within "$BIN_DIR" "$APP_ROOT" &&
    fail "launcher directory must not be inside the application root"

required_source_paths=(
    VERSION
    LICENSE
    THIRD_PARTY_NOTICES.md
    README.md
    CHANGELOG.md
    bin
    config
    docs
    gallery/index.html
    gallery/UPSTREAM.md
    gallery/jscss/COPYING
    gallery/jscss/open360.css
    gallery/jscss/open360.js
    gallery/jscss/pannellum.css
    gallery/jscss/pannellum.js
    lib
    open360lib
    providers
    vendor
    uninstall.sh
)

for relative in "${required_source_paths[@]}"; do
    [[ -e "$SOURCE_ROOT/$relative" ]] ||
        fail "release file is missing: $relative"
done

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

app_parent="$(dirname -- "$APP_ROOT")"
mkdir -p "$app_parent" "$BIN_DIR"

for command_name in "${commands[@]}"; do
    launcher="$BIN_DIR/$command_name"

    if [[ -e "$launcher" ]]; then
        [[ -f "$launcher" ]] ||
            fail "launcher path exists and is not a file: $launcher"

        grep -Fqx "# Open360 launcher: $APP_ROOT" "$launcher" ||
            fail "refusing to replace an unrelated command: $launcher"
    fi
done

stage="$(mktemp -d -- "$app_parent/.open360-install.XXXXXX")"
launcher_backup="$(mktemp -d -- "$app_parent/.open360-launchers.XXXXXX")"
backup="${APP_ROOT}.backup.$$"
old_saved="no"
app_installed="no"
launchers_started="no"
config_created="no"
installation_complete="no"

clean_up() {
    local status=$?

    [[ -z "$stage" ]] || rm -rf -- "$stage"

    if (( status != 0 )) && [[ "$installation_complete" != "yes" ]]; then
        if [[ "$launchers_started" == "yes" ]]; then
            for command_name in "${commands[@]}"; do
                launcher="$BIN_DIR/$command_name"

                if [[ -e "$launcher_backup/$command_name" ]]; then
                    mv -f -- "$launcher_backup/$command_name" "$launcher" || true
                elif [[ -f "$launcher" ]] &&
                     grep -Fqx "# Open360 launcher: $APP_ROOT" "$launcher"
                then
                    rm -f -- "$launcher"
                fi
            done
        fi

        if [[ "$app_installed" == "yes" ]]; then
            rm -rf -- "$APP_ROOT"
        fi

        if [[ "$old_saved" == "yes" && -e "$backup" ]]; then
            mv -- "$backup" "$APP_ROOT" || true
        fi

        if [[ "$config_created" == "yes" ]]; then
            rm -f -- "$CONFIG_PATH"
        fi
    fi

    rm -rf -- "$launcher_backup"
    return "$status"
}
trap clean_up EXIT

mkdir -p "$stage/gallery/jscss"

for relative in \
    VERSION LICENSE THIRD_PARTY_NOTICES.md README.md CHANGELOG.md \
    bin config docs lib open360lib providers vendor uninstall.sh
do
    cp -a -- "$SOURCE_ROOT/$relative" "$stage/$relative"
done

cp -a -- \
    "$SOURCE_ROOT/gallery/index.html" \
    "$SOURCE_ROOT/gallery/UPSTREAM.md" \
    "$stage/gallery/"

for asset in COPYING open360.css open360.js pannellum.css pannellum.js; do
    cp -a -- \
        "$SOURCE_ROOT/gallery/jscss/$asset" \
        "$stage/gallery/jscss/$asset"
done

find "$stage" -type d -name '__pycache__' -prune -exec rm -rf {} +
find "$stage" -type f -name '*.py[co]' -delete

printf 'version\t%s\n' "$OPEN360_VERSION" > "$stage/.open360-installation"
printf 'bin_dir\t%s\n' "$BIN_DIR" >> "$stage/.open360-installation"
printf 'config_path\t%s\n' "$CONFIG_PATH" >> "$stage/.open360-installation"
printf 'data_root\t%s\n' "$DATA_ROOT" >> "$stage/.open360-installation"

[[ -x "$stage/bin/open360" ]] ||
    fail "staged main command is not executable"
[[ -x "$stage/uninstall.sh" ]] ||
    fail "staged uninstaller is not executable"

if [[ -e "$APP_ROOT" ]]; then
    [[ -f "$APP_ROOT/.open360-installation" ]] ||
        fail "existing application directory is not an Open360 user installation: $APP_ROOT"

    [[ ! -e "$backup" ]] ||
        fail "temporary backup path already exists: $backup"

    mv -- "$APP_ROOT" "$backup"
    old_saved="yes"
fi

mv -- "$stage" "$APP_ROOT"
stage=""
app_installed="yes"

if [[ "$CREATE_CONFIG" == "yes" && ! -e "$CONFIG_PATH" ]]; then
    mkdir -p "$(dirname -- "$CONFIG_PATH")"
    config_tmp="${CONFIG_PATH}.tmp.$$"

    {
        echo "# Open360 user configuration"
        echo
        echo "[storage]"
        printf 'root = %s\n' "$(toml_quote "$DATA_ROOT")"
        echo
        echo "[source]"
        echo 'provider = "auto"'
        echo
        echo "[viewer]"
        echo 'host = "127.0.0.1"'
        echo 'port = 8000'
        echo 'auto_open = true'
    } > "$config_tmp"

    chmod 0600 "$config_tmp"
    mv -- "$config_tmp" "$CONFIG_PATH"
    config_created="yes"
fi

if [[ -e "$CONFIG_PATH" ]]; then
    resolved_data_root="$(
        OPEN360_CONFIG="$CONFIG_PATH" \
            "$APP_ROOT/bin/open360-config" get storage.root
    )" || fail "installed configuration could not be resolved"

    mkdir -p -- \
        "$resolved_data_root/originals" \
        "$resolved_data_root/panoramas" \
        "$resolved_data_root/logs" \
        "$resolved_data_root/gallery"
else
    resolved_data_root="not configured"
fi

for command_name in "${commands[@]}"; do
    launcher="$BIN_DIR/$command_name"
    if [[ -e "$launcher" ]]; then
        cp -a -- "$launcher" "$launcher_backup/$command_name"
    fi
done

install_launcher() {
    local name="$1"
    local target="$2"
    local destination="$BIN_DIR/$name"
    local temporary="$BIN_DIR/.${name}.tmp.$$"
    local quoted_target
    local quoted_config

    printf -v quoted_target '%q' "$target"
    printf -v quoted_config '%q' "$CONFIG_PATH"

    cat > "$temporary" <<LAUNCHER
#!/usr/bin/env bash
# Open360 launcher: $APP_ROOT
export OPEN360_CONFIG=$quoted_config
exec $quoted_target "\$@"
LAUNCHER

    chmod 0755 "$temporary"
    mv -f -- "$temporary" "$destination"
}

launchers_started="yes"

for command_name in "${commands[@]}"; do
    if [[ "$command_name" == "open360-uninstall" ]]; then
        target="$APP_ROOT/uninstall.sh"
    else
        target="$APP_ROOT/bin/$command_name"
    fi

    install_launcher "$command_name" "$target"
done

if [[ "$old_saved" == "yes" ]]; then
    rm -rf -- "$backup"
fi

installation_complete="yes"

printf '\nOpen360 %s installed\n' "$OPEN360_VERSION"
printf 'Application: %s\n' "$APP_ROOT"
printf 'Commands:    %s\n' "$BIN_DIR"
printf 'Config:      %s%s\n' \
    "$CONFIG_PATH" \
    "$([[ "$config_created" == "yes" ]] && echo ' (created)' || true)"
printf 'Data:        %s\n' "$resolved_data_root"

case ":$PATH:" in
    *":$BIN_DIR:"*)
        ;;
    *)
        echo
        echo "Add this directory to PATH before using the commands:"
        echo "    $BIN_DIR"
        ;;
esac

echo
echo "Run: open360-status"

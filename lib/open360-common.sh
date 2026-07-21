#!/usr/bin/env bash

# Shared path and configuration setup for Open360's Bash entry points.

OPEN360_LIB_DIR="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 &&
    pwd -P
)"

_open360_default_app_root="$(
    cd -- "$OPEN360_LIB_DIR/.." >/dev/null 2>&1 &&
    pwd -P
)"

if [[ -n "${OPEN360_APP_ROOT:-}" ]]; then
    OPEN360_APP_ROOT="$(readlink -f -- "$OPEN360_APP_ROOT")"
elif [[ -n "${OPEN360_ROOT:-}" ]]; then
    # OPEN360_ROOT is retained as a backward-compatible legacy override.
    OPEN360_APP_ROOT="$(readlink -f -- "$OPEN360_ROOT")"
else
    OPEN360_APP_ROOT="$_open360_default_app_root"
fi

OPEN360_CONFIG_COMMAND="$OPEN360_APP_ROOT/bin/open360-config"

if [[ ! -x "$OPEN360_CONFIG_COMMAND" ]]; then
    printf 'Open360: configuration helper is missing or not executable: %s\n' \
        "$OPEN360_CONFIG_COMMAND" >&2
    return 1 2>/dev/null || exit 1
fi

open360_config_get() {
    "$OPEN360_CONFIG_COMMAND" get "$1"
}

if ! OPEN360_DATA_ROOT="$(open360_config_get storage.root)"; then
    return 1 2>/dev/null || exit 1
fi

OPEN360_ORIGINALS_DIR="$OPEN360_DATA_ROOT/originals"
OPEN360_PANORAMAS_DIR="$OPEN360_DATA_ROOT/panoramas"
OPEN360_LOG_DIR="$OPEN360_DATA_ROOT/logs"
OPEN360_MANIFEST="$OPEN360_DATA_ROOT/imported-files.tsv"

export OPEN360_APP_ROOT
export OPEN360_DATA_ROOT

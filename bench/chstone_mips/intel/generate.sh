#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MATCHAPP="${MATCHAPP_BIN:-matchapp}"
STUBS="$SCRIPT_DIR/../../../tests/hls_stubs"
SRC="$SCRIPT_DIR/chstone_mips.mt"

if ! command -v "$MATCHAPP" >/dev/null 2>&1; then
    echo "error: matchapp binary not found/executable at $MATCHAPP (set MATCHAPP_BIN to override)" >&2
    exit 1
fi

gen() {
    local out="$1"; shift
    echo "generating $out ..."
    "$MATCHAPP" -Xcc "-I$STUBS" "$SRC" -o "$SCRIPT_DIR/$out" "$@"
}

gen chstone_mips.cpp --hls=intel

gen chstone_mips_bitpack.cpp --hls=intel --bit-pack

echo "done."

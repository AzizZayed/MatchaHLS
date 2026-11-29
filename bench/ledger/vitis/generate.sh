#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MATCHAPP="${MATCHAPP_BIN:-matchapp}"
STUBS="$SCRIPT_DIR/../../../tests/hls_stubs"
SRC="$SCRIPT_DIR/ledger.mt"

if ! command -v "$MATCHAPP" >/dev/null 2>&1; then
    echo "error: matchapp binary not found/executable at $MATCHAPP (set MATCHAPP_BIN to override)" >&2
    exit 1
fi

gen() {
    local out="$1"; shift
    echo "generating $out ..."
    "$MATCHAPP" -Xcc "-I$STUBS" "$SRC" -o "$SCRIPT_DIR/$out" "$@"
}

gen ledger.cpp --hls=vitis

gen ledger_bitpack.cpp --hls=vitis --bit-pack

gen ledger_matchopt2.cpp   --sink-hoist=match --max-fan-in=2
gen ledger_matchopt3.cpp   --sink-hoist=match --max-fan-in=3
gen ledger_matchoptmax.cpp --sink-hoist=match --max-fan-in=99

gen ledger_opt2.cpp --hls=vitis --bit-pack --sink-hoist=all --max-fan-in=2
gen ledger_opt3.cpp --hls=vitis --bit-pack --sink-hoist=all --max-fan-in=3

echo "done."

#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MATCHAPP="${MATCHAPP_BIN:-matchapp}"
STUBS="$SCRIPT_DIR/../../../tests/hls_stubs"
SRC="$SCRIPT_DIR/calc.mt"

if ! command -v "$MATCHAPP" >/dev/null 2>&1; then
    echo "error: matchapp binary not found/executable at $MATCHAPP (set MATCHAPP_BIN to override)" >&2
    exit 1
fi

gen() {
    local out="$1"; shift
    echo "generating $out ..."
    "$MATCHAPP" -Xcc "-I$STUBS" "$SRC" -o "$SCRIPT_DIR/$out" "$@"
}

gen calc_bitpack.cpp --hls=intel --bit-pack

gen calc_matchopt2.cpp   --sink-hoist=match --max-fan-in=2
gen calc_matchopt3.cpp   --sink-hoist=match --max-fan-in=3
gen calc_matchoptmax.cpp --sink-hoist=match --max-fan-in=99

gen calc_opt2.cpp --hls=intel --bit-pack --sink-hoist=all --max-fan-in=2
gen calc_opt3.cpp --hls=intel --bit-pack --sink-hoist=all --max-fan-in=3
gen calc_opt4.cpp --hls=intel --bit-pack --sink-hoist=all --max-fan-in=4
gen calc_opt6.cpp --hls=intel --bit-pack --sink-hoist=all --max-fan-in=6
gen calc_opt8.cpp --hls=intel --bit-pack --sink-hoist=all --max-fan-in=8

echo "done."

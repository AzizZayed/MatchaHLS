#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MATCHAPP="${MATCHAPP_BIN:-matchapp}"
STUBS="$SCRIPT_DIR/../../../tests/hls_stubs"

if ! command -v "$MATCHAPP" >/dev/null 2>&1; then
    echo "error: matchapp binary not found/executable at $MATCHAPP (set MATCHAPP_BIN to override)" >&2
    exit 1
fi

gen() {
    local src="$1" out="$2"; shift 2
    echo "generating $out ..."
    "$MATCHAPP" -Xcc "-I$STUBS" "$SCRIPT_DIR/$src" -o "$SCRIPT_DIR/$out" "$@"
}

fanins() {
    local k=$1 n=2
    while [ "$n" -le "$k" ]; do
        echo "$n"
        n=$((n * 2))
    done
}

for k in 2 4 8 16 32 64 128 256 512; do
    gen "micro$k.mt" "micro$k.cpp" --hls=intel
    for n in $(fanins "$k"); do
        gen "micro$k.mt" "micro${k}_opt${n}.cpp" --hls=intel --bit-pack \
            --sink-hoist=all --max-fan-in="$n"
    done
done

echo "done."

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

for base in cpu_onchip cpu_offchip; do
    src="$base.mt"

    gen "$src" "${base}.cpp" --hls=intel

    gen "$src" "${base}_bitpack.cpp" --hls=intel --bit-pack

    gen "$src" "${base}_matchopt2.cpp"   --sink-hoist=match --max-fan-in=2
    gen "$src" "${base}_matchopt3.cpp"   --sink-hoist=match --max-fan-in=3
    gen "$src" "${base}_matchoptmax.cpp" --sink-hoist=match --max-fan-in=99

    gen "$src" "${base}_opt2.cpp"  --hls=intel --bit-pack --sink-hoist=all --max-fan-in=2
    gen "$src" "${base}_opt3.cpp"  --hls=intel --bit-pack --sink-hoist=all --max-fan-in=3
    gen "$src" "${base}_opt4.cpp"  --hls=intel --bit-pack --sink-hoist=all --max-fan-in=4
    gen "$src" "${base}_opt6.cpp"  --hls=intel --bit-pack --sink-hoist=all --max-fan-in=6
    gen "$src" "${base}_opt11.cpp" --hls=intel --bit-pack --sink-hoist=all --max-fan-in=11
done

echo "done."

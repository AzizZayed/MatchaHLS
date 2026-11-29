#!/usr/bin/env bash
# Runs the tests/pass and tests/fail sanity suite against the matchapp clang fork.
#
# tests/pass/*.c(pp) must compile, link, and run successfully (exit 0 throughout).
# tests/fail/*.c(pp) must be rejected by Sema/parsing; each file's leading
# "// EXPECT-ERROR: <substring>" comment (if present) must appear in stderr.
# .cpp files are compiled/checked as C++, .c files as C (Clang infers this
# from the file extension, for both the driver and -cc1).
# Every clang invocation is timeout-guarded: a parser bug that spins
# forever (we've hit real ones) must fail this suite loudly rather than
# hang it indefinitely.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -z "${MATCHAPP_CLANG:-}" ]]; then
    echo "error: set MATCHAPP_CLANG to the forked clang binary's path (a bare 'clang' on PATH would silently pick up an unrelated, unforked compiler)" >&2
    exit 1
fi
BIN="$MATCHAPP_CLANG"
TIMEOUT_SECS="${MATCHAPP_TEST_TIMEOUT:-20}"

if [[ ! -x "$BIN" ]]; then
    echo "error: clang binary not found/executable at $BIN (set MATCHAPP_CLANG to override)" >&2
    exit 1
fi

pass_count=0
fail_count=0

for f in "$SCRIPT_DIR"/pass/*.c "$SCRIPT_DIR"/pass/*.cpp; do
    [[ -e "$f" ]] || continue
    name="$(basename "$f")"
    out="/tmp/matchapp-test-$name.bin"
    extra_flags="$(grep -m1 '^// EXTRA-FLAGS: ' "$f" | sed 's/^\/\/ EXTRA-FLAGS: //')"
    if ! timeout "$TIMEOUT_SECS" "$BIN" -Xclang -fsumtype-sugar -I"$SCRIPT_DIR/hls_stubs" $extra_flags -o "$out" "$f" 2>/tmp/matchapp-test-$name.compile.log; then
        status=$?
        [[ $status -eq 124 ]] && echo "FAIL (compile TIMED OUT after ${TIMEOUT_SECS}s -- possible infinite loop) pass/$name" \
                               || echo "FAIL (compile) pass/$name"
        cat "/tmp/matchapp-test-$name.compile.log"
        fail_count=$((fail_count + 1))
        continue
    fi
    if ! timeout "$TIMEOUT_SECS" "$out" >/tmp/matchapp-test-$name.run.log 2>&1; then
        echo "FAIL (runtime) pass/$name"
        cat "/tmp/matchapp-test-$name.run.log"
        fail_count=$((fail_count + 1))
        continue
    fi
    echo "PASS pass/$name"
    pass_count=$((pass_count + 1))
done

for f in "$SCRIPT_DIR"/fail/*.c "$SCRIPT_DIR"/fail/*.cpp; do
    [[ -e "$f" ]] || continue
    name="$(basename "$f")"
    expect="$(grep -m1 '^// EXPECT-ERROR: ' "$f" | sed 's/^\/\/ EXPECT-ERROR: //')"
    extra_flags="$(grep -m1 '^// EXTRA-FLAGS: ' "$f" | sed 's/^\/\/ EXTRA-FLAGS: //')"
    stderr="$(timeout "$TIMEOUT_SECS" "$BIN" -Xclang -fsumtype-sugar -I"$SCRIPT_DIR/hls_stubs" $extra_flags -fsyntax-only "$f" 2>&1 >/dev/null)"
    status=$?
    if [[ $status -eq 124 ]]; then
        echo "FAIL (TIMED OUT after ${TIMEOUT_SECS}s -- possible infinite loop) fail/$name"
        fail_count=$((fail_count + 1))
        continue
    fi
    if [[ $status -eq 0 ]]; then
        echo "FAIL (should have been rejected) fail/$name"
        fail_count=$((fail_count + 1))
        continue
    fi
    if [[ -n "$expect" ]] && ! grep -qF -- "$expect" <<<"$stderr"; then
        echo "FAIL (wrong diagnostic) fail/$name -- expected '$expect', got:"
        echo "$stderr"
        fail_count=$((fail_count + 1))
        continue
    fi
    echo "PASS fail/$name"
    pass_count=$((pass_count + 1))
done

echo "---"
echo "$pass_count passed, $fail_count failed"
[[ $fail_count -eq 0 ]]

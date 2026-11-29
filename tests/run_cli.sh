#!/usr/bin/env bash
# Smoke-tests the `matchapp` CLI binary itself (not the `clang` fork
# directly, which is what tests/run.sh exercises). Unlike run.sh, this
# drives matchapp's own argument handling -- extension-based language
# detection, --lang override, -Xcc forwarding -- and pipes its output
# through a REAL, unmodified compiler (gcc/g++), matching how matchapp is
# actually meant to be used.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="${MATCHAPP_BIN:-matchapp}"
TIMEOUT_SECS="${MATCHAPP_TEST_TIMEOUT:-20}"

if ! command -v "$BIN" >/dev/null 2>&1; then
    echo "error: matchapp binary not found/executable at $BIN (set MATCHAPP_BIN to override)" >&2
    exit 1
fi

pass_count=0
fail_count=0

check() {
    # matchapp args and args for the real gcc/g++ verification build (e.g.
    # an -I an #include in the transpiled output still needs) are split by
    # a literal '--'.
    local name="$1" expected="$2" cc="$3"; shift 3
    local matchapp_args=() cc_args=()
    local seen_sep=0
    for a in "$@"; do
        if [[ "$a" == "--" && $seen_sep -eq 0 ]]; then
            seen_sep=1
            continue
        fi
        if [[ $seen_sep -eq 0 ]]; then matchapp_args+=("$a"); else cc_args+=("$a"); fi
    done
    local ext=c
    [[ "$cc" == g++ ]] && ext=cpp
    # gcc/g++ also dispatch on the input file's extension (same class of
    # issue matchapp itself now works around) -- give the transpiled
    # output a real extension so the *verification* compiler step doesn't
    # hit that too.
    local out_c="/tmp/matchapp-cli-test-$name.$ext"
    local bin="/tmp/matchapp-cli-test-$name.bin"
    if ! timeout "$TIMEOUT_SECS" "$BIN" "${matchapp_args[@]}" -o "$out_c" 2>"/tmp/matchapp-cli-test-$name.transpile.log"; then
        echo "FAIL (transpile) $name"
        cat "/tmp/matchapp-cli-test-$name.transpile.log"
        fail_count=$((fail_count + 1))
        return
    fi
    if ! timeout "$TIMEOUT_SECS" "$cc" "${cc_args[@]}" "$out_c" -o "$bin" 2>"/tmp/matchapp-cli-test-$name.cc.log"; then
        echo "FAIL (real-compiler build of transpiled output) $name"
        cat "/tmp/matchapp-cli-test-$name.cc.log"
        fail_count=$((fail_count + 1))
        return
    fi
    local got
    got="$(timeout "$TIMEOUT_SECS" "$bin")"
    if [[ -n "$expected" && "$got" != "$expected" ]]; then
        echo "FAIL (wrong output) $name -- expected '$expected', got '$got'"
        fail_count=$((fail_count + 1))
        return
    fi
    echo "PASS $name"
    pass_count=$((pass_count + 1))
}

# Extension-based auto-detection: a '.mt' file (not a standard C/C++
# extension) must default to C and just work, with no '-x'/'--lang'
# needed -- this is the exact regression case a real user hit.
cp "$SCRIPT_DIR/cli/basic.mt" "/tmp/matchapp-cli-basic-autodetect.mt"
check "basic_autodetect" "12.56636" gcc "/tmp/matchapp-cli-basic-autodetect.mt"
rm -f "/tmp/matchapp-cli-basic-autodetect.mt"

# --lang override: the same kind of unrecognized '.mt' extension, but
# containing C++-only syntax (namespaces), must be compilable by forcing
# the language explicitly.
cp "$SCRIPT_DIR/cli/cxx_only.mt" "/tmp/matchapp-cli-cxx-lang-override.mt"
check "cxx_lang_override" "12.56636" g++ --lang=c++ "/tmp/matchapp-cli-cxx-lang-override.mt"
rm -f "/tmp/matchapp-cli-cxx-lang-override.mt"

# Plain '.c'/'.cpp' extensions must still be auto-detected correctly (no
# regression from adding extension-based detection for the unrecognized
# case).
check "plain_c_still_works" "" gcc "$SCRIPT_DIR/pass/ctor_basic.c"
cp "$SCRIPT_DIR/cli/cxx_only.mt" "/tmp/matchapp-cli-plain-cpp.cpp"
check "plain_cpp_still_works" "12.56636" g++ "/tmp/matchapp-cli-plain-cpp.cpp"
rm -f "/tmp/matchapp-cli-plain-cpp.cpp"

# --bit-pack: forwards -fsumtype-pack-tags (the double -Xcc-forwarding
# workaround this flag needed before this was added as a first-class
# matchapp option).
check "bit_pack" "5" gcc --bit-pack "$SCRIPT_DIR/cli/bit_pack.c"

# --bitint-backend=ap (bare, no --hls): forwards -fbitint-backend=ap,
# synthesizing ap_uint<N>/ap_int<N> instead of a plain stdint.h scalar.
# matchapp's own parse needs no real header at all (it synthesizes its
# own minimal "assume it exists" declaration internally -- seeing this
# fixture never includes anything HLS-specific is the point). Bare
# --bitint-backend (unlike --hls) doesn't auto-insert an #include into
# the *output*, so the real/stand-in header is instead handed directly
# to the *verification* g++ step via its own -include, independent of
# matchapp and never seen by matchapp's parse at all.
check "bitint_backend_ap" "3" g++ --bitint-backend=ap \
    "$SCRIPT_DIR/cli/hls_no_include.c" \
    -- -include "$SCRIPT_DIR/hls_stubs/ap_int.h"

# An invalid --bitint-backend value must be rejected up front with a
# clear matchapp-level error, not silently forwarded to cc1.
if "$BIN" --bitint-backend=bogus "$SCRIPT_DIR/cli/hls_no_include.c" \
       -o /tmp/matchapp-cli-test-bad_backend.out >/tmp/matchapp-cli-test-bad_backend.log 2>&1; then
    echo "FAIL (should have been rejected) bad_backend_value"
    fail_count=$((fail_count + 1))
elif ! grep -qF "invalid --bitint-backend value" /tmp/matchapp-cli-test-bad_backend.log; then
    echo "FAIL (wrong diagnostic) bad_backend_value -- got:"
    cat /tmp/matchapp-cli-test-bad_backend.log
    fail_count=$((fail_count + 1))
else
    echo "PASS bad_backend_value"
    pass_count=$((pass_count + 1))
fi

# --hls=vitis: implies --bitint-backend=ap, the C++ language default (this
# fixture is deliberately a '.c' file, to confirm --hls overrides even an
# explicit-looking extension), AND auto-inserts '#include <ap_int.h>' at
# the top of the output -- the fixture itself never includes it.
check "hls_vitis" "3" g++ --hls=vitis \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/hls_no_include.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

# --hls=intel: implies --bitint-backend=ac and auto-inserts
# '#include "HLS/ac_int.h"' (Intel's own nested packaging convention).
check "hls_intel" "3" g++ --hls=intel \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/hls_no_include.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

# An invalid --hls value must be rejected up front, same as an invalid
# --bitint-backend value.
if "$BIN" --hls=bogus "$SCRIPT_DIR/cli/hls_no_include.c" \
       -o /tmp/matchapp-cli-test-bad_hls.out >/tmp/matchapp-cli-test-bad_hls.log 2>&1; then
    echo "FAIL (should have been rejected) bad_hls_value"
    fail_count=$((fail_count + 1))
elif ! grep -qF "invalid --hls value" /tmp/matchapp-cli-test-bad_hls.log; then
    echo "FAIL (wrong diagnostic) bad_hls_value -- got:"
    cat /tmp/matchapp-cli-test-bad_hls.log
    fail_count=$((fail_count + 1))
else
    echo "PASS bad_hls_value"
    pass_count=$((pass_count + 1))
fi

# Regression test: matchapp's internally-synthesized "assume it exists"
# stub type must be default-constructible (declaring only a converting
# constructor, with no default one, suppresses C++'s implicit default
# constructor -- so an uninitialized array/local/struct member of the
# packed sumtype's underlying type would otherwise fail to compile, even
# though it never touches matchapp's own generated casts at all). Found
# via a real user file (calc.mt) declaring 'Op prog_l[PROG_SIZE];'.
check "hls_default_construct" "3" g++ --hls=vitis \
    "$SCRIPT_DIR/cli/hls_default_construct.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

# Use-count-based match field binding: a field read 0 times is omitted
# entirely, read exactly once is inlined at that one site instead of
# declared, and read 2+ times keeps a declared local as before -- decided
# by counting real DeclRefExprs on the parsed AST (VarDecl* identity), so
# a shadowing redeclaration of a bound name is handled correctly too.
check "field_use_count" "25 16 1 100" gcc "$SCRIPT_DIR/cli/field_use_count.c"

# Structural check on the same fixture: 'w' (1 use) and the fully-unused
# src/dst/len must not appear as declared locals in the output, while
# 'radius'/'h' (2 uses each) still must.
out="/tmp/matchapp-cli-test-field_use_count_shape.c"
"$BIN" "$SCRIPT_DIR/cli/field_use_count.c" -o "$out" 2>/dev/null
if grep -qE '\b(radius|h)\b\s*=' "$out" && \
   ! grep -q 'w = s\.as\.Rect\.w' "$out" && \
   ! grep -qE '(src|dst|len)\s*=\s*p\.as\.Tcp\.' "$out"; then
    echo "PASS field_use_count_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL field_use_count_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test: a match nested inside another match's bind-all arm
# must still get its own single-use bindings inlined, even though the
# OUTER match's own printPretty call is what actually re-prints (and
# Rewriter uses) that embedded sub-AST. Requires the hide/substitute
# decisions to be shared across the whole parse, not local to one
# ParseMatchStatement call. Found via chstone_mips.mt's Addiu-style cases.
check "field_use_count_nested" "-1 7 9" gcc \
    "$SCRIPT_DIR/cli/field_use_count_nested.c"

out="/tmp/matchapp-cli-test-field_use_count_nested_shape.c"
"$BIN" "$SCRIPT_DIR/cli/field_use_count_nested.c" -o "$out" 2>/dev/null
if ! grep -qE '\b(x|y)\b\s*=\s*tagged\.as\.' "$out"; then
    echo "PASS field_use_count_nested_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL field_use_count_nested_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real bug (found via packet_filter.mt's Tcp arm):
# a field-bind read exactly once is normally inlined at its one use site,
# but if that use is itself inside ANOTHER, unrelated local's own
# initializer ('int dp = dport;'), the substitution can never actually
# apply -- Clang's DeclPrinter, which prints a kept local's initializer,
# never threads a PrinterHelper through, so the substitution silently
# never happens, leaving a bare, undeclared identifier. Expected: tcp's
# dp=4,fl=6 -> 10; udp's dport=7 used directly (still safely inlined,
# confirming the fix doesn't overcorrect) -> 7.
check "field_use_count_unsafe_inline" "10 7" gcc \
    "$SCRIPT_DIR/cli/field_use_count_unsafe_inline.c"

out="/tmp/matchapp-cli-test-field_use_count_unsafe_inline_shape.c"
"$BIN" "$SCRIPT_DIR/cli/field_use_count_unsafe_inline.c" -o "$out" 2>/dev/null
if grep -q 'dport = p\.as\.Tcp\.dport' "$out" \
    && grep -q 'flags = p\.as\.Tcp\.flags' "$out" \
    && grep -q 'accept = (p\.as\.Udp\.dport)' "$out"; then
    echo "PASS field_use_count_unsafe_inline_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL field_use_count_unsafe_inline_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# --sink-hoist / --max-fan-in (milestone 10): reshapes a tagged-union
# dispatch loop into a flat sequence of per-sink mux expressions. Runtime
# behavior must be unchanged relative to the untransformed baseline in
# all three modes. Exercises a scalar-sink mux with a reducible wildcard
# fold-in, an array-sink write, an off-chip guarded read, and -- the real
# bug this fixture was written to catch -- a single case writing TWO
# sinks with a genuine ordering dependency (Call's 'link[0] = pc; pc =
# target;', mirroring chstone_mips.mt's Jal): every sink's candidate
# value must be computed from PRE-commit state before ANY sink commits,
# not sink-by-sink, or the array write sees the scalar sink's already-
# updated value instead of its original one.
check "sink_hoist_off" "6" gcc "$SCRIPT_DIR/cli/sink_hoist_basic.c"
check "sink_hoist_match" "6" gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_basic.c"
check "sink_hoist_fanin2" "6" gcc --sink-hoist=match --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_basic.c"
check "sink_hoist_fanin3" "6" gcc --sink-hoist=match --max-fan-in=3 \
    "$SCRIPT_DIR/cli/sink_hoist_basic.c"
check "sink_hoist_all" "6" gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_basic.c"

# Structural check on build_mux's actual chunking policy, confirmed by
# reading AND actually running the ORIGINAL Python optimizer.py
# (optimizer/passes.py's build_mux) against calc.mt's real baseline and
# diffing the byte-for-byte identical output: chunk = ceil(N/fanin), a
# FIXED size, partitioned front-to-back with the remainder absorbed
# entirely by the LAST chunk -- NOT N evenly-sized groups with the
# remainder spread across the first few (an earlier, plausible-looking
# but wrong guess). 7 named variants, all writing the sink, at fan-in 3:
# chunk=ceil(7/3)=3, giving groups of sizes {3,3,1} (bounds 'tag<3' and
# 'tag<6'), not {3,2,2} (bounds 'tag<3' and 'tag<5').
check "sink_hoist_fanin7" "4" gcc --sink-hoist=match --max-fan-in=3 \
    "$SCRIPT_DIR/cli/sink_hoist_fanin7.c"

out="/tmp/matchapp-cli-test-sink_hoist_fanin7_shape.c"
"$BIN" --sink-hoist=match --max-fan-in=3 "$SCRIPT_DIR/cli/sink_hoist_fanin7.c" \
    -o "$out" 2>/dev/null
if grep -q '__sink_tag0 < 3' "$out" && grep -q '__sink_tag0 < 6' "$out" && \
   ! grep -q '__sink_tag0 < 5' "$out"; then
    echo "PASS sink_hoist_fanin7_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_fanin7_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test: every sink (scalar AND array) is committed via a
# guarded 'if (writer_pred) sink = mux;' -- writer_pred and the mux's
# own pairs list cover ONLY tags that actually write that sink, with NO
# self-reference padding for non-writing named tags -- confirmed by
# actually running the real optimizer.py against calc.mt and finding its
# 'stack[sp]'/'sp' commits both guarded this way. sink_hoist_basic.c's
# 'acc' sink is written by only 3 of its 7 named variants (Push/Add/
# Load); the guard must mention exactly those 3 tags, never the other 4.
out="/tmp/matchapp-cli-test-sink_hoist_writer_guard_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_basic.c" \
    -o "$out" 2>/dev/null
if grep -qE '__sink_tag0 == 0\) \|\| \(__sink_tag0 == 1\) \|\| \(__sink_tag0 == 6\)\) acc' "$out"; then
    echo "PASS sink_hoist_writer_guard_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_writer_guard_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test mirroring calc.mt's own real shape exactly (found by
# running optimizer.py, not guessed): an array sink indexed by a scalar
# sink ALSO committed in the same switch ('stack[sp] = val; sp = sp+1;').
# The array's index is evaluated inline at commit time, not pre-computed
# as a candidate, so array commits must run BEFORE scalar commits, or
# this write would see sp's already-incremented value and land in the
# wrong slot.
check "sink_hoist_array_scalar_order" "99" gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_array_scalar_order.c"

out="/tmp/matchapp-cli-test-sink_hoist_array_scalar_order_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_array_scalar_order.c" \
    -o "$out" 2>/dev/null
array_line=$(grep -n 'stack\[sp\]' "$out" | head -1 | cut -d: -f1)
scalar_line=$(grep -n ') sp = ' "$out" | head -1 | cut -d: -f1)
if [[ -n "$array_line" && -n "$scalar_line" && "$array_line" -lt "$scalar_line" ]]; then
    echo "PASS sink_hoist_array_scalar_order_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_array_scalar_order_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test: build_mux's group-COUNT formula must avoid degenerate
# size-1 groups by reducing the group count below `fanin` when needed
# (confirmed against packet_filter.mt's real reference output) -- 4
# named variants at --max-fan-in=3 must split into 2 groups of 2 (one
# 'tag < 2' bound), NOT 3 groups of {2,1,1} (which an earlier, wrong
# implementation of this fix would have produced as 'tag < 2' AND
# 'tag < 3').
check "sink_hoist_fanin_groups" "30" gcc --sink-hoist=match --max-fan-in=3 \
    "$SCRIPT_DIR/cli/sink_hoist_fanin_groups.c"

out="/tmp/matchapp-cli-test-sink_hoist_fanin_groups_shape.c"
"$BIN" --sink-hoist=match --max-fan-in=3 \
    "$SCRIPT_DIR/cli/sink_hoist_fanin_groups.c" -o "$out" 2>/dev/null
if grep -q '__sink_tag0 < 2' "$out" && ! grep -q '__sink_tag0 < 3' "$out"; then
    echo "PASS sink_hoist_fanin_groups_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_fanin_groups_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test: build_mux's group-COUNT formula is min(fanin,
# ceil(N/2)), not max(2, min(fanin, floor(N/2))) (an earlier, also-wrong
# fix). Confirmed against calc.mt's real reference output: a 5-tag sink
# at BOTH --max-fan-in=3 and --max-fan-in=4 splits into 3 groups of
# {2,2,1} (bounds 'tag<2'/'tag<4'), not 2 groups of {3,2} (which would
# show only 'tag<3'). Both fan-in values must produce IDENTICAL shape,
# matching calc_opt3.cpp/calc_opt4.cpp being identical for this sink.
check "sink_hoist_fanin_odd3" "3" gcc --sink-hoist=match --max-fan-in=3 \
    "$SCRIPT_DIR/cli/sink_hoist_fanin_odd.c"
check "sink_hoist_fanin_odd4" "3" gcc --sink-hoist=match --max-fan-in=4 \
    "$SCRIPT_DIR/cli/sink_hoist_fanin_odd.c"

out3="/tmp/matchapp-cli-test-sink_hoist_fanin_odd3_shape.c"
out4="/tmp/matchapp-cli-test-sink_hoist_fanin_odd4_shape.c"
"$BIN" --sink-hoist=match --max-fan-in=3 "$SCRIPT_DIR/cli/sink_hoist_fanin_odd.c" \
    -o "$out3" 2>/dev/null
"$BIN" --sink-hoist=match --max-fan-in=4 "$SCRIPT_DIR/cli/sink_hoist_fanin_odd.c" \
    -o "$out4" 2>/dev/null
if grep -q '__sink_tag0 < 2' "$out3" && grep -q '__sink_tag0 < 4' "$out3" && \
   diff -q "$out3" "$out4" >/dev/null; then
    echo "PASS sink_hoist_fanin_odd_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_fanin_odd_shape -- fanin=3 output:"
    cat "$out3"
    fail_count=$((fail_count + 1))
fi

# Structural check: --sink-hoist=match must actually have fired (not
# silently no-op'd due to a detection failure) -- the assembled
# replacement always introduces a '__sink_tag' temp.
out="/tmp/matchapp-cli-test-sink_hoist_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_basic.c" -o "$out" 2>/dev/null
if grep -q '__sink_tag' "$out"; then
    echo "PASS sink_hoist_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test: a real bug found via chstone_mips.mt under --hls=vitis
# -- a non-scalar --bitint-backend type (ap_uint/ap_int/ac_int/...) is a
# genuine C++ class, so using an extracted field in ordinary arithmetic
# (or converting it to a native integer) is represented in the AST as a
# real call node (the conversion operator, or an overloaded arithmetic/
# comparison operator), even though it's a pure, side-effect-free
# operation. Sink-hoist's reducibility check originally treated ANY call
# as disqualifying, so under a non-scalar backend EVERY case silently
# fell back to residual, defeating almost all of the hoisting (correct
# output, far more conservative than intended). Checked under scalar,
# ap (--hls=vitis), and ac (--hls=intel) backends: correct runtime result
# in all three, AND the same number of hoisted '__sink_c' candidates as
# the scalar baseline (confirming it's not silently degrading to
# all-residual under the non-scalar backends).
check "sink_hoist_bitint_scalar" "7" gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_bitint_backend.c"
check "sink_hoist_bitint_vitis" "7" g++ --hls=vitis --sink-hoist=match \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/sink_hoist_bitint_backend.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"
check "sink_hoist_bitint_intel" "7" g++ --hls=intel --sink-hoist=match \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/sink_hoist_bitint_backend.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

out_scalar="/tmp/matchapp-cli-test-sink_hoist_bitint_scalar_shape.c"
out_vitis="/tmp/matchapp-cli-test-sink_hoist_bitint_vitis_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_bitint_backend.c" \
    -o "$out_scalar" 2>/dev/null
"$BIN" --hls=vitis --sink-hoist=match \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/sink_hoist_bitint_backend.c" \
    -o "$out_vitis" 2>/dev/null
scalar_count=$(grep -c '__sink_c[0-9]' "$out_scalar")
vitis_count=$(grep -c '__sink_c[0-9]' "$out_vitis")
if [[ "$scalar_count" -gt 0 && "$scalar_count" == "$vitis_count" ]]; then
    echo "PASS sink_hoist_bitint_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_bitint_shape -- scalar had $scalar_count candidates, vitis had $vitis_count"
    fail_count=$((fail_count + 1))
fi

# Recursive flattening: a switch NESTED inside an otherwise-reducible
# case's own body (e.g. a real hand-written 'switch(funct)' inside a
# match arm) can itself be fully reduced and merged upward into the
# enclosing match's own per-sink mux, rather than staying residual
# purely because "this case contains a switch statement". Best case (no
# array-index conflict with any other arm): the nested switch disappears
# from the output entirely.
check "sink_hoist_recursive_flatten" "109" gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_flatten.c"

out="/tmp/matchapp-cli-test-sink_hoist_recursive_flatten_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_flatten.c" -o "$out" 2>/dev/null
if ! grep -q 'switch (funct)' "$out"; then
    echo "PASS sink_hoist_recursive_flatten_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_recursive_flatten_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real bug: tryFullyReduceSwitch (the nested-
# switch reduction path) required every writer of an array, across the
# WHOLE nested switch, to share byte-identical index text, or it bailed
# the entire nested reduction outright -- unlike processSwitch (the
# top-level path), which groups writers by distinct index text instead.
# Found via chstone_mips.mt's real I-type dispatch (every variant writes
# reg[rt], but each has its own separate storage, so 'rt's printed text
# differs per variant) -- the whole nested match fell back to residual
# verbatim text. Fixed by grouping inside tryFullyReduceSwitch too,
# folding multiple groups upward as one muxed-index/muxed-value pair.
check "sink_hoist_recursive_array_index_groups" "15 2 16" gcc \
    --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_array_index_groups.c"

out="/tmp/matchapp-cli-test-sink_hoist_recursive_array_index_groups_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_array_index_groups.c" -o "$out" 2>/dev/null
if grep -qE 'reg\[\(.*\?.*:.*\)\] = ' "$out"; then
    echo "PASS sink_hoist_recursive_array_index_groups_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_recursive_array_index_groups_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real bug: CaseInterpreter::interpret()'s
# statement dispatch didn't unwrap an ExprWithCleanups node, silently
# marking the whole case non-reducible whenever a full-expression
# materializes a class-typed temporary needing cleanup tracking --
# reachable whenever a bit-precise field is combined using an operator
# the backend class defines as a member (ap_int/ac_int/sc_int's own
# operator<</operator>>/operator|), rather than one it doesn't (which
# forces an early native conversion and never produces this wrapper).
# Found via chstone_mips.mt's real Lui case ('reg[rt] = imm << 16;').
check "sink_hoist_bitint_member_operator" "6 -6" g++ --hls=intel \
    --sink-hoist=all -Xcc -I"$SCRIPT_DIR/hls_stubs" \
    "$SCRIPT_DIR/cli/sink_hoist_bitint_member_operator.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

out="/tmp/matchapp-cli-test-sink_hoist_bitint_member_operator_shape.cpp"
"$BIN" --hls=intel --sink-hoist=all -Xcc -I"$SCRIPT_DIR/hls_stubs" \
    "$SCRIPT_DIR/cli/sink_hoist_bitint_member_operator.c" -o "$out" 2>/dev/null
if ! grep -qE 'switch *\(' "$out"; then
    echo "PASS sink_hoist_bitint_member_operator_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_bitint_member_operator_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Two real bugs found while implementing the nested switch's reducible-
# wildcard folding: (1) a sink written ONLY by the wildcard (no named
# tag writes it) had the wildcard's value apply unconditionally, not
# gated by "no named tag matched"; (2) an array sink written by every
# NAMED tag was still treated as unconditional, ignoring that a
# wildcard's mere existence means there's a reachable path where it
# ISN'T written. Expected: "99 30" (a named tag fires: pc stays 99,
# reg[2] becomes 30) then "0 0" (the wildcard fires: pc becomes 0,
# reg[2] stays untouched at its initial value).
check "sink_hoist_recursive_wildcard" "$(printf '99 30\n0 0')" \
    gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_wildcard.c"

# Regression test for the per-(array,distinct-index)-group fix: an array
# written at two genuinely DIFFERENT indices by different cases must
# each get their own independent commit, not force each other back to
# residual just because they share the same array variable (confirmed
# against calc.mt's real reference output, which commits 'stack[sp]' and
# 'stack[sp-1]'-style writes as two separate statements). 'Weird' writes
# the SAME array at two DISTINCT indices within ONE case -- a genuine
# alias hazard (mirroring calc's own SWAP), unrelated to the fix, and
# must still correctly stay residual. Expected: 5 (SetA) then 7 (SetB)
# then 12=5+7 (Combine) then Weird overwrites both -> arr = [1, 2] ->
# 1*100+2 = 102.
check "sink_hoist_array_index_groups" "102" gcc --sink-hoist=match --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_array_index_groups.c"

out="/tmp/matchapp-cli-test-sink_hoist_array_index_groups_shape.c"
"$BIN" --sink-hoist=match --max-fan-in=2 "$SCRIPT_DIR/cli/sink_hoist_array_index_groups.c" \
    -o "$out" 2>/dev/null
if grep -qE '__sink_tag0 == 0.*__sink_tag0 == 2.*arr\[0\] =' "$out" \
    && grep -qE 'if \(\(__sink_tag0 >= 1 && __sink_tag0 <= 1\)\) arr\[1\]' "$out" \
    && grep -q 'arr\[0\] = 1;' "$out"; then
    echo "PASS sink_hoist_array_index_groups_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_array_index_groups_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real bug in tryFullyReduceSwitch's scalar commit
# logic (found only once the per-index-group fix above let a case like
# chstone_mips.mt's real R-type actually keep its recursively flattened
# form instead of always falling back to residual anyway, for an
# unrelated reason): a scalar sink written by only SOME (not all, not
# none) of a nested switch's named cases, with a wildcard also present,
# was gated by "did ANY named tag fire" instead of "did one of THIS
# SINK'S OWN writer tags fire" -- so a non-writing named tag firing
# wrongly still applied the writing tags' own mux. Expected: funct==1
# writes flag ("10 1"), funct==2 and the wildcard both must leave it at
# its untouched initial value ("20 42", "-1 42").
check "sink_hoist_recursive_partial_writer" "$(printf '10 1\n20 42\n-1 42')" \
    gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_recursive_partial_writer.c"

out="/tmp/matchapp-cli-test-sink_hoist_recursive_partial_writer_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 "$SCRIPT_DIR/cli/sink_hoist_recursive_partial_writer.c" \
    -o "$out" 2>/dev/null
if ! grep -qE 'switch[[:space:]]*\(' "$out"; then
    echo "PASS sink_hoist_recursive_partial_writer_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_recursive_partial_writer_shape -- switch(funct) should have fully flattened:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real scope-leak bug: recursive flattening was
# never gated by --sink-hoist=match/all, so a hand-written nested switch
# got swept into recursive flattening even under --sink-hoist=match,
# purely because it happened to be textually nested inside an eligible
# match arm. Runtime result (14) must hold under both scopes; the SHAPE
# must differ -- switch(funct) stays untouched under match, fully
# flattens under all.
check "sink_hoist_scope_gate_match" "14" gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_scope_gate.c"
check "sink_hoist_scope_gate_all" "14" gcc --sink-hoist=all \
    "$SCRIPT_DIR/cli/sink_hoist_scope_gate.c"

out_match="/tmp/matchapp-cli-test-sink_hoist_scope_gate_match_shape.c"
out_all="/tmp/matchapp-cli-test-sink_hoist_scope_gate_all_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_scope_gate.c" -o "$out_match" 2>/dev/null
"$BIN" --sink-hoist=all "$SCRIPT_DIR/cli/sink_hoist_scope_gate.c" -o "$out_all" 2>/dev/null
match_switches=$(grep -c 'switch (' "$out_match")
all_switches=$(grep -c 'switch (' "$out_all")
if [[ "$match_switches" -eq 1 && "$all_switches" -eq 0 ]]; then
    echo "PASS sink_hoist_scope_gate_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_scope_gate_shape -- expected 1 switch under match, 0 under all; got $match_switches/$all_switches"
    echo "--- match ---"; cat "$out_match"
    echo "--- all ---"; cat "$out_all"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real gap: a reducible wildcard that writes an
# array sink used to force the WHOLE wildcard case back to residual
# (no representation for a value with no concrete tag), rather than
# being layered on top as its own independently guarded commit --
# exactly the trick already used for scalar sinks. Expected: SetA(5) ->
# arr[0]=5, SetB fires the wildcard -> arr[1]=99 -> 5*10+99 = 149.
check "sink_hoist_wildcard_array" "149" gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_wildcard_array.c"

out="/tmp/matchapp-cli-test-sink_hoist_wildcard_array_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_wildcard_array.c" \
    -o "$out" 2>/dev/null
if grep -qE 'if \(!\(.*\)\) arr\[1\]' "$out" && ! grep -q 'switch' "$out"; then
    echo "PASS sink_hoist_wildcard_array_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_wildcard_array_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a real gap (confirmed to diverge from the real
# reference tool, found via turtle.mt's real Fwd case): a conditional
# array write used to force the whole case to residual. Fixed by
# CaseInterpreter::handleIf merging it into a ternary (new value vs. a
# self-read-back of the array), mirroring what the real tool actually
# does. Three shapes: a lone if (self-reference fallback), an if/else
# writing the SAME index (merges, no self-reference needed), and an
# if/else writing DIFFERENT indices (a genuine alias hazard, must still
# stay residual).
check "sink_hoist_conditional_array_write" "$(printf '1 2 99 4\n1 2 3 4\n10\n20\n99 6 7 8')" \
    gcc --sink-hoist=match \
    "$SCRIPT_DIR/cli/sink_hoist_conditional_array_write.c"

out="/tmp/matchapp-cli-test-sink_hoist_conditional_array_write_shape.c"
"$BIN" --sink-hoist=match "$SCRIPT_DIR/cli/sink_hoist_conditional_array_write.c" \
    -o "$out" 2>/dev/null
if grep -qE '__sink_tag0 <= 0\) arr\[' "$out" \
    && grep -qE '__sink_tag0 >= 1 && __sink_tag0 <= 1\)\) arr\[' "$out" \
    && grep -q 'arr\[idx1\] = a;' "$out"; then
    echo "PASS sink_hoist_conditional_array_write_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_conditional_array_write_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Regression test for a deeper variant of the mixed-candidate-type ternary
# bug: under a non-scalar --bitint-backend, CaseInterpreter::handleIf's
# own scalar-merge can bake a ternary combining a bit-precise field value
# with a plain native self-reference DIRECTLY into a candidate's text,
# before that candidate ever reaches declareTemp -- so normalizing only
# declareTemp's own declared type (the fix for the simpler calc.mt case)
# isn't enough. Fixed by casting a bit-precise-typed local down to its
# smallest containing native type the moment it enters Env, mirroring the
# real reference tool's own decode_field. Expected: flag=true -> next_pc
# = target(42), then +1 = 43; flag=false -> next_pc stays 0, then +1 = 1.
check "sink_hoist_mixed_type_ternary" "$(printf '43\n1')" \
    g++ --hls=intel --bit-pack --sink-hoist=match \
    -Xcc -I"$SCRIPT_DIR/hls_stubs" "$SCRIPT_DIR/cli/sink_hoist_mixed_type_ternary.c" \
    -- -I"$SCRIPT_DIR/hls_stubs"

# Regression test for the loop-free "return-only switch" hoisting path
# (processReturnSwitch), added for the benchmark/micro family: a whole-
# function dispatch-by-match kernel has no enclosing loop, so ordinary
# loop-based sink-hoist detection never finds it. Covers a bare-return
# case, a case with a setup statement before its return, and a reducible
# wildcard.
check "sink_hoist_return_only" "$(printf '3\n11\n-1')" gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_return_only.c"

out="/tmp/matchapp-cli-test-sink_hoist_return_only_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 "$SCRIPT_DIR/cli/sink_hoist_return_only.c" \
    -o "$out" 2>/dev/null
if ! grep -qE 'switch *\(' "$out" && grep -q '__retval_tag0' "$out" && grep -q 'return (' "$out"; then
    echo "PASS sink_hoist_return_only_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_return_only_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Negative case: a call (printf) inside one case's body is a disallowed
# construct -- the whole switch must stay untouched (no residual fallback
# exists for a return-only switch), and the program must still run
# correctly.
check "sink_hoist_return_negative_call" "$(printf 'side effect\n3 10')" \
    gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_return_negative_call.c"

out="/tmp/matchapp-cli-test-sink_hoist_return_negative_call_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 "$SCRIPT_DIR/cli/sink_hoist_return_negative_call.c" \
    -o "$out" 2>/dev/null
if grep -qE 'switch *\(' "$out"; then
    echo "PASS sink_hoist_return_negative_call_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_return_negative_call_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# Negative case: a return reached only via a nested if/else branch is not
# modeled (CaseInterpreter::ReturnHoistMode is disabled while interpreting
# an if/else's own branches) -- must stay untouched, still correct.
check "sink_hoist_return_negative_if" "3 5" gcc --sink-hoist=all --max-fan-in=2 \
    "$SCRIPT_DIR/cli/sink_hoist_return_negative_if.c"

out="/tmp/matchapp-cli-test-sink_hoist_return_negative_if_shape.c"
"$BIN" --sink-hoist=all --max-fan-in=2 "$SCRIPT_DIR/cli/sink_hoist_return_negative_if.c" \
    -o "$out" 2>/dev/null
if grep -qE 'switch *\(' "$out"; then
    echo "PASS sink_hoist_return_negative_if_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_return_negative_if_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# A write to a function-parameter array is never treated as a hoistable
# sink at all -- its 'sink_names' is built purely from the kernel's own
# local-prefix declarations, never from the parameter list.
check "sink_hoist_offchip_param_residual" "42 7 0 0" gcc --sink-hoist=all \
    "$SCRIPT_DIR/cli/sink_hoist_offchip_param_residual.c"

out="/tmp/matchapp-cli-test-sink_hoist_offchip_param_residual_shape.c"
"$BIN" --sink-hoist=all \
    "$SCRIPT_DIR/cli/sink_hoist_offchip_param_residual.c" -o "$out" 2>/dev/null
if grep -qE 'if \(__sink_tag0 == 0\) \{' "$out" \
    && grep -qE 'scratch\[\(op\.as\.Local\.idx\)\] = __sink_c0;' "$out"; then
    echo "PASS sink_hoist_offchip_param_residual_shape"
    pass_count=$((pass_count + 1))
else
    echo "FAIL sink_hoist_offchip_param_residual_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

# All sink candidate declarations (scalar and array alike) are built in
# one unified pass, sorted by each sink's own minimum writer tag value.
check "sink_hoist_unified_tag_order" "1 12 3 4 -1" gcc --sink-hoist=all \
    "$SCRIPT_DIR/cli/sink_hoist_unified_tag_order.c"

out="/tmp/matchapp-cli-test-sink_hoist_unified_tag_order_shape.c"
"$BIN" --sink-hoist=all \
    "$SCRIPT_DIR/cli/sink_hoist_unified_tag_order.c" -o "$out" 2>/dev/null
if grep -qE 'int __sink_c0 = \(arr\[\(op\.as\.Add\.idx\)\]\)' "$out" \
    && grep -qE 'int __sink_c1 = ' "$out"; then
    c0_line=$(grep -n '__sink_c0 = ' "$out" | head -1 | cut -d: -f1)
    c1_line=$(grep -n '__sink_c1 = ' "$out" | head -1 | cut -d: -f1)
    if [ "$c0_line" -lt "$c1_line" ]; then
        echo "PASS sink_hoist_unified_tag_order_shape"
        pass_count=$((pass_count + 1))
    else
        echo "FAIL sink_hoist_unified_tag_order_shape -- array candidate not declared before scalar candidate:"
        cat "$out"
        fail_count=$((fail_count + 1))
    fi
else
    echo "FAIL sink_hoist_unified_tag_order_shape -- transpiled output:"
    cat "$out"
    fail_count=$((fail_count + 1))
fi

echo "---"
echo "$pass_count passed, $fail_count failed"
[[ $fail_count -eq 0 ]]

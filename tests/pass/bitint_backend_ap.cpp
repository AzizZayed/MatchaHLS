// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fbitint-backend=ap
// Exercises -fbitint-backend=ap: 'uN'/'sN' pseudo-bit-types in a packed
// sumtype declaration synthesize into ap_uint<N>/ap_int<N> (Xilinx/AMD
// Vitis HLS's arbitrary-precision integer types) instead of a plain
// stdint.h scalar, both for the declaration's underlying type and for
// match-bound field extraction casts -- and a non-standard width (u24) is
// allowed here, unlike the default 'scalar' backend, since ap_uint/ap_int
// support any width. tests/hls_stubs/ap_int.h is a minimal stand-in for
// the real Xilinx library (not installed here), just enough to validate
// this codegen actually compiles and runs correctly.
#include <ap_int.h>
#include <cassert>

sumtype Foo : u24 {
    Q { u1 = 1; u23 q; },
    R { u1 = 0; s23 r; },
};

int main() {
    Foo a = Q{ .q = 100 };
    Foo b = R{ .r = -7 };
    long long got_q = -1, got_r = 0;
    match (a) {
        case Q { q } => got_q = (long long)q;
        case R { r } => got_r = (long long)r;
    }
    match (b) {
        case Q { q } => got_q = (long long)q;
        case R { r } => got_r = (long long)r;
    }
    assert(got_q == 100);
    assert(got_r == -7);
    return 0;
}

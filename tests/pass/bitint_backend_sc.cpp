// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fbitint-backend=sc
// Exercises -fbitint-backend=sc: 'uN'/'sN' synthesize into
// sc_uint<N>/sc_int<N> (SystemC's bit-precise integer types).
// tests/hls_stubs/systemc.h is a minimal stand-in for the real SystemC
// library (not installed here).
#include <systemc.h>
#include <cassert>

sumtype Foo : u8 {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; s7 r; },
};

int main() {
    Foo a = Q{ .q = 3 };
    Foo b = R{ .r = -5 };
    long long got_q = -1, got_r = 0;
    match (a) {
        case Q { q } => got_q = (long long)q;
        case R { r } => got_r = (long long)r;
    }
    match (b) {
        case Q { q } => got_q = (long long)q;
        case R { r } => got_r = (long long)r;
    }
    assert(got_q == 3);
    assert(got_r == -5);
    return 0;
}

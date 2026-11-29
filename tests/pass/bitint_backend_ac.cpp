// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fbitint-backend=ac
// Exercises -fbitint-backend=ac: 'uN'/'sN' synthesize into
// ac_int<N, false>/ac_int<N, true> (Mentor/Siemens Catapult HLS's
// arbitrary-precision integer type -- a single template with an explicit
// signedness argument, unlike ap_uint/ap_int's separate class names, so
// this is the backend most likely to have a template-argument-order bug).
// tests/hls_stubs/ac_int.h is a minimal stand-in for the real Catapult
// library (not installed here).
#include <ac_int.h>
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

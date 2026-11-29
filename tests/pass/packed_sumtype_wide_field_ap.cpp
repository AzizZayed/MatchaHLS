// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fbitint-backend=ap
// A single packed field wider than 64 bits: previously a hard error
// (err_sumtype_packed_width_too_large) regardless of backend, since the
// field's mask/sign-extension arithmetic was always done in native
// (<=64-bit) arithmetic. Now allowed under a non-scalar backend, whose
// match-arm extraction instead casts the scrutinee's own wide type down
// to the field's exact width/signedness directly (ap_uint<N>/ap_int<N>'s
// own narrowing/sign-reinterpreting conversion does the work). Total
// width (100 bits) and the wide field (65 bits) both exceed 64 to
// exercise this for real. tests/hls_stubs/ap_int.h provides the
// cross-width converting constructor this codegen relies on.
#include <ap_int.h>
#include <cassert>

sumtype Foo : u100 {
    A { u1 = 0; u65 lo; u34 hi; },
    B { u1 = 1; u65 lo; s34 hi; },
};

int main() {
    Foo a = A{ .lo = 123456789012LL, .hi = 987654321 };
    Foo b = B{ .lo = 42, .hi = -7 };
    long long got_lo = -1, got_hi = 0;
    match (a) {
        case A { lo, hi } => { got_lo = (long long)lo; got_hi = (long long)hi; }
        case B { lo, hi } => { got_lo = (long long)lo; got_hi = (long long)hi; }
    }
    assert(got_lo == 123456789012LL);
    assert(got_hi == 987654321);
    match (b) {
        case A { lo, hi } => { got_lo = (long long)lo; got_hi = (long long)hi; }
        case B { lo, hi } => { got_lo = (long long)lo; got_hi = (long long)hi; }
    }
    assert(got_lo == 42);
    assert(got_hi == -7);
    return 0;
}

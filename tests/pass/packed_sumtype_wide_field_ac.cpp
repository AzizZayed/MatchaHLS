// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fbitint-backend=ac
// Same as packed_sumtype_wide_field_ap.cpp, under -fbitint-backend=ac
// (ac_int<N,S>, a single template with an explicit signedness argument,
// unlike ap_uint/ap_int's separate class names -- worth its own test
// since a template-argument-order bug in the extraction cast wouldn't
// show up under ap/sc). See that file for the full rationale.
#include <ac_int.h>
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

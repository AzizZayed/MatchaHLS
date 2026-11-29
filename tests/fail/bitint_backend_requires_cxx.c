// EXPECT: FAIL
// EXPECT-ERROR: -fbitint-backend=ap requires C++ mode
// EXTRA-FLAGS: -Xclang -fbitint-backend=ap
// ap_uint/ap_int (and ac_int, sc_uint/sc_int) are C++ class templates, so
// a non-'scalar' -fbitint-backend must be rejected in C mode with a clear
// diagnostic rather than emitting a malformed typedef.
sumtype Foo : u8 {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u7 r; },
};

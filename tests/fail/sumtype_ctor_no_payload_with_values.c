// EXPECT: FAIL
// EXPECT-ERROR: has no fields, but this constructor supplies field values
// Since a sum type with no payload anywhere has no 'as' union member to
// reference at all, supplying field values on such a variant's constructor
// must be a clear, direct error -- not silently discarded and not a
// confusing "no member named 'as'" error from the desugared code.
sumtype Signal { Start, Stop, Pause, };
int main(void) { Signal s = Start{ .oops = 5 }; return 0; }

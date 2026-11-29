// EXPECT: FAIL
// EXPECT-ERROR: total 4 bits, but underlying type
// A variant's fields (including its discriminant) must sum to exactly the
// underlying type's bit width -- here 1+3=4 bits, but uint8_t is 8 bits.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u1 = 1; u3 q; }, };

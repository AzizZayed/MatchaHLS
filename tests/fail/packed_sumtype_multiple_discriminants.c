// EXPECT: FAIL
// EXPECT-ERROR: has more than one discriminant field
// Exactly one '= literal' discriminant field is allowed per variant.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u1 = 1; u1 = 0; u6 q; }, };

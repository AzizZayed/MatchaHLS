// EXPECT: FAIL
// EXPECT-ERROR: has no discriminant field
// Every packed sum type variant needs exactly one '= literal' discriminant
// field for match to be able to distinguish variants at runtime.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u8 q; }, };

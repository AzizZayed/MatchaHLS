// EXPECT: FAIL
// EXPECT-ERROR: is not a field of packed sum type variant
// Constructing a packed variant with a field name it doesn't declare must
// be rejected, same spirit as the non-packed constructor's field checks.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u1 = 1; u7 q; }, };
int main(void) { Foo f = Q{ .oops = 3 }; return 0; }

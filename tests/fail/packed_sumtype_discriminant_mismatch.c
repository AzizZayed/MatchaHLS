// EXPECT: FAIL
// EXPECT-ERROR: all variants of a packed sum type must share the same discriminant position and width
// Q's discriminant is 1 bit at the top of the byte; R's is 2 bits shifted
// down by one -- these must agree so match dispatch can stay a single
// switch over one shared bit-range.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u1 = 1; u7 q; }, R { u2 = 0; u6 r; }, };

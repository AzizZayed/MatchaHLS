// EXPECT: PASS
// A signed ('sN') packed field must be sign-extended when read back out
// via match, not just zero-extended -- accesses are "extended with the
// declared signedness of the field", same as a real bitfield.
#include <assert.h>
#include <stdint.h>

sumtype Val : uint8_t {
    N { u1 = 1; s7 v; }, // v is a signed 7-bit field
    P { u1 = 0; u7 v; }, // v is an unsigned 7-bit field
};

int main(void) {
    Val a = N{ .v = -5 };
    Val b = N{ .v = -1 };
    Val c = P{ .v = 100 };

    match (a) { case N { v } => assert(v == -5); case P { v } => assert(0); }
    match (b) { case N { v } => assert(v == -1); case P { v } => assert(0); }
    match (c) { case N { v } => assert(0); case P { v } => assert(v == 100); }
    return 0;
}

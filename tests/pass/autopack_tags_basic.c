// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fsumtype-pack-tags
// Basic -fsumtype-pack-tags auto-pack case: a regular (non-`: Type`)
// sumtype whose variants are all integer-only-payload is automatically
// converted from the traditional tag-enum+union representation into a
// packed scalar, using the exact same layout/codegen machinery as a
// hand-written `sumtype Name : Type {...}` declaration.
// Layout: 2 variants -> 1-bit tag; payload is `int` (32 bits) in both
// variants -> 1 + 32 = 33 bits needed -> rounds up to 64 -> uint64_t.
#include <assert.h>
#include <stdint.h>
#include <stdio.h>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

int main(void) {
    Shape c = Circle{ .radius = 5 };
    Shape s = Square{ .side = 7 };
    assert(sizeof(Shape) == sizeof(uint64_t));

    int got_radius = -1, got_side = -1;
    match (c) {
        case Circle { radius } => got_radius = (int)radius;
        case Square { side } => got_side = (int)side;
    }
    match (s) {
        case Circle { radius } => got_radius = (int)radius;
        case Square { side } => got_side = (int)side;
    }
    assert(got_radius == 5);
    assert(got_side == 7);
    return 0;
}

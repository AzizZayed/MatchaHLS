// EXPECT: PASS
// Confirms -fsumtype-pack-tags is off by default: this sumtype's variants
// are all-integer-payload (auto-pack *eligible*, if the flag were on), but
// since EXTRA-FLAGS is deliberately absent here, it must still desugar to
// the traditional tag-enum+union representation, not a packed scalar.
#include <assert.h>
#include <stdint.h>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

int main(void) {
    Shape c = Circle{ .radius = 5 };
    // Only compiles against the traditional tag-enum+union representation
    // (a packed scalar has no '.tag'/'.as' members at all) -- a much
    // stronger check than comparing sizeof, since an 8-byte
    // enum-tag+int-union struct can coincidentally match sizeof(uint64_t).
    assert(c.tag == Shape_Circle);
    assert(c.as.Circle.radius == 5);

    int got_radius = -1;
    match (c) {
        case Circle { radius } => got_radius = radius;
        case Square { side } => got_radius = side;
    }
    assert(got_radius == 5);
    return 0;
}

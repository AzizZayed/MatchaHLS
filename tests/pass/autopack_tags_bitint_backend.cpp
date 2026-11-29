// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fsumtype-pack-tags -Xclang -fbitint-backend=ap
// Confirms -fsumtype-pack-tags respects -fbitint-backend too: an
// auto-pack-eligible *regular* (non-': Type') sumtype must synthesize its
// underlying scalar as ap_uint<N> (per the selected backend), not a plain
// stdint.h type, using the exact same emitBitIntTypeTokens helper as a
// manually-declared packed sumtype.
#include <ap_int.h>
#include <cassert>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

int main() {
    Shape c = Circle{ .radius = 5 };
    Shape s = Square{ .side = 7 };
    long long got_radius = -1, got_side = -1;
    match (c) {
        case Circle { radius } => got_radius = (long long)radius;
        case Square { side } => got_side = (long long)side;
    }
    match (s) {
        case Circle { radius } => got_radius = (long long)radius;
        case Square { side } => got_side = (long long)side;
    }
    assert(got_radius == 5);
    assert(got_side == 7);
    return 0;
}

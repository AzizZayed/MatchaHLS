// EXPECT: PASS
// match on a packed sumtype dispatches on the shared discriminant bit
// range (switch over an extracted bit-range instead of '.tag'), and each
// named field binding is extracted via shift/mask from the scrutinee
// scalar instead of '.as.Variant.field'.
#include <stdio.h>
#include <stdint.h>

sumtype Foo : uint8_t {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u2 r1, r2; u3 r3; },
};

void describe(Foo f) {
    match (f) {
        case Q { q } => printf("Q: q=%d\n", q);
        case R { r1, r2, r3 } => printf("R: r1=%d r2=%d r3=%d\n", r1, r2, r3);
    }
}

int main(void) {
    describe(Q{ .q = 3 });
    describe(R{ .r1 = 1, .r2 = 2, .r3 = 1 });
    return 0;
}

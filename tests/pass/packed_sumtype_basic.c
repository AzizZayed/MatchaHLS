// EXPECT: PASS
// The exact worked example from the packed-sumtype design: MSB-first
// bit-packing into a single scalar uint8_t, with the discriminant field
// ('u1 = ...') at the same bit position/width in every variant.
//   Q{ .q = 3 }                       => 0b10000011
//   R{ .r1 = 1, .r2 = 2, .r3 = 1 }    => 0b00110001
#include <assert.h>
#include <stdint.h>

sumtype Foo : uint8_t {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u2 r1, r2; u3 r3; },
};

int main(void) {
    Foo a = Q{ .q = 3 };
    Foo b = R{ .r1 = 1, .r2 = 2, .r3 = 1 };
    assert(a == 0x83); // 0b10000011
    assert(b == 0x31); // 0b00110001
    assert(sizeof(Foo) == sizeof(uint8_t));
    return 0;
}

// EXPECT: PASS
// A packed variant's bit-type can be a real integral type (e.g. uint8_t),
// not just the uN/iN pseudo-syntax -- its width/signedness comes from the
// real type (resolved the same way as the underlying ': Type'), same as
// confirmed for the underlying type itself.
#include <assert.h>
#include <stdint.h>

sumtype Foo : uint16_t {
    A { u1 = 1; uint8_t byte; u7 rest; },
    B { u1 = 0; u15 val; },
};

int main(void) {
    Foo x = A{ .byte = 0xAB };
    match (x) {
        case A { byte } => assert(byte == 0xAB);
        case B { val } => assert(0);
    }
    return 0;
}

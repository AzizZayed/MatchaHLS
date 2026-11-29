// EXPECT: FAIL
// EXPECT-ERROR: cannot take the address of packed sum type field
// A match-bound packed field is a copy of extracted bits, never a real
// addressable object -- mirrors C's own prohibition on '&bitfield', for
// the same reason (it may not correspond to any real, individually
// addressable storage).
#include <stdint.h>
sumtype Foo : uint8_t {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u7 r; },
};
void bad(Foo f) {
    match (f) {
        case Q { q } => { int *p = (int*)&q; (void)p; }
        case R { r } => (void)r;
    }
}

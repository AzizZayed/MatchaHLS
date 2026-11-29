// EXPECT: FAIL
// EXPECT-ERROR: cannot take the address of packed sum type field
// Regression test for a real bug introduced (and caught before landing)
// while adding scrutinee-copy elision for a bare-identifier match
// scrutinee: the address-of-packed-field safety check assumed the parsed
// match statement was always a CompoundStmt wrapping the switch, and
// silently found nothing (never firing) once a bare-identifier scrutinee
// made the switch the top-level statement directly. This exact shape --
// 'match (f)' where 'f' is a plain parameter, not a more complex
// expression -- must still be rejected.
#include <stdint.h>
sumtype Foo : uint8_t {
    Q { u1 = 1; u7 q; },
};
void use(Foo f) {
    match (f) {
        case Q { q } => { int *p = &q; (void)p; }
    }
}

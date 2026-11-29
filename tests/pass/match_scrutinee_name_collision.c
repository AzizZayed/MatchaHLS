// EXPECT: PASS
// Regression test for a real bug found via a real user file (MatchaHLS's
// chstone_mips benchmark): 'Shape tagged = ...; match (tagged) { ...
// case tagged => ... }' -- an idiomatic way to shadow the scrutinee with
// itself inside one arm (e.g. before a nested match on it). The
// scrutinee-copy-elision optimization (see match_scrutinee_copy_elision.c)
// must NOT use the bare identifier 'tagged' directly as its dispatch
// variable here, since the colliding bind-all arm would then desugar to
// 'auto tagged = tagged;' -- self-referential, which C++ rejects outright
// for a deduced 'auto' type. Must fall back to the safe
// '__matchapp_scrutineeN' temporary whenever any arm's own bound name
// (field bind, rename target, or bind-all) collides with the scrutinee's
// name, while still eliding the copy for any *other*, non-colliding
// match on the same variable (exercised here by the nested match, whose
// own field names don't collide with 'tagged').
#include <assert.h>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

int main(void) {
    Shape tagged = Circle{ .radius = 5 };

    int result = -1;
    match (tagged) {
        case Circle { radius } => result = radius;
        case tagged =>
            match (tagged) {
                case Circle { radius } => result = radius * 10;
                case Square { side } => result = side * 10;
            }
    }
    assert(result == 5);

    Shape s2 = Square{ .side = 3 };
    match (s2) {
        case Circle { radius } => result = radius;
        case tagged =>
            match (tagged) {
                case Circle { radius } => result = radius * 10;
                case Square { side } => result = side * 10;
            }
    }
    assert(result == 30);

    return 0;
}

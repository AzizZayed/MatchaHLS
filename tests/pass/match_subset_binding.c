// EXPECT: PASS
// A pattern may bind only a subset of a variant's fields; unlisted fields
// (here 'y') are simply left unbound with no explicit '..' marker needed.
#include <stdio.h>

sumtype Point3 {
    Point { double x; double y; double z; },
};

int main(void) {
    Point3 p = Point{ .x = 1.0, .y = 2.0, .z = 3.0 };
    match (p) {
        case Point { x, z } => printf("x=%.1f z=%.1f\n", x, z);
    }
    return 0;
}

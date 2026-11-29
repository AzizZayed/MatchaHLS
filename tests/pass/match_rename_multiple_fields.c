// EXPECT: PASS
// A single pattern can mix renamed and non-renamed field binders freely:
// 'x = a' renames, 'y' binds by its own name, 'z = c' renames again.
#include <stdio.h>

sumtype Point3 {
    Point { double x; double y; double z; },
};

int main(void) {
    Point3 p = Point{ .x = 1.0, .y = 2.0, .z = 3.0 };
    match (p) {
        case Point { x = a, y, z = c } => printf("a=%.1f y=%.1f c=%.1f\n", a, y, c);
    }
    return 0;
}

// EXPECT: PASS
// A binding's local name -- renamed or not -- lives in the match arm's own
// block scope. Binding 'radius = radius' (a rename to the same spelling as
// the field itself, a legal no-op rename) must shadow an outer variable of
// the same name inside the arm, and must leave the outer variable
// unaffected once the match statement ends.
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    double radius = 100.0;
    Shape s = Circle{ .radius = 2.0 };

    match (s) {
        case Circle { radius = radius } => printf("inner radius=%.1f\n", radius);
        case Square { side } => (void)side;
    }

    printf("outer radius=%.1f\n", radius);
    return 0;
}

// EXPECT: PASS
// Canonical match example: dispatch on a sumtype's variant, computing a
// result per-arm via by-name field binding. Exercises the core desugaring
// to a tag-switch with __auto_type bindings.
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

double area(Shape s) {
    match (s) {
        case Circle { radius } => return 3.14159 * radius * radius;
        case Square { side } => return side * side;
    }
    return -1.0;
}

int main(void) {
    Shape c = Circle{ .radius = 2.0 };
    Shape sq = Square{ .side = 3.0 };
    printf("circle area=%.4f\n", area(c));
    printf("square area=%.4f\n", area(sq));
    return 0;
}

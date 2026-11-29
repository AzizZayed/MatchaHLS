// EXPECT: PASS
// A lowercase-leading identifier pattern (not '_') is a catch-all that also
// binds the *whole* scrutinee value to that local name, e.g. 'case n'. It
// follows the same reachability/exhaustiveness rules as '_'.
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

double area(Shape s) {
    match (s) {
        case Circle { radius } => return 3.14159 * radius * radius;
        case n => { printf("fallback\n"); return 0.0; }
    }
}

int main(void) {
    printf("circle area=%.4f\n", area(Circle{ .radius = 2.0 }));
    printf("square area=%.4f\n", area(Square{ .side = 3.0 }));
    return 0;
}

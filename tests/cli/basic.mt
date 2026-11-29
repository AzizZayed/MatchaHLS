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
}

int main(void) {
    Shape c = Circle{ .radius = 2.0 };
    printf("%.5f\n", area(c));
    return 0;
}

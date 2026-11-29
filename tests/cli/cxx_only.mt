#include <cstdio>

namespace shapes {
sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};
}
using namespace shapes;

double area(Shape s) {
    match (s) {
        case Circle { radius } => return 3.14159 * radius * radius;
        case Square { side } => return side * side;
    }
}

int main() {
    Shape c = Circle{ .radius = 2.0 };
    std::printf("%.5f\n", area(c));
    return 0;
}

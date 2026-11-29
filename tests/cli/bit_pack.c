#include <stdio.h>
#include <stdint.h>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

int main(void) {
    Shape c = Circle{ .radius = 5 };
    match (c) {
        case Circle { radius } => printf("%d\n", (int)radius);
        case Square { side } => printf("%d\n", (int)side);
    }
    return 0;
}

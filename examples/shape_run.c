#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    Shape c = Circle{ .radius = 2.0 };
    Shape sq = Square{ .side = 3.0 };

    printf("circle radius=%.1f tag=%d (Shape_Circle=%d)\n", c.as.Circle.radius, c.tag, Shape_Circle);
    printf("square side=%.1f tag=%d (Shape_Square=%d)\n", sq.as.Square.side, sq.tag, Shape_Square);
    printf("sizeof(Shape)=%zu\n", sizeof(Shape));
    return 0;
}

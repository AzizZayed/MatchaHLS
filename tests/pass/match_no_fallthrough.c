// EXPECT: PASS
// match uses OCaml-style first-match, never-fallthrough semantics even
// though the body syntax mirrors switch (no braces needed for multiple
// statements). Must print "circle" and "still circle" but never "square".
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    Shape s = Circle{ .radius = 1.0 };
    match (s) {
        case Circle { radius } => printf("circle\n"); printf("still circle\n");
        case Square { side } => printf("square\n");
    }
    return 0;
}

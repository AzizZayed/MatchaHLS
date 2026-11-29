// EXPECT: PASS
// OCaml-style field rename in a pattern: 'radius = r' binds the 'radius'
// field to a local named 'r' instead of 'radius'.
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    Shape s = Circle{ .radius = 5.0 };
    match (s) {
        case Circle { radius = r } => printf("r=%.1f\n", r);
        case _ => printf("other\n");
    }
    return 0;
}

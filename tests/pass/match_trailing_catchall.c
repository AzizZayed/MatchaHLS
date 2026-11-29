// EXPECT: PASS
// A match that already covers every variant by name, followed by a single
// trailing 'case _', must compile with no warning or error (an idiomatic
// defensive catch-all), and its dead code must still be present in the
// desugared 'default:' arm even though it can never execute here.
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    Shape s = Circle{ .radius = 1.0 };
    match (s) {
        case Circle { radius } => printf("circle\n");
        case Square { side } => printf("square\n");
        case _ => printf("unreachable but must compile\n");
    }
    return 0;
}

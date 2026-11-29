#include <stdio.h>

sumtype Foo : u8 {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u7 r; },
};

// An array with no initializer default-constructs each element -- this
// needs matchapp's internally-synthesized stub type (for --hls's "assume
// the type exists" behavior) to declare a default constructor, not just
// the converting one our own codegen happens to use.
Foo table[4];

int main(void) {
    Foo a = Q{ .q = 3 };
    table[0] = a;
    match (table[0]) {
        case Q { q } => printf("%d\n", (int)(long long)q);
        case R { r } => printf("%d\n", (int)(long long)r);
    }
    return 0;
}

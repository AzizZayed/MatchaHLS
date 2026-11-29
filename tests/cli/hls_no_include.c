#include <stdio.h>

sumtype Foo : u8 {
    Q { u1 = 1; u7 q; },
    R { u1 = 0; u7 r; },
};

int main(void) {
    Foo a = Q{ .q = 3 };
    match (a) {
        case Q { q } => printf("%d\n", (int)(long long)q);
        case R { r } => printf("%d\n", (int)(long long)r);
    }
    return 0;
}

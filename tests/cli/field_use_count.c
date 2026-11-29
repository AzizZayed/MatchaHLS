#include <stdio.h>

sumtype Shape {
    Circle { int radius; },
    Rect { int w, h; },
};

int area(Shape s) {
    int result = 0;
    match (s) {
        /* radius: 2 uses -> stays a bound local */
        case Circle { radius } => result = radius * radius;
        case Rect { w, h } => {
            /* w: 1 use -> inlined directly, no local declared */
            /* h: 2 uses -> stays a bound local */
            result = w * h;
            result += h;
        }
    }
    return result;
}

sumtype Packet {
    Tcp { int src, dst, len; },
};

/* src, dst, len: 0 uses each -> no extraction at all */
int accept_all(Packet p) {
    int accept = 0;
    match (p) {
        case Tcp { src, dst, len } => accept = 1;
    }
    return accept;
}

/* Shadowing: the bound 'x' is never read (its only occurrence in the arm
   is the unrelated inner redeclaration), so it must be omitted -- and the
   inner 'x' must be completely untouched. */
sumtype Foo {
    Bar { int x; },
};

int shadow_test(Foo f) {
    int result = 0;
    match (f) {
        case Bar { x } => { int x = 100; result = x; }
    }
    return result;
}

int main(void) {
    Shape c = Circle{ .radius = 5 };
    Shape r = Rect{ .w = 3, .h = 4 };
    Packet p = Tcp{ .src = 1, .dst = 2, .len = 3 };
    Foo f = Bar{ .x = 999 };
    printf("%d %d %d %d\n", area(c), area(r), accept_all(p), shadow_test(f));
    return 0;
}

// EXPECT: PASS
// A bare-identifier scrutinee (e.g. 'match (c)' where 'c' is a plain local
// variable) must desugar without an intermediate '__matchapp_scrutineeN'
// copy or wrapper block -- the switch dispatch and every field extraction
// should reference the identifier directly. Not directly observable from
// this test's own runtime behavior (a copy would behave identically), but
// exercises the exact statement shapes the copy-elision code path
// produces: a bind-all pattern (itself an intentional, unrelated copy),
// two sequential matches on the same variable in one function (no
// naming/scoping conflict from omitting the wrapper block), and a packed
// sum type (the discriminant-bit-range dispatch path, not just '.tag').
#include <assert.h>
#include <stdint.h>

sumtype Shape {
    Circle { int radius; },
    Square { int side; },
};

sumtype Foo : uint8_t {
    Q { u1 = 1; u7 q; },
};

int main(void) {
    Shape c = Circle{ .radius = 5 };

    int bindall_tag = -1;
    match (c) {
        case Circle { radius } => bindall_tag = radius;
        case n => bindall_tag = (int)n.tag;
    }
    assert(bindall_tag == 5);

    int first = -1, second = -1;
    match (c) {
        case Circle { radius } => first = radius;
        case Square { side } => first = side;
    }
    match (c) {
        case Circle { radius } => second = radius;
        case Square { side } => second = side;
    }
    assert(first == 5);
    assert(second == 5);

    Foo f = Q{ .q = 42 };
    int q = -1;
    match (f) {
        case Q { q = qv } => q = qv;
    }
    assert(q == 42);

    return 0;
}

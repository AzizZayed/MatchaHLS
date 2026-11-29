// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fsumtype-pack-tags
// Regression test for the most fragile part of -fsumtype-pack-tags:
// Parser::tryParseIntegerFieldList speculatively re-parses a copy of each
// variant's already-captured field tokens to decide eligibility, and must
// unconditionally drain any partially-consumed injected token stream when
// it bails out early (e.g. on a non-integer field like `double`), or the
// Preprocessor's lexer stack is left corrupted for everything parsed
// afterward. `Shape` here is ineligible (double fields) and must fall
// back to the traditional tag-enum+union representation; `AfterFallback`,
// declared immediately after it, must still parse and auto-pack
// correctly, proving the fallback didn't corrupt subsequent parsing.
#include <assert.h>
#include <stdint.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

sumtype AfterFallback {
    First { int x; },
    Second { int y; },
};

int main(void) {
    Shape c = Circle{ .radius = 2.0 };
    Shape s = Square{ .side = 3.0 };
    AfterFallback a = First{ .x = 42 };
    assert(sizeof(AfterFallback) == sizeof(uint64_t));

    double got_radius = 0, got_side = 0;
    int got_x = -1;
    match (c) {
        case Circle { radius } => got_radius = radius;
        case Square { side } => got_side = side;
    }
    match (s) {
        case Circle { radius } => got_radius = radius;
        case Square { side } => got_side = side;
    }
    match (a) {
        case First { x } => got_x = (int)x;
        case Second { y } => got_x = (int)y;
    }
    assert(got_radius == 2.0);
    assert(got_side == 3.0);
    assert(got_x == 42);
    return 0;
}

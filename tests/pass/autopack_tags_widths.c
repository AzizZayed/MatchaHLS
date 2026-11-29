// EXPECT: PASS
// EXTRA-FLAGS: -Xclang -fsumtype-pack-tags
// Exercises -fsumtype-pack-tags tag-width computation (ceil(log2(N)),
// minimum 1 bit) across several variant counts and no-payload/mixed
// variants, plus a non-eligible sumtype (a pointer field) declared
// alongside them to confirm eligible/ineligible sumtypes in the same
// file don't interfere with each other regardless of ordering.
//   Pair (2 variants, all-int payload)  -> 1-bit tag, 32-bit payload -> 64
//   Node (pointer field)                -> ineligible, traditional repr
//   Tri  (3 no-payload variants)        -> 2-bit tag, no payload -> 8
//   Five (5 variants, mixed no-payload/int) -> 3-bit tag, up to 32-bit
//        payload (35 bits needed) -> 64
#include <assert.h>
#include <stdint.h>

sumtype Pair {
    A { int x; },
    B { int y; },
};

sumtype Node {
    Leaf { int val; },
    Branch { int *ptr; },
};

sumtype Tri {
    T1,
    T2,
    T3,
};

sumtype Five {
    E0,
    E1 { char c; },
    E2 { short s; },
    E3,
    E4 { int i; },
};

int main(void) {
    assert(sizeof(Pair) == sizeof(uint64_t));
    assert(sizeof(Tri) == sizeof(uint8_t));
    assert(sizeof(Five) == sizeof(uint64_t));

    Pair p = A{ .x = 10 };
    Node n = Leaf{ .val = 99 };
    Tri t2 = T2;
    Five f = E4{ .i = 1234 };

    int got_x = -1;
    match (p) {
        case A { x } => got_x = (int)x;
        case B { y } => got_x = (int)y;
    }
    assert(got_x == 10);

    int got_val = -1;
    match (n) {
        case Leaf { val } => got_val = val;
        case Branch { ptr } => (void)ptr;
    }
    assert(got_val == 99);

    int is_t2 = 0;
    match (t2) {
        case T1 => is_t2 = 0;
        case T2 => is_t2 = 1;
        case T3 => is_t2 = 0;
    }
    assert(is_t2);

    int got_i = -1;
    match (f) {
        case E0 => got_i = 0;
        case E1 { c } => got_i = (int)c;
        case E2 { s } => got_i = (int)s;
        case E3 => got_i = 0;
        case E4 { i } => got_i = (int)i;
    }
    assert(got_i == 1234);
    return 0;
}

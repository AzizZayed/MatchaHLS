#include <stdio.h>

/* Regression test for a real bug found via chstone_mips.mt: a match nested
   inside another match's bind-all arm. Each 'match' statement's own
   printPretty call re-prints its ENTIRE subtree, including any nested
   match's already-parsed AST -- so an outer match's own printPretty
   (which typically wins, since Rewriter replaces the larger, enclosing
   source range) must still honor the inner match's own hide/inline
   decisions, not just its own. This requires the hide/substitute state
   to be shared across the whole parse (Parser::MatchBindingHiddenDecls/
   MatchBindingSubstitutions), not local to one ParseMatchStatement call. */
sumtype Foo {
    A,
    B { int x; },
    C { int y; },
};

int use(Foo f) {
    int result = 0;
    match (f) {
        case A => result = -1;
        case tagged =>
            match (tagged) {
                case A => result = -2;
                case B { x } => result = x;   /* 1 use -> must be inlined */
                case C { y } => result = y;   /* 1 use -> must be inlined */
            }
    }
    return result;
}

int main(void) {
    printf("%d %d %d\n",
           use(A), use(B{ .x = 7 }), use(C{ .y = 9 }));
    return 0;
}

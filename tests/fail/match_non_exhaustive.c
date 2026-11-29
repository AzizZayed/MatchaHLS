// EXPECT: FAIL
// EXPECT-ERROR: is not exhaustive
// A match that doesn't cover every variant and has no wildcard catch-all
// must be rejected -- this is the main safety property match is supposed
// to provide.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) { case Circle { radius } => (void)radius; } }

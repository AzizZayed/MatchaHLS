// EXPECT: FAIL
// EXPECT-ERROR: can never execute
// A variant-specific arm appearing after a 'case _' catch-all can never
// run (the wildcard already swallowed it) and must be rejected as dead
// code, not silently accepted.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) {
  case _ => (void)0;
  case Square { side } => (void)side;
} }

// EXPECT: FAIL
// EXPECT-ERROR: already handled by an earlier
// Two arms for the same variant must be rejected as a duplicate/unreachable
// arm, not silently accept the second.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) {
  case Circle { radius } => (void)radius;
  case Circle { radius } => (void)radius;
  case Square { side } => (void)side;
} }

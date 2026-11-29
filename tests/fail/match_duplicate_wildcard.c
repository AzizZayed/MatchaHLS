// EXPECT: FAIL
// EXPECT-ERROR: duplicate catch-all
// A second 'case _' is a genuine mistake, not a defensive pattern (unlike a
// single trailing catch-all after full explicit coverage, which is allowed)
// -- it must be rejected outright, same as any other duplicate/unreachable
// arm.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) {
  case Circle { radius } => (void)radius;
  case _ => (void)0;
  case _ => (void)1;
} }

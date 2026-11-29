// EXPECT: FAIL
// EXPECT-ERROR: duplicate catch-all pattern
// '_' and a lowercase bind-all pattern (like 'n') are both catch-alls, so
// mixing the two kinds is still a duplicate catch-all, not two distinct
// pattern kinds that could coexist.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) {
  case Circle { radius } => (void)radius;
  case _ => (void)0;
  case n => (void)n;
} }

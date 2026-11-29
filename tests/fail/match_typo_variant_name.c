// EXPECT: FAIL
// EXPECT-ERROR: is not a known sumtype variant
// An uppercase-leading but misspelled variant name must still be rejected
// as an unknown variant, NOT silently accepted as some other pattern kind
// -- this is the whole point of requiring uppercase variant names: casing
// alone can't turn a typo into an accidentally-valid bind-all pattern,
// since 'Circl' (uppercase) is never treated as a bind-all candidate.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
void f(Shape s) { match (s) {
  case Circl { radius } => (void)radius;
  case Square { side } => (void)side;
} }

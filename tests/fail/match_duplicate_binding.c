// EXPECT: FAIL
// EXPECT-ERROR: is already bound earlier in this pattern
// Renaming two different fields to the same local name in one pattern must
// be rejected directly and clearly, not left to surface as a confusing
// "redefinition" error from the desugared code.
sumtype Point3 { Point { double x; double y; double z; }, };
void f(Point3 p) { match (p) { case Point { x = a, y = a, z = a } => (void)a; } }

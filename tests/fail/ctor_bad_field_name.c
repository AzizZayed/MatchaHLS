// EXPECT: FAIL
// EXPECT-ERROR: does not refer to any field
// Constructing a variant with a field name that doesn't exist on it must be
// rejected. This comes for free from Clang's ordinary designated-initializer
// checking on the desugared anonymous struct -- no bespoke field-checking
// code needed in the sumtype/match implementation itself.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
int main(void) { Shape c = Circle{ .nonexistent = 2.0 }; return 0; }

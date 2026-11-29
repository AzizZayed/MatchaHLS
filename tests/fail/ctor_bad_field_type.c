// EXPECT: FAIL
// EXPECT-ERROR: incompatible type
// Constructing a variant with a value of the wrong type for a field must be
// rejected. Also comes for free from Clang's ordinary designated-initializer
// type-checking on the desugared anonymous struct.
sumtype Shape { Circle { double radius; }, Square { double side; }, };
int main(void) { Shape c = Circle{ .radius = "oops" }; return 0; }

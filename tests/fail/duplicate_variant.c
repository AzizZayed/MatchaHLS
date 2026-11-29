// EXPECT: FAIL
// EXPECT-ERROR: duplicate variant
// A sumtype declaring the same variant name twice must be rejected by Sema,
// not silently accept the second (which would otherwise shadow/overwrite
// the first variant's tag value).
sumtype Shape {
    Circle { double radius; },
    Circle { double r2; },
};

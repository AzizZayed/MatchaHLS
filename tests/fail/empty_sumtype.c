// EXPECT: FAIL
// EXPECT-ERROR: must declare at least one variant
// A sumtype with zero variants is meaningless (no value could ever be
// constructed) and must be rejected rather than silently producing a
// degenerate tagged struct.
sumtype Empty {
};

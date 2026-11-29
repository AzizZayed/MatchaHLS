// EXPECT: FAIL
// EXPECT-ERROR: must start with an uppercase letter
// Variant names must start uppercase -- this is what lets match patterns
// disambiguate a variant reference from a lowercase bind-all pattern
// ('case n') purely by leading case, with no name-resolution/scoping
// needed and no risk of a typo'd variant name silently becoming a
// catch-all binding instead of an error.
sumtype Shape { circle { double radius; }, Square { double side; }, };

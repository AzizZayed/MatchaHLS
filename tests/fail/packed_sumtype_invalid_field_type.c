// EXPECT: FAIL
// EXPECT-ERROR: expected a bit-field type
// Regression test for a real infinite-loop bug: a non-integral (or
// otherwise unrecognized) bit-field type must be rejected with a clean,
// terminating error -- not spin forever re-parsing the same token. This
// exact shape (an unrecognized identifier immediately followed by ';')
// previously hung until Clang's internal error-count limit aborted it,
// because the failed ParseTypeName() call consumed nothing and the
// following SkipUntil(..., StopBeforeMatch) was then a no-op when already
// sitting on the ';'.
#include <stdint.h>
sumtype Foo : uint8_t { Q { u1 = 1; double q; }, };

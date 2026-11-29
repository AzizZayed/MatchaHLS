// EXPECT: PASS
// A variant with no payload can omit the '{ }' entirely -- in its
// declaration ('None' instead of 'None {}'), in a match pattern
// ('case None =>' instead of 'case None {} =>'), and when constructing a
// value ('None' instead of 'None{}'). All three are exactly equivalent to
// writing the explicit empty braces.
#include <stdio.h>

sumtype Option {
    Some { double value; },
    None,
};

double unwrap_or(Option o, double fallback) {
    match (o) {
        case Some { value } => return value;
        case None => return fallback;
    }
}

int main(void) {
    Option a = Some{ .value = 42.0 };
    Option b = None;
    printf("a=%.1f\n", unwrap_or(a, -1.0));
    printf("b=%.1f\n", unwrap_or(b, -1.0));
    return 0;
}

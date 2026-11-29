// EXPECT: PASS
// sumtype/match/constructor must all work correctly when compiled as C++
// (not just C). The tag enum is synthesized as its own separate top-level
// declaration rather than nested inside the struct specifically so this
// works: in C++ (unlike C), an enum nested inside a struct/class scopes
// its enumerators as members of that class, breaking unqualified access
// from match patterns and constructors.
//
// Known v1 limitation (not tested here as a failure case, just documented):
// a sumtype declared inside a namespace can only be constructed/matched
// using an *unqualified* variant name (from inside the namespace, or after
// 'using namespace'/'using Ns::Variant') -- explicit qualification like
// 'shapes::Circle{...}' from outside isn't recognized, since our
// constructor/pattern lookup only intercepts bare identifiers, not
// qualified-id syntax. Likewise, a sumtype declared as a C++ class member
// isn't supported at all in v1 (only namespace/global/function scope).
#include <cstdio>

namespace shapes {

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

double area(Shape s) {
    match (s) {
        case Circle { radius } => return 3.14159 * radius * radius;
        case Square { side } => return side * side;
    }
}

Shape make_circle(double r) {
    return Circle{ .radius = r };
}

} // namespace shapes

int main() {
    using namespace shapes;
    Shape c = Circle{ .radius = 2.0 };
    printf("area=%.4f\n", area(c));
    printf("area2=%.4f\n", area(make_circle(3.0)));
    return 0;
}

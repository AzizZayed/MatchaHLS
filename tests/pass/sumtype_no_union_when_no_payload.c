// EXPECT: PASS
// A sumtype where NO variant carries a payload (a plain enum-like sum type)
// must desugar with no 'union ... as;' member at all -- there's nothing to
// store. sizeof(Signal) must be just the tag enum's size (4), not padded
// out by a wasted union of empty structs.
#include <stdio.h>
#include <assert.h>

sumtype Signal {
    Start,
    Stop,
    Pause,
};

const char *name(Signal s) {
    match (s) {
        case Start => return "start";
        case Stop => return "stop";
        case Pause => return "pause";
    }
}

int main(void) {
    Signal s = Start;
    assert(sizeof(Signal) == sizeof(int));
    printf("%s\n", name(s));
    return 0;
}

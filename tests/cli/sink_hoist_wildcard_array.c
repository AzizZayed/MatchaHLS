#include <stdio.h>

/* Regression fixture for a real gap: a reducible wildcard that writes an
   array sink used to force the WHOLE wildcard case back to residual (no
   representation for a value with no concrete tag in the array-commit
   model), rather than being layered on top as its own independently
   guarded commit -- exactly the trick already used for scalar sinks.
   'arr[1] = 99' (the wildcard's own write, matching SetB) must now hoist
   into 'if (!(named_pred)) arr[1] = ...;' instead of staying residual. */
sumtype Op {
    SetA { int val; },
    SetB { int val; },
};

int run(Op *prog, int n) {
    int arr[4] = { 0, 0, 0, 0 };
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case SetA { val } => arr[0] = val;
            case _ => arr[1] = 99;
        }
    }
    return arr[0] * 10 + arr[1];
}

int main(void) {
    Op prog[2];
    prog[0] = SetA{ .val = 5 };
    prog[1] = SetB{ .val = 7 };
    printf("%d\n", run(prog, 2));
    return 0;
}

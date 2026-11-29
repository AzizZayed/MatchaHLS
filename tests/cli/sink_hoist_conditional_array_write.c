#include <stdio.h>

/* Conditional (branch-guarded) array write: matches
   CaseInterpreter::handleIf's three-way array-merge logic.
   - SetOne: a single if with no else -- falls back to a self-
     referencing read of the array.
   - SetBoth: an if/else where BOTH branches write the SAME index --
     merges into one ternary, no self-reference needed.
   - SetDiff: an if/else where the two branches write DIFFERENT indices
     -- a genuine alias hazard, must stay residual.

   'arr' is a plain global here (not a function parameter): a write to a
   function-parameter array is never hoisted at all (a separate rule),
   which would make this fixture stop exercising the conditional-merge
   logic it's actually meant to test. */
sumtype Op {
    SetOne { int idx, val, cond; },
    SetBoth { int idx, a, b, cond; },
    SetDiff { int idx1, idx2, a, b, cond; },
};

int arr[4];

void run(Op *prog, int n) {
    for (int i = 0; i < n; i++) {
        Op op = prog[i];
        match (op) {
            case SetOne { idx, val, cond } => {
                if (cond) arr[idx] = val;
            }
            case SetBoth { idx, a, b, cond } => {
                if (cond) arr[idx] = a; else arr[idx] = b;
            }
            case SetDiff { idx1, idx2, a, b, cond } => {
                if (cond) arr[idx1] = a; else arr[idx2] = b;
            }
        }
    }
}

int main(void) {
    arr[0] = 1; arr[1] = 2; arr[2] = 3; arr[3] = 4;
    Op p1[1]; p1[0] = SetOne{ .idx = 2, .val = 99, .cond = 1 };
    run(p1, 1);
    printf("%d %d %d %d\n", arr[0], arr[1], arr[2], arr[3]); /* 1 2 99 4 */

    arr[0] = 1; arr[1] = 2; arr[2] = 3; arr[3] = 4;
    Op p2[1]; p2[0] = SetOne{ .idx = 2, .val = 99, .cond = 0 };
    run(p2, 1);
    printf("%d %d %d %d\n", arr[0], arr[1], arr[2], arr[3]); /* unchanged: 1 2 3 4 */

    arr[0] = 0; arr[1] = 0; arr[2] = 0; arr[3] = 0;
    Op p3[1]; p3[0] = SetBoth{ .idx = 1, .a = 10, .b = 20, .cond = 1 };
    run(p3, 1);
    printf("%d\n", arr[1]); /* cond true -> a = 10 */

    arr[0] = 0; arr[1] = 0; arr[2] = 0; arr[3] = 0;
    Op p4[1]; p4[0] = SetBoth{ .idx = 1, .a = 10, .b = 20, .cond = 0 };
    run(p4, 1);
    printf("%d\n", arr[1]); /* cond false -> b = 20 */

    arr[0] = 5; arr[1] = 6; arr[2] = 7; arr[3] = 8;
    Op p5[1]; p5[0] = SetDiff{ .idx1 = 0, .idx2 = 3, .a = 99, .b = 88, .cond = 1 };
    run(p5, 1);
    printf("%d %d %d %d\n", arr[0], arr[1], arr[2], arr[3]); /* cond true -> arr[0]=99: 99 6 7 8 */

    return 0;
}

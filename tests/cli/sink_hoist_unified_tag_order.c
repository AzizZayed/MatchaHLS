#include <stdio.h>

/* Sink candidate declarations (scalar and array alike) are built in one
   unified pass, sorted by each sink's own minimum writer tag value --
   not a fixed "every scalar sink, then every array sink" grouping.
   'arr' (array sink, written by tag 0) has a strictly lower minimum
   writer tag than 'acc' (scalar sink, written by tags 1 and 2), so the
   unified ordering must declare arr's candidate before acc's. */
sumtype Op {
    Add { int idx, delta; },
    Beq { int cond, val; },
    Halt,
};

int arr[4];

void run(Op *prog, int n) {
    int acc = 0;
    for (int i = 0; i < n; i++) {
        Op op = prog[i];
        match (op) {
            case Add { idx, delta } => arr[idx] += delta;
            case Beq { cond, val } => { if (cond) acc = val; }
            case Halt => acc = -1;
        }
    }
    printf("%d %d %d %d %d\n", arr[0], arr[1], arr[2], arr[3], acc);
}

int main(void) {
    arr[0] = 1; arr[1] = 2; arr[2] = 3; arr[3] = 4;
    Op prog[3];
    prog[0] = Add{ .idx = 1, .delta = 10 };
    prog[1] = Beq{ .cond = 1, .val = 7 };
    prog[2] = Halt;
    run(prog, 3);
    return 0;
}

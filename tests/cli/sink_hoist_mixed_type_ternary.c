#include <cstdint>
#include <cstdio>

/* Regression test for a real bug found while comparing against the real
   optimizer.py's own reference output: under a non-scalar --bitint-
   backend, CaseInterpreter::handleIf's own scalar-merge ternary can end
   up combining a bit-precise field value (e.g. Cond's own 'target',
   cast to its exact ac_int<16,true>/ap_int<16> type per the match-bound
   field policy) with a plain native self-reference (next_pc, an
   ordinary int) -- 'next_pc = (flag) ? (target) : (next_pc);' -- and
   since ac_int/ap_int have a non-explicit converting constructor in
   both directions, the two branches have no single common type,
   producing a genuine compile error ("operands to '?:' have different
   types") the moment this merge happens BEFORE the outer declareTemp
   assignment (which by itself only fixes the case where two ALREADY-
   SEPARATE candidates are combined afterward, not a ternary already
   baked into one candidate's own text).

   Fixed by casting a bit-precise-typed local down to the smallest
   containing native integer type the MOMENT it enters CaseInterpreter's
   Env (mirroring the real reference tool's own decode_field, whose
   docstring states exactly this reasoning: "keeps decoded values out of
   the ac_int type domain, so they never form an ambiguous ac_int ? :
   native ternary"). */
sumtype Op {
    Cond { short target; bool flag; },
    Other,
};

void run(Op *prog, int n) {
    int next_pc = 0;
    for (int i = 0; i < n; i++) {
        Op op = prog[i];
        match (op) {
            case Cond { target, flag } =>
                if (flag) next_pc = target;
            case Other => next_pc = next_pc + 1;
        }
    }
    printf("%d\n", next_pc);
}

int main(void) {
    Op prog1[2];
    prog1[0] = Cond{ .target = 42, .flag = true };
    prog1[1] = Other{};
    run(prog1, 2); /* flag true: next_pc = 42, then +1 = 43 */

    Op prog2[2];
    prog2[0] = Cond{ .target = 42, .flag = false };
    prog2[1] = Other{};
    run(prog2, 2); /* flag false: next_pc stays 0, then +1 = 1 */

    return 0;
}

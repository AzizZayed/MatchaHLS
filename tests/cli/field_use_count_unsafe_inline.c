#include <stdio.h>

/* Regression test for a real bug: a field-bind read exactly once would
   normally be inlined (its own declaration dropped, its one use site
   spliced with the extraction expression directly) -- but if that one
   use is itself inside ANOTHER local variable's own initializer (e.g.
   'int dp = dport;'), the substitution can never actually apply: Clang's
   DeclPrinter (which prints a *kept* local's own initializer) never
   threads a PrinterHelper through, unlike ordinary statement printing --
   every call site in DeclPrinter.cpp that prints a VarDecl's init passes
   a hardcoded null helper. Before the fix, this produced a bare, now-
   undeclared 'dport'/'flags' reference that failed to compile (found via
   packet_filter.mt, whose Tcp arm has exactly this shape). The fix keeps
   the field-bind's own declaration instead of inlining it whenever its
   single use is unsafe this way. */
sumtype Packet {
    Tcp { int src, dst, sport, dport, len, flags; },
    Udp { int src, dst, sport, dport, len; },
};

int classify(Packet p) {
    int accept = 0;
    match (p) {
        case Tcp { src, dst, sport, dport, len, flags } => {
            int dp = dport;
            int fl = flags;
            accept = dp + fl;
        }
        /* Udp's own dport is used directly in a plain expression
           statement (not nested inside another local's initializer),
           so it's still safely inlined -- confirming the fix doesn't
           overcorrect and disable inlining in the safe, ordinary case. */
        case Udp { src, dst, sport, dport, len } => accept = dport;
    }
    return accept;
}

int main(void) {
    Packet tcp = Tcp{ .src = 1, .dst = 2, .sport = 3, .dport = 4, .len = 5, .flags = 6 };
    Packet udp = Udp{ .src = 1, .dst = 2, .sport = 3, .dport = 7, .len = 5 };
    printf("%d %d\n", classify(tcp), classify(udp));
    return 0;
}

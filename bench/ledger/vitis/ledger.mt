// ledger -- MatchaHLS source (sum-type + match), mem offchip.
//
// A bank ledger over NACCT accounts, applying a fixed batch of PROG_SIZE
// transactions.  Each transaction is a tagged union; every account starts at 0.
// There is no terminator transaction - the batch is always exactly PROG_SIZE
// long, so the loop trip count is static.  The result is the account balance
// array, written to out[0 .. NACCT-1].
//
// Transactions:
//
//   DEPOSIT  (acct, amt)          bal[acct] += amt
//   WITHDRAW (acct, amt)          bal[acct] -= amt
//   TRANSFER (from, to, amt)      bal[from] -= amt, bal[to] += amt
//   INTEREST (acct, rate_bp)      bal[acct] += bal[acct] * rate_bp / 10000
//                                 (rate_bp is basis points, so 500 = 5%)
//
// A WITHDRAW or TRANSFER whose source account cannot cover `amt` is refused: it
// is simply not applied, and no account changes.  Balances therefore never go
// negative.  Nothing is reported about a refusal; it is only visible as the
// balance having stayed put.

#include <cstdint>

typedef int32_t s32;

constexpr int PROG_SIZE = 32;
constexpr int NACCT = 16;

sumtype Txn {
  Deposit { s32 acct, amt; },
  Withdraw { s32 acct, amt; },
  Transfer { s32 from, to, amt; },
  Interest { s32 acct, rate_bp; },
};

void run_ledger(Txn* prog, s32* out) {
#pragma HLS INTERFACE m_axi port = prog offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE m_axi port = out offset = slave bundle = gmem1 depth = NACCT
#pragma HLS INTERFACE s_axilite port = prog
#pragma HLS INTERFACE s_axilite port = out
#pragma HLS INTERFACE s_axilite port = return
    Txn prog_l[PROG_SIZE];
    for (int i = 0; i < PROG_SIZE; i++) prog_l[i] = prog[i];
    s32 bal[NACCT];
    for (int i = 0; i < NACCT; i++) bal[i] = 0;

    int pc = 0;
    while (pc < PROG_SIZE) {
        Txn t = prog_l[pc];
        match (t) {
            case Deposit { acct, amt } => bal[acct] += amt;
            case Withdraw { acct, amt } => bal[acct] = (bal[acct] >= amt) ? (bal[acct] - amt) : bal[acct];
            case Transfer { from, to, amt } => {
                if (bal[from] >= amt) {
                    bal[from] -= amt;
                    bal[to] += amt;
                }
            }
            case Interest { acct, rate_bp } => bal[acct] += (s32) (((int64_t) bal[acct] * rate_bp) / 10000);
        }
        pc++;
    }
    for (int i = 0; i < NACCT; i++) out[i] = bal[i];
}

#include <cstdio>

static void check(const char *name, s32 got, s32 exp, int *pass, int *fail) {
    if (got == exp) {
        printf("PASS  %s = %d\n", name, (int)got);
        (*pass)++;
    } else {
        printf("FAIL  %s: expected %d, got %d\n", name, (int)exp, (int)got);
        (*fail)++;
    }
}

int main() {
    static Txn prog[PROG_SIZE];
    static s32 out[NACCT];
    int pass = 0, fail = 0;

    // Exactly PROG_SIZE transactions.
    int p = 0;
    prog[p++] = Deposit{ .acct = 0, .amt = 100 };             //  0  a0 = 100
    prog[p++] = Deposit{ .acct = 1, .amt = 200 };             //  1  a1 = 200
    prog[p++] = Deposit{ .acct = 2, .amt = 300 };             //  2  a2 = 300
    prog[p++] = Deposit{ .acct = 3, .amt = 50 };              //  3  a3 = 50
    prog[p++] = Deposit{ .acct = 4, .amt = 400 };             //  4  a4 = 400
    prog[p++] = Deposit{ .acct = 5, .amt = 500 };             //  5  a5 = 500
    prog[p++] = Transfer{ .from = 0, .to = 1, .amt = 30 };    //  6  a0 = 70,  a1 = 230
    prog[p++] = Withdraw{ .acct = 2, .amt = 100 };            //  7  a2 = 200
    prog[p++] = Interest{ .acct = 1, .rate_bp = 500 };        //  8  a1 = 241  (230 + 5%)
    prog[p++] = Withdraw{ .acct = 3, .amt = 80 };             //  9  a3 = 50   REFUSED: 50 < 80
    prog[p++] = Deposit{ .acct = 6, .amt = 600 };             // 10  a6 = 600
    prog[p++] = Transfer{ .from = 4, .to = 5, .amt = 100 };   // 11  a4 = 300, a5 = 600
    prog[p++] = Interest{ .acct = 2, .rate_bp = 1000 };       // 12  a2 = 220  (200 + 10%)
    prog[p++] = Withdraw{ .acct = 5, .amt = 50 };             // 13  a5 = 550
    prog[p++] = Deposit{ .acct = 7, .amt = 700 };             // 14  a7 = 700
    prog[p++] = Transfer{ .from = 6, .to = 7, .amt = 200 };   // 15  a6 = 400, a7 = 900
    prog[p++] = Withdraw{ .acct = 4, .amt = 1000 };           // 16  a4 = 300  REFUSED: 300 < 1000
    prog[p++] = Deposit{ .acct = 8, .amt = 800 };             // 17  a8 = 800
    prog[p++] = Interest{ .acct = 8, .rate_bp = 250 };        // 18  a8 = 820  (800 + 2.5%)
    prog[p++] = Transfer{ .from = 8, .to = 9, .amt = 300 };   // 19  a8 = 520, a9 = 300
    prog[p++] = Withdraw{ .acct = 9, .amt = 300 };            // 20  a9 = 0
    prog[p++] = Deposit{ .acct = 10, .amt = 1000 };           // 21  a10 = 1000
    prog[p++] = Withdraw{ .acct = 10, .amt = 400 };           // 22  a10 = 600
    prog[p++] = Interest{ .acct = 10, .rate_bp = 100 };       // 23  a10 = 606  (600 + 1%)
    prog[p++] = Transfer{ .from = 10, .to = 11, .amt = 606 }; // 24  a10 = 0,  a11 = 606
    prog[p++] = Deposit{ .acct = 12, .amt = 120 };            // 25  a12 = 120
    prog[p++] = Withdraw{ .acct = 12, .amt = 100 };           // 26  a12 = 20
    prog[p++] = Transfer{ .from = 12, .to = 13, .amt = 50 };  // 27  a12 = 20  REFUSED: 20 < 50, a13 stays 0
    prog[p++] = Deposit{ .acct = 14, .amt = 140 };            // 28  a14 = 140
    prog[p++] = Interest{ .acct = 14, .rate_bp = 10000 };     // 29  a14 = 280  (140 + 100%)
    prog[p++] = Withdraw{ .acct = 14, .amt = 80 };            // 30  a14 = 200
    prog[p++] = Deposit{ .acct = 15, .amt = 150 };            // 31  a15 = 150

    for (int i = 0; i < NACCT; i++) out[i] = 0;
    run_ledger(prog, out);

    static const s32 expect[NACCT] = {70,  241, 220, 50,  300, 550, 400, 900,
                                      520, 0,   0,   606, 20,  0,   200, 150};
    static const char *names[NACCT] = {"a0", "a1", "a2",  "a3",  "a4",  "a5",  "a6",  "a7",
                                       "a8", "a9", "a10", "a11", "a12", "a13", "a14", "a15"};
    for (int i = 0; i < NACCT; i++) check(names[i], out[i], expect[i], &pass, &fail);

    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}

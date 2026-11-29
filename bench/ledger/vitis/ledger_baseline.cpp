#include <cstdint>
#include <cstdio>

// ledger -- toolchain vitis, unoptimized hand-written baseline (optimizer/ reads this)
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

typedef int32_t s32;
constexpr int PROG_SIZE = 32;
constexpr int NACCT = 16;

enum TxnTag { DEPOSIT, WITHDRAW, TRANSFER, INTEREST };

struct DepositData {
    s32 acct;
    s32 amt;
};
struct WithdrawData {
    s32 acct;
    s32 amt;
};
struct TransferData {
    s32 from;
    s32 to;
    s32 amt;
};
struct InterestData {
    s32 acct;
    s32 rate_bp;
};
union TxnData {
    DepositData deposit;
    WithdrawData withdraw;
    TransferData transfer;
    InterestData interest;
};

struct Txn {
    TxnTag tag;
    TxnData data;
    Txn() : tag(DEPOSIT), data{} {
    }
    Txn(TxnTag t, const TxnData &d) : tag(t), data(d) {
    }
    // Payload staged into a zero-initialised TxnData, then the Txn is
    // constructed in one step; see packet_filter.cpp for why not designated
    // initialisers.
    static Txn deposit(s32 a, s32 amt) {
        TxnData x{};
        x.deposit = DepositData{a, amt};
        return Txn(DEPOSIT, x);
    }
    static Txn withdraw(s32 a, s32 amt) {
        TxnData x{};
        x.withdraw = WithdrawData{a, amt};
        return Txn(WITHDRAW, x);
    }
    static Txn transfer(s32 f, s32 t, s32 amt) {
        TxnData x{};
        x.transfer = TransferData{f, t, amt};
        return Txn(TRANSFER, x);
    }
    static Txn interest(s32 a, s32 bp) {
        TxnData x{};
        x.interest = InterestData{a, bp};
        return Txn(INTEREST, x);
    }
};

void run_ledger(Txn *prog, s32 *out) {
#pragma HLS INTERFACE m_axi port = prog offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE m_axi port = out offset = slave bundle = gmem1 depth = NACCT
#pragma HLS INTERFACE s_axilite port = prog
#pragma HLS INTERFACE s_axilite port = out
#pragma HLS INTERFACE s_axilite port = return
    Txn prog_l[PROG_SIZE];
    for (int i = 0; i < PROG_SIZE; i++)
        prog_l[i] = prog[i];
    s32 bal[NACCT];
    for (int i = 0; i < NACCT; i++)
        bal[i] = 0;

    int pc = 0;
    while (pc < PROG_SIZE) {
        Txn t = prog_l[pc];
        switch (t.tag) {
        case DEPOSIT:
            bal[t.data.deposit.acct] += t.data.deposit.amt;
            break;
        case WITHDRAW: {
            s32 a = t.data.withdraw.acct, m = t.data.withdraw.amt;
            bal[a] = (bal[a] >= m) ? (bal[a] - m) : bal[a];
            break;
        }
        case TRANSFER: {
            s32 f = t.data.transfer.from, to = t.data.transfer.to, m = t.data.transfer.amt;
            if (bal[f] >= m) {
                bal[f] -= m;
                bal[to] += m;
            }
            break;
        }
        case INTEREST: {
            s32 a = t.data.interest.acct;
            bal[a] += (s32)(((int64_t)bal[a] * t.data.interest.rate_bp) / 10000);
            break;
        }
        }
        pc++;
    }
    for (int i = 0; i < NACCT; i++)
        out[i] = bal[i];
}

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
    prog[p++] = Txn::deposit(0, 100);       //  0  a0 = 100
    prog[p++] = Txn::deposit(1, 200);       //  1  a1 = 200
    prog[p++] = Txn::deposit(2, 300);       //  2  a2 = 300
    prog[p++] = Txn::deposit(3, 50);        //  3  a3 = 50
    prog[p++] = Txn::deposit(4, 400);       //  4  a4 = 400
    prog[p++] = Txn::deposit(5, 500);       //  5  a5 = 500
    prog[p++] = Txn::transfer(0, 1, 30);    //  6  a0 = 70,  a1 = 230
    prog[p++] = Txn::withdraw(2, 100);      //  7  a2 = 200
    prog[p++] = Txn::interest(1, 500);      //  8  a1 = 241  (230 + 5%)
    prog[p++] = Txn::withdraw(3, 80);       //  9  a3 = 50   REFUSED: 50 < 80
    prog[p++] = Txn::deposit(6, 600);       // 10  a6 = 600
    prog[p++] = Txn::transfer(4, 5, 100);   // 11  a4 = 300, a5 = 600
    prog[p++] = Txn::interest(2, 1000);     // 12  a2 = 220  (200 + 10%)
    prog[p++] = Txn::withdraw(5, 50);       // 13  a5 = 550
    prog[p++] = Txn::deposit(7, 700);       // 14  a7 = 700
    prog[p++] = Txn::transfer(6, 7, 200);   // 15  a6 = 400, a7 = 900
    prog[p++] = Txn::withdraw(4, 1000);     // 16  a4 = 300  REFUSED: 300 < 1000
    prog[p++] = Txn::deposit(8, 800);       // 17  a8 = 800
    prog[p++] = Txn::interest(8, 250);      // 18  a8 = 820  (800 + 2.5%)
    prog[p++] = Txn::transfer(8, 9, 300);   // 19  a8 = 520, a9 = 300
    prog[p++] = Txn::withdraw(9, 300);      // 20  a9 = 0
    prog[p++] = Txn::deposit(10, 1000);     // 21  a10 = 1000
    prog[p++] = Txn::withdraw(10, 400);     // 22  a10 = 600
    prog[p++] = Txn::interest(10, 100);     // 23  a10 = 606  (600 + 1%)
    prog[p++] = Txn::transfer(10, 11, 606); // 24  a10 = 0,  a11 = 606
    prog[p++] = Txn::deposit(12, 120);      // 25  a12 = 120
    prog[p++] = Txn::withdraw(12, 100);     // 26  a12 = 20
    prog[p++] = Txn::transfer(12, 13, 50);  // 27  a12 = 20  REFUSED: 20 < 50, a13 stays 0
    prog[p++] = Txn::deposit(14, 140);      // 28  a14 = 140
    prog[p++] = Txn::interest(14, 10000);   // 29  a14 = 280  (140 + 100%)
    prog[p++] = Txn::withdraw(14, 80);      // 30  a14 = 200
    prog[p++] = Txn::deposit(15, 150);      // 31  a15 = 150

    for (int i = 0; i < NACCT; i++)
        out[i] = 0;
    run_ledger(prog, out);

    static const s32 expect[NACCT] = {70,  241, 220, 50,  300, 550, 400, 900,
                                      520, 0,   0,   606, 20,  0,   200, 150};
    static const char *names[NACCT] = {"a0", "a1", "a2",  "a3",  "a4",  "a5",  "a6",  "a7",
                                       "a8", "a9", "a10", "a11", "a12", "a13", "a14", "a15"};
    for (int i = 0; i < NACCT; i++)
        check(names[i], out[i], expect[i], &pass, &fail);

    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}

// packet_filter -- MatchaHLS source (sum-type + match), mem onchip.

#include <cstdint>

typedef int32_t s32;
typedef uint32_t u32;

constexpr int STREAM_SIZE = 32;
constexpr s32 SYN = 1, ACK = 2;

sumtype Packet {
  Tcp { u32 src, dst; s32 sport, dport, len, flags; },
  Udp { u32 src, dst; s32 sport, dport, len; },
  Icmp { u32 src, dst; s32 type, len; },
  Arp { u32 sip, tip; },
};

u32 run_packet_filter(Packet* stream) {
#pragma HLS INTERFACE m_axi port = stream offset = slave bundle = gmem0 depth = STREAM_SIZE
#pragma HLS INTERFACE s_axilite port = stream
#pragma HLS INTERFACE s_axilite port = return
    Packet prog_l[STREAM_SIZE];
    for (int i = 0; i < STREAM_SIZE; i++) prog_l[i] = stream[i];
    u32 verdicts = 0;

    int pc = 0;
    while (pc < STREAM_SIZE) {
        Packet p = prog_l[pc];
        bool accept = false;
        match (p) {
            case Tcp { src, dst, sport, dport, len, flags } => {
                s32 dp = dport;
                s32 fl = flags;
                bool is_web = (dp == 80) || (dp == 443);
                bool inbound_syn = (fl & SYN) && !(fl & ACK);
                if (dp == 23) accept = false;
                else if (inbound_syn && !is_web)
                    accept = false;
                else
                    accept = true;
            }
            case Udp { src, dst, sport, dport, len } => accept = (dport == 53);
            case Icmp { src, dst, type, len } => accept = false;
            case Arp { sip, tip } => accept = true;
        }
        if (accept) verdicts |= ((u32) 1 << pc);
        pc++;
    }
    return verdicts;
}

#include <cstdio>

static void check_u32(const char *name, u32 got, u32 exp, int *pass, int *fail) {
    if (got == exp) {
        printf("PASS  %s = 0x%08x\n", name, got);
        (*pass)++;
    } else {
        printf("FAIL  %s: expected 0x%08x, got 0x%08x\n", name, exp, got);
        (*fail)++;
    }
}

int main() {
    static Packet stream[STREAM_SIZE];
    int pass = 0, fail = 0;

    // Exactly STREAM_SIZE packets; the comment on each is its expected verdict.
    int p = 0;
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1000, .dport = 80, .len = 500, .flags = SYN };  //  0 web SYN        accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1001, .dport = 23, .len = 40, .flags = SYN };   //  1 telnet SYN     drop
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1002, .dport = 22, .len = 40, .flags = SYN };   //  2 ssh SYN        drop
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1003, .dport = 22, .len = 60, .flags = ACK };   //  3 ssh ACK        accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1004, .dport = 53, .len = 100 };                //  4 DNS            accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1005, .dport = 123, .len = 80 };                //  5 NTP            drop
    stream[p++] = Icmp{ .src = 1, .dst = 2, .type = 8, .len = 64 };                                 //  6 ICMP echo      drop
    stream[p++] = Arp{ .sip = 1, .tip = 2 };                                                        //  7 ARP            accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1006, .dport = 443, .len = 300, .flags = SYN }; //  8 https SYN      accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1007, .dport = 23, .len = 40, .flags = ACK };   //  9 telnet ACK     drop (23 always)
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1008, .dport = 80, .len = 200, .flags = ACK };  // 10 web ACK        accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1009, .dport = 25, .len = 90, .flags = SYN };   // 11 smtp SYN       drop
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1010, .dport = 25, .len = 90, .flags = ACK };   // 12 smtp ACK       accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1011, .dport = 53, .len = 60 };                 // 13 DNS            accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1012, .dport = 67, .len = 300 };                // 14 DHCP          drop
    stream[p++] = Icmp{ .src = 1, .dst = 2, .type = 0, .len = 64 };                                 // 15 ICMP reply     drop
    stream[p++] = Arp{ .sip = 3, .tip = 4 };                                                        // 16 ARP            accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1013, .dport = 443, .len = 150, .flags = ACK }; // 17 https ACK      accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1014, .dport = 8080, .len = 70, .flags = SYN }; // 18 alt-http SYN   drop (not 80/443)
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1015, .dport = 8080, .len = 70, .flags = ACK }; // 19 alt-http ACK   accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1016, .dport = 53, .len = 120 };                // 20 DNS            accept
    stream[p++] = Icmp{ .src = 1, .dst = 2, .type = 3, .len = 32 };                                 // 21 ICMP unreach   drop
    stream[p++] = Arp{ .sip = 5, .tip = 6 };                                                        // 22 ARP            accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1017, .dport = 23, .len = 40, .flags = 0 };     // 23 telnet no-flag drop (23 always)
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1018, .dport = 80, .len = 400, .flags = 0 };    // 24 web no-flag    accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1019, .dport = 161, .len = 90 };                // 25 snmp           drop
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1020, .dport = 443, .len = 500, .flags = SYN | ACK }; // 26 https SYN+ACK  accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1021, .dport = 22, .len = 80, .flags = SYN | ACK };   // 27 ssh SYN+ACK    accept
    stream[p++] = Icmp{ .src = 1, .dst = 2, .type = 11, .len = 48 };                                      // 28 ICMP ttl       drop
    stream[p++] = Arp{ .sip = 7, .tip = 8 };                                                              // 29 ARP            accept
    stream[p++] = Udp{ .src = 1, .dst = 2, .sport = 1022, .dport = 53, .len = 40 };                       // 30 DNS            accept
    stream[p++] = Tcp{ .src = 1, .dst = 2, .sport = 1023, .dport = 21, .len = 50, .flags = SYN };         // 31 ftp SYN        drop

    // accepted: 0,3,4,7,8,10,12,13,16,17,19,20,22,24,26,27,29,30
    u32 expect = (1u << 0) | (1u << 3) | (1u << 4) | (1u << 7) | (1u << 8) | (1u << 10) |
                 (1u << 12) | (1u << 13) | (1u << 16) | (1u << 17) | (1u << 19) | (1u << 20) |
                 (1u << 22) | (1u << 24) | (1u << 26) | (1u << 27) | (1u << 29) | (1u << 30);
    check_u32("verdicts", run_packet_filter(stream), expect, &pass, &fail);

    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}

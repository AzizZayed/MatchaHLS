#include <cstdint>
#include <cstdio>

// packet_filter -- toolchain vitis, unoptimized hand-written baseline (optimizer/ reads this)
//
// A stateless firewall over a fixed stream of STREAM_SIZE packets.  Each packet
// is a tagged union of four protocol headers; the kernel decides accept/drop per
// packet and returns the verdicts as one u32 bitmask: bit n is 1 iff packet n
// was accepted.  There is no terminator packet - the stream is always exactly
// STREAM_SIZE long, so the loop trip count is static.
//
// Accept / drop rules, by protocol:
//
//   TCP   drop  destination port 23            (telnet is never allowed)
//         drop  an inbound connection attempt  (SYN set, ACK clear) unless it is
//               to a web port (80 or 443)      (only web services accept from
//                                               outside; everything else may
//                                               only reply on an established
//                                               connection)
//         accept everything else               (established / outbound traffic)
//
//   UDP   accept destination port 53 only      (DNS); drop all other UDP
//
//   ICMP  drop  always                         (no ping / no ICMP tunnelling)
//
//   ARP   accept always                        (needed for link-local operation)

typedef int32_t s32;
typedef uint32_t u32;
constexpr int STREAM_SIZE = 32;
constexpr s32 SYN = 1, ACK = 2;

enum Proto { TCP, UDP, ICMP, ARP };

struct TcpHdr {
    u32 src;
    u32 dst;
    s32 sport;
    s32 dport;
    s32 len;
    s32 flags;
};
struct UdpHdr {
    u32 src;
    u32 dst;
    s32 sport;
    s32 dport;
    s32 len;
};
struct IcmpHdr {
    u32 src;
    u32 dst;
    s32 type;
    s32 len;
};
struct ArpHdr {
    u32 sip;
    u32 tip;
};
union PktData {
    TcpHdr tcp;
    UdpHdr udp;
    IcmpHdr icmp;
    ArpHdr arp;
};

struct Packet {
    Proto tag;
    PktData data;
    Packet() : tag(TCP), data{} {
    }
    Packet(Proto t, const PktData &d) : tag(t), data(d) {
    }
    // The payload is staged into a zero-initialised PktData and the Packet is
    // then constructed in one step.  Designated initialisers (`PktData {.udp =
    // ...}`) would be more direct, but the Vitis cosim testbench preprocessor
    // drops them silently, and positional init only ever reaches `tcp`, the
    // union's first member.
    static Packet tcp(u32 s, u32 d, s32 sp, s32 dp, s32 len, s32 fl) {
        PktData x{};
        x.tcp = TcpHdr{s, d, sp, dp, len, fl};
        return Packet(TCP, x);
    }
    static Packet udp(u32 s, u32 d, s32 sp, s32 dp, s32 len) {
        PktData x{};
        x.udp = UdpHdr{s, d, sp, dp, len};
        return Packet(UDP, x);
    }
    static Packet icmp(u32 s, u32 d, s32 type, s32 len) {
        PktData x{};
        x.icmp = IcmpHdr{s, d, type, len};
        return Packet(ICMP, x);
    }
    static Packet arp(u32 sip, u32 tip) {
        PktData x{};
        x.arp = ArpHdr{sip, tip};
        return Packet(ARP, x);
    }
};

u32 run_packet_filter(Packet *stream) {
#pragma HLS INTERFACE m_axi port = stream offset = slave bundle = gmem0 depth = STREAM_SIZE
#pragma HLS INTERFACE s_axilite port = stream
#pragma HLS INTERFACE s_axilite port = return
    Packet prog_l[STREAM_SIZE];
    for (int i = 0; i < STREAM_SIZE; i++)
        prog_l[i] = stream[i];
    u32 verdicts = 0;

    int pc = 0;
    while (pc < STREAM_SIZE) {
        Packet p = prog_l[pc];
        bool accept = false;
        switch (p.tag) {
        case TCP: {
            s32 dp = p.data.tcp.dport;
            s32 fl = p.data.tcp.flags;
            bool is_web = (dp == 80) || (dp == 443);
            bool inbound_syn = (fl & SYN) && !(fl & ACK);
            if (dp == 23)
                accept = false;
            else if (inbound_syn && !is_web)
                accept = false;
            else
                accept = true;
            break;
        }
        case UDP:
            accept = (p.data.udp.dport == 53);
            break;
        case ICMP:
            accept = false;
            break;
        case ARP:
            accept = true;
            break;
        }
        if (accept)
            verdicts |= ((u32)1 << pc);
        pc++;
    }
    return verdicts;
}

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
    stream[p++] = Packet::tcp(1, 2, 1000, 80, 500, SYN);  //  0 web SYN        accept
    stream[p++] = Packet::tcp(1, 2, 1001, 23, 40, SYN);   //  1 telnet SYN     drop
    stream[p++] = Packet::tcp(1, 2, 1002, 22, 40, SYN);   //  2 ssh SYN        drop
    stream[p++] = Packet::tcp(1, 2, 1003, 22, 60, ACK);   //  3 ssh ACK        accept
    stream[p++] = Packet::udp(1, 2, 1004, 53, 100);       //  4 DNS            accept
    stream[p++] = Packet::udp(1, 2, 1005, 123, 80);       //  5 NTP            drop
    stream[p++] = Packet::icmp(1, 2, 8, 64);              //  6 ICMP echo      drop
    stream[p++] = Packet::arp(1, 2);                      //  7 ARP            accept
    stream[p++] = Packet::tcp(1, 2, 1006, 443, 300, SYN); //  8 https SYN      accept
    stream[p++] = Packet::tcp(1, 2, 1007, 23, 40, ACK);   //  9 telnet ACK     drop (23 always)
    stream[p++] = Packet::tcp(1, 2, 1008, 80, 200, ACK);  // 10 web ACK        accept
    stream[p++] = Packet::tcp(1, 2, 1009, 25, 90, SYN);   // 11 smtp SYN       drop
    stream[p++] = Packet::tcp(1, 2, 1010, 25, 90, ACK);   // 12 smtp ACK       accept
    stream[p++] = Packet::udp(1, 2, 1011, 53, 60);        // 13 DNS            accept
    stream[p++] = Packet::udp(1, 2, 1012, 67, 300);       // 14 DHCP           drop
    stream[p++] = Packet::icmp(1, 2, 0, 64);              // 15 ICMP reply     drop
    stream[p++] = Packet::arp(3, 4);                      // 16 ARP            accept
    stream[p++] = Packet::tcp(1, 2, 1013, 443, 150, ACK); // 17 https ACK      accept
    stream[p++] = Packet::tcp(1, 2, 1014, 8080, 70, SYN); // 18 alt-http SYN   drop (not 80/443)
    stream[p++] = Packet::tcp(1, 2, 1015, 8080, 70, ACK); // 19 alt-http ACK   accept
    stream[p++] = Packet::udp(1, 2, 1016, 53, 120);       // 20 DNS            accept
    stream[p++] = Packet::icmp(1, 2, 3, 32);              // 21 ICMP unreach   drop
    stream[p++] = Packet::arp(5, 6);                      // 22 ARP            accept
    stream[p++] = Packet::tcp(1, 2, 1017, 23, 40, 0);     // 23 telnet no-flag drop (23 always)
    stream[p++] = Packet::tcp(1, 2, 1018, 80, 400, 0);    // 24 web no-flag    accept
    stream[p++] = Packet::udp(1, 2, 1019, 161, 90);       // 25 snmp           drop
    stream[p++] = Packet::tcp(1, 2, 1020, 443, 500, SYN | ACK); // 26 https SYN+ACK  accept
    stream[p++] = Packet::tcp(1, 2, 1021, 22, 80, SYN | ACK);   // 27 ssh SYN+ACK    accept
    stream[p++] = Packet::icmp(1, 2, 11, 48);                   // 28 ICMP ttl       drop
    stream[p++] = Packet::arp(7, 8);                            // 29 ARP            accept
    stream[p++] = Packet::udp(1, 2, 1022, 53, 40);              // 30 DNS            accept
    stream[p++] = Packet::tcp(1, 2, 1023, 21, 50, SYN);         // 31 ftp SYN        drop

    // accepted: 0,3,4,7,8,10,12,13,16,17,19,20,22,24,26,27,29,30
    u32 expect = (1u << 0) | (1u << 3) | (1u << 4) | (1u << 7) | (1u << 8) | (1u << 10) |
                 (1u << 12) | (1u << 13) | (1u << 16) | (1u << 17) | (1u << 19) | (1u << 20) |
                 (1u << 22) | (1u << 24) | (1u << 26) | (1u << 27) | (1u << 29) | (1u << 30);
    check_u32("verdicts", run_packet_filter(stream), expect, &pass, &fail);

    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}

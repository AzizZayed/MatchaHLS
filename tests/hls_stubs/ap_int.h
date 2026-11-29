#pragma once
// Minimal stand-in for Xilinx/AMD Vitis HLS's ap_int.h, sufficient to
// validate matchapp's -fbitint-backend=ap codegen (shift/mask/OR
// arithmetic + explicit casts) actually compiles and runs correctly.
// Not a full/accurate reimplementation of the real library.
template <int W> class ap_int;
template <int W> class ap_uint {
  unsigned __int128 v;
  template <int> friend class ap_uint;
  template <int> friend class ap_int;

  static unsigned __int128 truncate(unsigned __int128 raw) {
    if (W >= 128)
      return raw;
    return raw & (((unsigned __int128)1 << W) - 1);
  }

public:
  ap_uint() : v(0) {}
  ap_uint(unsigned long long x) : v(truncate(x)) {}
  template <int W2>
  ap_uint(const ap_uint<W2> &other) : v(truncate(other.v)) {}
  template <int W2>
  ap_uint(const ap_int<W2> &other) : v(truncate((unsigned __int128)other.v)) {}
  operator unsigned long long() const { return (unsigned long long)v; }
  ap_uint operator<<(int shift) const { ap_uint r; r.v = v << shift; return r; }
  ap_uint operator>>(int shift) const { ap_uint r; r.v = v >> shift; return r; }
  ap_uint operator|(ap_uint rhs) const { ap_uint r; r.v = v | rhs.v; return r; }
};
template <int W> class ap_int {
  __int128 v;
  template <int> friend class ap_uint;
  template <int> friend class ap_int;

  static __int128 truncate(unsigned __int128 raw) {
    if (W >= 128)
      return (__int128)raw;
    unsigned __int128 mask = ((unsigned __int128)1 << W) - 1;
    unsigned __int128 low = raw & mask;
    if (low & ((unsigned __int128)1 << (W - 1)))
      low |= ~mask;
    return (__int128)low;
  }

public:
  ap_int() : v(0) {}
  ap_int(long long x) : v(truncate((unsigned __int128)x)) {}
  template <int W2>
  ap_int(const ap_int<W2> &other) : v(truncate((unsigned __int128)other.v)) {}
  template <int W2>
  ap_int(const ap_uint<W2> &other) : v(truncate(other.v)) {}
  operator long long() const { return (long long)v; }
  ap_int operator<<(int shift) const { ap_int r; r.v = v << shift; return r; }
  ap_int operator>>(int shift) const { ap_int r; r.v = v >> shift; return r; }
  ap_int operator|(ap_int rhs) const { ap_int r; r.v = v | rhs.v; return r; }
};

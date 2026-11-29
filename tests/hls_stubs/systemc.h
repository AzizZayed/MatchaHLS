#pragma once
// Minimal stand-in for SystemC's sc_uint/sc_int, sufficient to validate
// matchapp's -fbitint-backend=sc codegen. Not a full/accurate
// reimplementation of the real library.
template <int W> class sc_int;
template <int W> class sc_uint {
  unsigned __int128 v;
  template <int> friend class sc_uint;
  template <int> friend class sc_int;

  static unsigned __int128 truncate(unsigned __int128 raw) {
    if (W >= 128)
      return raw;
    return raw & (((unsigned __int128)1 << W) - 1);
  }

public:
  sc_uint() : v(0) {}
  sc_uint(unsigned long long x) : v(truncate(x)) {}
  template <int W2>
  sc_uint(const sc_uint<W2> &other) : v(truncate(other.v)) {}
  template <int W2>
  sc_uint(const sc_int<W2> &other) : v(truncate((unsigned __int128)other.v)) {}
  operator unsigned long long() const { return (unsigned long long)v; }
  sc_uint operator<<(int shift) const { sc_uint r; r.v = v << shift; return r; }
  sc_uint operator>>(int shift) const { sc_uint r; r.v = v >> shift; return r; }
  sc_uint operator|(sc_uint rhs) const { sc_uint r; r.v = v | rhs.v; return r; }
};
template <int W> class sc_int {
  __int128 v;
  template <int> friend class sc_uint;
  template <int> friend class sc_int;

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
  sc_int() : v(0) {}
  sc_int(long long x) : v(truncate((unsigned __int128)x)) {}
  template <int W2>
  sc_int(const sc_int<W2> &other) : v(truncate((unsigned __int128)other.v)) {}
  template <int W2>
  sc_int(const sc_uint<W2> &other) : v(truncate(other.v)) {}
  operator long long() const { return (long long)v; }
  sc_int operator<<(int shift) const { sc_int r; r.v = v << shift; return r; }
  sc_int operator>>(int shift) const { sc_int r; r.v = v >> shift; return r; }
  sc_int operator|(sc_int rhs) const { sc_int r; r.v = v | rhs.v; return r; }
};

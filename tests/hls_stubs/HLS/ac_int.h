#pragma once
// Minimal stand-in for Mentor/Siemens Catapult HLS's ac_int.h, sufficient
// to validate matchapp's -fbitint-backend=ac codegen. Not a full/accurate
// reimplementation of the real library.
template <int W, bool S> class ac_int {
  __int128 v;
  template <int, bool> friend class ac_int;

  static __int128 truncate(__int128 raw) {
    if (W >= 128)
      return raw;
    unsigned __int128 mask = ((unsigned __int128)1 << W) - 1;
    unsigned __int128 low = (unsigned __int128)raw & mask;
    if (S && (low & ((unsigned __int128)1 << (W - 1))))
      low |= ~mask;
    return (__int128)low;
  }

public:
  ac_int() : v(0) {}
  ac_int(long long x) : v(truncate((__int128)x)) {}
  template <int W2, bool S2>
  ac_int(const ac_int<W2, S2> &other) : v(truncate(other.v)) {}
  operator long long() const { return (long long)v; }
  ac_int operator<<(int shift) const { ac_int r; r.v = v << shift; return r; }
  ac_int operator>>(int shift) const { ac_int r; r.v = v >> shift; return r; }
  ac_int operator|(ac_int rhs) const { ac_int r; r.v = v | rhs.v; return r; }
};

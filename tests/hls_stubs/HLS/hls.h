#pragma once
// Minimal stand-in for Intel/Altera HLS Compiler's HLS/hls.h, sufficient to
// let the real benchmark .mt files (which all #include "HLS/hls.h") parse
// and transpile without the actual Intel HLS toolchain installed. Not a
// full/accurate reimplementation of the real header -- just the handful of
// pragma-style macros the benchmarks actually use, all defined away to
// nothing so plain gcc/g++ can also compile the transpiled output.
#define component
#define hls_memory
#define hls_register
#define hls_param

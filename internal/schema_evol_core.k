namespace schema_evol_core;

import std;

inline fn types_compatible(old_t: const u8[:], new_t: const u8[:]) -> bool {
    if old_t == new_t {
        return true;
    }
    // Widening i32 -> i64 is backward compatible
    return old_t == "i32" && new_t == "i64";
}

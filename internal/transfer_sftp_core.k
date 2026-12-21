namespace transfer_sftp_core;
import std;

inline fn safe_path(p: const u8[:]) -> bool {
    if p.len == 0 || p.len > 128 { return false; }
    for i in p.len {
        if p[i] == 0 { return false; }
        if i + 1 < p.len && p[i] == 46 && p[i + 1] == 46 { return false; } // ".."
    }
    return true;
}

inline fn min_i64(a: i64, b: i64) -> i64 { return if a < b { a } else { b }; }

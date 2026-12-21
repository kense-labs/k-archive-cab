namespace archive_cab_core;

import std;

inline fn read_le16(b: const u8[:], off: i64) -> i64 {
    return b[off] | ((b[off + 1] as i64) << 8);
}

inline fn read_le32(b: const u8[:], off: i64) -> i64 {
    return b[off]
        | ((b[off + 1] as i64) << 8)
        | ((b[off + 2] as i64) << 16)
        | ((b[off + 3] as i64) << 24);
}

namespace archive_cab_core;

import std;

fn read_le16(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) | ((b[off + 1] as i64) << 8);
}

fn read_le32(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64)
        | ((b[off + 1] as i64) << 8)
        | ((b[off + 2] as i64) << 16)
        | ((b[off + 3] as i64) << 24);
}

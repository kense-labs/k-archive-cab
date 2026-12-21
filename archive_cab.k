namespace archive_cab;

import std;
import .internal.archive_cab_core;

struct CabInfo {
    cab_size: i64 = 0,
    folders:  i64 = 0,
    files:    i64 = 0,
}

inline fn cab_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_cab_magic"; }
    if rc == 2 { return "unsupported_cab_version"; }
    if rc == 3 { return "invalid_counts"; }
    return "size_or_budget_exceeded";
}

inline fn unpack_cab(buf: const u8[:], max_bytes: i64, out: CabInfo&) -> i64 {
    out = CabInfo { .. };
    if buf.len < 36 || !starts_with(buf, "MSCF") {
        return 1;
    }
    let cb_cabinet = archive_cab_core::read_le32(buf, 8);
    let ver_minor = buf[24] as i64;
    let ver_major = buf[25] as i64;
    if ver_major != 1 || ver_minor != 3 {
        return 2;
    }
    let cfolders = archive_cab_core::read_le16(buf, 26);
    let cfiles = archive_cab_core::read_le16(buf, 28);
    if cfolders == 0 || cfolders > 16 {
        return 3;
    }
    if cfiles == 0 || cfiles > 64 {
        return 3;
    }
    if cb_cabinet < 36 || cb_cabinet > buf.len || cb_cabinet > max_bytes {
        return 4;
    }
    out = CabInfo { cab_size: cb_cabinet, folders: cfolders, files: cfiles };
    return 0;
}

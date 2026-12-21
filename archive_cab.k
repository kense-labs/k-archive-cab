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

inline fn is_cab(buf: const u8[:]) -> bool {
    return buf.len >= 36 && buf[0] == 77 && buf[1] == 83 && buf[2] == 67 && buf[3] == 70;
}

inline fn cab_flags(buf: const u8[:]) -> i64 {
    if !is_cab(buf) {
        return -1;
    }
    return archive_cab_core::read_le16(buf, 30);
}

inline fn validate_cab(buf: const u8[:], max_bytes: i64) -> i64 {
    if !is_cab(buf) {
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
    if cfolders == 0 || cfolders > 16 || cfiles == 0 || cfiles > 64 {
        return 3;
    }
    if cb_cabinet < 36 || cb_cabinet > buf.len || cb_cabinet > max_bytes {
        return 4;
    }
    return 0;
}

inline fn encode_header(info: CabInfo, out: u8[:]) -> i64 {
    if out.len < 36 || info.cab_size < 36 {
        return 4;
    }
    if info.folders <= 0 || info.folders > 16 || info.files <= 0 || info.files > 64 {
        return 3;
    }
    for i in 36 {
        out[i] = 0;
    }
    out[0] = 77; out[1] = 83; out[2] = 67; out[3] = 70;
    archive_cab_core::write_le32(out, 8, info.cab_size);
    out[24] = 3;
    out[25] = 1;
    archive_cab_core::write_le16(out, 26, info.folders);
    archive_cab_core::write_le16(out, 28, info.files);
    return 0;
}

inline fn unpack_cab(buf: const u8[:], max_bytes: i64, out: CabInfo&) -> i64 {
    out.cab_size = 0;
    out.folders = 0;
    out.files = 0;
    if !is_cab(buf) {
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
    if cfolders == 0 || cfolders > 16 || cfiles == 0 || cfiles > 64 {
        return 3;
    }
    if cb_cabinet < 36 || cb_cabinet > buf.len || cb_cabinet > max_bytes {
        return 4;
    }
    out.cab_size = cb_cabinet;
    out.folders = cfolders;
    out.files = cfiles;
    return 0;
}

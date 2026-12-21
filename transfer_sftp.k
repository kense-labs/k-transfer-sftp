namespace transfer_sftp;
import std;
import .internal.transfer_sftp_core;

struct SftpReadResult {
    ok:          bool = false,
    rc:          i64  = 0,
    bytes_read:  i64  = 0,
    next_offset: i64  = 0,
    eof:         bool = false,
}

inline fn sftp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_handle_or_unsafe_path"; }
    if rc == 2 { return "invalid_read_range"; }
    if rc == 3 { return "read_length_exceeds_packet_limit"; }
    return "unknown_sftp_error";
}

inline fn read_file(
    handle_id: i64,
    path:      const u8[:],
    file_size: i64,
    offset:    i64,
    req_len:   i64,
    max_pkt:   i64,
) -> SftpReadResult {
    if handle_id <= 0 || !transfer_sftp_core::safe_path(path) || file_size < 0 || max_pkt < 1 {
        return SftpReadResult { ok: false, rc: 1, .. };
    }
    if offset < 0 || req_len <= 0 || offset > file_size {
        return SftpReadResult { ok: false, rc: 2, .. };
    }
    if req_len > max_pkt {
        return SftpReadResult { ok: false, rc: 3, .. };
    }
    let rem = file_size - offset;
    let got = transfer_sftp_core::min_i64(rem, req_len);
    let next_off = offset + got;
    return SftpReadResult {
        ok:          true,
        rc:          0,
        bytes_read:  got,
        next_offset: next_off,
        eof:         next_off == file_size,
    };
}

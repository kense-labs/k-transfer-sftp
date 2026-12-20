import std;
import transfer_sftp from "..";

fn main() {
    // 01: chunked read to EOF including zero-byte file
    let r1 = transfer_sftp::read_file(1, "/srv/a.bin", 100, 0, 64, 64);
    assert(r1.ok && r1.bytes_read == 64 && r1.next_offset == 64 && !r1.eof);
    let r2 = transfer_sftp::read_file(1, "/srv/a.bin", 100, 64, 64, 64);
    assert(r2.ok && r2.bytes_read == 36 && r2.eof);
    let r0 = transfer_sftp::read_file(1, "/srv/empty", 0, 0, 16, 64);
    assert(r0.ok && r0.bytes_read == 0 && r0.eof);

    // 02: diagnostics for path traversal, overshoot offset, packet limit
    let e1 = transfer_sftp::read_file(1, "/srv/../etc/passwd", 100, 0, 16, 64);
    assert(!e1.ok && e1.rc == 1 && transfer_sftp::sftp_diagnostic(e1.rc) == "invalid_handle_or_unsafe_path");
    let e2 = transfer_sftp::read_file(1, "/srv/a.bin", 100, 101, 16, 64);
    assert(!e2.ok && e2.rc == 2 && transfer_sftp::sftp_diagnostic(e2.rc) == "invalid_read_range");
    let e3 = transfer_sftp::read_file(1, "/srv/a.bin", 100, 0, 65, 64);
    assert(!e3.ok && e3.rc == 3 && transfer_sftp::sftp_diagnostic(e3.rc) == "read_length_exceeds_packet_limit");

    // 03: exact EOF offset read returns 0 bytes + eof=true
    let r3 = transfer_sftp::read_file(2, "/srv/a.bin", 100, 100, 16, 64);
    assert(r3.ok && r3.bytes_read == 0 && r3.eof);
    // diagnostic coverage
    assert(transfer_sftp::sftp_diagnostic(0) == "ok");
    assert(transfer_sftp::sftp_diagnostic(1) == "invalid_handle_or_unsafe_path");
    assert(transfer_sftp::sftp_diagnostic(2) == "invalid_read_range");
    assert(transfer_sftp::sftp_diagnostic(3) == "read_length_exceeds_packet_limit");
    assert(transfer_sftp::sftp_diagnostic(99) == "unknown_sftp_error");
    assert(transfer_sftp::sftp_diagnostic(-1) == "unknown_sftp_error");
    print("E2E OK");
}

import std;
import transfer_sftp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let paths = ["/ok.dat", "/../bad"];
    let offs = [-1, 0, 50, 100, 101];
    let lens = [0, 32, 65];
    for pi in 2 {
        for oi in 5 {
            for li in 3 {
                let r = transfer_sftp::read_file(1, paths[pi], 100, offs[oi], lens[li], 64);
                let exp = pi == 0 && offs[oi] >= 0 && offs[oi] <= 100 && lens[li] > 0 && lens[li] <= 64;
                let post = if exp {
                    r.rc == 0 && r.next_offset == offs[oi] + r.bytes_read && r.next_offset <= 100 && r.eof == (r.next_offset == 100)
                } else {
                    r.rc != 0 && r.bytes_read == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

import std;
import archive_cab from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for mag_ok in 2 {
        for ver_ok in 2 {
            for cfiles in 0..3 {
                for bud_ok in 2 {
                    var hdr: u8[40] = [0; 40];
                    hdr[0] = if mag_ok == 1 { 77 } else { 88 };
                    hdr[1] = 83; hdr[2] = 67; hdr[3] = 70;
                    hdr[8] = 40;
                    hdr[24] = 3;
                    hdr[25] = if ver_ok == 1 { 1 } else { 2 };
                    hdr[26] = 1;
                    hdr[28] = cfiles as! u8;
                    let bud = if bud_ok == 1 { 64 } else { 32 };
                    let expected = mag_ok == 1 && ver_ok == 1 && cfiles > 0 && bud_ok == 1;
                    var info = archive_cab::CabInfo { .. };
                    let rc = archive_cab::unpack_cab(hdr, bud, info);
                    let actual = rc == 0;
                    let post = if expected {
                        info.files == cfiles && info.cab_size == 40
                    } else {
                        info.files == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}

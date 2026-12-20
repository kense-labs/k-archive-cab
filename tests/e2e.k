import std;
import archive_cab from "..";

fn main() {
    var hdr: u8[40] = [0; 40];
    hdr[0] = 77; hdr[1] = 83; hdr[2] = 67; hdr[3] = 70; // MSCF
    hdr[8] = 40; // cbCabinet = 40
    hdr[24] = 3; hdr[25] = 1; // v1.3
    hdr[26] = 1; // 1 folder
    hdr[28] = 2; // 2 files

    var info = archive_cab::CabInfo { .. };
    assert(archive_cab::unpack_cab(hdr, 128, info) == 0);
    assert(info.cab_size == 40 && info.folders == 1 && info.files == 2);

    hdr[28] = 0;
    let rc_z = archive_cab::unpack_cab(hdr, 128, info);
    assert(rc_z == 3 && archive_cab::cab_diagnostic(rc_z) == "invalid_counts");

    // Bad magic, unsupported version, 0 folders, budget exceeded & diagnostic
    assert(archive_cab::unpack_cab("bad", 128, info) == 1);
    hdr[28] = 2;
    hdr[25] = 2;
    assert(archive_cab::unpack_cab(hdr, 128, info) == 2);
    hdr[25] = 1;
    hdr[26] = 0;
    assert(archive_cab::unpack_cab(hdr, 128, info) == 3);
    hdr[26] = 1;
    assert(archive_cab::unpack_cab(hdr, 10, info) == 4);
    assert(archive_cab::cab_diagnostic(4) == "size_or_budget_exceeded");
    print("E2E OK");
}

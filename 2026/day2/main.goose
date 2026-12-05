namespace day2;

import os;

fn parse_a(n) {
    match n {
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        _ => 0,
    }
}

// rvbgyo
// input no b

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day2/input", input);
    let input = input.trim();
    var c = 0;
    var o = 0;
    for i in input {
        o += (parse_a(i) - c - 1) % 6 + 1;
        c = parse_a(i);
    }
    print("day2a: ", o);
    print("day2b: ", input.len * 6 - 5);
}

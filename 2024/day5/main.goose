namespace day5;

import os;

fn make_rules(input) {
    var rules: bool[100][100] = [[false; 100]; 100];
    for l in input.words() {
        let a, b, _ = l.split_once('|');
        let a = a.parse_int();
        let b = b.parse_int();
        rules[a][b] = true;
    }
    return rules;
}
fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day5/input", input);
    let input = input.trim().split("\n\n");
    let rules = make_rules(input[0]);
    var a = 0;
    var b = 0;
    for pages in input[1].words() {
        let pages = pages.split(',').map() { x => x.parse_int() };
        var p = pages.copy();
        p.sort() { a, b => rules[a][b] };
        if pages == p {
            a += pages[pages.len / 2];
        } else {
            b += p[p.len / 2];
        }
    }
    print("day5a: ", a);
    print("day5b: ", b);
}

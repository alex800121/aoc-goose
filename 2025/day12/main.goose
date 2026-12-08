namespace day12;

import std;
import os;

fn parse_input(input) {
    let input = input.trim().split("\n\n");
    var out: i64[3][>..] = [];
    let input = input.last().split('\n');
    for l in input {
        let l = l.words();
        let area = l[0][..l[0].len - 1].split('x').map() { x => x.parse_int() };
        let total = l[1..].fold(0) { acc, x => acc + x.parse_int() };
        out.push([area[0], area[1], total]);
    }
    out
}
fn run() {
    var s: u8[>..] = [];
    read_file("day12/input", s);
    let regions = parse_input(s);
    print("day12a: ", regions.filter() {r => 
      (r[0] / 3) * (r[1] / 3) >= r[2]
    }.len);
    print("day12b: Merry Christmas!!!");
}

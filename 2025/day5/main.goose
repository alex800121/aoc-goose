namespace day5;

import std;
import os;

struct Range<T> { lower: T, upper: T }

fn is_fresh(a: i64, range: Range<i64>[:]) -> bool {
    range.any() { r => r.lower <= a && r.upper > a }
}

fn run() {
    var s: u8[>..] = [];
    read_file("day5/input", s);
    //read_file("day5/test", s);
    let x = s.split("\n\n");
    var range: Range<i64>[>..<] = x[0].words().map() {
        x => {
            let y = x.split('-');
            day5::Range { lower: parse_int(y[0]), upper: parse_int(y[1]) + 1 }
        }
    };
    range.sort() { a, b => a.lower < b.lower || a.lower == a.upper && a.upper < b.upper };
    let ingredient: i64[>..] = x[1].words().map() { x => x.parse_int() };
    print("day5a: ", ingredient.filter() { i => i.is_fresh(range) }.len);
    var sum = 0;
    var l = 0;
    var u = 0;
    for r in range {
        if r.upper <= u { continue; }
        if r.lower <= u { u = r.upper; continue; }
        sum += (u - l);
        u = r.upper;
        l = r.lower;
    }
    sum += (u - l);
    print("day5b: ", sum);
}

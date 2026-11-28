namespace day3;

import std;
import os;

fn solve(input, n: i64) -> i64 {
    var i = 0;
    var o = 0;
    for m in n {
        var x = input[i];
        for y in i..input.len - n + m + 1 {
            if input[y] > x {
                x = input[y];
                i = y;
            }
            if x == 9 { break; }
        }
        o = o * 10 + x - '0';
        i++;
    }
    o
    // var o: u8[>..<] = [];
    // for d, i in input {
    //     while o.len > 0 &&
    //          o.last() < d &&
    //          o.len + input.len - i > n {
    //         o.pop();
    //     }
    //     if o.len < n {
    //       o.push(d);
    //     }
    // }
    // o.fold(0) { acc, x => acc * 10 + x - '0' }
}

fn run() {
    var s: u8[>..] = [];
    read_file("day3/input", s);
    let inputs = s.words();
    let suma = inputs.map() { x => solve(x, 2) }.sum();
    let sumb = inputs.map() { x => solve(x, 12) }.sum();
    print("day3a: ", suma);
    print("day3b: ", sumb);
}

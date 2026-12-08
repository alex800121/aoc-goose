namespace day8;

import os;
import math;
import mylib from "../../lib/mylib";

recursive fn find_pass(n0: i64, seed: u8[:]) -> u8 {
    if n0 < seed.len {
        return seed[n0];
    }
    let n = n0 - seed.len;
    let m = mylib::bin_search(0, (n as f64).sqrt() as i64 * 4) { x => {
        x * (x + 1) <= n * 2
    } };
    let i = (m * (m + 1)) / 2;
    let j = m * 2;
    let o = j - (n - i);
    // print(m, " ", i, " ", j, " ", o);
    return find_pass(o, seed);
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day8/input", input);
    // let ok = read_file("day8/test", input);
    let l = input.trim().words();
    let seed = l[1];
    var start = l[4].parse_int();
    let len = l[7].parse_int();
    var pass: u8[>..] = [];
    var i = 1;
    pass.append(seed);
    while pass.len < start + len {
        let seg = pass[i - 1..2 * i - 1];
        var j = 2 * i - 2;
        while j >= i - 1 {
            pass.push(pass[j]);
            j--;
        }
        i++;
    }
    var a: u8[>..] = [];
    for i in start - 1..start - 1 + len {
        a.push(find_pass(i, seed));
    }
    print("day8a: ", a);
    var b: u8[>..] = [];
    start += 100000000000000;
    for i in start - 1..start - 1 + len {
        b.push(find_pass(i, seed));
    }
    print("day8b: ", b);
}

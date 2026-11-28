namespace day7;

import std;
import os;

fn solve(input) {
    var times = 0;
    var s: i64[>..] = [];
    var t: i64[>..] = [];
    s.push_n(0, input[0].len);
    t.push_n(0, input[0].len);
    let i = input[0].find_index() { x => x == 'S' };
    s[i] = 1;
    var i = 2;
    while i < input.len {
        for c, n in s {
            if c == 0 { continue; }
            if input[i][n] == '^' {
                t[n - 1] += c;
                t[n + 1] += c;
                s[n] = 0;
                times++;
            } else {
                t[n] += c;
                s[n] = 0;
            }
        }
        s = t.copy();
        t.fill(0);
        i += 2;
    }
    return times, s.sum();
}

fn run() {
    var s: u8[>..] = [];
    read_file("day7/input", s);
    let input = s.words();
    let a, b = solve(input);
    print("day7a: ", a);
    print("day7b: ", b);
}

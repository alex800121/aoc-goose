namespace day6;

import std;
import os;

fn solve_a(input) -> i64 {
    var s: bool[>..] = [];
    var i: i64[>..]  = [];
    for x in input[input.len - 2].words() {
        match x[0] {
            '*' => {
                s.push(true);
                i.push(1);
            },
            _ => {
                s.push(false);
                i.push(0);
            },
        }
    }
    for l in input[..input.len - 2] {
        for c, n in l.words() {
            if s[n] {
                i[n] *= c.parse_int();
            } else {
                i[n] += c.parse_int();
            }
        }
    }
    i.sum()
}

fn solve_b(input) -> i64 {
    var xs: i64[>..] = [];
    xs.push_n(0, input[0].len);
    for l in input[..input.len - 2] {
        for c, n in l {
            if c != ' ' { xs[n] = xs[n] * 10 + c - '0'; }
        }
    }
    let b = input[input.len - 2].words().map() { x => x[0] == '*' };
    var i = 0;
    var o = 0;
    var s = b[i];
    var v = if s { 1 } else { 0 };
    for x in xs {
        if x == 0 {
            o += v;
            i++;
            s = b[i];
            v = if s { 1 } else { 0 };
            continue;
        }
        if s { v *= x; } else { v += x; };
    }
    o += v;
    o
}

fn run() {
    var s: u8[>..] = [];
    read_file("day6/input", s);
    var input = s.split('\n');
    print("day6a: ", solve_a(input));
    print("day6b: ", solve_b(input));
}

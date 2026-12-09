namespace day1;

import os;

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day1/input", input);
    var left:  i64[>..] = [];
    var right: i64[>..] = [];
    for l in input.trim().split('\n') {
        let l = l.words();
        left.push(l[0].parse_int());
        right.push(l[1].parse_int());
    }
    left.sort();
    right.sort();
    var a = 0;
    for l, n in left {
        a += (right[n] - l).abs();
    }
    print("day1a: ", a);
    var left_chunk:  i64[2][>..] = [];
    var right_chunk: i64[2][>..] = [];
    var c = [0, 0];
    for l in left {
        if l == c[0] {
            c[1]++;
            continue;
        }
        if c[1] > 0 {
            left_chunk.push(c.copy());
        }
        c = [l, 1];
    }
    var c = [0, 0];
    for l in right {
        if l == c[0] {
            c[1]++;
            continue;
        }
        if c[1] > 0 {
            right_chunk.push(c.copy());
        }
        c = [l, 1];
    }
    var l = 0;
    var r = 0;
    var b = 0;
    while l < left_chunk.len && r < right_chunk.len {
        if left_chunk[l][0] == right_chunk[r][0] {
            b += left_chunk[l][0] * left_chunk[l][1] * right_chunk[r][1];
            r++;
            l++;
        } else if left_chunk[l][0] > right_chunk[r][0] {
            r++;
        } else {
            l++;
        }
    }
    print("day1b: ", b);
}

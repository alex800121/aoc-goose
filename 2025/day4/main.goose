namespace day4;

import std;
import os;

fn solve(input: Point[>..<]&, width, height) -> i64 {
    var acc: u8[>..] = [];
    acc.push_n(0, (width + 2) * (height + 2));
    var b = 0;
    for p in input {
        let y = p.y;
        let x = p.x;
        for m in 3 {
            acc[y * (width + 2) + x + m]++;
        }
        for m in [0, 2] {
            acc[(y + 1) * (width + 2) + x + m]++;
        }
        for m in 3 {
            acc[(y + 2) * (width + 2) + x + m]++;
        }
    }
    var i = input.len - 1;
    while i >= 0 {
        if acc[(input[i].y + 1) * (width + 2) + input[i].x + 1] < 4 {
            input.swap_remove(i);
            b++;
        }
        i--;
    }
    return b;
}

fn solve_b(input: Point[>..<]&, width, height) -> i64 {
    var acc: u8[>..] = [];
    acc.push_n(0, (width + 2) * (height + 2));
    var b = 0;
    for p in input {
        let y = p.y;
        let x = p.x;
        for m in 3 {
            acc[y * (width + 2) + x + m]++;
        }
        for m in [0, 2] {
            acc[(y + 1) * (width + 2) + x + m]++;
        }
        for m in 3 {
            acc[(y + 2) * (width + 2) + x + m]++;
        }
    }
    loop {
        var a = 0;
        var i = input.len - 1;
        while i >= 0 {
            if acc[(input[i].y + 1) * (width + 2) + input[i].x + 1] < 4 {
                let y = input[i].y;
                let x = input[i].x;
                for m in 3 {
                    acc[y * (width + 2) + x + m]--;
                }
                for m in [0, 2] {
                    acc[(y + 1) * (width + 2) + x + m]--;
                }
                for m in 3 {
                    acc[(y + 2) * (width + 2) + x + m]--;
                }
                input.swap_remove(i);
                a++;
            }
            i--;
        }
        if a == 0 { break; }
        b += a;
    }
    return b;
}

struct Point { x: u8, y: u8 }

fn run() {
    var s: u8[>..] = [];
    read_file("day4/input", s);
    var width = 0;
    var x: u8 = 0;
    var y: u8 = 0;
    var input: Point[>..<] = [];
    for c in s {
        match c {
            '@' => {
                input.push(Point { x, y });
                x++;
            },
            '.' => {
                x++;
            },
            _ => {
                y++;
                width = x;
                x = 0;
            },
        }
    }
    var acc = solve(input, width, y);
    print("day4a: ", acc);
    acc += solve_b(input, width, y);
    print("day4b: ", acc);
}

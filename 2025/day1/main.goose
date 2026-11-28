namespace day1;

import parser;
import os;

enum Turn { R, L }
struct Ins {
    turn: day1::Turn,
    step: i64,
}

fn solve_a(i) {
    var s = 0;
    var t = 50;
    for x in i {
        let n, _ = x[1..].parse_int();
        match x[0] {
            'R' => { t = (t + n) % 100; },
            _ => { t = (t - n) % 100; },
        }
        if t == 0 { s++; }
    }
    return s;
}

fn solve_b(i) {
    var s = 0;
    var t = 50;
    for x in i {
        let n, _ = x[1..].parse_int();
        match x[0] {
            'R' => {
                let nx = t + n;
                s = s + (nx / 100);
                t = nx % 100;
            },
            _ => {
                let nx = (-t % 100) + n;
                s = s + (nx / 100);
                t = -nx % 100;
            },
        }
        // print(x, " s: ", s, " t: ", t)
    }
    return s;
}
// fn parse_ins(i) -> parser::Result<u8, Ins> {
//     var t: day1::Turn;
//     var rest = [];
//     match parser::one_of(i, "RL") {
//         Error e => {
//             return parser::Result<u8, Ins>.Error { e.rest } from parse_ins
//         },
//         Ok ok => {
//             if ok.value == 'R' {
//                 t = day1::Turn.R;
//                 rest = ok.rest;
//             } else {
//                 t = day1::Turn.L;
//                 rest = ok.rest;
//             }
//         },
//     };
//     print("rest:", rest);
//     let n, ok = parse_int(rest, 10);
//     print(ok);
//     if ok { return parser::Result<u8, Ins>.Ok { "", day1::Ins { t, n } } }
//     return parser::Result<u8, Ins>.Error { i }
// }

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day1/input", input);
    let inputs = words(trim(input));
    // print(inputs);
    // let ins = map(inputs) {
    //     s => parse_ins(s)
    // };
    // print(ins);
    print("day1a: ", solve_a(inputs));
    print("day1b: ", solve_b(inputs));
}

fn ::main() {
    day1::run();
}

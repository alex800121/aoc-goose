namespace day5;

import os;

enum Buttons {
    Oct,
    Bksp,
    Digit { digit: i64 },
    Mul { mul: i64 },
    Div { div: i64 },
    Rplc { from: i64, to: i64 },
}

fn parse_input(input) {
    var b: Buttons[>..] = [];
    for i in input.words() {
        let w = i[1..i.len - 1];
        if w == "oct" {
            b.push(Buttons.Oct);
        } else if w == "bksp" {
            b.push(Buttons.Bksp);
        } else if w[0] == '*' {
            b.push(Buttons.Mul { w[1..].parse_int() });
        } else if w[0] == '/' {
            b.push(Buttons.Div { w[1..].parse_int() });
        } else {
            let l = w.split("->");
            if l.len > 1 {
                b.push(Buttons.Rplc { l[0].parse_int(), l[1].parse_int() });
            } else {
                b.push(Buttons.Digit { l[0].parse_int() });
            }
        };
    }
    return b;
}

fn apply(n, i) {
    match i {
        Oct => {
            var o = 0;
            var j = 1;
            var m = n;
            while m > 0 {
                o += j * (m & 7);
                j *= 10;
                m >>= 3;
            }
            return o;
        },
        Bksp => { return n / 10; },
        Digit d => {
            return n * 10 + d.digit;
        },
        Mul m => {
            return n * m.mul;
        },
        Div m => {
            return n / m.div;
        },
        Rplc r => {
            var o = 0;
            var j = 1;
            var m = n;
            loop {
                if m % 10 == r.from {
                    o += j * r.to;
                } else {
                    o += j * (m % 10);
                }
                m /= 10;
                if m <= 0 {
                    return o;
                }
                j *= 10;
            }
        },
    }
}

fn solve_b(buttons) {
    var o = [false; 10000];
    recursive fn press(n: i64) {
        if n > 9999 || o[n] {
            return;
        }
        o[n] = true;
        for b in buttons {
            press(n.apply(b));
        }
    }
    press(0);
    return o;
}
fn solve_a(buttons, p) {
    var o = [false; 10000];
    recursive fn press(n: i64, p: i64) {
        if p <= 0 {
            o[n] = true;
            return;
        }
        for b in buttons {
            press(n.apply(b), p - 1);
        }
    }
    press(0, 3);
    return o;
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day5/input", input);
    print("day5a: ", solve_a(parse_input(input), 3).fold([0, 0]) {
        acc, x => {
            if x {
                [acc[0] + acc[1], acc[1] + 1]
            } else {
                [acc[0], acc[1] + 1]
            }
        }
    }[0]);
    print("day5b: ", solve_b(parse_input(input)).fold([0, 0]) {
        acc, x => {
            if x {
                [acc[0] + acc[1], acc[1] + 1]
            } else {
                [acc[0], acc[1] + 1]
            }
        }
    }[0]);
}

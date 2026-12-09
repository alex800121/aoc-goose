namespace day2;

import os;

fn run() {
    var input: u8[>..] = [];
    // let ok = read_file("day2/test", input);
    let ok = read_file("day2/input", input);
    var a = 0;
    var b = 0;
    for l in input.trim().split('\n') {
        let w0 = l.words().map() { x => x.parse_int() };
        var v: i64[>..] = [];
        for i in 1..w0.len {
            v.push(w0[i] - w0[i - 1]);
        }
        if (v.map() { x => x.sign() }.sum().abs() == v.len && !(v.any() { x => x.abs() < 1 || x.abs() > 3 })) {
            a++;
            b++;
            continue;
        }
        let w = v[..v.len - 1];
        if (w.map() { x => x.sign() }.sum().abs() == w.len && !(w.any() { x => x.abs() < 1 || x.abs() > 3 })) {
            b++;
            continue;
        }
        let w = v[1..];
        if (w.map() { x => x.sign() }.sum().abs() == w.len && !(w.any() { x => x.abs() < 1 || x.abs() > 3 })) {
            b++;
            continue;
        }
        for i in v.len - 1 {
            var w: i64[>..] = [];
            var j = 0;
            while j < v.len {
                if i == j {
                    w.push(v[j] + v[j + 1]);
                    j += 2;
                    continue;
                }
                w.push(v[j]);
                j++;
            }
            if (w.map() { x => x.sign() }.sum().abs() == w.len && !(w.any() { x => x.abs() < 1 || x.abs() > 3 })) {
                b++;
                break;
            }
        }
    }
    print("day2a: ", a);
    print("day2b: ", b);
}

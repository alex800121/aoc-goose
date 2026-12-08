namespace day7;

import os;
import math;
import dictionary;

enum Rule {
    At { i0: i64, at: i64[2] },
    From { i0: i64, i1: i64, from: i64[2] },
    Between { i0: i64, i1: i64, i2: i64 },
}
enum Point {
    None,
    P { p: i64[2] },
}
fn normalize(left: i64[:], right: i64[:]) {
    var q = right[0].gcd(right[1]);

    for l in left {
        if l != 0 {
            q = q.gcd(l);
        }
    }

    if q > 1 {
        for &l in left {
            l /= q;
        }

        for &r in right {
            r /= q;
        }
    }
}
fn parse_input(input) {
    var ht = dictionary<const u8[:], i64> {};
    var rules: Rule[>..] = [];
    var len = 0;
    for l in input.trim().split('\n') {
        let l = l.words();
        if !ht.contains(l[0]) {
            ht.insert(l[0], len);
            len++;
        };
        let ref = ht.get(l[0]);
        assert(ref);
        let n0 = ref.copy();
        if l[2] == "at" {
            let i = l[3].split(',');
            rules.push(Rule.At { n0, [i[0].parse_int(), i[1].parse_int()] });
        } else if l[2] == "between" {
            for i in [3, 5] {
                if !ht.contains(l[i]) {
                    ht.insert(l[i], len);
                    len++;
                }
            }
            let refa = ht.get(l[3]);
            assert(refa);
            let a = refa.copy();
            let refb = ht.get(l[5]);
            assert(refb);
            let b = refb.copy();
            rules.push(Rule.Between { n0, a, b });
        } else {
            if !ht.contains(l[4]) {
                ht.insert(l[4], len);
                len++;
            }
            let refc = ht.get(l[4]);
            assert(refc);
            let c = refc.copy();
            let p = l[2].split(',');
            rules.push(Rule.From { n0, c, [p[0].parse_int(), p[1].parse_int()] });
        }
    }
    var left:  i64[>..]    = [];
    var right: i64[2][>..] = [];
    for r, i in rules {
        left.push_n(0, len);
        match r {
            At a => {
                left[i * len + a.i0] = 1;
                right.push(a.at);
            },
            From f => {
                left[i * len + f.i0] += 1;
                left[i * len + f.i1] -= 1;
                right.push(f.from);
            },
            Between b => {
                left[i * len + b.i0] -= 2;
                left[i * len + b.i1] += 1;
                left[i * len + b.i2] += 1;
                right.push([0, 0]);
            }, }
    }
    var i = 0;

    while i * len < left.len {
        if i > 0 {
            for x in len {
                left[x].swap(left[i * len + x]);
            }

            right[0].swap(right[i]);
        }

        // Skip redundant equations
        if !(left[..len].any() { x => x != 0 }) {
            assert(right[0][0] == 0);
            assert(right[0][1] == 0);
            i++;
            continue;
        }

        normalize(left[..len], right[0]);

        let x0 = left[..len].find_index() {
            x => x != 0
        };

        let p0 = left[x0];

        var j = 1;

        while j * len < left.len {
            let off = j * len;
            let p1 = left[off + x0];

            if p1 != 0 {
                let g = p0.gcd(p1);
                let a = p0 / g;
                let b = p1 / g;

                for l0, y0 in left[..len] {
                    left[off + y0] =
                        left[off + y0] * a - l0 * b;
                }

                for r0, y0 in right[0] {
                    right[j][y0] =
                        right[j][y0] * a - r0 * b;
                }

                normalize(
                    left[off..off + len],
                    right[j],
                );
            }

            j++;
        }

        i++;
    }
    return left, right, rules, ht, len;
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day7/input", input);
    let left, right, rules, ht, len = parse_input(input);
    let refs = ht.get("SHOVEL");
    assert(refs);
    let shovel = refs.copy();
    var i = 0;
    while i * len < left.len {
        let row = left[i * len..i * len + len];
        var flag = false;
        for r, x in row {
            if (x == shovel && r == 0) || (x != shovel && r != 0) {
                flag = true;
                break;
            }
        }
        if flag {
            i++;
            continue;
        }
        print("day7a: ", right[i][0] / row[shovel], ",", right[i][1] / row[shovel]);
        break;
    }
    let refx = ht.get("X");
    assert(refx);
    let x = refx.copy();
    var i = 0;
    while i * len < left.len {
        let row = left[i * len..i * len + len];
        var flag = false;
        for r, y in row {
            if (y == x && r == 0) || (y != x && r != 0) {
                flag = true;
                break;
            }
        }
        if flag {
            i++;
            continue;
        }
        print("day7b: ", right[i][0] / row[x], ",", right[i][1] / row[x]);
        break;
    }
}

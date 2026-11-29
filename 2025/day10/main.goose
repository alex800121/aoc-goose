namespace day10;

import std;
import os;
import math;
import dictionary;

fn all_combs(n, buttons) {
    let size = 1 << buttons.len;

    var o: i32[2][>..] = [];
    o.push_n([0 as i32, 0], size);

    // Generate count and parity
    for b, k in buttons {
        let m = 1 << k;
        for p, j in o[..m] {
            o[m + j] = [
                p[0] + 1,
                p[1] ^ (b as i32),
            ];
        }
    }

    var offsets: i32[>..] = [];
    offsets.push_n(0, (1 << n) + 1);

    for p in o {
        offsets[p[1] + 1]++;
    }

    // Prefix sum
    for k in 1..offsets.len {
        offsets[k] += offsets[k - 1];
    }

    var cursor = offsets.copy();

    var grouped: i32[2][>..] = [];
    grouped.push_n([0 as i32, 0], size);

    for p, j in o {
        grouped[cursor[p[1]]] = [
            p[0],
            j as i32,
        ];
        cursor[p[1]]++;
    }

    return grouped, offsets;
}
struct Index {
    button:   u16[]&,
    target_a: u16,
    target_b: i32[]&,
    pre_calc: i32[2][]&,
    offsets:  i32[]&,
}

fn solve_b(i: Index) {
    var ht = dictionary<const u8[:], i64> {};
    var q: i32[>..<] = [];
    var qc = i.target_b.copy();
    let l = qc.len;
    let q0 = qc.map() { x => 0 };
    ht.insert(q0.bytes_of(), 0);
    recursive fn solve(qc: i32[:]) -> i64, bool {
        guard (qc.any() { x => x != 0 }) else {
            return 0, true;
        };
        var parity: i32 = 0;
        for v, k in qc {
            parity |= (v & 1) << k;
        }
        let o = ht.get(qc.bytes_of());
        guard (o == null) else {
            assert(o);
            return o, o != -1;
        };
        var o = -1;
        q.append(qc);
        let start = i.offsets[parity];
        let end = i.offsets[parity + 1];

        for p in i.pre_calc[start..end] {
            var k = p[1];

            for b in i.button {
                guard k > 0 else { break; };

                if k & 1 == 1 {
                    var c = b;

                    for &q in qc {
                        guard c > 0 else { break; };

                        if c & 1 == 1 {
                            q--;
                        }

                        c >>= 1;
                    }
                }

                k >>= 1;
            }

            if (qc.any() { x => x < 0 }) {
                qc.copy_into(q[^l..]);
                continue;
            }

            for &q in qc {
                q /= 2;
            }

            let o0, t = solve(qc);

            if t {
                let o1 = o0 * 2 + p[0];

                if o == -1 || o1 < o {
                    o = o1;
                }
            }

            qc.copy_into(q[^l..]);
        } q.pop_n(l);
        ht.insert(qc.bytes_of(), o);
        return o, o != -1;
    }
    return solve(qc);
}

fn run() {
    var s: u8[>..] = [];
    read_file("day10/input", s);
    var target_bs: i32[][>..]    = [];
    var buttons:   u16[][>..]    = [];
    var pre_calcs: i32[2][][>..] = [];
    var offsets:   i32[][>..]    = [];
    var index:     Index[>..]    = [];
    for l in s.trim().split('\n') {
        let w = l.words();
        let b = target_bs.push(
            w
            .last()[1..w.last().len - 1]
            .split(',')
            .map() { x => x.parse_int() as i32 },
        );
        let x = buttons.push(w[1..w.len - 1].map() { b => {
            b[1..b.len - 1].split(',').fold(0 as u16) { acc, x => {
                acc | (1 << x.parse_int()) as u16
            } }
        } });
        var o: u16 = 0;
        for c, n in w[0][1..w[0].len - 1] {
            if c == '#' {
                o |= 1 << n;
            }
        }
        let p, q = all_combs(w[0].len - 2, x);
        let p = pre_calcs.push(p.copy());
        let q = offsets.push(q.copy());
        index.push(Index {
            button:   x,
            target_a: o,
            target_b: b,
            pre_calc: p,
            offsets:  q,
        });
    };
    assert(buttons.len == pre_calcs.len && buttons.len == target_bs.len);
    print("day10a: ", index.map() { i => {
        let start = i.offsets[i.target_a];
        let end = i.offsets[i.target_a + 1];
        let m = i.pre_calc[start..end].map() { x => x[0] };
        m.min()
    } }.sum());
    print("day10b: ", index.map() { i => solve_b(i) }.sum());
}

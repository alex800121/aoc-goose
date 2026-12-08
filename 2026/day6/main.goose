namespace day6;

import os;
import math;
import dictionary;

fn parse_input(input) {
    var from = [-1 as i16; 10000];
    var conn: i16[6][>..] = [];
    var n:    i16         = 0;
    for l in input.trim().words() {
        let w0, ws, _ = l.split_once('-');
        let w0 = w0.parse_int() as i16;
        if from[w0] == -1 {
            from[w0] = n;
            conn.push([w0, 0, -1, -1, -1, -1]);
            n++;
        }
        let n0 = from[w0];
        for w1 in ws.split(',') {
            let w1 = w1.parse_int() as i16;
            if from[w1] == -1 {
                from[w1] = n;
                conn.push([w1, 0, -1, -1, -1, -1]);
                n++;
            }
            let n1 = from[w1];
            conn[n0][1]++;
            conn[n0][conn[n0][1] + 1] = n1;
            conn[n1][1]++;
            conn[n1][conn[n1][1] + 1] = n0;
        }
    }
    var corner = conn.find_index() { x => x[1] <= 2 };
    var len = (conn.len as f64).sqrt() as i64;
    var sqr: i16[>..] = [];
    sqr.push_n(-1, len * len);
    sqr[0] = corner as i16;
    for x in 1..len {
        var z .= conn[sqr[x - 1]];
        for &q in z[2..] {
            if q != -1 && conn[q][1] <= 3 {
                sqr[x] = q.copy();
                for &c in conn[q][2..] {
                    if c == sqr[x - 1] {
                        c = -1;
                        conn[q][1]--;
                        break;
                    }
                }
                q = -1;
                z[1]--;
                break;
            }
        }
    }
    for y in 1..len {
        var z .= conn[sqr[(y - 1) * len]];
        for &q in z[2..] {
            if q != -1 && conn[q][1] <= 3 {
                sqr[y * len] = q.copy();
                for &c in conn[q][2..] {
                    if c == sqr[(y - 1) * len] {
                        c = -1;
                        conn[q][1]--;
                        break;
                    }
                }
                q = -1;
                z[1]--;
                break;
            }
        }
    }
    for y in 1..len {
        for x in 1..len {
            let up = sqr[(y - 1) * len + x];
            let left = sqr[y * len + x - 1];
            for &u in conn[up][2..] {
                if u != -1 {
                    sqr[y * len + x] = u.copy();
                    for &l in conn[left][2..] {
                        if l == u {
                            l = -1;
                            conn[left][1]--;
                            break;
                        }
                    }
                    for &c in conn[u][2..] {
                        if c == left || c == up {
                            c = -1;
                            conn[u][1]--;
                        }
                    }
                    u = -1;
                    conn[up][1]--;
                    break;
                }
            }
        }
    }
    for x in len {
        for y in len {
            sqr[y * len + x] = conn[sqr[y * len + x]][0];
        }
    }
    return len, sqr;
}

import os;

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day6/input", input);
    var len, sqr = parse_input(input);
    print("day6a: ", sqr[(len / 2) * len + (len / 2)]);
    let t = [[47, 30], [29, 59], [56, 35]];
    let t01 = [t[0][0] - t[1][0], t[0][1] - t[1][1]];
    let s1 = sqr.find_index() { x => x == 1 };
    let s2 = sqr.find_index() { x => x == 2 };
    let s2026 = sqr.find_index() { x => x == 2026 };
    var x1 = s1 % len;
    var x2 = s2 % len;
    var x2026 = s2026 % len;
    var y1 = s1 / len;
    var y2 = s2 / len;
    var y2026 = s2026 / len;
    if (x1 - x2).abs() == t01[1].abs() {
        x1.swap(y1);
        x2.swap(y2);
        x2026.swap(y2026);
    }
    assert((x1 - x2).abs() == t01[0].abs());
    if x2 - x1 == t01[0] {
        x1 = -x1;
        x2 = -x2;
        x2026 = -x2026;
    }
    if y2 - y1 == t01[1] {
        y1 = -y1;
        y2 = -y2;
        y2026 = -y2026;
    }
    let dx = t[0][0] - x1;
    let dy = t[0][1] - y1;
    print("day6b: ", x2026 + dx, ",", y2026 + dy);
}

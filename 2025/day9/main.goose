namespace day9;

import std;
import os;

fn solve_a(input) {
    var o = 0;
    for i, n in input {
        for j in input[n..] {
            o = o.max(area(i, j));
        }
    }
    return o;
}

fn area(i, j) {
    return (((i[0] - j[0]).abs() + 1) * ((i[1] - j[1]).abs() + 1));
}

fn solve_b(input) {
    var ranges: i64[2][>..<] = [];
    var points: i64[4][>..<] = [];
    var o = 0;
    var n = 0;
    while n < input.len {
        var ys: i64[2][>..] = [];
        let x = input[n][0];
        while n < input.len && input[n][0] == x {
            assert(input[n + 1][0] == x);
            ys.push([input[n][1], input[n + 1][1]]);
            for p in points {
                for q in [input[n][1], input[n + 1][1]] {
                    if p[2] <= q && p[3] >= q {
                        let a = area(p[..2], [x, q]);
                        // if a > o { print("---------", a, " ", p[..2], " ", [x, q]) };
                        o = o.max(a);
                    }
                }
            }
            n += 2;
        }
        // print(x, " ", ys);
        var i = 0;
        for y in ys {
            if ranges.len == 0 { ranges.push(y); continue; }
            var cr = y;
            var done = false;
            while i < ranges.len {
                if ranges[i][1] < cr[0] {
                    i++;
                    continue;
                }
                if ranges[i][1] == cr[0] {
                    cr = [ranges[i][0], cr[1]];
                    ranges.remove_at(i);
                    continue;
                }
                if ranges[i][1] == cr[1] {
                    if ranges[i][0] == cr[0] {
                        ranges.remove_at(i);
                    } else {
                        ranges[i][1] = cr[0];
                    }
                    done = true;
                    break;
                }
                if ranges[i][0] > cr[0] && ranges[i][1] < cr[1] {
                    ranges.insert_at(i + 1, [cr[1], ranges[i][1]]);
                    ranges[i][0] = cr[0];
                    done = true;
                    break;
                }
                if ranges[i][0] == cr[0] {
                    ranges[i][0] = cr[1];
                    done = true;
                    break;
                }
                if ranges[i][0] == cr[1] {
                    ranges[i][0] = cr[0];
                    done = true;
                    break;
                }
                ranges.insert_at(i, cr);
                done = true;
                break;
            }
            if !done { ranges.push(cr); }
        }
        // print(ranges);
        var p = 0;
        for r in ranges {
            while p < points.len {
                if points[p][1] < r[0] {
                    points.remove_at(p);
                    continue;
                }
                if points[p][1] <= r[1] {
                    points[p][2] = points[p][2].max(r[0]);
                    points[p][3] = points[p][3].min(r[1]);
                    if points[p][3] < points[p][2] {
                        points.remove_at(p);
                        continue;
                    }
                    p++;
                    continue;
                }
                break;
            }
        }
        while p < points.len {
            points.remove_at(p);
        }
        for r in ranges {
            for y in ys {
                for z in y {
                    if z >= r[0] && z <= r[1] {
                        points.push([x, z, r[0], r[1]]);
                    }
                }
            }
        }
        points.sort() { a, b => a[1] < b[1] };
        // print("points: ", points);
    }
    return o;
}

fn run() {
    var s: u8[>..] = [];
    read_file("day9/input", s);
    var input: i64[2][>..] = s.trim().words().map() {
        l => {
            let x, y, _ = l.split_once(',');
            [x.parse_int(), y.parse_int()]
        }
    };
    input.sort() { a, b => {
        a[0] < b[0] || a[0] == b[0] && a[1] < b[1]
    } };
    print("day9a: ", solve_a(input));
    print("day9b: ", solve_b(input));
}

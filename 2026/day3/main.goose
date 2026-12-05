namespace day3;

import os;

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day3/input", input);
    let input = input.trim().words();
    let len = input.len;
    var points:  i16[>..] = [];
    var offsets: i16[>..] = [];
    offsets.push(0);
    var o: i16       = 0;
    var v: bool[>..] = [];
    for l, i in input {
        for x, j in l {
            v.push(x == '#');
            if x == '#' {
                o++;
                points.push(j as i16);
            }
        }
        offsets.push(o);
    }
    var output_a = 0;
    var output_b = 0;
    for i in offsets.len - 1 {
        for j in i + 1..offsets.len - 1 {
            for p0 in points[offsets[i]..offsets[i + 1]] {
                let dy = j - i;
                let x0 = p0 - dy;
                guard x0 >= 0 else { break; }
                for p1 in points[offsets[j]..offsets[j + 1]] {
                    guard p0 <= p1;
                    let dx = p1 - p0;
                    let y0 = i + dx;
                    let x1 = p1 - dy;
                    let y1 = j + dx;
                    guard y1 < len else { break; }
                    guard v[y0 * len + x0] && v[y1 * len + x1];
                    output_b++;
                    if dx == 0 { output_a++; }
                }
            }
        }
    }
    print("day3a: ", output_a);
    print("day3b: ", output_b);
}

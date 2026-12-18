namespace day9;

import os;

fn parse_input(input) {
    var o: u8[>..] = [];
    let input = input.trim().words();
    let width = input[0].len;
    let height = input.len;
    o.push_n(0, width + 2);
    for l, y in input {
        o.push(0);
        for c, x in l {
            o.push(from_char(c));
        }
        o.push(0);
    }
    o.push_n(0, width + 2);
    return o, width + 2, height + 2;
}

fn to_char(i: u8) -> u8 {
    match i {
        0 => '#',
        51 => 'L',
        85 => '|',
        102 => 'F',
        170 => '-',
        204 => '7',
        153 => 'J',
        _ => '.',
    }
}

fn from_char(c) -> u8 {
    match c {
        '#' => { 0 },
        'F' => { 6 + (6 << 4) },
        '7' => { 12 + (12 << 4) },
        'J' => { 9 + (9 << 4) },
        'L' => { 3 + (3 << 4) },
        '-' => { 10 + (10 << 4) },
        '|' => { 5 + (5 << 4) },
        _ => { 15 << 4 },
    }
}

const adjacent = [[0, -1], [1, 0], [0, 1], [-1, 0]];

fn print_o(o, width) {
    var w = 0;
    while w * width < o.len {
        var v: u8[>..] = [];
        for x in width {
            v.push(to_char(o[x + w * width]));
        }
        w++;
        print(v);
    }
}

fn index(width, i) {
    return i[1] * width + i[0];
}

fn deduce(o, width, q, in_q, changed) {
    fn index_(i) {
        return index(width, i);
    }
    let adjacent_ = adjacent.map() { a => index_(a) };
    while q.len > 0 {
        let q0 = q.pop();
        guard in_q[q0] else { continue; }
        in_q[q0] = false;
        let p0 = o[q0];
        let on0 = p0 & 15;
        let off0 = p0 >> 4;
        var sure = false;
        if on0.popcount() == 2 {
            assert((off0 & on0).popcount() == 2);
            changed = changed || (off0 != on0);
            o[q0] = on0 + (on0 << 4);
            sure = true;
        } else if off0.popcount() == 2 {
            assert((off0 | on0).popcount() == 2);
            changed = changed || (off0 != on0);
            o[q0] = off0 + (off0 << 4);
            sure = true;
        } else if off0.popcount() < 2 {
            assert(on0.popcount() == 0);
            changed = changed || (o[q0] != 0);
            o[q0] = 0;
            sure = true;
        }
        guard sure else { continue; }
        for a0, d0 in adjacent_ {
            let a = a0 + q0;
            guard a >= 0 && a < o.len else { continue; }
            let p = o[a];
            let on = p & 15;
            let off = p >> 4;
            if p == 0 || (on.popcount() == 2 && off.popcount() == 2) {
                continue;
            }
            let d = 1 << (d0 ^ 2);
            if o[q0] & (1 << d0) > 0 {
                let ox = o[a] | d as u8;
                changed = changed || (ox != o[a]);
                o[a] |= d as u8;
            } else {
                let ox = o[a] & ~(d << 4) as u8;
                changed = changed || (ox != o[a]);
                o[a] &= ~(d << 4) as u8;
            }
            if !in_q[a] {
                in_q[a] = true;
                q.push(a);
            }
        }
    }
}

fn init(o, width, height) {
    var q: i64[>..<] = [];
    var in_q = o.map() { x => {
        x != (15 << 4)
    } };
    for y in height {
        for x in width {
            if in_q[index(width, [x, y])] {
                q.push(index(width, [x, y]));
            }
        }
    }
    return q, in_q;
}

fn calc(o, width, height) {
    var s = 0;
    for y in 1..height - 1 {
        for x in 1..width - 1 {
            let a = (x - 1) * 1000 + y;
            s += a * (match to_char(o[index(width, [x, y])]) {
                '|' => { 2 },
                '-' => { 3 },
                'F' => { 5 },
                '7' => { 7 },
                'L' => { 11 },
                'J' => { 13 },
                _ => { 0 },
            });
        }
    }
    return s;
}

fn calc_mate(o, width, mate, components) {
    let adjacent_ = adjacent.map() { a => index(width, a) };
    for p0, i0 in o {
        if mate[i0] == -2 { continue; }
        if p0 == 0 { mate[i0] = -2; continue; }
        for a0, d in adjacent_[..2] {
            let i1 = a0 + i0;
            if p0 & (1 << d) == 0 || mate[i1] == -2 { continue; }
            if mate[i0] == -1 && mate[i1] == -1 {
                mate[i0] = i1;
                mate[i1] = i0;
                components--;
            } else if mate[i0] == -1 {
                mate[i0] = mate[i1];
                mate[mate[i1]] = i0;
                mate[i1] = -2;
                components--;
            } else if mate[i1] == -1 {
                mate[i1] = mate[i0];
                mate[mate[i0]] = i1;
                mate[i0] = -2;
                components--;
            } else {
                mate[mate[i0]] = mate[i1];
                mate[mate[i1]] = mate[i0];
                mate[i0] = -2;
                mate[i1] = -2;
                components--;
            }
        }
    }
}

fn mate_deduce(o, width, q, in_q, mate, components) {
    let adjacent_ = adjacent.map() { a => index(width, a) };
    fn is_adjacent(i0, i1) {
        return (i0 - i1).abs() == 1 || (i0 - i1).abs() == width;
    }
    loop {
        var changed = false;
        for m1, m0 in mate {
            guard m1 > 0 else { continue; }
            for a0, d in adjacent_ {
                let x = a0 + m0;
                if x == m1 && components > 1 {
                    o[m0] &= ~(1 << (d + 4));
                    o[m1] &= ~(1 << ((d ^ 2) + 4));
                    if !in_q[m0] { in_q[m0] = true; q.push(m0); }
                    if !in_q[m1] { in_q[m1] = true; q.push(m1); }
                }
            }
        }
        deduce(o, width, q, in_q, &changed);
        if !changed { break; }
        calc_mate(o, width, mate, &components);
        if components <= 1 { break; }
    }
}

fn run() {
    var input: u8[>..] = [];
    // let ok = read_file("day9/test", input);
    let ok = read_file("day9/input", input);
    var o, width, height = parse_input(input);
    let q, in_q = init(o, width, height);
    var changed = false;
    deduce(o, width, q, in_q, &changed);
    print("day9a: ", calc(o, width, height));
    var mate: i64[>..] = [];
    mate.push_n(-1, o.len);
    var components = o.filter() { x => x > 0 }.len;
    calc_mate(o, width, mate, &components);
    mate_deduce(o, width, q, in_q, mate, &components);
    print("day9b: ", calc(o, width, height));
}

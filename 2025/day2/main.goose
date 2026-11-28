namespace day2;

import std;
import os;
import math;

fn parse_input(i: u8[:]) -> i64[2][>..] {
    var o: i64[2][>..] = [];
    for x in i.trim().split(',') {
        var a: i64[2] = [0; 2];
        for w, n in x.split('-') {
            let v, ok = parse_int(w);
            guard ok;
            a[n] = v;
        }
        o.push(a)
    }
    return o;
}

fn gcd(a, b) {
    var x = a.max(b);
    var y = b.min(a);
    while x % y != 0 {
        x %= y;
        swap(x, y);
    }
    return y;
}

fn build_len(i: i64[2]&) -> i64[][>..] {
    var o: i64[][>..] = [];
    for l
        in ((i[0] as f64).log10().floor() as i64 + 1)
        ..((i[1] as f64).log10().floor() as i64 + 2) {
        var x = l;
        var v: i64[>..] = [l];
        for p in 2..l / 2 + 1 {
            if x % p == 0 { v.push(l / p); };
            while x % p == 0 { x /= p; }
            if x == 1 { break; }
        }
        if x != 1 { v.push(l / x); }
        o.push(v.copy());
    }
    // print(i, "  ", o);
    return o;
}

fn build_comb(n: i64) -> i64[][][>..] {
    var out: i64[][][>..] = [];
    for k in 1..(n + 1) {
        var c: i64[>..<] = [];
        var v: i64[][>..] = [];
        // First combination of length k
        for i in k {
            c.push(i);
        }
        loop {
            // The only copy of the current combination
            v.push(c.copy());
            // Find the rightmost element that can increase
            var j = k - 1;
            while j >= 0 {
                if c[j] < n - k + j {
                    break;
                }
                j -= 1;
            }
            if j < 0 {
                break;
            }
            // Advance to the next combination
            c[j] += 1;
            for p in (j + 1)..k {
                c[p] = c[p - 1] + 1;
            }
        }
        out.push(v.copy());
    }
    return out;
}

fn build_pr_comb(i: i64[:]) -> i64[][>..] {
    var o: i64[][>..] = [];
    for x in build_comb(i.len) {
        var v: i64[>..] = [];
        for y in x {
            var z = i[y[0]];
            for w in y[1..] {
                z = z.gcd(i[w]);
            }
            v.push(z);
        }
        o.push(v.copy());
    }
    // print(o);
    return o;
}

fn bin_search<FL>(lower, upper) {
    var l = lower;
    var u = upper;
    loop {
        let mid = (l + u).div_euclid(2);
        if mid == l { return mid, FL(mid) }
        if FL(mid) { l = mid; } else { u = mid; }
    }
}

fn solve(i: i64[2], suma, sumb) {
    for x in build_len(i) {
        let len = x[0];
        if len % 2 == 0 {
            suma += helper(i, len, len / 2);
        }
        var sign = 1;
        for pr in build_pr_comb(x[1..]) {
            for slice in pr {
                sumb += helper(i, len, slice) * sign;
            }
            sign = -sign;
        }
    }
}

fn helper(i, len, slice) {
    let n = len / slice;
    var n10 = 0;
    for x in n {
        n10 *= (10 as f64).pow(slice) as i64;
        n10++;
    }
    var lower = (10 as f64).pow(slice - 1) as i64;
    var upper = (10 as f64).pow(slice) as i64;
    lower = bin_search(lower, upper) { x => {
        x * n10 < i[0]
    } };
    if lower * n10 < i[0] { lower++; }
    if lower * n10 > i[1] { return 0; }
    upper = bin_search(lower, upper) { x => {
        x * n10 <= i[1]
    } };
    if upper * n10 < i[0] { return 0; }
    // print(slice, " ", n, " ", n10, " ", lower, " ", upper);
    // print(n10 * (lower + upper) * (upper - lower + 1) / 2);
    return n10 * (lower + upper) * (upper - lower + 1) / 2
}

fn solve_a(i: i64[2], suma, sumb) {
    for x in i[0]..i[1] + 1 {
        let y = str(x);
        var flag = false;
        for j in 1..(y.len / 2) + 1 {
            let r = y[0..j];
            var b = false;
            var s = j;
            var t = j + j;
            loop {
                b = r == y[s..t.min(y.len)];
                if !b || t >= y.len { break; }
                s += j;
                t += j;
            }
            if b {
                sumb += x;
                if y.len % 2 == 0 && y[..y.len / 2] == y[y.len / 2..] {
                    suma += x;
                }
                flag = true;
                break;
            }
        }
        if flag { continue; }
    }
}

fn run() {
    var input: u8[>..] = [];
    read_file("day2/input", input);
    var inputs: i64[2][>..] = [];
    let inputs = parse_input(input);
    // print(inputs.len);
    var suma: i64 = 0;
    var sumb: i64 = 0;
    for x in inputs {
        solve(x, &suma, &sumb);
    }
    print("day2a: ", suma);
    print("day2b: ", sumb);
}

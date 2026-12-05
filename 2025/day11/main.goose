namespace day11;

import std;
import os;
import math;
import dictionary;

fn parse_input(input, ht, offsets, roots) {
    var n = 0;
    offsets.push(0);
    for l in input.trim().split('\n') {
        let l = l.words();
        let m0 = l[0][..l[0].len - 1];
        if !ht.contains(m0) {
            ht.insert(m0, n);
            offsets.push(0);
            n++;
        }
        var n0 = ht.get(m0);
        assert(n0);
        for m1 in l[1..] {
            if !ht.contains(m1) {
                ht.insert(m1, n);
                offsets.push(0);
                n++;
            }
            roots.push(0);
            var n1 = ht.get(m1);
            assert(n1);
            offsets[n1 + 1]++;
        }
    }
    for &o, n in offsets[1..] {
        o += offsets[n];
    }
    for l in input.trim().split('\n') {
        let l = l.words();
        let m0 = l[0][..l[0].len - 1];
        var n0 = ht.get(m0);
        assert(n0);
        for m1 in l[1..] {
            var n1 = ht.get(m1);
            assert(n1);
            roots[offsets[n1]] = n0;
            offsets[n1]++;
        }
    }
    var i = offsets.len - 1;
    while i > 0 {
        offsets[i] = offsets[i - 1];
        i--;
    }
    offsets[0] = 0;
}

fn solve(start, end, ht, offsets, roots) {
    var cache: i64[>..] = [];
    cache.push_n(-1, offsets.len - 1);
    let s = ht.get(start);
    assert(s);
    cache[s] = 1;
    let e = ht.get(end);
    assert(e);
    recursive fn solve_rec(e: i64) -> i64 {
        if cache[e] < 0 {
            cache[e] = 0;
            for r in roots[offsets[e]..offsets[e + 1]] {
                cache[e] += solve_rec(r);
            }
        }
        return cache[e];
    }
    solve_rec(e)
}

fn run() {
    var s: u8[>..] = [];
    // read_file("day11/test", s);
    read_file("day11/input", s);
    var offsets: i64[>..] = [];
    var roots:   i64[>..] = [];
    var ht = dictionary<const u8[:], i64> {};
    parse_input(s, ht, offsets, roots);
    // print(offsets);
    // ht.each() { k, v => {
    //     print(v, " ", k);
    //     print(roots[offsets[v]..offsets[v + 1]]);
    // } };
    print("day11a: ", solve("you", "out", ht, offsets, roots));
    print("day11b: ",
        (solve("svr", "dac", ht, offsets, roots)
            * solve("dac", "fft", ht, offsets, roots)
            * solve("fft", "out", ht, offsets, roots))
            + (solve("svr", "fft", ht, offsets, roots)
                * solve("fft", "dac", ht, offsets, roots)
                * solve("dac", "out", ht, offsets, roots)));
}

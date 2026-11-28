namespace day8;

import std;
import os;

struct Point { x: i64, y: i64, z: i64, best: i64, parent: u16, used: bool }
struct Tree { mother: u16, size: u16 }
struct Dist { a: u16, b: u16, d: i64 }

fn calc_dist(p, q) {
    (p.x - q.x) * (p.x - q.x) +
    (p.y - q.y) * (p.y - q.y) +
    (p.z - q.z) * (p.z - q.z)
}

fn find_mother(x, tree) {
    var y = x;
    while tree[y].mother != y {
        y = tree[y].mother;
    }
    var z = x;
    while tree[z].mother != z {
        let next = tree[z].mother;
        tree[z].mother = y;
        z = next;
    }
    y
}

fn combine_tree(tree, a, b) {
    if tree[a].size < tree[b].size {
        a.swap(b);
    }
    tree[a].size += tree[b].size;
    tree[b].mother = a;
}

fn step(tree, a, b) {
    var ma = a.find_mother(tree);
    var mb = b.find_mother(tree);
    if ma != mb {
        tree.combine_tree(ma, mb);
        return true;
    }
    return false;
}

fn run() {
    var s: u8[>..] = [];
    read_file("day8/input", s);
    var input: Point[>..]   = [];
    var dist:  Dist[..1000] = [];
    var tree:  Tree[>..]    = [];
    for l, i in s.words() {
        let m = l.split(',');
        input.push(Point {
            x:      m[0].parse_int(),
            y:      m[1].parse_int(),
            z:      m[2].parse_int(),
            best:   -1,
            parent: i as u16,
            used:   false,
        });
        tree.push(Tree { i as u16, 1 });
    }
    var i = 0;
    var long_a = 0;
    var long_b = 0;
    var long_d = -1;
    input[i].used = true;
    for _ in input.len - 1 {
        let p = &input[i];
        var next_i = -1;
        var next_d = -1;
        for &q, j in input {
            // print(p, " ", q);
            if q.used { continue; }
            let d = p.calc_dist(q);
            if dist.len < 1000 {
                dist.heap_push(Dist { i as u16, j as u16, d }) { a, b => a.d > b.d };
            } else if dist[0].d > d {
                dist.heap_pop() { a, b => a.d > b.d };
                dist.heap_push(Dist { i as u16, j as u16, d }) { a, b => a.d > b.d }; }
            if q.best == -1 || q.best > d { q.best = d; q.parent = i as u16; }
            if next_i == -1 || next_d > q.best { next_i = j; next_d = q.best; }
        }
        if long_d < next_d {
            long_a = next_i;
            long_b = input[next_i].parent;
            long_d = next_d;
        }
        i = next_i;
        input[i].used = true;
    }
    for d in dist {
        tree.step(d.a, d.b);
    }
    var g: i64[3] = [0, 0, 0];
    for t, i in tree {
        if t.mother == i {
            let s = tree[i].size;
            if s > g[0] {
                g[2] = g[1];
                g[1] = g[0];
                g[0] = s;
            } else if s > g[1] {
                g[2] = g[1];
                g[1] = s;
            } else if s > g[2] {
                g[2] = s;
            }
        }
    }
    print("day8a: ", g.fold(1) { acc, x => acc * x });
    print("day8b: ", input[long_a].x * input[long_b].x);
}

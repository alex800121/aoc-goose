namespace day4;

import os;

fn solve(i) {
    var sum_a = 0;
    for n in 1..i.len + 1 {
        var v: u8[>..] = [];
        var flag = true;
        for c, m in i {
            v.push(c);
            if c == '?' { continue; }
            if v[m % n] == '?' {
                v[m % n] = c;
                continue;
            }
            if c != v[m % n] {
                flag = false;
                break;
            }
        }
        if !flag { continue; }
        // print(i, " ", n);
        sum_a += n;
        break;
    }
    return sum_a;
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day4/input", input);
    let input = input.trim().words();
    var sum_a = 0;
    var input2: u8[>..] = [];
    for i in input {
        input2.append(i);
        sum_a += solve(i);
    }
    let sum_b = solve(input2);
    print("day4a: ", sum_a);
    print("day4b: ", sum_b);
}

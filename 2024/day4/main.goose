namespace day4;

import os;
import parser from "../../lib/parser";

fn xmas(input, width, height, x) {
    var o = 0;
    for i in -1..2 {
        for j in -1..2 {
            var k = x;
            var z = [i, j];
            var flag = true;
            for c in "XMAS" {
                if k[0] >= 0 && k[0] < width - 1
                  && k[1] >= 0 && k[1] < height
                  && input[k[0] + k[1] * width] == c {
                    k += z;
                    continue;
                }
                flag = false;
                break;
            }
            if flag {
                o++;
            }
        }
    }
    return o;
}

fn x_mas(input, width, height, x) {
    guard input[x[0] + x[1] * width] == 'A' else { return false; }
    let a = x + [-1, -1];
    let b = x + [1, 1];
    let c = x + [-1, 1];
    let d = x + [1, -1];
    if ([a, b, c, d].any() { i => i[0] < 0 || i[0] >= width - 1 || i[1] < 0 || i[1] >= height }) {
        return false;
    }
    let ab = [a, b].map() { i => input[i[0] + i[1] * width] };
    let cd = [c, d].map() { i => input[i[0] + i[1] * width] };
    return (ab == "MS" || ab == "SM") && (cd == "MS" || cd == "SM");
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day4/input", input);
    let width = input.find_index() { x => x == '\n' } + 1;
    let height = input.trim().words().len;
    var a = 0;
    for x in width - 1 {
        for y in height {
            a += xmas(input, width, height, [x, y]);
        }
    }
    print("day4a: ", a);
    var b = 0;
    for x in width - 1 {
        for y in height {
            if x_mas(input, width, height, [x, y]) {
                b++;
            }
        }
    }
    print("day4b: ", b);
}

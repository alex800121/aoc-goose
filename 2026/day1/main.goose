namespace day1;

import os;

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day1/input", input);
    var inputs = words(trim(input)).map() { x => x.parse_int() };
    inputs.sort();
    var group: i64[2][>..] = [];
    group.push([inputs[0],1]);
    for i in inputs[1..] {
      if group.last()[0] == i {
        group.last()[1]++;
      } else {
        group.push([i,1]);
      }
    }
    group.sort() {a, b => a[1] > b[1]};
    print("day1a: ", group[..3].fold(1) {acc, x => acc * x[0]});
    print("day1b: ", group[^3..].fold(1) {acc, x => acc * x[0]});
}

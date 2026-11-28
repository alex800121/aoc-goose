import std;
namespace mylib;

fn bin_search<FL>(lower, upper) {
    var l = lower;
    var u = upper;
    while lower < upper {
        let mid = (l + u).div_euclid(2);
        if mid == l { return mid, FL(mid) }
        if FL(mid) { l = mid; } else { u = mid; }
    }
    return lower, false
}


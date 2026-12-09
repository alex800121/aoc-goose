namespace day3;

import os;
import parser from "../../lib/parser";

fn mul(input: const u8[:]) -> parser::Result<u8, i64> {
    let r = parser::chunk<u8, const u8[:]>(input, "mul(");
    let rest = match r {
        Ok ok => {
            ok.rest
        },
        Error er => {
            return parser::Result<u8, i64>.Error { er.rest };
        },
    };
    var n0 = 0;
    var n1 = 0;
    let r = parser::some<u8, u8>(rest) { x => parser::satisfy<u8, u8>(x) { x => x <= '9' && x >= '0' } };
    let rest = match r {
        Ok ok => {
            n0 = ok.value.parse_int();
            ok.rest
        },
        Error er => {
            return parser::Result<u8, i64>.Error { er.rest };
        },
    };
    guard (rest[0] == ',') else {
        return parser::Result<u8, i64>.Error { rest };
    }
    let r = parser::some<u8, u8>(rest[1..]) { x => parser::satisfy<u8, u8>(x) { x => x <= '9' && x >= '0' } };
    let rest = match r {
        Ok ok => {
            n1 = ok.value.parse_int();
            ok.rest
        },
        Error er => {
            return parser::Result<u8, i64>.Error { er.rest };
        },
    };
    guard (rest[0] == ')') else {
        return parser::Result<u8, i64>.Error { rest };
    }
    return parser::Result<u8, i64>.Ok { rest[1..], n0 * n1 };
}

fn mul_or_char(input: const u8[:]) -> parser::Result<u8, i64> {
    let r = mul(input);
    match r {
        Ok ok => {
            return parser::Result<u8, i64>.Ok { ok.rest, ok.value };
        },
        Error r => {},
    };
    let r = parser::any_single<u8, u8>(input);
    match r {
        Ok ok => { return parser::Result<u8, i64>.Ok { ok.rest, 0 } },
        Error _ => { return parser::Result<u8, i64>.Error { input }; },
    }
}

fn run() {
    var input: u8[>..] = [];
    let ok = read_file("day3/input", input);
    let r = parser::many<u8, i64>(input) { x => mul_or_char(x) };
    match r {
        Ok ok => { print("day3a: ", ok.value.sum()); },
        Error _ => {},
    };
    let inputs = input.split("do()");
    var b = 0;
    for i in inputs {
        let j = i.split("don't()");
        let r = parser::many<u8, i64>(j[0]) { x => mul_or_char(x) };
        match r {
            Ok ok => { b += ok.value.sum(); },
            Error _ => {},
        };
    }
    print("day3b: ", b);
}

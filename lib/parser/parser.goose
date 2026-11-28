import std;
namespace parser;

enum Result<I, O> {
    Error { rest: const I[:] },
    Ok { rest: const I[:], value: O },
}

fn eof<I, O: I[:]>(i: I[:]) -> Result<I, O>.. {
    if i.len == 0 { return Result<I, O>.Ok { rest: i, value: default<O>() } };
    return Result<I, O>.Error { i }
}

fn pure<I, O>(i: I[:], o: O) -> Result<I, O>.. {
    return { Result<I, O>.Ok { rest: i, value: o } }
}

fn empty<I, O>(i: I[:]) -> Result<I, O>.. {
    return { Result<I, O>.Error { i } }
}

fn single<I, O: I>(i: I[:], x: O) -> Result<I, O>.. {
    guard i.len > 0 && i[0] == x else { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { i[1..], x }
}

fn any_single_but<I, O: I>(i: I[:], x: O) -> Result<I, O>.. {
    if i.len == 0 || i[0] == x { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { rest: i[1..], value: i[0] }
}

fn any_single<I, O: I>(i: I[:]) -> Result<I, O>.. {
    if i.len == 0 { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { rest: i[1..], value: i[0] }
}

fn one_of<I, O: I>(i: I[:], xs: O[:]) -> Result<I, O>.. {
    guard i.len > 0 && xs.contains(i[0]) else { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { rest: i[1..], value: i[0] }
}

fn none_of<I, O: I>(i: I[:], xs: O[:]) -> Result<I, O>.. {
    if i.len == 0 || xs.contains(i[0]) { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { rest: i[1..], value: i[0] }
}

fn satisfy<I, O, F>(i: I[:]) -> Result<I, O>.. {
    guard (i.len > 0 && F(i[0])) else { return Result<I, O>.Error { i } }
    return Result<I, O>.Ok { i[1..], i[0] }
}

fn chunk<I, O: I[:]>(i: I[:], xs: I[:]) -> Result<I, O>.. {
    if i.starts_with(xs) { return Result<I, O>.Ok { i[xs.len..], i[..xs.len] } }
    return Result<I, O>.Error { i }
}

fn take_rest<I, O: I[:]>(i: I[:]) -> Result<I, O>.. {
    return Result<I, O>.Ok { i, i }
}

fn not_followed_by<I, O, F>(i: I[:]) -> Result<I, O>.. {
    let ok = F(i);
    match ok {
        Error => { return Result<I, O>.Ok { i, default<O>() } },
        _ => { return Result<I, O>.Error { i } },
    }
}

fn look_ahead<I, O, F>(i: I[:]) -> Result<I, O>.. {
    let ok = F(i);
    match ok {
        Error => { return Result<I, O>.Error { i } },
        Ok ok => { return Result<I, O>.Ok { i, copy(ok.value) } },
    }
}

fn many<I, E, F>(i: I[:]) -> Result<I, E[]>.. {
    var out: E[>..] = [];
    var rest: const I[:] = i;
    loop {
        match F(rest) {
            Error e => {
                // TODO: consider error with consumed input
                // rest != e.rest

                // Currently this seems ok because we're using rest instead of e.rest.
                return Result<I, E[]>.Ok { rest, out }
            },
            Ok ok => {
                // reject parsers that does not consume
                if rest == ok.rest {
                    return Result<I, E[]>.Error { ok.rest }
                }

                out.push(copy(ok.value));
                rest = ok.rest;
            },
        }
    }
}

fn some<I, E, F>(i: I[:]) -> Result<I, E[]>.. {
    var out: E[>..] = [];
    var rest: const I[:] = i;
    match F(rest) {
        Error e => {
            return Result<I, E[]>.Error { rest };
        },
        Ok ok => {
            rest = ok.rest;
            out.push(copy(ok.value));
        },
    };
    match many<I, E>(rest, F) {
        Error e => {
            return Result<I, E[]>.Error { i };
        },
        Ok ok => {
            out.append(ok.value);
            return Result<I, E[]>.Ok { ok.rest, out };
        },
    };
}

fn count<I, O, F>(i: I[:], n) -> Result<I, O[]>.. {
    var o: O[>..] = [];
    var rest: const I[:] = i;
    for _ in n {
        match F(rest) {
            Error => { return Result<I, O[]>.Error { i } },
            Ok ok => {
                o.push(copy(ok.value));
                rest = ok.rest;
            },
        }
    }
    return Result<I, O[]>.Ok { rest, o }
}

fn and_then<I, M, O, F0, F1>(i: I[:],) -> Result<I, O>.. {
    var rest: const I[:] = i;
    let first = F0<I, M>(rest);
    let second = match first {
        Error => {
            return Result<I, O>.Error { rest };
        },
        Ok &outer => {
            rest = outer.rest;
            F1(outer.value[..])
        },
    };
    match second {
        Error => {
            return Result<I, O>.Error { rest };
        },
        Ok inner => {
            return Result<I, O>.Ok {
                rest: rest,
                value: copy(inner.value),
            };
        },
    }
}

fn or<I, O, F0, F1>(i: I[:]) -> Result<I, O>.. {
    let ok = F0<I, O>(i);
    match ok {
        Error => { return F1(i) },
        _ => { return ok },
    }
}

fn optional<I, O, F>(i: I[:]) -> Result<I, O?>.. {
    let ok = F(i);
    match ok {
        Error => { return Result<I, O?>.Ok { i, null } },
        Ok ok => { return Result<I, O?>.Ok { ok.rest, ok.value } },
    }
}

fn map<I, O0, O1, F, G>(i: I[:]) -> Result<I, O1>.. {
    let ok = F<I, O0>(i);
    match ok {
        Error e => { return Result<I, O1>.Error { e.rest } },
        Ok &ok => { return Result<I, O1>.Ok { ok.rest, G(&ok.value) } },
    }
}

fn ::main() {
    let s = "123ab";
    let s0 = "";
    // helpers
    fn value_length<A, B>(v) {
        return v.len;
    }
    fn pure_a<I, O>(s) {
        return parser::pure<I, O>(s, 'a');
    }
    fn ascii<I, O>(s) -> parser::Result<I, O>.. {
        match parser::any_single<I, I>(s) {
            Error e => { return parser::Result<I, O>.Error { e.rest } },
            Ok ok => {
                return parser::Result<I, O>.Ok {
                    ok.rest, str("ascii:  ", ok.value),
                }
            },
        }
    }
    fn or_any_a<I, O>(s) {
        return parser::or<u8, u8>(s, parser::any_single) { s => parser::pure<u8, u8>(s, 'a') }
    }
    fn some_any<I, O>(s) {
        return parser::some<I, I>(s) { s => parser::any_single<I, I>(s) }
    }
    fn to_ascii<A, B>(v) {
        return str("ascii: ", v);
    }

    // eof
    print("eof:");
    print(parser::eof<u8, u8>(s));
    // eof fail
    print("eof fail:");
    print(parser::eof<u8, u8>(s0));
    print();

    // pure
    print("pure:");
    print(parser::pure(s, [1, 2, 3]));
    print();

    // empty always fail
    print("empty:");
    print(parser::empty<u8, u8[]>(s));
    print(parser::empty<u8, i32>(s));
    print(parser::empty<u8, parser::Result<u8, i32>>(s));
    print();

    // any
    print("any:");
    print(parser::some<u8, u8>(s) { s => parser::any_single<u8, u8>(s) });
    // any fail
    print("any fail:");
    print(parser::some<u8, u8>(s0) { s => parser::any_single<u8, u8>(s) });
    print();

    // satisfy
    print("satisfy:");
    print(parser::satisfy<u8, u8>(s) { x => x < 128 });
    // satisfy fail
    print("satisfy fail:  ");
    print(parser::satisfy<u8, u8>(s) { x => x >= 128 });
    print();

    // many
    print("many any:  ");
    print(parser::many<u8, u8>(s) { s => parser::any_single<u8, u8>(s) });
    print(parser::many<u8, u8>(s0) { s => parser::any_single<u8, u8>(s) });
    print(parser::many<u8, u8>(s) { s => or_any_a<u8, u8>(s) });
    // many_fail succeeds
    print("many_fail:  ");
    print(parser::many<u8, u8>(s) { s => parser::empty<u8, u8>(s) });
    print(parser::many<u8, u8>(s0) { s => parser::empty<u8, u8>(s) });
    // many_pure fails
    print("many_pure fails:  ");
    print(parser::many<u8, u8>(s) { s => parser::pure<u8, u8>(s, 'a') });
    print(parser::many<u8, u8>(s0) { s => parser::pure<u8, u8>(s, 'a') });
    // many_ascii
    print("many_ascii fails:  ");
    print(parser::many<u8, u8[]>(s) { s => ascii<u8, u8[]>(s) });
    print(parser::many<u8, u8[]>(s0) { s => ascii<u8, u8[]>(s) });
    print();

    // some
    print("some:");
    print(parser::some<u8, u8[]>(s) { s => ascii<u8, u8[]>(s) });
    // some fail
    print("some fail:");
    print(parser::some<u8, u8>(s) { s => parser::empty<u8, u8>(s) });
    print(parser::some<u8, u8>(s0) { s => parser::any_single<u8, u8>(s) });
    print();

    // and then
    print("and then:  ");
    print(
        parser::and_then<u8, u8[], u8>(s, some_any) {
            s => parser::any_single<u8, u8>(s)
        },
    );
    // and then fail
    print("and then fail:  ");
    print(parser::and_then<u8, u8[], u8>(s, some_any) {
        s => parser::empty<u8, u8>(s)
    });
    print(parser::and_then<u8, u8[], u8>(s0, some_any) {
        s => parser::any_single<u8, u8>(s)
    });
    print();

    // count
    print("count:");
    print(parser::count<u8, u8>(s, 3) { s => parser::any_single<u8, u8>(s) });
    print(parser::count<u8, u8>(s, 3) { s => parser::pure<u8, u8>(s, 'a') });
    print(parser::count<u8, u8[]>(s, 3) { s => ascii<u8, u8[]>(s) });
    // count fail
    print("count fail:");
    print(parser::count<u8, u8>(s, 6) { s => parser::any_single<u8, u8>(s) });
    print(parser::count<u8, u8>(s, 3) { s => parser::empty<u8, u8>(s) });
    print();

    // or
    print("or:  ");
    print(parser::or<u8, u8>(s, parser::empty) {
        s => parser::any_single<u8, u8>(s)
    });
    print(parser::or<u8, u8[]>(s, some_any) {
        s => parser::empty<u8, u8[]>(s)
    });
    // or fail
    print("or fail:");
    print(parser::or<u8, u8>(s, parser::empty) {
        s => parser::empty<u8, u8>(s)
    });
    print();

    // map
    print("map:");
    print(parser::map<u8, u8, u8[]>(s, parser::any_single) {
        s => to_ascii<u8, u8[]>(s)
    });
    print(parser::map<u8, u8[], i64>(s, ascii) {
        s => value_length<u8[], i64>(s)
    });
    print();

    // look_ahead
    print("look_ahead:");
    print(parser::look_ahead<u8, u8>(s) { s => parser::any_single<u8, u8>(s) });
    print(
        parser::look_ahead<u8, u8[]>(s) {
            s => parser::some<u8, u8>(s) {
                t => parser::any_single<u8, u8>(t)
            }
        },
    );
    print(parser::look_ahead<u8, u8[]>(s) { s => ascii<u8, u8[]>(s) });
    // look_ahead fail
    print("look_ahead fail:");
    print(parser::look_ahead<u8, u8>(s) { s => parser::empty<u8, u8>(s) });
}

# How blu writes Blood

This is [How the Blood compiler writes Blood][original], adapted for blu. It keeps the rules that matter here, adds what
we learned by porting Ruau, and focuses on the Luau libraries.
Where this guide says nothing, follow the original, and the [Blood Lexicon][lexicon] for names. Where they disagree, this
guide wins.

[original]: https://github.com/anomalyco/blood/blob/dev/docs/blood-style.md
[lexicon]: https://github.com/anomalyco/blood/blob/dev/docs/lexicon.md

Adapted from the version of 23 December 2026 ([`1c64ac6`][pinned]), which is under the MIT License, Copyright (c) 2026
Anomaly.

[pinned]: https://github.com/anomalyco/blood/blob/1c64ac6f63bd4ac6502a43d3c348547f0053aeb1/docs/blood-style.md

The toolchain that blu uses can be older than the original. If it refuses something from there, use what works today, and
check a name with `blood map` before you call it.

## Say which case it is

**No bare `true` or `false` in a call.** A reader can't tell what it means. Use an enum of two:

```blood
compile_block(mut c, ast, body, .Return)    // Not: compile_block(mut c, ast, body, true)
```

A `bool` is right for a fact with a name: a field such as `is_const`, or the `when` that a jump compares with. The tree
keeps the `bool` fields that Ruau has.

**Name every case when forgetting one would be a bug.** These matches have no `_` arm, so a new variant stops the build
until someone decides:

- what the collector marks, in `vm/collect.blood`
- what an instruction reads, writes and jumps to, in `bytecode/instr.blood`
- what a statement or an expression can change, in `bytecode/facts`

A `_` is fine when the question is "is it one of these?", as in `is_multi`, and for text, numbers and pairs of values.

**No special numbers for "nothing".** Return an `Option`. `Table.find` does, in the hottest code there is, and it costs
nothing.

**Give each kind of id its own type**, such as `LocalId`, `ConstId` and `TableId`.

**Don't tell variants apart by their number.** `f.index() < 20` breaks when someone adds a variant. Match on the names. An
index is only for looking up the name of a library function.

## Say it once

| Write | Instead of |
|---|---|
| `[pool_value(mut c.code, v) for v in known]` | An empty list, and a loop that only pushes |
| `for x in xs`, `for x in mut xs` | A loop over the indexes that only uses `xs[i]` |
| `for i in 1..=n` | `for i in 1..n + 1` |
| `n \|= bit`, `n /= base` | `n = n \| bit`, `n = n / base` |
| `if t.find(k, seed) is .Some(at) { … }` | A `match` with an empty arm |
| `std.i32.MAX`, `TWO_TO_63` | `2147483647`, `9223372036854775808.0` |
| `"$path at byte $at"` | Several calls of `push` |

A `for` can't give the index and the item, so a loop that needs both goes over the indexes.

## Copy only on purpose

- `std.bytes.of_str(s)` and `to_vec()` already give a value of your own. Don't `.clone()` it.
- To hand on what's inside something you own, write `if move x is .Some(v)`.
- To change part of the heap while you read another part, take it out with `std.mem.take` and put it back after.
- A view into a struct can't live across a call that changes the struct. Get the id and the length first, and the view last.

## Functions and files

- Keep a function under about 60 lines. The exception is a single `match` with a short arm for each case, such as
  `write_expr` in the outline, or the interpreter's loop. To split one of those, you'd need a `_` arm in each half.
- Match once. If a second `match` on the same value needs a made-up arm, join the two.
- A file is about one thing. Folders inside a package are plain folders, and all of a package shares one namespace.
- Every item says `pub` or `priv`: Blood takes one that says neither as public. `priv` hides a function or type from other
  packages, but hides methods from other files too, both `priv` methods and all those of a `priv` type. So when another file
  of the package needs a method, the method says neither, and nor does its type unless that's `pub`.

## Names

- Ruau's name comes first, for anything that a host or a reader of Ruau knows: `SyntaxFlags`, `CompileError`, `Proto`.
  [design.md](design.md) lists where blu differs. This is why `blood-lint.json` turns off `lex_stutter_type`.
- For everything else, follow the Lexicon. `blood lint` checks some of it. Its rules that we met most:
  - `try_` is for what doesn't wait, and `_or` isn't for a default: `optional_number`, not `number_or`.
  - `to_` copies, `as_` lends and `into_` takes.
  - `len` is how many, and `bytes` is how much memory.
- A test's name is a sentence that is true when it passes: "a missing close says where its opener is".

## Comments

Write `///` only for what the name and the types don't say: a unit, a promise to the caller, or a reason. A comment that
explains a `bool` parameter means that the parameter should be an enum.

## Traps

- A literal takes its type from what's around it. In `1 << by` it gets the type of `by`, and shifting a `u32` by 32 or more
  stops the program. Write `let one: u64 = 1`, then `one << by`.
- Sums stop the program when they overflow. A number from a script can be anything up to `std.i64.MAX`, so compare with the
  last position, or use `std.num.min` first, instead of adding one or taking a difference.
- Whether Blood inlines a small function depends on the rest of the program. The lexer took half as many instructions again
  when it was built together with the parser. Mark the smallest functions of a hot loop `@inline(always)`, and measure
  with the whole of `corpus/bench.blood`, not with `-k`.
- Don't call `str.clear()` in pure code. Start a new `""`, or use `std.bytes.Bytes`.

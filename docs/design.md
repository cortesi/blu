# Design

This document describes the Luau port. Package paths are relative to `blu/`. Run commands at the workspace root.

blu gives a Blood program what Ruau gives a Rust one: it parses, checks and runs untrusted Luau under
limits that the host sets. Someone who knows Ruau should recognize the packages, the names and the
behavior of scripts. The API follows Blood where Rust's shape doesn't fit.

The [pending list](../blu/corpus/types/pending.txt) tracks unresolved differences
against the saved Ruau type-checker results. [Deliberate differences](#different-on-purpose)
have separate fixtures.

The [playground](../sandbox/) builds a browser host for blu. Its pure analysis,
canvas and engine packages also run in native tests. Only the Wasm bridge owns
the exported functions and persistent handles. The browser exchanges JSON
with the compiled module in workers. The editor and renderer use no native
terminal packages.

## Packages

Each Ruau crate has become one package:

| Package | Ruau crate | Needs |
|---|---|---|
| `syntax` | `ruau-syntax` | |
| `bytecode` | `ruau-bytecode` | `syntax` |
| `vm` | `ruau-vm` | `bytecode` |
| `lib` | the library in `ruau-vm` | `bytecode`, `vm` |
| `typecheck` | `ruau-typecheck` | `syntax`, `bytecode`, `vm`, `lib` |
| `blu`, in the folder `host` | `ruau` | `bytecode`, `vm`, `lib`, `typecheck` |
| `highlight` | `ruau-highlight` | `syntax` |
| `cli` | `ru` | `blu`, `syntax`, `highlight` |
| `script_api` | `ruau-script-api`, and what it reads of `ruau-declaration` | `syntax` |
| `deadcode` | `ruau-deadcode` | `syntax`, `lib`, `typecheck` |

Two crates have no package of their own. `blu.lib.Modules` does what a host needs of `ruau-source`. Of `ruau-declaration`, a VM writes
the declarations of its host's types, and `script_api` reads them.

Separate packages keep testing fast. Blood builds one test program per package, so an edit to
`vm` doesn't rebuild the tests of `syntax`.

Not ported: anything that follows, checks out or compares with upstream Luau. blu tests against files
saved once from Ruau.

## A pure core

Settled. Everything between source text and a script's result is a pure function of its input. Blood
then skips a test whose code hasn't changed.

This rules out some things that Ruau does:

- **Cancellation** can't be an atomic flag that another thread sets. The VM runs for a budget of steps,
  then returns to the host, which decides whether to go on.
- **Time and randomness** reach a script through the host, never from the machine.
- **Printing** goes to the host as data.

Only `corpus` and the command line tool read files, and Blood reruns a test that does so every time. So only whole scripts and a few large
cases are read while testing. The small cases are files too, so that other tools can use them. Blood has no way
to include a file in a program, so `corpus/embed.py` copies them into generated Blood code before each check.
About ten cases share a test: that is quicker to compile than one each, and an edit still reruns few of them.

## Text and tokens

Settled, and in use. A token is a small value that copies freely. It holds byte offsets, not text, so
`token.text(source)` takes the source that the token came from. Ruau's `Lexeme` borrows or owns up to
two strings.

A token's payload is one enum. Ruau has five optional fields, which allows a number with a quote style.

A lexer can't fail. Malformed text becomes a token such as `BrokenString`, for the parser to report.

## Syntax trees

Settled, and in use. `Ast` keeps its nodes in one `std.arena.Arena` per kind, and nodes refer to each other by typed
id: an `ExprId` can't be used where a `StatId` belongs. Where Ruau has a `Box<Expr>`, blu has an `ExprId`,
and `ast.expr(id)` gives the node. An id is also a key for whatever a later pass learns about a node, so
Ruau's syntax ids aren't needed.

Names are stored once for each tree, and comparing two is comparing two numbers. The table that finds
them is ordered, not hashed, so a script can't choose names that make it slow.

## Parsing

Settled, and in use. Parsing can't fail. What isn't Luau becomes an error node, and `Parsed.errors` says
what was wrong, in Ruau's words and at Ruau's locations.

- The lexer runs first, over the whole source. Looking ahead is then reading a list, where Ruau copies
  its lexer.
- Looking up a local takes the same time however many are in scope.
- Nesting stops at 96 levels and a tree at 1024, as in Ruau, because later passes will recurse through it.
  A level of nesting is a linear value, so the compiler refuses code that enters one and doesn't leave it.
- `Parsed.outline(source)` gives the tree as text. Tests compare it, and it's the quickest way to see
  what the parser did.

The grammar is in `syntax/parser`, one file for each part of Luau. Its functions aren't public: they take
the `Parser` and return ids.

## Compiling

Settled, and in use. `blu.bytecode.compile(parsed, config)` turns a parsed script into a `Chunk`: its
functions, each after the ones inside it, with the main one last.

- **An instruction is an enum value** of 12 bytes. Registers, constants, upvalues and places in the code have
  separate types. A jump names the instruction it goes to. There are no packed words and no long forms.
- **There are two levels**, in `Config.optimization_level`. `Basic` makes the code that Ruau makes at its level 1, and the
  saved listings compare with that. `Full` is the default. A script does the same at both: what it prints, its errors with
  their lines, its tracebacks and `debug.info`. Only the steps, the memory and the depth of calls that it takes differ. `--!optimize` and
  `--!native` are accepted and change nothing.
- **A call can turn into the code of its function** at the full level, if a local always holds that function, and it's
  small and makes no closures. `Proto.inlined` says where such code is, so the VM still counts the function as running.
  Code that reads globals comes after `JumpIfPlainEnv`, which makes the call after all once `setfenv` has been used.
- **A loop with up to 8 rounds that are known** becomes those rounds at the full level, if it's small and makes no closures.
  Its variable is then a constant in each. What is only known in one round, or in one copy of a function, is folded only
  if that can't change the line of an error.
- **A register is cleared when its local ends**, so that it keeps nothing alive. At the full level, `bytecode/tidy.blood`
  leaves the clears out that nothing can tell: those with another write, or the end of the function, before the next call.
  A loop clears the locals of its body once, at the end, if each round overwrites them first. What temporary values leave
  behind can still keep an object until the next collection, at both levels, but not always the same one.
- **What the compiler makes has a limit for the whole chunk**, so that a short source can't ask for a huge one. Joining
  constant strings makes at most 8 MB, as in Ruau, and past that the script joins them when it runs. Code that takes the
  place of calls and loops comes to about 65,000 instructions at most, and those after that stay as they are. The functions of a chunk
  share the strings that they name. `corpus/growth` has a script for each. None of this is an error.
- **Work has a limit too**, `Config.max_work`, which parsing and compiling share. "Limits on work" says how it's counted. A source that
  needs more has the error "The code is too complex to compile", with its place.
- **Code that needs too many registers or upvalues** at the full level is compiled again at the basic one.
- **Questions come first.** `bytecode/facts` answers each question about the whole script: which locals change,
  what a value always is, what can't run. It returns one answer for each node. `bytecode/compiler` then writes
  each function once, and only reads those answers.
- **Jumps go to labels**, which can be placed before or after the jump. A scope of locals is a linear value.
- **A size limit is noted, not raised**, while a function is being written. `compile` raises the first one.
- `chunk.listing()` gives the code as text, which is what tests compare.

Bytecode never leaves the process, so there is no file format, no version and no validator. A test on random
scripts checks what a validator would: registers, jumps, constants and captures all exist.

Ruau's bytecode was the scaffold, not the contract. What scripts print is what counts, so the instructions may change.

## The VM

Settled, and in use. A `Vm` holds loaded code, a heap and the running coroutine. It's a value that the host owns:
two of them share nothing, and dropping one frees all that its scripts made.

- **Values** are a 16-byte `Copy` enum. Numbers and vectors are inside it. Strings, tables, functions, coroutines
  and buffers are places in the heap, with a type for each kind.
- **Places are plain numbers.** They carry no generation, which would cost about 5%. Inside the VM the collector
  knows of every value. A host that keeps a value between calls holds a `Ref` from `Heap.keep`, which keeps it alive.
- **Limits** on memory, steps, depth and sizes are counters. Whatever grows asks for the memory first, so a
  refusal leaves everything as it was. The VM then collects garbage and does the same thing once more. If memory
  is refused again, the script gets an error that it can catch.

### Nothing calls itself

Everything that waits is a frame in the VM's own list, and `Then` says what happens to its results. A metamethod,
the function in `pcall`, and a comparison in `table.sort` are all frames. The Blood stack stays flat, so a script can
yield, run out of steps or call the host anywhere, and one depth limit covers it all.

`vm/run.blood` runs instructions. What it can't do itself, it leaves to `Vm.advance` in `vm/vm.blood`, by returning a
`Stop`: a library function, a coroutine, a collection, or something for the host.

### Calling the host

This is the largest change from Ruau, which stores host functions as trait objects, some of them async. In blu, a
call to the host stops the VM and comes back as a value. The host does the work in its own time, and answers:

```blood
let vm = blu.lib.new_vm(blu.vm.Limits {}, blu.vm.Ambient {})?
let main = vm.load(blu.bytecode.compile_source(source)?, "=script")
vm.start(main, [])
loop {
    match vm.resume(1_000_000, blu.lib.call) {
        .Done(values) => break
        .Failed(error) => break
        .HostCall { function, args } => vm.answer(results_of(function, args))
        .OutOfSteps => {}    // Go on, or drop the VM.
    }
}
```

A slice can take more steps than it's given, because sorting a table or compiling a source isn't cut in two. The script then owes the
rest, and later slices pay it before the script goes on. `vm.steps_owed()` says how much that is.

`loadstring` and `require` cost a step for each unit of work, also when they fail, and 60 more for each source. So a script can't get a
compiler for free by asking again. One source may take up to `vm.load_config.max_work`, on credit. A host that gives a script no
more slices sets `vm.steps_to_come` to 0, and then a source may take only what's left. A script that can't pay is out of steps, which
isn't an error that it could catch.

This covers plain calls, async calls, cancellation and time slices. `print` is host function 0, and gets whole lines.

### The library

A library function is pure: it gets the heap and its arguments, and adds its results. It can't call a script.
`blu.lib.call` finds one by its number, which is the library times 256 plus the place in that library's list of names.
The host passes `blu.lib.call` to `resume`, so a test of the VM alone doesn't depend on the library.

Functions that do call a script, such as `table.sort` and `gsub` with a function, are written in Luau, in
`lib/prelude.luau`. Each does the hard part with a pure function. That is what lets a callback yield. Errors and
tracebacks leave these functions out.

### The collector

It marks and frees everything in one go, between instructions. All live values are then in registers or in the
heap. Its work costs the script steps, like any other.

Code is freed too, a whole chunk at once, when no closure of any of its functions is left. What `loadstring` loads counts as the script's
memory until then, at more than it takes. What the host loads doesn't count.

### Tests

- `corpus/vm` holds small scripts and what they print in Ruau. Each runs in one go, one step at a time, and with a
  collection at every stop, and must print the same.
- `corpus/scripts` holds whole scripts that check themselves.
- `corpus/host` holds scripts for the small host in `corpus/host.blood`, which has types of its own.
- Random programs must also print the same however they're stopped.
- Everything above runs at both levels of the compiler. `corpus/levels.blood` makes random scripts full of what the full
  level changes. `.blood/list --random 0 100000` searches many of them for a difference.
- Blood stops the whole program when a sum overflows or an index is outside, and a script must not get it to do that. So
  `lib/lib_tests.blood` calls every library function with thousands of odd arguments.
- `vm.audit()` looks for damage in the heap: freed values that something still holds, searches that miss, and memory that's
  counted wrong. Tests ask now and then, as it takes as long as a collection. A host can ask too.

### Typed host values

Settled. As in Ruau, `IntoLua` makes a script's value of a host's, `FromLua` reads one back, and both can be derived:

```blood
@derive(blu.vm.LuaValue)
struct Order {
    id: i64
    lines: Vec<Line>
    note: Option<str>
    @blu.vm.LuaValue(rename: "isGift")
    is_gift: bool
}

let order: Order = blu.vm.FromLua.from_lua(value, heap)?
let value = blu.vm.IntoLua.into_lua(order, mut heap)?
```

- `@derive(blu.vm.LuaValue)` stands for both derives. Derive one of them for a type that only goes one way. The options
  belong to `LuaValue` either way, so a renamed field can't get a different name in each direction.
- The derivers in `vm/derive.blood` are plain functions that the compiler runs. They write one call for each field, to a
  function in `vm/convert.blood`. `blood show --expanded` prints what they wrote for a type.
- A type that can't be derived stops the build, with the name of the field or variant and the reason.
- Reading makes nothing in the heap. The error says where the wrong value was: `at .lines: at [2]: at .sku: expected
  string, got number`.
- A `Map` is a table with its keys and values.
- Nothing is collected during a conversion, so the ids that it holds stay good. After `Raise.Memory`, call
  `vm.collect_garbage()` and convert again. What was left half made is garbage by then. A derived service does this itself.

### Host functions

Settled. Ruau registers closures one at a time. In blu, a host's functions are a Blood service:

```blood
@derive(blu.vm.HostFunctions)
service Shop {
    fn find(id: i64) -> Option<Order>
    fn save(order: Order) -> (str, u32) fails { blu.vm.Raise }
}

Shop.install(1, .Library("shop"), mut vm)?
// Then, for each `HostCall { function, args }`:
Shop.answer(function.index, args, mut vm)
```

- The derive writes both functions. `install` also tells the checker about them, if the session checks. `answer` reads the arguments, calls the operation and gives the script its results.
- A test provides a fake layer, as it would for a clock or a file system.
- What a run belongs to, such as the current user, is a field of the layer that the host provides. This replaces Ruau's
  app data. A layer can't change its fields, so a count or the like is in a `std.cell.Cell`.
- An operation that waits just waits. The VM is stopped meanwhile, so there's no second, async kind of function.
- An operation gets no VM, so it can't call a script back or change the heap. The VM never asks for a call twice, even
  when memory runs out while it converts the results.
- A tuple is several results. `blu.vm.Values` is any number of values, as the last parameter or as the result.
- The number is the host's own name for the service. 0 is taken by the library, for `print`.
- `vm.caller()` names the chunk that called.

### Host objects

Settled. The host keeps its objects, and a script holds only the type and number of one. Ruau's heap owns them, and checks
who borrows them while the program runs. In blu there's nothing to borrow, and the heap stays pure.

```blood
@derive(blu.vm.HostObject)
struct Connection { id: u32 }
```

- A script gets one from a host function, and can't make one or see its number, unless the host shows it.
- Its methods are operations whose first parameter is the object, marked `@blu.vm.HostFunctions(method: true)`. `getter`
  makes one a field, and `tostring` gives the text.
- The heap has each type and number once, so an object is equal to itself however it was reached, and works as a key.
- After `vm.report_dropped(Connection.object_type())`, `vm.dropped(…)` lists the ones that no script holds any more, for the
  host to close. A collection finds them. `vm.held(…)` lists what's left when the host drops the VM.

### Modules

Settled. `blu.lib.open_modules(mut vm)` gives scripts `require`, which is written in Luau, in `lib/require.luau`. It asks the
host two things: which module a name means, and that module's code. `blu.lib.Modules` answers both for sources in memory:

```blood
let modules = blu.lib.Modules.new()
modules.add("lib/shapes", source)
// Then, for a `HostCall` of `blu.lib.RESOLVE` or `blu.lib.READ`:
modules.answer(function, args, mut vm)
```

- A host with sources elsewhere answers with `resolve_module` and `give_key`, then `give_module`. The VM waits meanwhile, so
  a slow read needs nothing special.
- A module runs once in each VM. A failed load isn't kept, so a script can try again.
- A module can yield while it loads. Another coroutine that wants it yields too, until it's there.
- `Shop.install(1, .Module("host/shop"), mut vm)` makes a service a module, and `vm.give_module` any value.
- Ruau's separate module caches inside one VM are left out until a host needs them.

### Sessions

Settled. The package `blu` has what most hosts would otherwise write themselves. A `Session` is a VM with the library and
`require`, the sources for its modules, and the text that scripts printed.

- `session.eval` compiles and runs a script. A closure does the calls of the host's services. It sees the layers that the
  host has provided, so the closure is one line.
- The result is an `Outcome`: values, an error with its place and traceback, or `OutOfSteps`, after which `session.go_on`
  continues. That's how a host sets a time limit: it gives steps in slices, and looks at its clock in between.
- `session.call` runs a function that a script returned earlier. Hold on to it with `session.vm.heap.keep`.
- With `asks_for_modules`, the closure also gets the calls for modules that the session doesn't have.
- `session.used()` says what the last `eval`, `check` or `call` took: work to compile and check, and steps to run. A host can charge
  for both. `session.vm.heap.bytes_used()` says what the scripts hold.

There's no executor, as Ruau has. A session is a value, so Blood's own tasks run many at once, as `std.tasks.for_n_bounded`
does in `corpus/session_tests.blood`. Copy a session that has everything installed instead of making each one: a copy took
0.04 ms in our trial, and a new session 0.6 ms. Two copies share nothing, but they do have the same host objects in them, so
make the copies before scripts get any.

A layer that a session's closure uses must own its strings. With a borrowed one, such as `layer L(name: view str)`, Blood 0.0.19
refuses the call to `answer`.

### Checking in sessions

Settled. Nobody writes declarations for a host's types and functions: they describe themselves to the checker.

```blood
let session = blu.Session.with_checking(blu.vm.Limits {}, blu.vm.Ambient {}, .RefuseErrors)?
Shop.install(1, .Library("shop"), mut session.vm)?
let outcome = session.eval(source, "=main", 1_000_000) { function, args, mut vm => Shop.answer(function.index, args, mut vm) }
// Or without running anything:
for d in session.check(source, "=main", blu.no_calls) { print(d.text()) }    // main:3: Type 'Order' is missing property 'nmae'
```

- **`Checking` says when**: `Off`, `WhenAsked` for `session.check` alone, or `RefuseErrors` for `eval` too. Then a script with an
  error doesn't run, and `ScriptError.diagnostics` has the module, place and text of each. A session that's `Off`, as
  `Session.new` makes it, keeps no types at all. That's why the choice comes first.
- **The derives write the types.** `IntoLua.given_type` says what a script gets and `FromLua.taken_type` what it may pass, as Luau
  text. A conversion written by hand can say so too, and is `any` if it doesn't. `vm/declare.blood` collects the text, so
  `vm` needs no checker. `vm.declarations().definitions()` shows it. It exports each type, so that a catalog of the host's API lists it.
- **The two directions differ.** For `Order`, a script gets an `Order`, a table of its own that it may change. It may pass an
  `OrderLike`, whose fields are all `read`: the host only looks, so a table with narrower or more fields will do. An enum and an
  object are the same both ways. Every number of the host is a `number`, so only the run finds that one is too large or has a
  fraction.

| Blood | Luau |
|---|---|
| a struct | `export type Order = { id: number, note: string? }` |
| the same as an argument | `type OrderLike = { read id: number, read note: string? }` |
| `Pair<str>` | `Pair_string` |
| an enum | `type Status = "Open" \| "on its way"` |
| `Option<T>`, `Vec<T>`, `Map<K, V>` | `T?`, `{ T }`, `{ [K]: V }` |
| `(A, B)`, `()`, `Values` | `(A, B)`, `()`, `...any` |
| `blu.vm.Value` | `any` |
| a host object | `declare extern type Door with … end`, with its methods and getters as `read` members |

- **Names go where the functions go.** Scripts can use the types of globals and libraries by name. A module exports its own, as in
  `shop.Order`. Objects have one name everywhere. If two types have the same name, the second is `Order_2`.
- **What has no type is `any`**: a global that an earlier script made, one that the host set in the heap itself, and a value from
  `vm.give_module`. `session.set_global` keeps the type.
- **Modules come as they do in a run.** `check` looks in `session.modules`, and then, with `asks_for_modules`, asks the closure. What
  that gives is kept in `session.modules`, so the run gets the source that was checked. The closure gets a VM of its own to answer,
  so a script that's paused stays as it is. A host that won't give a module can say why with
  `vm.withhold_source`, and the check's error says it too.
- **Results are kept** from one check to the next, by `Checks`, until the host installs something or a script makes a new global.
- **`session.vm.load_config.max_work`** is the one limit for compiling a script and checking it with all its modules, as "Limits on work"
  says. A script that needs more has an error, so `RefuseErrors` doesn't run it.

`corpus/host/NAME.luau.checked` holds what the checker says of each script for the small host. Every mistake there about types
is found, and each other line says why it's there.

## Speed

Measured in December 2026 on an Apple computer, in processor cycles, both built for release:

| | blu against Ruau |
|---|---|
| Calls, loops, fields, objects and arrays | 0.23 to 0.47 of the cycles |
| The scripts in `corpus/speed` | 0.27 to 0.46, but 0.73 for `inventory`, which is short |
| Joining and searching strings | 0.56 |
| Sorting | 1.02 |
| Checking the types of the scripts in `corpus/bench` | About 0.5 |

`corpus/bench.blood` follows blu's own numbers from change to change.

## Checking types quickly

Settled, and in use.

- **`Environment`** holds the types of the library and of what a host declares. Each check starts from a copy. Reading the
  declarations takes far longer than checking a small script. `Checks` keeps one for all its modules.
- **What's known about variables** is a tree that two branches share. A branch only copies the parts that it changes, and
  where the branches meet, only what differs is compared.
- **A type that can't change any more** is marked as closed, once a search for something open has been through it. Later
  searches stop there. Nothing is marked during a trial, which can open a type again.

A check has two limits, so that no script makes it hang or overflow the stack:

- **Work**, in `Config.max_work`. Each type that's looked at or made counts, and a table counts for more, so this limits memory too.
- **Depth**, of code and of the types inside it.

A script that needs more gets the error "The code is too complex to check", at the first code that was left out. The errors
from before that stay. The scripts in `corpus/limits` try both. A script and all its modules share the work. Every module that
it doesn't suffice for has the error, and is checked again the next time. A module that was checked in full costs nothing until it changes.
One that gives up has `any` as its value, so the modules that require it have no errors for that. Copying an interface doesn't call itself, so an
exported type can be nested to any depth.

### Limits on work

Settled, and in use. A `blu.syntax.Budget` counts the work of parsing, compiling and checking, before a script takes its first step.

- **It counts work, not time**, so a source gets the same answer on every computer, however busy.
- **A unit is about the same everywhere**: 200 to 300 instructions of the processor for most sources, and 850 for the worst that we found. A step of
  a script takes 30 to 180, and up to 420 in a loop that only calls `loadstring`.
- **Work grows with the source.** Parsing takes at most 6 units for each byte, and compiling 10 for each time it's done. Code in the place of calls and
  loops adds 1.2 million at most. Only the checker can take more than that, as one type can stand for many.
- **Running out is an error at a place**, and nothing half done is kept or run.
- **The default is 100 million**, `blu.syntax.MAX_WORK`. That's enough for a source of several megabytes, and at worst a few seconds.

A host that takes scripts from strangers should set much less:

| Limit | Advice | At worst |
|---|---|---|
| `session.vm.load_config.max_work` | 5 million, enough for thousands of lines | About a third of a second, and 70 MB |
| `Limits.max_memory_bytes` | What one script may hold | That much, and the memory for compiling on top |
| Steps for each slice | 1 million | About 0.03 seconds. A slice in which a script compiles something may take the limit on work besides |

The memory for compiling and checking isn't part of `max_memory_bytes`, and only the limit on work bounds it. The times are for one fast
core, so measure on your own computers. Look at the clock between slices, and drop the session when a script has had enough.

`corpus/costly` has the sources that were hardest to parse and compile, and `corpus/limits` those for the checker. The tests hold each
to its bounds. `.blood/list --cost`, `--check-cost` and `--run-cost`, with files, show instructions beside the work or the steps.

### What passes on purpose

What the checker lets pass on purpose, because a refusal would be in the way more often than it helps:

- A `{[string]: number}` can be used for `{x: number}`, though `x` may be missing. Reading `t.x` from it gives a `number` anyway.
- `local u = t` after which only `t` is frozen: writing to `u.x` fails, but the checker only follows names, not tables.
- `local x: string` without a value, which is `nil` until the script sets it.

## Checking modules

In use. `blu.typecheck.check_source` checks one script and knows nothing of others. `Checks` holds the modules of a program,
follows each `require`, and keeps what it finds:

```blood
let checks = blu.typecheck.Checks.new(blu.typecheck.Config {})
checks.add("main", main)
while checks.check("main") is .Wants(names) {
    for name in names { if read(name) is .Some(source) { checks.add(name, source) } else { checks.add_missing(name) } }
}
let checked = checks.checked("main")
```

- **It asks for sources**, as the VM asks for modules, so it stays pure. Names mean what `blu.lib.Modules` says, as when the
  program runs.
- **An interface is all that a module shows**: the type it returns and its exported types. It has a store of its own, and a module
  that requires it copies the types into its store. So nothing points into a store that may go away.
- **Results are kept** until the source changes or an interface that the module needs does. An edit that doesn't show from
  outside checks one module. `last_checked` says which were.
- **A cycle is an error** at each `require` in it, which then gives `any`. With `Config.type_only_requires`, a `require` that only
  serves types makes no cycle. Such modules are linked first: `typecheck/link.blood` reads all their aliases into one store.
  If an alias has a `typeof`, the modules are checked twice, because its type needs values.
- **A module with errors still has an interface.** One that's missing or doesn't parse is a single error at the `require`, and all
  that comes from it is `any`.

## Highlighting

In use. `blu.highlight` says what each part of a source is: a keyword, a name, a type, a string and so on.

```blood
let highlights = blu.highlight.highlight(source, .Luau)
for span in highlights.spans() {
    draw(span.text(source), theme.style_of(span.class))
}
```

- **A span is a range and a class**, and holds no text. The spans are in order and don't overlap. What none of them covers is
  plain, such as space.
- **An editor draws lines**, so `line_spans(line)` cuts the spans to one line.
- **The tokens come first, then the tree.** Each token has a span, however broken the source is. For a name, the tree says
  whether it's a type, a keyword or a variable. Where the tree has nothing, the tokens around the name decide, as in Ruau.
- **The tree isn't walked.** Each kind of node is one loop over all of them, so deep nesting costs nothing extra.
- **Colors are separate.** `ansi` and `ansi_prefixed` make text for a terminal from spans and a `Palette`. Nothing else knows
  of colors.
- **JSON** has a small scanner of its own, for values that a host shows beside scripts. It stops at the first mistake.
- `corpus/highlight` holds scripts with the spans that Ruau gives them, and in `different`, with those that blu does.

Definition files get no special treatment: `declare` is a plain name, as in Ruau.

## The command line tool

`blu`, the package `cli`, does what Ruau's `ru` does, with the same output where blu can. It has `check` and `parse`, and
`run` and `highlight`, which `ru` doesn't have.

- **One file reaches outside.** `cli/main.blood` reads the arguments and files and writes what's said. All that decides
  anything is pure: it gets the source, and reads modules through the service `Files`, which a test fakes.
- **Modules stay under a root**, as in `ru`: the working folder if the script is inside it, and the script's folder
  otherwise. A name that leads out, such as `../x` or `/etc/x`, is refused before anything is looked for. A file is
  opened by the path that's left once every link is followed, and that must be under the root too. A link made while
  `blu` runs, in place of a folder on that path, could still be followed. `ru` holds the root open and prevents that.
- **A snippet and standard input have no modules.** A `require` in them gives `any` to the checker.
- **`run` checks first**, and a script with an error doesn't run. It stops a script after `--steps`, and `--memory` limits
  what it holds. What it prints comes out as it runs. A long traceback loses its middle. The script gets the time, and
  random numbers that are seeded from it; `os.clock` stays at 0.
- **`highlight` colors** only on a terminal, never with `NO_COLOR`, and not if `TERM` is `dumb`. `COLORTERM` and `TERM` say
  how many colors. A file that ends in `.json` is JSON.
- **The exit status** is 0, 1 for an error in the script, or 2 for wrong usage or a file that can't be read.

Ruau's `ru` has more that blu has no part for yet: `ast`, which prints the tree as JSON; `locals`, as the checker keeps
no types by name; and for `check`, `--declaration`, `--exact-conformance` and `--config`. So `blu check` reads no
`.luaurc` or `.config.luau`, and aliases and `@self` don't resolve.

## Looking up a host's API

In use. `blu.script_api` answers the question "what can my script call?", for people and for agents. A host describes its
sources, and the catalog gives an overview, a list of every path, or the declaration of one source or symbol with the types
that it names:

```blood
let declarations = session.vm.declarations()    // Of a session that checks, or after `vm.keep_types()`.
let sources: Vec<blu.script_api.ScriptApiSource> = [blu.script_api.ScriptApiSource {
    id: "globals", description: "What every script has.", load: .Global { roots: ["shop"] },
    declaration: .Some(declarations.definitions())
}]
for (path, declaration) in declarations.modules() {
    sources.push(blu.script_api.ScriptApiSource {
        id: path.clone(), description: "A module.", load: .Require { path: path.clone() }, declaration: .Some(declaration.clone())
    })
}
let guide = blu.script_api.ScriptApiGuide { introduction: "Look up a function before you call it." }
let catalog = blu.script_api.ScriptApiCatalog.new(guide, sources)?
let response = catalog.query_ready(blu.script_api.ScriptApiQuery.detail("shop.find"))?
print(response.content)
```

- **The input is Luau text**, parsed by `syntax`. So the package doesn't know of the VM, and a host can write declarations by
  hand.
- **A query is pure and bounded.** `ScriptApiLimits` sets how long each kind of answer may be. What's longer is an error, not
  cut short.
- **A source can wait.** A query on one that's `Materializable` gives a request, and `catalog.complete` answers it once the
  host has the text.
- **JSON is Ruau's**, and is all in `script_api/wire.blood`: `ScriptApiQuery.from_json`, and `to_json` of a response and an
  error. The catalog knows nothing of it.
- **`parse_declaration_document`** is what reads the text. It gives each item with its place, its comments and the types that
  it names.
- `corpus/script_api` holds declarations and catalogs with what Ruau says of them, and in `different`, what only blu does.

Left out of `ruau-declaration`: its builder, because blu's derives write the declarations, and `parse_declaration` with its
`ParsedDeclaration`, which the catalog doesn't use. Left out of `ruau-script-api`: `iter_sources`, as `sources` will do,
reading a guide or a source from JSON, which a host in Blood builds directly, and the JSON schemas. A type named only inside
a `typeof(…)` isn't followed.

## Finding unused code

In use. `blu.deadcode` finds what the modules of a program never use:

```blood
let program = blu.deadcode.Program { entries: [blu.deadcode.Entry { module: "main" }], modules: ["main", "shapes", "old_shapes"] }
match blu.deadcode.analyze(mut checks, program) {
    .Wants(names) => for name in names { checks.add(name, read(name)) }    // Then call it again.
    .Done(report) => for f in report.findings { show(f.text()) }           // shapes:3: export `area` is never referenced
}
```

- **It would rather miss something than report what's used.** Whatever it can't follow counts as a use. When something could use any
  export of a module, the module is in `Report.unclear` instead.
- **`Checks` holds the modules**, so names, sources and types are those of the checker, and there's no second graph of modules.
- **It starts from entries**, which the host runs or requires. An `Entry` can say which exports and types the host uses. Tests are entries of
  another kind: what only they use is reported as such. A module in `Program.outside` is the host's.
- **Everything is a node, and every use an edge.** The code of a function, a type or an export belongs to it, so what's used there counts only if
  it's alive itself. That also finds groups that only use each other. It takes a loop over the edges, not a walk through the
  tree.
- **What's reported can go.** Without it, the program prints the same and has no new type errors. So a value that does something, or may
  fail, isn't reported, however unused: that includes a `require` of a module that prints. A finding's `others` are the places that
  must go with it, such as `f = function() … end` for a `local f`.
- **Fields are found by name.** A field of a record type is alive when living code reads any field of that name, or when something may go
  through all fields of such a record: a loop, an index that isn't known, a cast, or the host. So `deadcode/exposure.blood` asks which of the
  program's record types fit the type that's exposed there. `any` fits all of them. One finding is about all places that set the
  field, and its `others` include the type that declares it.
- **Fields need a program without type errors**, in all its modules. Otherwise nothing is said about any field. Two types with the same name
  aren't looked at either.
- **A branch can't run when it reads a variable that has no type left there.** Only a strict module without errors has such findings. A
  branch that ends in `error(…)`, or that comes after a test of `type(x)`, is a guard and stays. A finding in an `if` expression needs
  an edit by hand, since each branch must have a value.
- **A comment keeps things**, and what they need: `-- dead-code: allow` above or beside a statement, `-- dead-code: allow-file` for a module, and
  `-- dead-code: allow-file unused_type, dead_local: why` for some kinds. `-- lint: allow dead-code` is the same as the first.
- `corpus/deadcode/ruau` holds the cases of Ruau's tests with their answers, and `different` those where blu's answer is another. The test in
  `corpus/unused_tests.blood` makes programs, takes out all that's reported, and compares what they print.

Left out, because only Ruau's own scripts need it: `.d.luau` files beside a module, with the rule for files that say
"Generated by", and `extra_dependencies` for scripts inside other sources, which can be entries. `Checks` reports what doesn't
parse, and the counts of a `Summary` are easy to make from the findings.

## Failures

Settled. A function says in its signature which failures it raises, such as `fails { ParseError }`. blu has
no error type that covers everything. A script's own error is a result, not a failure of the host's call.

## Names

| Ruau | blu |
|---|---|
| `ruau_syntax::lexer::Lexer::new(source)` | `blu.syntax.Lexer.new(source)` |
| `Lexer::with_options(source, options)` | `Lexer.with_options(source, options)` |
| `lexer.next_token()` | `lx.next_token()` |
| `lexeme.text`, `.name` | `token.text(source)` |
| `lexeme.block_depth`, `.quote_style`, `.codepoint` | `token.payload` |
| `lexeme.display()` | `token.display(source)` |
| `position.byte_offset_with_line_starts(source, starts)` | `position.byte_offset(source, starts)` |
| `location.byte_range_with_line_starts(source, starts)` | `location.byte_range(source, starts)` |
| `parse(source)`, `parse_with_config(source, &config)` | the same |
| `parse_bytes_with_config`, `parse_type_with_config` | the same |
| `parse::Result`, `NodeResult<Type>` | `Parsed`, `ParsedType` |
| `result.root` | `parsed.ast.block(parsed.ast.root)` |
| `parse::Error`, `ErrorKind` | `ParseError`, `ParseErrorKind` |
| `SyntaxFlags::luau_export_value_syntax` | `SyntaxFlags.export_values` |
| `SyntaxFlags::debug_luau_user_defined_classes` | `SyntaxFlags.classes` |
| `SyntaxFlags::debug_luau_no_inline` | `SyntaxFlags.debug_no_inline` |
| `Expr::Function { … }` | `Expr.Function(id)`, then `ast.function(id)` |
| `compile_source(source, &options, cancel)` | `blu.bytecode.compile_source(source)`, or `compile_bytes_with_config(source, config)` |
| `CompileOptions` | `Config`, with `type_only_requires` and `optimization_level`, which has two levels |
| `BytecodeChunk`, `Proto`, `Constant` | `Chunk`, `Proto`, `Constant` |
| `disassemble_chunk` | `chunk.listing()` |
| `Vm::builder()…build()` | `blu.lib.new_vm(limits, ambient)` |
| `Ambient::deterministic(…)` | `Ambient { time, clock, hash_seed, random_seed }` |
| `vm.load_named(&chunk, name)`, `vm.call(&module, …)` | `vm.load(chunk, name)`, then `vm.start(main, args)` and `vm.resume(steps, blu.lib.call)` |
| gas | steps, and for parsing, compiling and checking the work in a `blu.syntax.Budget` |
| the checker's `builtins::Environment`, `Checker::with_builtins` | `blu.typecheck.Environment` |
| `#[derive(IntoLua, FromLua)]` | `@derive(blu.vm.LuaValue)`, or either one alone |
| `scoped_function`, `leaf_function`, `async_function` | an operation of a service with `@derive(blu.vm.HostFunctions)` |
| `IntoLuaMulti` | `IntoResults`, for tuples, `()` and `Values` |
| `HostTypeBuilder` | `@derive(blu.vm.HostObject)`, and a service with its methods |
| `NativeModule` | `Shop.install(…, .Module(name), mut vm)` |
| `SourceProvider`, `InMemorySource` | `RESOLVE` and `READ`, `blu.lib.Modules` |
| `GraphChecker::check(root)`, `checked_module(name)` | `Checks.check(name)`, `checks.checked(name)` |
| `session::Runtime`, `session::eval::Evaluator` | `blu.Session` |
| `Executor` | `std.tasks`, with a copy of a session for each run |
| `Evaluator::eval_checked` | `Session.with_checking(…, .RefuseErrors)`, then `session.eval` |
| `Surface::check_graph`, `CheckedGraph::diagnostics` | `session.check`, which gives `ModuleDiagnostic`s |
| `ruau_declaration`, `DefinitionModule` | nothing to write: `IntoLua.given_type`, `FromLua.taken_type` and `Vm.declarations` |
| `ru` | `blu`, the command line tool |
| `scope.app_data::<T>()` | the fields of the service's layer |
| `ruau_highlight::highlight(source, Language::Luau)` | `blu.highlight.highlight(source, .Luau)` |
| `highlight_with`, `Highlights`, `Class`, `Palette`, `Depth`, `ansi`, `ansi_prefixed` | the same |
| `Span { range: Range<usize>, class }` | `Span { range: blu.syntax.Span, class }`, and `span.text(source)` |
| `ruau_script_api::ScriptApiCatalog`, `ScriptApiQuery` and the other types | `blu.script_api`, with the same names |
| `catalog.sources()`, `request.source_id()` | the same |
| `serde` on queries, responses and errors | `ScriptApiQuery.from_json`, `response.to_json()`, `error.to_json()` |
| `ruau_declaration::parse_declaration_document` | `blu.script_api.parse_declaration_document` |
| `ruau_deadcode::analyze(input, resolver)`, `analyze_typed` | `blu.deadcode.analyze(mut checks, program)` |
| `RootSpec::whole_module(m)`, `RootSpec::named(m, values, types)` | `Entry { module, visible: .Everything }`, `.Only { values, types }` |
| `Finding::sloc`, `Summary::escaped_modules` | `Finding.lines`, `Report.unclear` |
| `#[ruau(rename = "isGift")]` | `@blu.vm.LuaValue(rename: "isGift")` |

Left out: `LexerOptions::read_names`, which only served Ruau's fixtures, and the slower forms of
`byte_offset` and `byte_range` that find the line starts on every call. `Class::ALL` is left out too, as only the palettes
need it.

## Different on purpose

Scripts behave as they do in Ruau. Each exception is here, with its reason:

- **Strings are bytes.** Ruau's trees hold text, and spell a byte that isn't UTF-8 as a code. blu's hold
  the bytes. This also covers the text of an interpolated string, where Ruau loses such bytes.

The compiler differs in these ways, most of which have a case in `corpus/bytecode/different`:

- **An empty `else` after a `return`** still gets a return after it. In Ruau, `if x then return 1 else end` at
  the end of a function leaves a jump past the end of the code, which its VM puts up with.
- **A loop that does nothing**, `while true do break end`, never hides the statements after it. In Ruau it
  does when it comes first in a branch inside another loop.
- **Paths may have more than three names.** Ruau refuses some of them, such as `game.players.first.name`.
- **Strings that aren't valid UTF-8** are joined while compiling, like any others.
- **Captured locals are detached before every return.** Ruau leaves this out in one place, because its VM also
  does it on return.
- **Code that can't run is left out** more often, such as an `until` that nothing reaches. A function may then
  capture less and need fewer registers.
- **Small functions become part of their callers**, whatever they do, where Ruau's level 2 has narrower rules. A call that
  did so doesn't count for the depth limit, so endless recursion can end on another line. If a function changes the environment of a small one that is running, by its
  level on the stack, that starts with the next call.
- **The error about `continue` skipping a local** that `until` reads points at the condition, not at the
  statement after it.

The VM and the library differ in these ways:

- **A script can yield anywhere** in a coroutine: in a metamethod, a comparison for `table.sort`, a replacement for
  `gsub`, or the handler of `xpcall`. In Ruau some of these are errors.
- **A yield outside a coroutine** is an error that `pcall` catches, and `coroutine.isyieldable()` is false there.
- **The handler of `xpcall`** still has room to run after a stack overflow.
- **`collectgarbage("step")`** always collects everything.
- **`gsub` finds all matches** before it calls a function for the first one.
- **A search with a pattern** ends in the error "pattern takes too long" after 100 million steps, because the host
  can't stop it halfway. `Limits.max_pattern_steps` changes that.
- **`math.sin` and its relatives** may differ from Ruau's in the last digit. They come from Blood's own library.
- **The key -0** is the key 0. Ruau keeps the sign, which `next` then shows.
- **The library functions written in Luau** say `[C]` where `debug.info` gives a source, as those in Blood do.
- **An enum whose variants hold nothing** can be derived, and is a string for scripts. Ruau's derives refuse enums.
- **Arguments for the host** are errors in the words of the library: `invalid argument #1 to 'find': expected integer, got
  string`. Ruau leaves out the function and the place.
- **Code from `loadstring`** can `require` a relative name. It counts from the module that made the code. Ruau refuses.
- **A module that doesn't compile** is named twice in the error, where Ruau's leaves the place before the line empty.
- **Coverage counters** don't exist. They can come when a host needs them.

The type checker differs where Ruau is wrong: it refuses a script that works, misses a mistake, or describes one badly.
`corpus/types/different.txt` lists the cases under the same headings, and the tests hold each to blu's own answer, in
`NAME.luau.checked`. Cases that blu still has to get right are in `corpus/types/pending.txt` instead.

- **A function returns everything that its `return`s give.** Without an annotation, Ruau takes the first `return` and refuses
  others with another type. It also asks for an annotation, or misses a `return`, when a function calls itself.
- **A type can contain itself.** In `function f(a: typeof(f)) end` it does. Ruau refuses some of these.
- **`local f` can come before `function f`.** Ruau takes `f` to stay `nil`, and says "Expected type 'nil', got 'nil'".
- **A variable without an annotation can change its type.** Ruau refuses some of these changes: `t += 3` when that gives
  something other than a `t`, a new value for a loop's variable, or one given inside a function that captures the variable.
- **A function fits a type with parameters that it doesn't need.** `() -> ()` can be used as `<T>() -> ()`. Ruau wants the same
  number of type parameters.
- **Aliases can use each other with other parameters.** `Turn<A, B>` can use a `Turned<B, A>` that uses `Turn`, because that comes
  back to where it began. Only aliases that grow, such as `Up<T>` by way of `Down<{ T }>`, are errors. Ruau refuses both.
- **A test shows what a parameter can be.** After `n = n or 0`, `n` is never `nil`, but the caller can leave it out. Ruau
  loses one or the other.
- **A function that calculates takes more than numbers.** `function mul(a, b) return a * b end` also takes a number and a
  vector, or objects with `__mul`. Ruau sometimes insists on numbers.
- **A function isn't its own operand.** `#f` or `f .. "a"` inside `f` always fails, so it's an error. Ruau says nothing.
  Where its body uses it as a table, blu points at the function's name.
- **A loop starts by passing `nil`.** In `for x in f do`, `f` must take two `nil`s. Ruau doesn't look.
- **A call can change the variables that a function inside gives values to.** After any call, such a variable can hold
  all that it may, so `if f then clear() f() end` is an error when `clear` sets `f` to `nil`. Ruau keeps what the test said.
- **A parameter that must hold itself is a table.** With `local function set(a) a.x = b end`, `set(b)` says so of `b`.
  Ruau lets the caller pass anything.
- **A test gives a number no fields.** What's left of a number after `if a then` still can't be passed for a table.
- **A body that `until` repeats starts with what didn't end it.** In `repeat f(n.x) n = next(n) until n`, `n` can be `nil`
  the second time.
- **A function that returns itself takes anything each time.** So does one that returns the table that it's in: after
  `builder.with(1).with("x")`, Ruau says that `"x"` must be a number.
- **A field that a test spoke of can still change.** After `if order.status ~= "open" then return end`, `order` is still an
  `Order`, and `order.status = "paid"` is fine. Ruau takes it for a table whose `status` is always `"open"`.
- **A key that's one of several names reads one of those fields.** With `key: "x" | "y"`, `point[key]` has the type of either field, and
  `point[key] = v` needs a value that fits both. Ruau says that `point` has no indexer.
- **A frozen table is read-only.** That's what `table.freeze` returns, unless an annotation asks for a type that can be
  written. Ruau only does so for a literal.
- **A type says each thing once.** Any string isn't a number, so `~number | string` is `~number`.
- **A function passed for a union needs to fit just one of its types.** Ruau picks the first, and refuses what only fits
  another.
- **A type parameter stands for all that the arguments need.** Two arguments `{ read T }` can be a `{number}` and a
  `{boolean}`. Ruau takes the first.
- **A call can give any number of values.** After `local a, b = f()`, where `f` returns `...number`, both are numbers. Ruau
  says that `b` is `nil`.
- **A script can define a function that the library has.** Ruau wants the new one to have the old one's type.
- **A function with several types gives something of all their results.** A function that is both `(number?) -> A` and
  `(string?) -> B` gives an `A & B` for `nil`. Ruau looks at one of its types at a time. It refuses some that fit, and
  accepts some that don't.
- **What works on a value of unknown type is allowed.** After `type(x) == "function"` a script can call `x`, and after
  `type(x) == "table"` it can read `x[1]`. A function can add fields to a table that it gets, and a field that `__index`
  finds counts as a field.
- **Operators and loops check what they pass on.** `2 + a` calls `__add` with 2 first, so `__add` must take that. An iterator
  must take the loop's state and first value. `<` needs two numbers or two strings, not values that may be either.
  A function can't be added or joined to anything, not even to an `any`.
  `function(a) return #a end` takes anything with a length: a call with a number is refused, though `<a>(a) -> number`
  can't say so. The same goes for `<`, but not for whether the two sides are of the same kind.
- **A key must fit every type that a table may have.** Ruau accepts any key for a union of tables.
- **More mistakes are found.** Among them are `most(1, "a")` when `most` compares its two
  parameters, also by way of `pcall`, a write to a table after `table.freeze(t)`, what a loop finds in a `{}`, the `T` of a function inside another one that has a
  `T` too, aliases that only stand for each other, a missing field that `pairs` made
  Ruau forget, a host class used as another, an unknown name in a type, or in a script that isn't strict, a `select` without
  arguments, the `nil` from a function that returns a value in only one branch, and what a variable holds the second time that a loop inside a loop runs.
- **An error points at the part that's wrong.** For example, it marks the second `a` in `<a, a>`, where Ruau marks the
  function, and the `f` in `f()` when that's `nil`. In a script that isn't strict, `a += 1` is the error for an `a` that nobody
  set, not a later use. The text can differ too: a call with too few arguments says so.
- **One mistake gives one error.** Ruau often adds a second one that follows from the first.
- **A type function runs where Ruau gives up.** Ruau keeps `F<number>` as it is when `F` is private to the module that a value
  comes from, or compares types that are 200 levels deep, and then refuses every value for it.
- **An object from another module can be filled.** After `local q = queue.new()`, a script can put things in an empty `q.items`,
  as it can when `new` is in the same script. Ruau takes the table to stay empty.
- **Modules that need each other's types know them all.** Such modules are linked before any is checked. In Ruau, the fields of a
  type that comes back to its own module by way of another are `any`, which hides mistakes.

The catalog of a host's API differs in two ways. Both matter for what `Vm.declarations` writes, and have cases in
`corpus/script_api/different`:

- **A module can end with `return m`**, where `m` is a local with a type, as the modules of a host do. The members of that
  type are the module's. Ruau only reads `export type Module`.
- **A type that a source doesn't declare is looked for in the sources of globals**, such as a host object that a module takes.
  Every script can name those. Ruau leaves it out.

Highlights differ where Ruau has only the tokens to go by. The cases are in `corpus/highlight/different`:

- **Types are `Type`.** Ruau has this class, but doesn't use it yet. A type is a `Name`, a `Builtin` or, after a `:`, a `Field`
  there. The module in `shapes.Circle` is a `Name`.
- **`const` is a `Keyword`** in a declaration, and so is `export` before any declaration. Ruau only knows `export type`.
- **`continue` and `type` are keywords only where they act as such.** In Ruau, `continue = 5` on a line of its own starts with a
  keyword, and so does the end of `local kind = type` when the next line starts with a name.
- **A key isn't a `Builtin`.** In `{ type = 1 }` or the type `{ type: string }`, `type` is a `Name`, like any other key.
- **`typeof` in a type is always a `Builtin`.** Ruau takes it for a method after a `:`.

Unused code differs where Ruau reports something that's used, or that can't go without a change. The cases are in
`corpus/deadcode/different`:

- **A method can use the module through its first parameter.** After `shapes:size()`, what `size` does with `self` counts as a use of
  `shapes`. Ruau reports a function that's only called as `self:side()`.
- **Values that may do something stay.** `list.n + 1` can fail or call a metamethod, and `require("./log")` runs the module. Ruau reports
  the variables that hold them, when nobody reads those. blu also looks through sums of plain numbers.
- **A name that can't be told makes every module needed.** So does `require` as a value, as in `pcall(require, "./shapes")`. Ruau reports
  the modules as unreachable.
- **`require` counts wherever it is.** A variable inside a function can stand for a module too, so its other exports are reported. Ruau
  gives up on such a module.
- **`export local` and `export function` make exports.** Ruau takes them for locals.
- **Type functions use each other** by name, as `inner()` in the body of another. Ruau reports `inner`.
- **A function named `error` in the script** is like any other. In Ruau, nothing runs after it.
- **What a comment keeps needs its own modules.** In Ruau, a module that's allowed to be unreachable doesn't keep what it requires.
- **Setting a field twice makes one finding**, not one for each place. The message for a method says only that it's never called.
- **What sets a field may do something**, as `os.clock()` does. Then the field stays. Ruau reports it.
- **Another type can need a field.** If a record is used as a `{ size: number }`, its `size` stays, and so does whatever `keyof` can see.
  Ruau reports both, and also fields that are only read through another type.
- **An unknown parameter doesn't expose a record** by itself. What the function does with it decides, so `tostring(x)` exposes nothing. In
  Ruau, passing a record as `unknown` keeps all its fields.
- **A narrowed variable says nothing about the code before it.** After `if e.kind == "a" then return end`, `e` has no type left in the rest of
  the block. Ruau reports the whole branch around it, although it runs.
- **A variable that gets another value** never makes a branch unreachable.
- **The fields of a dead table go with it**: `function t.f() … end` doesn't keep `t` alive.
- **What's inside a finding isn't reported again**, such as a statement that can't run in a function that nobody calls.

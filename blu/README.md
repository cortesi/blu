# blu

A typed, sandboxed [Luau](https://luau.org) runtime for [Blood](https://github.com/anomalyco/blood)
programs. It is a port of [Ruau](https://github.com/cortesi/ruau), which does the same for Rust.

The host sets limits on memory, VM steps and the work it takes to compile and check a script.

## Quickstart

With [Blood 0.0.20](https://github.com/anomalyco/blood/releases/tag/v0.0.20) installed in
`~/.blood` and Git available, paste this into a shell outside any Blood workspace.
It creates a new Blood program, runs Luau and reads the result back as a Blood integer.
The last line of output should be `42`.

```sh
(
  set -e
  ~/.blood/bin/blood new hello_blu
  cd hello_blu
  ~/.blood/bin/blood pkg add https://github.com/cortesi/blu.git --branch=main --name=blu --path=blu/host
  cat > main.blood <<'BLOOD'
namespace hello_blu

pub fn main() needs { std.sys.Stdio } fails { std.sys.IoError, blu.vm.Raise } {
    let session = blu.Session.new(blu.vm.Limits { max_memory_bytes: 16_000_000 }, blu.vm.Ambient {})?
    let outcome = session.eval("return 6 * 7", "=hello", 1_000_000, blu.no_calls)
    match outcome {
        .Done(values) => {
            let answer: u32 = session.result(values, 0)?
            std.sys.Stdio.write_out("$answer\n")?
        }
        .Failed(error) => std.sys.Stdio.eprintln(error.message)
        .OutOfSteps => std.sys.Stdio.eprintln("Out of steps")
    }
}
BLOOD
  ~/.blood/bin/blood run
)
```

To add blu to an existing package, run just the `pkg add` command from that package.
Commit `package.lock` to keep the exact revision. The host package lives in `blu/host`
and brings in the VM, compiler, type checker and standard library.

## Calling Blood from Luau

To expose a host function, define a service and provide a layer that implements it.
This sketch assumes you have a `MyShop` layer and a script in `source`.

```blood
@derive(blu.vm.HostFunctions)
service Shop { fn price(item: str) -> Option<f64> }

let session = blu.Session.new(blu.vm.Limits { max_memory_bytes: 16_000_000 }, blu.vm.Ambient {})?
Shop.install(1, .Library("shop"), mut session.vm)?
provide { MyShop } {
    let outcome = session.eval(source, "=script", 1_000_000) { function, args, mut vm => Shop.answer(function.index, args, mut vm) }
    match outcome {
        .Done(values) => {}     // What the script returned: `session.result(values, 0)?` converts the first.
        .Failed(error) => {}    // `error.message` says where it was, and `error.traceback` what was running.
        .OutOfSteps => {}       // `session.go_on` for more, or drop the session.
    }
}
```

`blu/corpus/session_tests.blood` has whole examples: modules, functions kept between runs, and many users at once.

| Package | Does | State |
|---|---|---|
| `syntax` | Source text, tokens and syntax trees | Lexer and parser |
| `bytecode` | Compiles a syntax tree to bytecode | All of Luau except classes |
| `vm` | Runs bytecode | All of it, with coroutines and a collector |
| `lib` | The standard library | Everything that Ruau has |
| `typecheck` | Finds type errors, in single scripts and in modules that require each other | Includes type functions. See [known differences](corpus/types/pending.txt) |
| `blu`, in `host` | Sessions, which most programs use | Run scripts, and check them first if the host asks |
| `highlight` | Says what's a keyword, a name, a type and so on, for editors and terminals | Luau and JSON |
| `script_api` | Looks up the functions and types that a host's scripts can use | All of Ruau's catalog |
| `deadcode` | Finds what the modules of a program never use | Modules, exports, locals, types, fields, statements and branches |
| `cli` | The command line tool, `blu` | `check`, `run`, `parse` and `highlight` |
| `corpus` | Tests blu on Luau files | Tokens, trees, bytecode, output, types, highlights and command lines |

[The design](../docs/design.md) explains how blu is built and where it differs from Ruau.

## The command line tool

Run the examples from the workspace root. Start with `./check.sh` on a fresh checkout.

```sh
~/.blood/bin/blood build blu.cli.main -o .blood/blu

.blood/blu check script.luau         # type errors, or OK
.blood/blu run script.luau           # check it, then run it
.blood/blu run --steps 5000000 --memory 16M script.luau
.blood/blu parse -e 'local ='        # syntax errors only
.blood/blu highlight script.luau     # in color, on a terminal
echo 'print(1)' | .blood/blu run -
```

Each command takes a file, `-e SNIPPET`, or `-` for standard input. A script in a file can `require` modules under the
working folder, or under its own folder if it's elsewhere. The exit status is 0, 1 for an error in the script, or 2 for
wrong usage.

## Working on it

See [development](../docs/development.md) for dependencies, caching and focused tests.

```sh
./check.sh                             # types, tests and lint
./check.sh blu/syntax/lexer_tests.blood    # types, then one file's tests
```

To see what a script prints, what it compiles to, or whether it returns "OK", or what a folder of modules never uses:

```sh
~/.blood/bin/blood build blu.corpus.main -o .blood/list
.blood/list --run hello.luau
.blood/list blu/corpus/scripts/sort.luau
.blood/list --check blu/corpus/scripts/calls.luau
.blood/list --unused blu/corpus/deadcode/ruau/exports/
```

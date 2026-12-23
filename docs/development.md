# Building blu

Install the [Blood release](https://github.com/anomalyco/blood/releases) selected by
[workspace.blood](../workspace.blood) in `~/.blood`. You also need Git and Python 3.10
or newer. Run commands from the repository root on macOS or Linux.

```sh
./check.sh
.blood/blu run -e 'print(6 * 7)'
```

The check generates fixtures from the [Luau corpus](../blu/corpus/), checks types,
runs the tests and linter, builds the CLI and verifies its output. To run a subset
of tests, pass a package or file to the script.

```sh
./check.sh blu/vm/
./check.sh blu/syntax/lexer_tests.blood
```

For a quick build without tests, use `./check.sh --prepare` followed by
`~/.blood/bin/blood build blu.cli.main -o .blood/blu`. Keep the same PATH and
`.blood` directory between runs so Blood can reuse its build and test caches.
After changing a Luau fixture, rerun the preparation step before using Blood directly.

To try the [embedding quickstart](../blu/README.md#quickstart) as an external user,
run `python3 tools/test_quickstart.py --local` after committing. It fetches the current
commit from your checkout into a fresh Blood project and checks that Luau returns
`42`. CI runs the same example against that commit on GitHub.

## Playground

Install Node.js with npm and [a WebAssembly linker](../sandbox/wasm/README.md).
The browser tests use Chrome or the Chromium executable named by `CHROME_BIN`.

```sh
./sandbox/play.sh                       # serve locally
./sandbox/play.sh test --release        # build and test the optimized site
```

The first build installs the dependencies locked in [package-lock.json](../sandbox/package-lock.json).
[GitHub Pages](../.github/workflows/pages.yml) serves only the contents of
`sandbox/web/`. The [playground guide](../sandbox/README.md) covers the editor,
examples, budgets and browser tests.

See the [design notes](design.md) and [Blood style guide](style.md) for work on the implementation.

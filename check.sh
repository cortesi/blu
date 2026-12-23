#!/bin/sh
# With no targets, run the suite, lint both projects and build the CLI.
set -eu
cd "$(dirname "$0")"
blood() { "${BLOOD_BIN:-$HOME/.blood/bin/blood}" "$@"; }

blood pkg fetch
blu/corpus/embed.py
sandbox/canvas/embed.py
sandbox/engine/embed.py
sandbox/examples/embed.py
if [ "${1:-}" = --prepare ]; then exit 0; fi

blood check
blood test "$@"
if [ "$#" -eq 0 ]; then
    blood lint blu/ sandbox/
    blood build blu.cli.main -o .blood/blu
    test "$(.blood/blu run -e 'print(6 * 7)')" = 42
fi

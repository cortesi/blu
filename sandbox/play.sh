#!/bin/sh
# Assemble a static site, with an optional browser qualification or local server.
set -eu
cd "$(dirname "$0")/.."
mode=${1:-serve}
if [ "$#" -gt 0 ]; then shift; fi
case "$mode:$*" in
    serve:|build:|test:|serve:--release|build:--release|test:--release) ;;
    *) echo "usage: sandbox/play.sh [serve|build|test] [--release]" >&2; exit 2 ;;
esac

# The browser bundle includes the example catalog. Build it alongside Wasm.
sandbox/examples/embed.py
(
    if ! test -d sandbox/node_modules || ! cmp -s sandbox/package-lock.json sandbox/node_modules/.blu-lock; then
        npm ci --prefix sandbox --no-audit --no-fund
        cp sandbox/package-lock.json sandbox/node_modules/.blu-lock
    fi
    npm run build --prefix sandbox
) &
editor=$!
trap 'wait "$editor" || true' EXIT
sandbox/build.sh "$@"
wait "$editor"
trap - EXIT
case "$mode" in
    serve) exec python3 sandbox/serve.py "${PORT:-8731}" ;;
    test)
        node sandbox/wasm/smoke.mjs
        node sandbox/engine/test.mjs
        node --test sandbox/test/*.mjs sandbox/ui/editor.test.js
        ;;
esac

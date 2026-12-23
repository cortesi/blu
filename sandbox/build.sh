#!/bin/sh
# Run from any directory. Pass --release to request an optimized Blood build.
set -eu
cd "$(dirname "$0")/.."
blood=${BLOOD_BIN:-"$HOME/.blood/bin/blood"}

# Keep PATH unchanged so the browser build can share Blood's normal cache.
if [ -z "${BLOOD_WASM_LD:-}" ]; then
    linker=$(command -v wasm-ld || true)
    if [ -z "$linker" ] && command -v rustc >/dev/null 2>&1; then
        host=$(rustc -vV | awk '/^host: / { print $2 }')
        linker="$(rustc --print sysroot)/lib/rustlib/$host/bin/gcc-ld/wasm-ld"
    fi
    if [ ! -x "$linker" ]; then
        echo "Set BLOOD_WASM_LD to wasm-ld or install LLVM lld." >&2
        exit 1
    fi
    export BLOOD_WASM_LD="$linker"
fi

# Blood loads the whole workspace, including generated test fixtures.
./check.sh --prepare
mkdir -p sandbox/web
exec "$blood" build sandbox_wasm --target wasm32-unknown-unknown --emit cdylib "$@" -o sandbox/web/blu.wasm

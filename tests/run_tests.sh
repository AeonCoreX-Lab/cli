#!/bin/sh
# Compile and run the cli package tests.
#
# The compiler resolves ~link only for standard-library
# modules; linking a package is XPM's job (it passes the
# package's .xh files to the compiler). This script does the
# same thing directly, so the tests run in a bare checkout:
# stdlib modules first (dependencies before dependents), then
# src/*.xh, then the test program.
#
# Environment:
#   XPHAGE_BIN   compiler binary (default: xphage on PATH)
#   XPHAGE_HOME  extracted XPhage release archive or compiler
#                source tree -- must contain library/
# Usage: tests/run_tests.sh [backend]   (transpiler|llvm|xil)
set -eu
cd "$(dirname "$0")/.."

BIN="${XPHAGE_BIN:-xphage}"
if [ -z "${XPHAGE_HOME:-}" ]; then
    echo "error: set XPHAGE_HOME to an extracted XPhage release or compiler source tree" >&2
    exit 2
fi
LIB="$XPHAGE_HOME/library"
BACKEND="${1:-}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# The compiler's link step looks for xprt/ relative to the
# working directory as well as under XPHAGE_HOME; stage it.
if [ -d "$XPHAGE_HOME/xprt" ]; then
    ln -s "$XPHAGE_HOME/xprt" "$TMP/xprt"
fi

set -- "$LIB/core/core.xh" "$LIB/string/string.xh" \
       "$LIB/io/io.xh" "$LIB/os/os.xh" \
       "$PWD/src/spec.xh" "$PWD/src/parse.xh" "$PWD/src/lib.xh" \
       "$PWD/tests/test_cli.xp"
if [ -n "$BACKEND" ]; then
    (cd "$TMP" && XPHAGE_HOME="$XPHAGE_HOME" "$BIN" build -o test_cli --backend="$BACKEND" "$@")
else
    (cd "$TMP" && XPHAGE_HOME="$XPHAGE_HOME" "$BIN" build -o test_cli "$@")
fi
"$TMP/test_cli"

# cli Examples

Two forms of the same program, showing XPhage's two architectures.

## Single-file (`.xp`) — the beginner on-ramp

[`examples/greet.xp`](../examples/greet.xp) holds everything in one
file: link the package, describe the command line, parse, act. In a
consumer project this file is the whole program.

```console
$ greet Nahid
Hello, Nahid!
$ greet -u -g Hi Nahid
HI, NAHID!
$ greet --greeting=Hey --upper World
HEY, WORLD!
$ greet --version
greet 0.1.0
$ greet --nope
error: unknown argument: --nope
Try 'greet --help' for usage.
```

## Tri-modular (`.xh` + `.xp0`) — logic and execution separated

[`examples/tri-modular/`](../examples/tri-modular/) splits the same
program by layer:

- **`greet.xh` (logic layer)** declares the specification
  (`greet_app()`) and the pure `greet_line(res)` pulse — parse result in,
  greeting line out, no I/O. Every pulse here is unit-testable by
  calling it with values.
- **`greet.xp0` (execution layer)**, the same-basename sibling, only
  runs the program: parse the process arguments, present
  help/version/errors, print, choose the exit code.

No `cli_*` call changes between the two forms; only where the code
lives. That is the point of the architecture: start in one `.xp` file,
and when the program grows, the logic moves to `.xh` modules, execution
to `.xp0`, and a future UI layer joins as `.xui` — without a rewrite.

The package itself is organised the same way: `src/spec.xh`,
`src/parse.xh`, and `src/lib.xh` are all logic-layer modules, split by
concern, and the test suite drives the pure parser directly.

## Compiling the examples inside this repository

In a consumer project XPM passes the package sources automatically.
Inside this repository, compile explicitly (stdlib modules first, then
the package, then the example) — `tests/run_tests.sh` shows the exact
file list:

```sh
export XPHAGE_HOME=/path/to/xphage-release-or-source-tree
BIN=$XPHAGE_HOME/bin/xphage        # or build/llvm/xphage in a source tree
LIB=$XPHAGE_HOME/library
$BIN build -o greet \
  $LIB/core/core.xh $LIB/string/string.xh $LIB/io/io.xh $LIB/os/os.xh \
  src/spec.xh src/parse.xh src/lib.xh \
  examples/tri-modular/greet.xh examples/tri-modular/greet.xp0
./greet --upper World
# HELLO, WORLD!
```

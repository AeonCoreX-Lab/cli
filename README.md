# cli

Command-line argument parsing for the [XPhage](https://github.com/xphage-lang/XPhage)
programming language, by [AeonCoreX-Lab](https://github.com/AeonCoreX-Lab).

Describe your program's command line once — flags, options, positionals —
and `cli` parses arguments against that description, generates the help
text from it, and reports every problem as a value your program presents
how it likes. No closures, no hidden state, no exiting behind your back:
a specification is a value you build, parsing is a pulse from
`(spec, args)` to a result value.

## Install

With [XPM](https://github.com/xphage-lang/XPM), the XPhage package manager:

```toml
# xpm.toml
[dependencies]
cli = "0.1.0"
```

```xphage
~link "cli"
```

Requires XPhage 0.1.0 or later (`xphage_min` in `xpm.toml`).

## Quick start

```xphage
~link "cli"
~link "string"
~link "io"

pulse main() -> int {
    shadow app = cli_new("greet", "0.1.0", "Greet someone from the command line")
    cli_add_flag(app, "upper", "u", "Shout the greeting")
    cli_add_option(app, "greeting", "g", "TEXT", "Greeting word", "Hello")
    cli_add_positional(app, "name", "Who to greet", true)

    atom res = cli_parse_os(app)
    if res.help_requested {
        print(cli_help(app))
        return 0
    }
    if res.version_requested {
        println(cli_version_text(app))
        return 0
    }
    if !res.ok {
        eprint(cli_error_text(app, res))
        return 2
    }

    shadow line = cli_option_or(res, "greeting", "Hello")
        + ", " + cli_positional_or(res, 0, "world") + "!"
    if cli_has_flag(res, "upper") {
        line = str_upper(line)
    }
    println(line)
    return 0
}
```

```console
$ greet -u -g Hi Nahid
HI, NAHID!
$ greet --help
greet 0.1.0
Greet someone from the command line

USAGE:
    greet [OPTIONS] <name>
...
$ greet
error: missing required argument: <name>
Try 'greet --help' for usage.
```

The full program is in [`examples/greet.xp`](examples/greet.xp).

## What it parses

| Form | Meaning |
|---|---|
| `--verbose`, `-v` | boolean flag |
| `-vu` | combined short flags |
| `--output file`, `--output=file` | option with value |
| `-o file`, `-ofile` | short option, separate or attached value |
| `--` | everything after is positional |
| `-` | a positional (the stdin convention) |
| `-h`, `--help` | sets `help_requested` (automatic) |
| `-V`, `--version` | sets `version_requested` (automatic) |

Defaults are applied for absent options, required options and positionals
are checked, unknown arguments are collected in `res.unknown`, and a
repeated option keeps its last value. Help and version requests skip the
required-argument checks, so `greet --help` works even when required
arguments are missing.

## API at a glance

Building the specification (`src/spec.xh`):

- `cli_new(name, version, about) -> CliApp`
- `cli_add_flag(app, long_name, short_name, help)` — `short_name` is `""` or one character
- `cli_add_option(app, long_name, short_name, value_name, help, default_value)`
- `cli_add_required_option(app, long_name, short_name, value_name, help)`
- `cli_add_positional(app, name, help, required)`
- `cli_help(app) -> str`, `cli_version_text(app) -> str`

Parsing and reading the result (`src/parse.xh`, `src/lib.xh`):

- `cli_parse(app, args) -> CliResult` — pure; `args` excludes the program name
- `cli_parse_os(app) -> CliResult` — parses the process arguments
- `cli_has_flag(res, long_name) -> bool`
- `cli_has_option(res, long_name) -> bool`
- `cli_get_option(res, long_name) -> Option<str>`
- `cli_option_or(res, long_name, fallback) -> str`
- `cli_positional_count(res) -> int`
- `cli_positional(res, index) -> Option<str>`
- `cli_positional_or(res, index, fallback) -> str`
- `cli_error_text(app, res) -> str`
- `cli_package_version() -> str`

`CliResult` fields: `ok`, `error`, `help_requested`, `version_requested`,
`flags_set`, `option_names`, `option_values`, `positional_values`,
`unknown`. Full reference: [`docs/api-reference.md`](docs/api-reference.md).

## Architecture: XPhage's modular layers, in one package

XPhage programs come in two shapes, and this package is built to serve
both — it is itself organised the modular way:

- **Logic layer (`.xh`)** — declarations and pure pulses, no entry point.
  The package splits its logic by concern: `src/spec.xh` (what a program
  accepts, plus help rendering), `src/parse.xh` (turning an argument
  vector into a `CliResult` value), and `src/lib.xh` (the package entry
  XPM links last, holding the one pulse that touches the process,
  `cli_parse_os`). Because parsing is pure, the test suite drives it with
  plain vectors and asserts on exact values — no subprocess, no terminal.
- **Execution layer (`.xp0`)** — the thin `main` that runs the program:
  parse, present help/errors, print, choose an exit code.
  [`examples/tri-modular/`](examples/tri-modular/) shows the split:
  `greet.xh` declares the specification and the pure `greet_line(res)`
  pulse; its same-basename sibling `greet.xp0` only executes. When a UI
  layer joins later, it arrives as a `.xui` sibling — the logic does not
  move.
- **Beginner on-ramp (`.xp`)** — one file holding everything, for small
  programs and first steps: [`examples/greet.xp`](examples/greet.xp) is
  the same program in single-file form. Growing from `.xp` to the
  tri-modular split changes where code lives, not a single `cli_*` call.

## Testing

```sh
export XPHAGE_HOME=/path/to/xphage-release-or-source-tree
export XPHAGE_BIN=$XPHAGE_HOME/bin/xphage   # or build/llvm/xphage in a source tree
tests/run_tests.sh            # transpiler backend
tests/run_tests.sh llvm       # or: xil
xpm check                     # the consumer's view of the package
```

The tests are value-checked (35 assertions over parsed flags, options,
positionals, errors, and help text) and pass on all three backends —
transpiler, LLVM, and XIL.

## Honest limitations (0.1.0)

- No subcommands yet; one flat specification per program.
- No abbreviated long options (`--verb` for `--verbose`), no `=` in
  short-option form (`-o=file` reads the value as `=file`).
- Option values are strings; convert with the stdlib
  (`str_parse_int`, `str_parse_float`, `str_parse_bool`).
- A value that starts with `-` must use the `=` form
  (`--offset=-3`) or follow `--`; `--offset -3` works too (the next
  token is taken as the value verbatim), but `--offset` at end of input
  is an error, as it should be.
- Help layout is fixed-width plain text; no colour, no wrapping.

## Versioning and releases

This package versions independently of the other AeonCoreX-Lab packages.
`VERSION`, `xpm.toml`, and `cli_package_version()` always agree; a
`v<version>` tag runs the release workflow (preflight → `xpm check` +
tests on all backends → source archive + `SHA256SUMS` → GitHub Release →
changelog bump commit). Publishing to the
[Spore](https://github.com/xphage-lang/Spore) registry is the separate,
maintainer-approved `xpm publish` + registry PR flow. See
[`CHANGELOG.md`](CHANGELOG.md).

## Documentation

- [Getting Started](docs/getting-started.md)
- [API Reference](docs/api-reference.md)
- [Examples](docs/examples.md)

## License

AGPL-3.0 — see [`LICENSE`](LICENSE).

Version 0.1.1 adds `cli_option_int_or` (see `docs/`), requires XPhage 0.1.1, is signed on Spore (Ed25519), and its CI uses the official `xphage-lang/setup-xphage@v1` action.

# Getting Started with cli

`cli` is command-line argument parsing for XPhage: you describe the
command line your program accepts, and the package parses arguments
against that description, generates help text from it, and reports
problems as values.

## Add the dependency

```toml
# xpm.toml
[dependencies]
cli = "0.1.0"
```

Then link it in your program:

```xphage
~link "cli"
```

XPM passes the package's `.xh` modules to the compiler for you. Requires
XPhage 0.1.0 or later.

## Describe, parse, act

Three steps, always in this order:

1. **Describe** — build a `CliApp` specification.
2. **Parse** — `cli_parse_os(app)` for the process arguments, or the pure
   `cli_parse(app, args)` for an explicit vector.
3. **Act** — check `help_requested` / `version_requested` / `ok`, then
   read flags, options, and positionals from the result.

```xphage
~link "cli"
~link "io"

pulse main() -> int {
    shadow app = cli_new("greet", "0.1.0", "Greet someone")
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
    println(cli_option_or(res, "greeting", "Hello") + ", "
        + cli_positional_or(res, 0, "world") + "!")
    return 0
}
```

`-h`/`--help` and `-V`/`--version` are recognised automatically; do not
declare them yourself.

## Flags, options, positionals

- A **flag** is a boolean switch: `--upper`, `-u`, combined as `-vu`.
  `cli_add_flag(app, long_name, short_name, help)` — pass `""` for no
  short form.
- An **option** takes a value: `--greeting Hi`, `--greeting=Hi`,
  `-g Hi`, `-gHi`. `cli_add_option(..., default_value)` applies the
  default when the option is absent; `cli_add_required_option(...)`
  makes absence an error instead.
- A **positional** is a bare argument matched in declaration order:
  `cli_add_positional(app, name, help, required)`. Declare required
  positionals before optional ones. Surplus positionals are an error.
  `--` ends option parsing; everything after it is positional.

## Reading values

```xphage
cli_has_flag(res, "upper")                 // bool
cli_option_or(res, "greeting", "Hello")    // str, with fallback
cli_get_option(res, "output")              // Option<str>
cli_positional_or(res, 0, "world")         // str, with fallback
cli_positional(res, 0)                     // Option<str>
```

Values are strings. Convert with the standard library when you need
numbers: `str_parse_int`, `str_parse_float`, `str_parse_bool` (from
`~link "string"`) return `Result` values you can probe.

## Errors are values

Parsing never prints and never exits. On a problem — unknown argument,
missing value, missing required option or positional, surplus positional —
`res.ok` is false, `res.error` holds a human-readable message,
`res.unknown` lists the unrecognised arguments, and the rest of the
result still holds whatever parsed successfully. `cli_error_text(app,
res)` renders the conventional two-line error block. Your program
chooses the exit code (2 is the usual convention for usage errors).

Because `cli_parse` is pure, it is trivially testable: build the spec,
parse a literal vector, assert on the result. The package's own test
suite (`tests/test_cli.xp`) does exactly this, 35 value-checked
assertions across all three compiler backends.

## Growing into the modular architecture

The example above is the single-file (`.xp`) form — the beginner
on-ramp. As a program grows, split it the tri-modular way without
changing any `cli_*` call:

- logic (the specification, pure pulses over `CliResult`) moves into
  `.xh` modules;
- the thin `main` that parses, prints, and exits becomes the `.xp0`
  execution layer;
- a future UI layer joins as a `.xui` sibling.

See `examples/tri-modular/` in the repository for the same program in
that shape, and the README's architecture section for how the package
itself is organised the same way.

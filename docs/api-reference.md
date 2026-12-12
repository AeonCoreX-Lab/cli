# cli API Reference

All pulses are prefixed `cli_`. Types are plain `forge` values; there is
no global state. Read-only parameters are passed by value (XPhage value
semantics), builders take `mut_ref CliApp`.

## Types

### `CliApp`

The specification of one program's command line.

| Field | Type | Meaning |
|---|---|---|
| `name` | `str` | program name, used in usage and version text |
| `version` | `str` | program version |
| `about` | `str` | one-line description for help (may be `""`) |
| `flags` | `Vec<CliFlag>` | declared flags, in order |
| `options` | `Vec<CliOption>` | declared options, in order |
| `positionals` | `Vec<CliPositional>` | declared positionals, in order |

### `CliFlag`

| Field | Type | Meaning |
|---|---|---|
| `long_name` | `str` | `--verbose` |
| `short_name` | `str` | `-v`, or `""` for none |
| `help` | `str` | help line |

### `CliOption`

| Field | Type | Meaning |
|---|---|---|
| `long_name` | `str` | `--output` |
| `short_name` | `str` | `-o`, or `""` for none |
| `value_name` | `str` | placeholder in help, e.g. `FILE` |
| `help` | `str` | help line |
| `default_value` | `str` | applied when absent; `""` for none |
| `required` | `bool` | must be supplied on the command line |

### `CliPositional`

| Field | Type | Meaning |
|---|---|---|
| `name` | `str` | shown as `<name>` (required) or `[name]` |
| `help` | `str` | help line |
| `required` | `bool` | must be supplied |

### `CliResult`

The outcome of one parse.

| Field | Type | Meaning |
|---|---|---|
| `ok` | `bool` | false when any problem was found |
| `error` | `str` | first problem, human-readable; `""` when ok |
| `help_requested` | `bool` | `-h`/`--help` was present |
| `version_requested` | `bool` | `-V`/`--version` was present |
| `flags_set` | `Vec<str>` | long names of flags present |
| `option_names` / `option_values` | `Vec<str>` | parallel vectors of option values (supplied or defaulted) |
| `positional_values` | `Vec<str>` | positional values in order |
| `unknown` | `Vec<str>` | unrecognised arguments, as given |

When `ok` is false the remaining fields still hold whatever parsed
successfully.

## Building a specification (`src/spec.xh`)

### `cli_new(name, version, about) -> CliApp`

Start a specification. `-h`/`--help` and `-V`/`--version` are automatic.

### `cli_add_flag(app, long_name, short_name, help)`

Add a boolean flag. `short_name` is `""` or a single character without
the dash.

### `cli_add_option(app, long_name, short_name, value_name, help, default_value)`

Add an option taking a value. The default applies when the option is
absent; `""` means no default.

### `cli_add_required_option(app, long_name, short_name, value_name, help)`

Add an option that must be supplied; absence is a parse error. A default
does not satisfy a required option — use one or the other.

### `cli_add_positional(app, name, help, required)`

Add a positional argument. Declare required positionals before optional
ones.

### `cli_help(app) -> str`

The full help text: `name version`, about, `USAGE:` line, then `ARGS:`,
`OPTIONS:`, and `FLAGS:` sections in declaration order with defaults and
`(required)` marked, automatic `-h`/`--help` and `-V`/`--version` last.
Ends with a newline.

### `cli_version_text(app) -> str`

`"name version"` on one line.

## Parsing (`src/parse.xh`, `src/lib.xh`)

### `cli_parse(app, args) -> CliResult`

Pure parse of an explicit argument vector **without** the program name.
Accepted forms: `--flag`, `-f`, combined `-abc`, `--opt value`,
`--opt=value`, `-o value`, `-ovalue`, `--` terminator, lone `-` as a
positional. A repeated option keeps its last value. Unknown arguments,
missing values, missing required options/positionals, and surplus
positionals set `ok = false` with a message in `error`. Help/version
requests skip the required checks.

### `cli_parse_os(app) -> CliResult`

Parse the process arguments (`os_args()` without the program name). The
only pulse in the package that touches the outside world.

### `cli_error_text(app, res) -> str`

`"error: <message>\nTry '<name> --help' for usage.\n"` — ready to print
to stderr.

## Reading a result (`src/parse.xh`)

### `cli_has_flag(res, long_name) -> bool`

True when the flag was present.

### `cli_has_option(res, long_name) -> bool`

True when the option has a value (supplied or defaulted).

### `cli_get_option(res, long_name) -> Option<str>`

The option's value, or `None`.

### `cli_option_or(res, long_name, fallback) -> str`

The option's value, or `fallback`.

### `cli_positional_count(res) -> int`

How many positional values were supplied.

### `cli_positional(res, index) -> Option<str>`

The positional at 0-based `index`, or `None` when out of range.

### `cli_positional_or(res, index, fallback) -> str`

The positional at `index`, or `fallback`.

## Package

### `cli_package_version() -> str`

The package version (`"0.1.0"`), matching `VERSION` and `xpm.toml`.
Named distinctly from an application's own `--version` text.

## New in 0.1.1

- `cli_option_int_or` — see the source comments in `src/lib.xh` for the exact signature and semantics. Requires XPhage 0.1.1.

# Changelog

All notable changes to `cli` are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning follows [Semantic Versioning](https://semver.org/). This
package versions independently of the other AeonCoreX-Lab packages;
`VERSION`, `xpm.toml`, and the version pulse in `src/lib.xh` always
agree, and the release workflow refuses a tag that does not match all
three.

Entries go under `[Unreleased]` as the work happens. At release time
`scripts/cut-release.sh` moves them under the version heading and
generates the GitHub release body from them; an empty `[Unreleased]`
fails the release preflight rather than publishing nothing.

## [Unreleased]

## [0.1.2] - 2026-12-13

### Fixed

- Examples and docs now use `beam` (the canonical newline output); the stdlib `println` duplicate was removed in XPhage v0.2.0.

### Added

- New helpers in 0.1.1: `cli_option_int_or` and companions (see API docs),
  verified with the current XPhage 0.1.1 compiler.
- CI and release workflows now use the official
  `xphage-lang/setup-xphage@v1` GitHub Action.
- This release is published to Spore with an Ed25519 signature
  (signed publish); consumers verify it before download.


## [0.1.0] - 2026-12-11

### Added

- First release of `cli`, command-line argument parsing for XPhage by
  AeonCoreX-Lab, matching the first stable compiler release (0.1.0).
- Specification builders: `cli_new`, `cli_add_flag`, `cli_add_option`
  (with defaults), `cli_add_required_option`, `cli_add_positional`,
  and generated help via `cli_help` / `cli_version_text`.
- Pure parser `cli_parse` plus `cli_parse_os` for process arguments:
  long/short/combined flags, `--opt value`, `--opt=value`, `-o value`,
  `-ovalue`, `--` terminator, automatic `-h`/`--help` and
  `-V`/`--version`, defaults, required checks, unknown-argument
  collection, and errors reported as values (`CliResult`), never by
  printing or exiting.
- Result accessors: `cli_has_flag`, `cli_has_option`,
  `cli_get_option`, `cli_option_or`, `cli_positional_count`,
  `cli_positional`, `cli_positional_or`, `cli_error_text`,
  `cli_package_version`.
- Logic split across `.xh` modules by concern (`spec.xh`, `parse.xh`,
  `lib.xh`); examples in both XPhage architectures — single-file
  `examples/greet.xp` and the tri-modular
  `examples/tri-modular/greet.xh` + `greet.xp0` split.
- Value-checked test suite (35 assertions) passing on the transpiler,
  LLVM, and XIL backends; `xpm check` clean; consumer smoke test via
  XPM path dependency.
- Documentation per the ecosystem specification §7: rich README plus
  `docs/` pages (Getting Started, API Reference, Examples) declared in
  the `[docs]` section of `xpm.toml` for the Spore package page.
- Independent CI and release workflows: latest official XPhage + XPM
  releases (checksum-verified), `xpm check` + tests, tag/VERSION
  preflight, source archive + `SHA256SUMS`, GitHub Release, changelog
  bump bot commit.

### Known gaps

- No subcommands, no abbreviated long options, option values are
  strings only, help layout is fixed-width plain text. See the
  README's honest-limitations section.

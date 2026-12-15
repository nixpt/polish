# Changelog

All notable changes to polish. Format: [Keep a Changelog](https://keepachangelog.com/).

## [0.2.1] - 2026-12-15

### Fixed
- `capsule.toml` `[capabilities] required` now lists every host power polish uses, ambient
  ones included: `io.print`, `sys.args` and `sys.exit` were missing. No code change.

## [0.2.0] - 2026-12-13

### Added
- `polish fmt --diff` and `polish check --diff`: print a unified diff of what the formatter
  would change instead of writing it (fmt implies `--check`; the file is never touched).
  The diff comes from the `diff` capsule (`diff_unified`), now a declared dependency.
- Two new token lints (warnings): `P-TODO` for TODO/FIXME/XXX/HACK markers in comments, and
  `P-UNUSED-LET` for a `let` binding that is never referenced again in the file.
- Lint findings are now emitted in source order (stable sort by line, column).

### Changed
- `scripts/build.sh` records the diff checkout in `build/diff.dir` next to `build/facet.dir`
  (`DIFF_DIR`, default `../crush-workspace/diff-crush/src`), and `scripts/polish` passes both
  `-L` directories.

## [0.1.1] - 2026-12-04

### Fixed
- `capsule.toml` declared facet as `path = "../facet"`, so polish could not be built from a clone
  or installed from the capsules registry. It now depends on facet from git, tag `v0.3.1` (which
  has the required-positional fix polish relies on). `scripts/polish` and `scripts/build.sh` still
  take `FACET_DIR` for a local facet checkout.
- `scripts/polish` turned every finding (exit 1) into an internal error (exit 70) under crush 0.13,
  which prints compiler notes such as N-VIS01 to stderr. It now ignores `[note]` lines and their
  `hint:` lines when deciding whether the VM failed; a real VM failure still exits 70.
  `tests/cli.sh`: 43 ok (was 33 ok, 10 failed).

## [0.1.0] - 2026-12-03


### Added
- `capsule.toml`: polish as a crush-pkg package (entry `src/main.crush`, dependency facet at `../facet`,
  capabilities `env.get`, `fs.exists`, `fs.read`, `fs.write`). `crush-pkg check` passes and
  `crush-pkg run -- --version` prints `polish 0.1.0`. A registry can now see the facet dependency.

### Changed
- polish's own modules are now imported too, not concatenated: `src/fmt.crush` and
  `src/lint.crush` import `lexer`, `src/main.crush` imports `fmt`, `lexer` and `lint`,
  and `tests/polish_test.crush` imports what it tests (run with `-L src`).
  `scripts/build.sh` is now a `crushc` compile check that records `build/facet.dir`;
  `scripts/polish` runs `src/main.crush` directly. `build/polish.crush` is gone.
- facet is now `import`ed (`import facet { facet_run, facet_fail }`) instead of
  concatenated by `scripts/build.sh`. `scripts/polish` runs with `-L <facet dir>`.
  `FACET_DIR` (directory holding `facet.crush`, default `../facet`) replaces the
  `FACET=` file variable. polish's own `src/*.crush` files are still concatenated.
- Running `fmt`, `lint` or `check` with no files now prints facet's
  `missing required argument 'files'` instead of polish's `no files given`.
  The exit code is unchanged (2). Needs facet with the required-positional fix (facet#3).

### Removed
- polish's own empty-file-list checks in `src/main.crush` (facet enforces it now).

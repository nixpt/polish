#!/usr/bin/env bash
# Check that polish compiles against its dependency checkouts and record where
# they are.  polish's modules import each other (src/main.crush imports fmt,
# lexer, lint, which resolve from src/); facet and diff are imported via -L.
# Nothing is concatenated any more.
#   FACET_DIR=/path/to/facet scripts/build.sh     (default ../facet; the
#                                                  directory that holds facet.crush)
#   DIFF_DIR=/path/to/diff-crush/src scripts/build.sh (default ../crush-workspace/diff-crush/src)
# The resolved directories are recorded in build/facet.dir and build/diff.dir
# for scripts/polish.
set -euo pipefail
cd "$(dirname "$0")/.."
FACET_DIR="${FACET_DIR:-../facet}"
DIFF_DIR="${DIFF_DIR:-../crush-workspace/diff-crush/src}"
[ -f "$FACET_DIR/facet.crush" ] || { echo "build: facet.crush not found in $FACET_DIR (set FACET_DIR=)" >&2; exit 1; }
[ -f "$DIFF_DIR/diff.crush" ] || { echo "build: diff.crush not found in $DIFF_DIR (set DIFF_DIR=)" >&2; exit 1; }
FACET_DIR="$(cd "$FACET_DIR" && pwd)"
DIFF_DIR="$(cd "$DIFF_DIR" && pwd)"
CRUSHC="${CRUSHC:-crushc}"
mkdir -p build
# Compile check only (catches a missing import or a facet without the needed names).
"$CRUSHC" -L "$FACET_DIR" -L "$DIFF_DIR" src/main.crush -o build/polish.cvm1 >/dev/null
printf '%s\n' "$FACET_DIR" > build/facet.dir
printf '%s\n' "$DIFF_DIR" > build/diff.dir
echo "polish compiles (facet from $FACET_DIR, diff from $DIFF_DIR)"

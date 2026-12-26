# toybox's tests

From toybox 0.8.15 (0BSD, `LICENSE`), unchanged: `scripts/runtest.sh`, which runs
a test and compares, and from `tests/` the file of each command that sawbox has,
with the ones of `tests/files/` that they read.
`tools/toybox-tests.sh` runs them all, and `../toybox-differences.txt` lists the
tests that fail, each with its reason.

A new command brings its file along, copied from the sawos repository
(`posix/toybox/upstream/tests/`).

#!/bin/bash
# Runs toybox's own tests against sawbox and prints the score:
#
#     tools/toybox-tests.sh [COMMAND...]
#
# The tests are read from the sawos repository beside this one, or from the
# toybox tree that TOYBOX names. A test that `tests/toybox-differences.txt` lists
# is expected to fail; any other failure, or a listed test that passes, makes
# this script fail.
set -o pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
toybox=${TOYBOX:-$root/../sawos/posix/toybox/upstream}
known=$root/tests/toybox-differences.txt
[ -f "$toybox/scripts/runtest.sh" ] || {
    echo "tools/toybox-tests.sh: no toybox tests in $toybox" >&2
    exit 1
}
toybox=$(cd "$toybox" && pwd)
[ $# -gt 0 ] || set -- basename dirname echo printf seq test

work=$(mktemp -d)
trap 'chmod -R u+rwx "$work"; rm -rf "$work"' EXIT
"$root/tools/links.sh" "$work/bin" || exit 1
# macOS's bash can't read the last function, `txpect`, which holds a
# conversation with a program. A test that calls it needs a newer bash.
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    cp "$toybox/scripts/runtest.sh" "$work/runtest.sh"
else
    sed '/^txpect()/,$d' "$toybox/scripts/runtest.sh" >"$work/runtest.sh"
fi

run() {
    mkdir -p "$work/$1/testdir"
    cd "$work/$1/testdir" || exit 1
    export PATH="$work/bin:$PATH" TESTDIR="$work/$1" LC_COLLATE=C FILES="$toybox/tests/files"
    export VERBOSE="all quiet" SHOWPASS=PASS SHOWFAIL=FAIL SHOWSKIP=SKIP
    # Says that this is not toybox, whose own extensions are then skipped.
    export TEST_HOST=1
    CMDNAME=$1 C="$work/bin/$1"
    . "$work/runtest.sh"
    . "$toybox/tests/$1.test"
}

status=0
for name in "$@"; do
    (run "$name") >"$work/log" 2>"$work/errors" </dev/null
    grep -a '^FAIL: ' "$work/log" | sed 's/^FAIL: //' >"$work/failed"
    grep -v '^#' "$known" 2>/dev/null | cut -f1 | grep "^$name " >"$work/known"
    passed=$(grep -ac '^PASS: ' "$work/log")
    total=$(grep -acE '^(PASS|FAIL): ' "$work/log")
    skipped=$(grep -ac '^SKIP: ' "$work/log")
    echo "$name: $passed of $total passed, $skipped skipped"
    if [ "$total" = 0 ]; then
        echo "  no test ran"
        status=1
    fi
    while IFS= read -r test; do
        grep -qxF -- "$test" "$work/known" || { echo "  failed: $test"; status=1; }
    done <"$work/failed"
    while IFS= read -r test; do
        grep -qxF -- "$test" "$work/failed" || { echo "  listed, and did not fail: $test"; status=1; }
    done <"$work/known"
    [ -z "${SHOW_ERRORS:-}" ] || sed 's/^/  | /' "$work/errors"
done
exit $status

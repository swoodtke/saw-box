#!/bin/bash
# What a patch must pass before it can be merged. The tracker's server runs it,
# named by `.sawtracker/tests.json`, in a fresh checkout of the patch:
#
#     tools/gate.sh
#
# A checkout with no toolchain links to one that every run shares, for each
# release its own, in SAWBOX_TOOLCHAINS or else ~/.cache/sawbox/toolchains. The
# first run after `sawlang.pin` changes builds it there.
#
# Every step has a limit on its time and its memory, because broken code can
# loop. Blade limits each test by itself, and nothing else limits the other steps
# or the whole.
set -euo pipefail
cd "$(dirname "$0")/.."

step() {
    local seconds=$1 gigabytes=$2
    shift 2
    echo "== $*"
    python3 tools/limited.py --seconds "$seconds" --gb "$gigabytes" "$@" || {
        local status=$?
        echo "== FAILED ($status): $*"
        exit 1
    }
}

if [ ! -e .toolchain ]; then
    sha=$(sed -n 's/^sha = "\(.*\)"$/\1/p' sawlang.pin)
    [ -n "$sha" ] || { echo "tools/gate.sh: sawlang.pin has no sha" >&2; exit 1; }
    shared=${SAWBOX_TOOLCHAINS:-$HOME/.cache/sawbox/toolchains}/$sha
    mkdir -p "$shared"
    ln -sfn "$shared" .toolchain
fi
step 1800 16 tools/toolchain.sh
. tools/env.sh
step 300 4 blade build
step 300 4 blade lint
step 900 4 blade test
step 300 4 tools/checks.sh
step 300 4 tools/toybox-tests.sh
echo "== passed"

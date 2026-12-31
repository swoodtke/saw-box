#!/bin/bash
# Makes `.toolchain` the sawlang release that `sawlang.pin` names, with its
# compiler and Blade built.
#
# It is a link into a place that the projects on a machine share, which holds a
# checkout for each release, named by its commit: SAW_TOOLCHAIN_CACHE, or else
# ~/.cache/saw-toolchain. A release that is not there yet is fetched. Others use
# it at the same time, so nothing in it is ever written over.
#
# A `.toolchain` that is a directory is a checkout of this one's own, and is
# brought to the pin.
#
# SAWLANG_REPO names another repository to fetch from, such as a local checkout.
set -euo pipefail
cd "$(dirname "$0")/.."

# A git hook names its own repository in the environment, which each `git` here would take
# for the one it is run in.
unset $(git rev-parse --local-env-vars) GIT_TEMPLATE_DIR
# Nor is what a person has set up for git to change the files that are checked out: their
# line ends, links and attributes, and what a new repository begins with.
export GIT_ATTR_NOSYSTEM=1
git() {
    command git -c core.autocrlf=false -c core.eol=lf -c core.attributesFile=/dev/null \
        -c core.symlinks=true -c init.templateDir= -c core.hooksPath=/dev/null "$@"
}

fail() { echo "tools/toolchain.sh: $*" >&2; exit 1; }
pin() { sed -n "s/^$1 = \"\(.*\)\"\$/\1/p" sawlang.pin; }

repo=${SAWLANG_REPO:-https://github.com/swoodtke/sawlang.git}
version=$(pin version)
sha=$(pin sha)
[ -n "$version" ] && [ -n "$sha" ] || fail "sawlang.pin lacks a version or a sha"

fetch_shared() {
    local place=$1 partial=$1.sawbox-$$
    mkdir -p "$(dirname "$place")"
    trap 'rm -rf "$partial"' EXIT
    git init --quiet "$partial"
    git -C "$partial" fetch --quiet --depth 1 "$repo" "$sha"
    git -C "$partial" checkout --quiet --detach "$sha"
    # This fails where another run was first, and then that one's is as good.
    python3 -c 'import os, sys; os.rename(sys.argv[1], sys.argv[2])' "$partial" "$place" 2>/dev/null ||
        [ -e "$place/bin/sawc" ] || fail "can't make $place"
    rm -rf "$partial"
    trap - EXIT
}

if [ -L .toolchain ] || [ ! -e .toolchain ]; then
    place=${SAW_TOOLCHAIN_CACHE:-$HOME/.cache/saw-toolchain}/$sha
    case $place in /*) ;; *) place=$PWD/$place ;; esac
    [ -e "$place" ] || fetch_shared "$place"
    ln -sfn "$place" .toolchain
fi
# With a broken `.git` there, git would take the repository above for this one,
# and check sawlang out over it.
[ "$(git -C .toolchain rev-parse --show-toplevel 2>/dev/null)" = "$(cd .toolchain && pwd -P)" ] ||
    fail "$(cd .toolchain && pwd -P) is no whole checkout of sawlang; remove it and run this again"
if [ -L .toolchain ]; then
    [ "$(git -C .toolchain rev-parse HEAD)" = "$sha" ] &&
        [ -z "$(git -C .toolchain status --porcelain --untracked-files=no)" ] ||
        fail "$(cd .toolchain && pwd -P) is not what its name says; remove it and run this again"
else
    git -C .toolchain cat-file -e "$sha^{commit}" 2>/dev/null ||
        git -C .toolchain fetch --quiet --tags "$repo"
    if [ "$(git -C .toolchain rev-parse HEAD)" != "$sha" ] ||
        [ ! -e .toolchain/Makefile ]; then
        rm -f .toolchain/.build/blade
        git -C .toolchain checkout --quiet --detach "$sha"
    fi
fi

. tools/env.sh
if [ ! -x "$SAWLANG_ROOT/.build/blade" ]; then
    # Put there whole, for somebody may start it at any moment.
    new=.build/blade-$$
    make -C "$SAWLANG_ROOT" blade BLADE_BIN="$new"
    mv -f "$SAWLANG_ROOT/$new" "$SAWLANG_ROOT/.build/blade"
    rm -rf "$SAWLANG_ROOT/$new".*
fi
found=$("$SAWC" --version)
[ "$found" = "sawc $version" ] ||
    fail "the compiler says \`$found\`, and sawlang.pin says $version"
echo "$found is ready; run \`. tools/env.sh\` to use it"

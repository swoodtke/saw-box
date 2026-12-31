#!/bin/bash
# Checks out the sawlang release that `sawlang.pin` names into `.toolchain/` and
# builds its compiler and Blade there. With the checkout already at the pin,
# only what is out of date is built.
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

[ -e .toolchain/.git ] || git clone --quiet --no-checkout "$repo" .toolchain
# With a broken `.git` there, git would take the repository above for this one,
# and check sawlang out over it.
[ "$(git -C .toolchain rev-parse --show-toplevel 2>/dev/null)" = "$(cd .toolchain && pwd -P)" ] ||
    fail "$(cd .toolchain && pwd -P) is no whole checkout of sawlang; remove it and run this again"
git -C .toolchain cat-file -e "$sha^{commit}" 2>/dev/null ||
    git -C .toolchain fetch --quiet --tags "$repo"
if [ "$(git -C .toolchain rev-parse HEAD)" != "$sha" ] ||
    [ ! -e .toolchain/Makefile ]; then
    git -C .toolchain checkout --quiet --detach "$sha"
fi

. tools/env.sh
make -C "$SAWLANG_ROOT" blade
found=$("$SAWC" --version)
[ "$found" = "sawc $version" ] ||
    fail "the compiler says \`$found\`, and sawlang.pin says $version"
echo "$found is ready; run \`. tools/env.sh\` to use it"

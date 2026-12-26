# Points a shell at the pinned toolchain. Source it from the repository's root:
#
#     . tools/env.sh
#
# The caches are kept in the tree, so a sandboxed session writes nothing to the
# home directory.
if [ -f "$PWD/sawlang.pin" ] && [ -d "$PWD/.toolchain" ]; then
    # Its own path and not a link's: sawlang's build writes the path down, and a
    # toolchain that checkouts share outlives the one it was built through.
    export SAWLANG_ROOT="$(cd "$PWD/.toolchain" && pwd -P)"
    export SAWC="$SAWLANG_ROOT/bin/sawc"
    export SAWC_CACHE_DIR="$PWD/.build/sawc-cache"
    export BLADE_CACHE_DIR="$PWD/.build/blade-cache"
    case ":$PATH:" in
        *":$SAWLANG_ROOT/bin:"*) ;;
        *) export PATH="$SAWLANG_ROOT/bin:$PATH" ;;
    esac
else
    echo "tools/env.sh: source this from the root of the sawbox repository," \
        "once tools/toolchain.sh has made .toolchain" >&2
    false
fi

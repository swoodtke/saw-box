# Points a shell at the pinned toolchain. Source it from the repository's root:
#
#     . tools/env.sh
#
# The caches are kept in the tree, so a sandboxed session writes nothing to the
# home directory.
if [ -f "$PWD/sawlang.pin" ]; then
    export SAWLANG_ROOT="$PWD/.toolchain"
    export SAWC="$SAWLANG_ROOT/bin/sawc"
    export SAWC_CACHE_DIR="$PWD/.build/sawc-cache"
    export BLADE_CACHE_DIR="$PWD/.build/blade-cache"
    case ":$PATH:" in
        *":$SAWLANG_ROOT/bin:"*) ;;
        *) export PATH="$SAWLANG_ROOT/bin:$PATH" ;;
    esac
else
    echo "tools/env.sh: source this from the root of the sawbox repository" >&2
    false
fi

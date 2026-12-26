#!/bin/bash
# Puts the built program into DIR, with a hard link for each command's name:
#
#     tools/links.sh DIR
set -euo pipefail
[ $# = 1 ] || { echo "usage: tools/links.sh DIR" >&2; exit 1; }
program=$(cd "$(dirname "$0")/.." && pwd)/.build/host/sawbox
[ -x "$program" ] || { echo "tools/links.sh: run \`blade build\` first" >&2; exit 1; }
mkdir -p "$1"
cp -f "$program" "$1/sawbox"
"$program" | while IFS= read -r name; do ln -f "$1/sawbox" "$1/$name"; done

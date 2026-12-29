#!/bin/bash
# Runs the cases of `checks/` on this machine, and sees that images/sawbox.toml, which
# puts sawbox into images for sawos, has a link for every command:
#
#     tools/checks.sh
set -euo pipefail
cd "$(dirname "$0")/.."
image=images/sawbox.toml
missing=$(.build/host/sawbox | while IFS= read -r name; do
    grep -qF "{ path = \"/bin/$name\", link = \"/bin/sawbox\" }," "$image" || echo "$name"
done)
[ -z "$missing" ] || { echo "$image has no link for:" $missing >&2; exit 1; }
(cd checks && blade build)
rm -rf .build/checks
tools/links.sh .build/checks/bin
PATH="$PWD/.build/checks/bin" checks/.build/host/checks checks/words.txt "$(pwd -P)/.build/checks/files"

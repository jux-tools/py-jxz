#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: Apache-2.0
#
# Check every dependency in uv.lock, with all extras, for known vulnerabilities.
#
# It audits the lock file rather than the environment, which may lag behind it.
#
# The lock can pin a package at different versions for different Pythons, and
# pip-audit skips any requirement whose marker does not match the Python it
# runs on. So the markers are dropped, and each version is audited: a package
# locked at two versions has its second one in a second file.
set -euo pipefail

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

uv export --quiet --locked --all-extras --no-emit-project --no-hashes \
    --output-file "$work/all.txt"

awk -v dir="$work" '
    /^[A-Za-z0-9]/ {
        sub(/ *;.*$/, "")
        name = tolower($0); sub(/[=<>!~ ].*$/, "", name)
        n = ++seen[name]
        print > (dir "/layer-" n ".txt")
    }
' "$work/all.txt"

[ -s "$work/layer-1.txt" ] || { echo "audit-dependencies: no requirements exported" >&2; exit 1; }

status=0
for requirements in "$work"/layer-*.txt; do
    # --no-deps: the export already lists every package, pinned
    uv run pip-audit --strict --disable-pip --no-deps --desc on --progress-spinner off \
        -r "$requirements" 2> >(/usr/bin/grep -v -e '--no-deps is supported' -e 'pip-compile' >&2) \
        || status=$?
done
exit "$status"

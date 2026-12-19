#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: Apache-2.0
#
# Print the CHANGELOG.md section for a version, without its heading; fail if it is
# missing or empty. The release workflow makes the GitHub release notes from it.
#
# Usage: scripts/changelog-section.sh X.Y.Z
set -euo pipefail

version="${1:?usage: changelog-section.sh X.Y.Z}"

# The section ends at the next version heading, or at the link definitions.
section="$(awk -v heading="## [$version]" '
  index($0, heading) == 1 { found = 1; next }
  /^## / || /^\[[^]]+\]: / { found = 0 }
  found
' "$(dirname "$0")/../CHANGELOG.md")"

if [[ -z "${section//[[:space:]]/}" ]]; then
  echo "error: CHANGELOG.md has no entry for $version" >&2
  exit 1
fi
printf '%s\n' "$section"

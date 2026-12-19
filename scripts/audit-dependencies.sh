#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: Apache-2.0
#
# Check every dependency in uv.lock, with all extras, for known vulnerabilities.
#
# It audits the lock file rather than the environment, which may lag behind it.
set -euo pipefail

requirements="$(mktemp)"
trap 'rm -f "$requirements"' EXIT

uv export --quiet --locked --all-extras --no-emit-project --output-file "$requirements"
uv run pip-audit --strict --disable-pip --desc on --progress-spinner off -r "$requirements"

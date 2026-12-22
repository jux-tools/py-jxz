#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: Apache-2.0
#
# Validate the C4 model with Structurizr: it must parse, and every view must
# name elements that exist.
#
# The image is pinned to a dated tag, which Structurizr never moves. It runs
# with Apple's `container` where available, otherwise podman, otherwise docker.
set -euo pipefail

image="docker.io/structurizr/structurizr:2026.09.19"
model="docs/architecture/workspace.dsl"

root="$(git rev-parse --show-toplevel)"

if command -v container >/dev/null 2>&1 && container system status >/dev/null 2>&1; then
    runtime=container
elif command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
    runtime=podman
elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    runtime=docker
else
    echo "check-c4: no running container runtime (container, podman or docker)" >&2
    exit 1
fi

# The whole project is mounted, so !docs, !adrs and !include can reach their files
exec "$runtime" run --rm -v "$root:/work" "$image" validate -w "/work/$model"

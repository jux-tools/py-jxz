#!/bin/bash
# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: Apache-2.0

# Pre-push guard: GitHub and GitLab receive only the main branch, and tags.
#
# Git runs this from its own configuration, not through prek. prek and pre-commit
# show a hook only the first ref of a push, so `git push github main develop`
# would get past a hook listed in .pre-commit-config.yaml. Set it up once per
# clone (needs git 2.54 or later):
#
#   git config hook.push-refs.event pre-push
#   git config hook.push-refs.command scripts/check-push-refs.sh
#
# Git passes the remote's name and URL as arguments, and on stdin one line per
# ref: <local ref> <local oid> <remote ref> <remote oid>.

remote="$1"
url="$2"

case "$url" in
    *github.com* | *gitlab.com*) ;;
    *) exit 0 ;;
esac

status=0
while read -r local_ref _ remote_ref _; do
    # Deleting a branch publishes nothing.
    [ "$local_ref" = "(delete)" ] && continue

    for ref in "$local_ref" "$remote_ref"; do
        case "$ref" in
            refs/heads/main) ;;
            refs/heads/*)
                echo "ERROR: cannot push '${ref#refs/heads/}' to $remote: only 'main' and tags go to GitHub/GitLab." >&2
                status=1
                break
                ;;
        esac
    done
done
exit "$status"

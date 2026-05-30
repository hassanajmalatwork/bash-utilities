#!/bin/bash
#
# git_quick_commit.sh
# -------------------
# Stages every tracked change, commits with a timestamped message, and
# pushes to the current branch's upstream. Designed for personal repos
# where you genuinely want a quick checkpoint - not for shared branches
# where the commit message matters.
#
# Usage:
#   ./git_quick_commit.sh [message]
#
# Arguments:
#   [message]    Optional extra text appended to the auto-generated
#                timestamp message. If omitted, just the timestamp is
#                used.
#
# Examples:
#   ./git_quick_commit.sh
#   ./git_quick_commit.sh "wip: refactoring auth"
#
# Flags:
#   --no-push    Commit but don't push.
#
# Notes:
#   * Refuses to run if the working tree is clean (nothing to commit).
#   * Refuses to run on 'main' or 'master' - you almost certainly don't
#     want a "wip" commit landing on a protected branch.
#   * If the branch has no upstream yet, the push step sets one with
#     -u origin <branch>.

set -e

push=1
extra_msg=""

for arg in "$@"; do
    case "$arg" in
        --no-push) push=0 ;;
        -h|--help)
            sed -n '2,/^set -e/p' "$0" | sed 's/^# \{0,1\}//' | head -n -1
            exit 0
            ;;
        *) extra_msg="$arg" ;;
    esac
done

# Must be inside a git work tree.
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "error: not inside a git repository" >&2
    exit 1
fi

branch="$(git rev-parse --abbrev-ref HEAD)"

if [ "$branch" = "main" ] || [ "$branch" = "master" ]; then
    echo "error: refusing to quick-commit on '$branch'. Switch to a feature branch." >&2
    exit 1
fi

# If nothing has changed, bail rather than make an empty commit.
if git diff --quiet && git diff --cached --quiet; then
    echo "Working tree is clean. Nothing to commit."
    exit 0
fi

stamp="$(date +'%Y-%m-%d %H:%M:%S')"
if [ -n "$extra_msg" ]; then
    msg="checkpoint $stamp - $extra_msg"
else
    msg="checkpoint $stamp"
fi

echo "Staging all changes..."
git add -A

echo "Committing on '$branch': $msg"
git commit -m "$msg"

if [ "$push" -eq 0 ]; then
    echo "Skipping push (--no-push). Done."
    exit 0
fi

# Push. If no upstream is configured yet, set it.
if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
    git push
else
    echo "No upstream set - pushing with -u origin $branch."
    git push -u origin "$branch"
fi

echo "Done."

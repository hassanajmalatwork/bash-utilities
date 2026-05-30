#!/bin/bash
#
# cleanup_temp.sh
# ---------------
# Walks a directory and removes regular files older than N days.
# Prompts before deleting so you don't accidentally wipe the wrong tree.
#
# Usage:
#   ./cleanup_temp.sh <directory> [days]
#
# Arguments:
#   <directory>  Path to the directory to clean. Required.
#   [days]       Age threshold in days. Files older than this go. Default: 30.
#
# Flags:
#   -y / --yes   Skip the confirmation prompt. Use in scripts/cron.
#
# Examples:
#   ./cleanup_temp.sh /tmp
#   ./cleanup_temp.sh ~/.cache 14
#   ./cleanup_temp.sh -y /var/log/myapp 90
#
# Notes:
#   Only deletes regular files. Directories, symlinks, and special files
#   are left alone. If you want directory cleanup too, edit the find call.

set -e

assume_yes=0
positional=()

for arg in "$@"; do
    case "$arg" in
        -y|--yes) assume_yes=1 ;;
        -h|--help)
            sed -n '2,/^set -e/p' "$0" | sed 's/^# \{0,1\}//' | head -n -1
            exit 0
            ;;
        *) positional+=("$arg") ;;
    esac
done

if [ "${#positional[@]}" -lt 1 ]; then
    echo "usage: $0 [-y] <directory> [days]" >&2
    exit 2
fi

target_dir="${positional[0]}"
days="${positional[1]:-30}"

if [ ! -d "$target_dir" ]; then
    echo "error: '$target_dir' is not a directory" >&2
    exit 1
fi

# Sanity check on the days argument - must be a positive integer.
if ! [[ "$days" =~ ^[0-9]+$ ]] || [ "$days" -lt 1 ]; then
    echo "error: days must be a positive integer (got '$days')" >&2
    exit 1
fi

echo "Scanning $target_dir for files older than $days days..."

# -mtime +N means "modified more than N*24 hours ago". Print a NUL-separated
# list so filenames with spaces / newlines still work.
mapfile -d '' -t stale < <(find "$target_dir" -type f -mtime +"$days" -print0)

count="${#stale[@]}"

if [ "$count" -eq 0 ]; then
    echo "Nothing to clean - no files older than $days days."
    exit 0
fi

echo
echo "Found $count file(s) older than $days days. First few:"
printf '  %s\n' "${stale[@]:0:5}"
if [ "$count" -gt 5 ]; then
    echo "  ... and $((count - 5)) more."
fi
echo

if [ "$assume_yes" -ne 1 ]; then
    read -r -p "Delete these $count file(s)? [y/N] " answer
    case "$answer" in
        y|Y|yes|YES) ;;
        *) echo "Aborted. Nothing was deleted."; exit 0 ;;
    esac
fi

removed=0
for f in "${stale[@]}"; do
    if rm -f -- "$f"; then
        removed=$((removed + 1))
    else
        echo "warning: could not remove $f" >&2
    fi
done

echo "Removed $removed of $count file(s) from $target_dir."

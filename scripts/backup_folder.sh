#!/bin/bash
#
# backup_folder.sh
# ----------------
# Creates a timestamped tar.gz archive of a folder. Drops the archive
# either next to the source or in a dedicated backup directory.
#
# Usage:
#   ./backup_folder.sh <source-dir> [dest-dir]
#
# Arguments:
#   <source-dir>  The folder you want to back up. Required.
#   [dest-dir]    Where the .tar.gz should land. Defaults to the parent
#                 of <source-dir>.
#
# Examples:
#   ./backup_folder.sh ~/projects/notes
#   ./backup_folder.sh /var/www/site /mnt/backups
#
# Output:
#   <dest-dir>/<basename>_YYYY-MM-DD_HHMMSS.tar.gz
#
# Notes:
#   Uses gzip. For very large folders consider piping into zstd instead -
#   it's faster and usually smaller.

set -e

if [ "$#" -lt 1 ]; then
    echo "usage: $0 <source-dir> [dest-dir]" >&2
    exit 2
fi

source_dir="$1"
dest_dir="${2:-}"

if [ ! -d "$source_dir" ]; then
    echo "error: source '$source_dir' is not a directory" >&2
    exit 1
fi

# Strip trailing slash so basename works the way we expect.
source_dir="${source_dir%/}"
base="$(basename "$source_dir")"
parent="$(dirname "$source_dir")"

if [ -z "$dest_dir" ]; then
    dest_dir="$parent"
fi

if [ ! -d "$dest_dir" ]; then
    echo "destination '$dest_dir' doesn't exist - creating it."
    mkdir -p "$dest_dir"
fi

stamp="$(date +'%Y-%m-%d_%H%M%S')"
archive="$dest_dir/${base}_${stamp}.tar.gz"

echo "Archiving '$source_dir' -> '$archive'"

# Run tar from the parent so paths inside the archive don't carry the
# full absolute prefix.
tar -czf "$archive" -C "$parent" "$base"

size="$(du -h "$archive" | cut -f1)"
echo "Done. Archive size: $size"
echo "Saved to: $archive"

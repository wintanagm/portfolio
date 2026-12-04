#!/usr/bin/env bash
# Verified Linux Backup | Wintana Medhanie
# Usage: bash linux-backup.sh SOURCE_DIRECTORY BACKUP_DIRECTORY
set -euo pipefail
umask 077

if (( $# != 2 )) || [[ ! -d ${1:-} || ! -d ${2:-} ]]; then
  printf 'Usage: %s SOURCE_DIRECTORY BACKUP_DIRECTORY (both must exist)\n' "$0" >&2
  exit 2
fi
source_dir=$(realpath -- "$1")
backup_dir=$(realpath -- "$2")
if [[ $source_dir == / || $backup_dir == "$source_dir" || $backup_dir == "$source_dir/"* ]]; then
  printf 'Choose a source below / and a backup directory outside that source.\n' >&2
  exit 2
fi

temporary_dir=$(mktemp -d -- "${backup_dir%/}/.backup.XXXXXXXX")
trap 'rm -f -- "$temporary_dir/archive.tar.gz"; rmdir -- "$temporary_dir"' EXIT
archive=$temporary_dir/archive.tar.gz
tar -czf "$archive" -C "$source_dir" .
tar -tzf "$archive" > /dev/null

stamp=$(date -u +%Y%m%dT%H%M%SZ)
output="${backup_dir%/}/backup-$stamp-${temporary_dir##*.}.tar.gz"
ln -T -- "$archive" "$output"
printf 'Created and verified %s\n' "$output"

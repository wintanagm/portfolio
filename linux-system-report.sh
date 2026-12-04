#!/usr/bin/env bash
# Linux System Report | Wintana Medhanie
# Usage: bash linux-system-report.sh [filesystem-path] [warning-percent]
set -euo pipefail

path=${1:-/}
threshold=${2:-85}
if (( $# > 2 )) || [[ ! $threshold =~ ^([1-9][0-9]?|100)$ ]]; then
  printf 'Usage: %s [filesystem-path] [warning-percent 1-100]\n' "$0" >&2
  exit 2
fi
if [[ ! -e $path ]]; then
  printf 'Path does not exist: %s\n' "$path" >&2
  exit 2
fi

disk_report=$(LC_ALL=C df -P -- "$path")
usage=$(awk 'NR == 2 { sub(/%$/, "", $5); print $5 }' <<< "$disk_report")
if [[ ! $usage =~ ^[0-9]+$ ]]; then
  printf 'Could not read filesystem usage for %s\n' "$path" >&2
  exit 2
fi

printf 'Linux system report for %s\nGenerated %s\n\n' "$(hostname)" "$(date -Is)"
printf 'Uptime and load\n'
uptime
printf '\nMemory\n'
free -m
printf '\nFilesystem\n%s\n' "$disk_report"
if (( usage >= threshold )); then
  printf '\nWARNING: Disk usage (%s%%) reached the %s%% threshold.\n' "$usage" "$threshold" >&2
  exit 1
fi
printf '\nOK: Disk usage (%s%%) is below the %s%% threshold.\n' "$usage" "$threshold"

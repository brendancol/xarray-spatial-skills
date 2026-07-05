#!/usr/bin/env bash
#
# sync.sh — distribute the xarray-spatial AI-assistant tooling into a target repo.
#
# This repo is the source of truth for Agent Skills (.agent/). This script
# copies the .agent/ directory into a target repository (e.g.
# xarray-spatial-contrib or xarray-spatial), leaving the target's runtime
# state (.agent/state/) untouched — those live alongside the skills but are
# never synced.
#
# Usage:
#   ./sync.sh /path/to/target-repo [--dry-run]
#
# The .agent/ directory is mirrored with deletion scoped to that directory,
# so a skill removed here is removed in the target, but runtime files under
# .agent/state/ are excluded and preserved.

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  awk 'NR==1 && /^#!/ {next} /^#/ {sub(/^# ?/,""); print; next} {exit}' "${BASH_SOURCE[0]}"
}

TARGET=""
DRY=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY="--dry-run" ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "error: unknown option '$arg'" >&2; usage; exit 1 ;;
    *) TARGET="$arg" ;;
  esac
done

if [ -z "$TARGET" ]; then
  echo "error: no target repo given" >&2
  usage
  exit 1
fi
if [ ! -d "$TARGET" ]; then
  echo "error: target '$TARGET' is not a directory" >&2
  exit 1
fi
if ! command -v rsync >/dev/null 2>&1; then
  echo "error: rsync is required but not found on PATH" >&2
  exit 1
fi

echo "Source: $SRC"
echo "Target: $TARGET"
[ -n "$DRY" ] && echo "(dry run — no changes will be written)"
echo

# Sync the .agent/ directory, excluding state/ (runtime, never synced).
if [ -z "$DRY" ]; then
  mkdir -p "$TARGET/.agent"
fi

rsync -a --delete $DRY \
  --exclude='state/' \
  "$SRC/.agent/" "$TARGET/.agent/"
echo "  synced .agent/ (excluding state/)"

echo
echo "Done. Review changes in the target repo (git status / git diff) before committing."
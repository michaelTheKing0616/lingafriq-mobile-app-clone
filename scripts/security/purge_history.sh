#!/usr/bin/env bash
# Lists or removes leaked credential files from the whole history of a mirror clone.
# Human-run (EXT-21). This script never pushes.
#
#   purge_history.sh --repo MIRROR.git [--dry-run]
#   purge_history.sh --repo MIRROR.git --apply --confirm-backup
#
# Exit codes: 0 ok, 1 failure, 2 refused or bad usage.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
paths_file="$here/purge_paths.txt"
repo=""
mode="dry-run"
confirmed=0

refuse() { echo "purge_history: $1" >&2; exit 2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --repo) [ $# -ge 2 ] || refuse "--repo needs a path"; repo="$2"; shift 2 ;;
    --dry-run) mode="dry-run"; shift ;;
    --apply) mode="apply"; shift ;;
    --confirm-backup) confirmed=1; shift ;;
    *) refuse "unknown argument: $1" ;;
  esac
done

[ -n "$repo" ] || refuse "--repo is required"
git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || refuse "not a git repository: $repo"

if [ "$mode" = "apply" ]; then
  [ "$confirmed" = 1 ] || refuse "--apply rewrites history; keep a backup and pass --confirm-backup"
  [ "$(git -C "$repo" rev-parse --is-bare-repository)" = "true" ] || refuse "--apply runs only on a bare mirror clone"
  git filter-repo --version >/dev/null 2>&1 || { echo "purge_history: install git-filter-repo" >&2; exit 1; }
fi

# Prints "<blob> <path>" for each blob in history that a glob matches.
list_matches() {
  git -C "$repo" log --all --format= --raw --no-abbrev --no-renames -m |
    awk -F'\t' '
      NR == FNR {
        if ($0 ~ /^glob:/) {
          g = substr($0, 6); any = ""
          if (substr(g, 1, 3) == "**/") { any = "(.*/)?"; g = substr(g, 4) }
          gsub(/[.]/, "[.]", g); gsub(/[*]/, "[^/]*", g)
          pats[++n] = "^" any g "$"
        }
        next
      }
      /^:/ {
        split($1, m, " ")
        blob = (m[4] ~ /^0+$/) ? m[3] : m[4]
        for (i = 1; i <= n; i++) if ($2 ~ pats[i]) { print blob " " $2; break }
      }' "$paths_file" - | sort -u
}

matches="$(list_matches)"
if [ -z "$matches" ]; then
  echo "purge_history: no matching blobs"
else
  echo "$matches"
fi
echo "purge_history: key literals matching purge_replace.txt are redacted on --apply"

if [ "$mode" = "dry-run" ]; then
  echo "purge_history: dry run, nothing changed"
  exit 0
fi

(cd "$repo" && git filter-repo --force --invert-paths --paths-from-file "$paths_file" \
  --replace-text "$here/purge_replace.txt")
[ -z "$(list_matches)" ] || { echo "purge_history: matching blobs remain" >&2; exit 1; }
echo "purge_history: done. Scan with gitleaks before force-pushing by hand."

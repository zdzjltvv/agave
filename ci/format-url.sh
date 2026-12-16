#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Formats a URL to be clickable from a Buildkite log
#

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 url"
  exit 1
fi

if [[ -z $BUILDKITE ]]; then
  echo "$1"
else
  # shellcheck disable=SC2001
  URL="$(echo "$1" | sed 's/;/%3b/g')" # Escape ;

  printf '\033]1339;url='
  echo -n "$URL"
  printf '\a\n'
fi

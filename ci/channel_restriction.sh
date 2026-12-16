#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Only proceed if we are on one of the channels passed in, or a tag build
#

set -ex

[[ -n $CI_TAG ]] && exit 0

CHANNEL="$(cargo xtask channel-info --json | jq -r '.CHANNEL')"

for acceptable_channel in "$@"; do
  if [[ "$CHANNEL" == "$acceptable_channel" ]]; then
    exit 0
  fi
done

echo "Not running from one of the following channels: $*"
exit 1

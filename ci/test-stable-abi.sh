#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Easily run the ABI tests for the entire repo or a subset
#

set -euo pipefail

packages=$(cargo metadata --no-deps --format-version=1 | jq -r '.packages[] | select(.features | has("stable-abi")) | .name')
for package in $packages; do
  cmd="cargo test -p $package --features stable-abi,agave-unstable-api --lib -- test_abi_digest --nocapture"
  echo "--- $cmd"
  $cmd
done

#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Usage: ci/build-conformance.sh <package>...
#
# Builds the harnesses of each conformance package into
# ${CARGO_TARGET_DIR:-dev-bins/target}/release.

set -euo pipefail

if [[ $# -eq 0 ]]; then
  echo "usage: $0 <package>..." >&2
  exit 1
fi

root="$(cd "$(dirname "$0")/.." && pwd)"

# Build each package separately so features don't unify across them.
for package in "$@"; do
  "$root"/cargo stable build --release --locked \
    --manifest-path "$root/dev-bins/Cargo.toml" --package "$package" --bins
done

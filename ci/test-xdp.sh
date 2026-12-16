#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
set -e

cd "$(dirname "$0")/.."

# docker mounts /proc/sys read-only by default, but we need to override some keys
mount -o remount,rw /proc/sys

# The CI container runs as root for network namespace privileges. Keep
# root-owned Cargo artifacts out of the mounted checkout.
export CARGO_TARGET_DIR=/tmp/agave-xdp-target
cargo xtask xdp-test --release-with-debug

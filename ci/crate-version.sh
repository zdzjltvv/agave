#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Outputs the current crate version from a given Cargo.toml
#
set -e

Cargo_toml=$1
[[ -n $Cargo_toml ]] || {
  echo "Usage: $0 path/to/Cargo.toml"
  exit 0
}

[[ -r $Cargo_toml ]] || {
  echo "Error: unable to read $Cargo_toml"
  exit 1
}

while read -r name equals value _; do
  if [[ $name = version && $equals = = ]]; then
    echo "${value//\"/}"
    exit 0
  fi
done < <(cat "$Cargo_toml")

echo Unable to locate version in Cargo.toml 1>&2
exit 1

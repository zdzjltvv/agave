#!/bin/bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---

# Get the directory of the current script
script_dir_by_bash_source=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

script_dir_by_0=$(cd "$(dirname "$0")" && pwd)

echo "script_dir_by_bash_source = $script_dir_by_bash_source"
echo "script_dir_by_0 = $script_dir_by_0"

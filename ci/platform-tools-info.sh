#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Finds the version of platform-tools used by this source tree.
#
# stdout of this script may be eval-ed.
#

here="$(dirname "$0")"

PLATFORM_TOOLS_VERSION=unknown

cargo_build_sbf_main="${here}/../cargo-build-sbf"
version=$(${cargo_build_sbf_main} --version | sed -nE 's/^(Default )?platform-tools:?[[:space:]]*//p')
if [[ ${version} != '' ]]; then
    PLATFORM_TOOLS_VERSION="${version}"
else
    echo '--- unable to parse PLATFORM_TOOLS_VERSION'
fi

echo PLATFORM_TOOLS_VERSION="${PLATFORM_TOOLS_VERSION}"

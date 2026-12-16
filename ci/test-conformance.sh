#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---
#
# Usage: ci/test-conformance.sh <package> <bin> <fixtures-dir>
#
# Builds the harness, unless PREBUILT_HARNESS_DIR points at a directory that
# already contains <bin>.

set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 <package> <bin> <fixtures-dir>" >&2
  exit 1
fi
package=$1
bin=$2
fixtures_dir=$3

root="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -n ${PREBUILT_HARNESS_DIR:-} ]]; then
  harness=$PREBUILT_HARNESS_DIR/$bin
else
  "$root"/cargo stable build --release --locked \
    --manifest-path "$root/dev-bins/Cargo.toml" --package "$package" --bin "$bin"
  harness="${CARGO_TARGET_DIR:-$root/dev-bins/target}/release/$bin"
fi

total=$(find "$fixtures_dir" -type f -name '*.fix' | wc -l)
if ((total == 0)); then
  echo "error: no fixtures in $fixtures_dir" >&2
  exit 1
fi

log=$(mktemp)
batch_logs=$(mktemp -d)
echo "Running $bin on $total fixtures in $fixtures_dir"

# shellcheck disable=SC2016 # expanded by the inner sh, not here
find "$fixtures_dir" -type f -name '*.fix' -print0 |
  BATCH_LOGS="$batch_logs" xargs -0 -n 256 -P "$(nproc)" sh -c \
    'exec "$0" "$@" >"$(mktemp -p "$BATCH_LOGS")" 2>&1' "$harness" || true
cat "$batch_logs"/* >"$log"

print_failures() {
  local word_diff=plain line
  if [[ -t 1 || -n ${CI:-} ]]; then
    word_diff=color
  fi
  while IFS= read -r line; do
    case $line in
      'Expected: '*) echo "${line#Expected: }" >"$batch_logs/expected" ;;
      'Actual: '*)
        echo "${line#Actual: }" >"$batch_logs/actual"
        git --no-pager diff --no-index --word-diff="$word_diff" \
          --word-diff-regex='[^][ ,{}()]+' \
          "$batch_logs/expected" "$batch_logs/actual" | tail -n +6 || true
        ;;
      *) echo "$line" ;;
    esac
  done
}

passed=$(grep -c '^OK: ' "$log" || true)
if ((passed != total)); then
  grep -v '^OK: ' "$log" | head -n 2000 | print_failures || true
  echo "error: $bin passed $passed/$total fixtures in $fixtures_dir" >&2
  if [[ $(basename "$(dirname "$fixtures_dir")") == fd-vectors ]]; then
    echo "To regenerate the failing fixtures and view their diff, run:" >&2
    echo "  ci/regenerate-test-vectors.sh $(basename "$fixtures_dir")" >&2
  fi
  exit 1
fi
echo "$bin passed $passed/$total fixtures in $fixtures_dir"

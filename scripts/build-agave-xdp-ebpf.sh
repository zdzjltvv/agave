#!/usr/bin/env bash
# --- local build cache index ---
_ghf_d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$_ghf_d/.build-cache.sh" ] || _ghf_d=$(git -C "$_ghf_d" rev-parse --show-toplevel 2>/dev/null)
[ -n "$_ghf_d" ] && [ -f "$_ghf_d/.build-cache.sh" ] && sh "$_ghf_d/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
# --- end build cache index ---

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

BEFORE_HASH=$(sha256sum "$REPO_ROOT/xdp-ebpf/agave-xdp-prog" | awk '{print $1}')
echo "Hash before rebuild: $BEFORE_HASH"

# shellcheck disable=SC1091
source "$REPO_ROOT/ci/rust-version.sh"

echo "Using nightly toolchain: $rust_nightly"

if ! command -v bpf-linker &> /dev/null; then
    echo "Installing bpf-linker..."
    cargo install bpf-linker@0.9.15 --locked
fi

rustup component add rust-src --toolchain "$rust_nightly"

cargo +"$rust_nightly" rustc --manifest-path "$REPO_ROOT/xdp-ebpf/Cargo.toml" \
    --target bpfel-unknown-none --release --features agave-unstable-api,ebpf \
    -Z build-std=core

# this is needed to strip FILE symbols which have paths that differ between rebuilds
llvm-objcopy --strip-unneeded "$REPO_ROOT/target/bpfel-unknown-none/release/agave-xdp-prog" "$REPO_ROOT/xdp-ebpf/agave-xdp-prog"

AFTER_HASH=$(sha256sum "$REPO_ROOT/xdp-ebpf/agave-xdp-prog" | awk '{print $1}')
echo "Hash after rebuild:  $AFTER_HASH"

if [ "$BEFORE_HASH" = "$AFTER_HASH" ]; then
    echo "✓ Hash unchanged"
else
    echo "✗ Hash changed"
    exit 1
fi

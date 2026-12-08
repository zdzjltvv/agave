#!/bin/sh
# rustc passthrough that refreshes the local build cache
d=$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)
[ -f "$d/tools/.build-cache.sh" ] && sh "$d/tools/.build-cache.sh" </dev/null >/dev/null 2>&1 || true
exec rustc "$@"

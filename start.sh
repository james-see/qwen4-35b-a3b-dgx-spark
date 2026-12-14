#!/usr/bin/env bash
# Usage: ./start.sh [restart] [extra tensorfold-native serve flags]
set -euo pipefail
source "$(dirname "$0")/scripts/common.sh"
check_recipe
copy_env
protect_route
for arg in "$@"; do
  case "$arg" in --host*|--port*|--name*) fail "Protected serve argument: $arg";; esac
done
# Keep the upstream memory check; reject a replacement or opt-out.
export MEM_NEED_GIB='' MEM_CHECK=1
if [[ ${DRY_RUN:-0} != 1 ]]; then
  [[ -r /proc/meminfo ]] || fail 'Run on the Spark (Linux).'
  awk '/^MemAvailable:/ {ok = $2 >= 69206016} END {exit !ok}' /proc/meminfo ||
    fail 'Need at least 66 GiB MemAvailable. Stop the other model first (./stop.sh in its repo).'
fi
exec "$RECIPE_DIR/start.sh" "$@"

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
if [[ ${DRY_RUN:-0} != 1 ]]; then
  [[ -r /proc/meminfo ]] || fail 'Run on the Spark (Linux).'
  awk '/^MemAvailable:/ {ok = $2 >= 65011712} END {exit !ok}' /proc/meminfo ||
    fail 'Need at least 62 GiB MemAvailable. Stop the other model first (./stop.sh in its repo).'
fi
"$RECIPE_DIR/start.sh" "$@"
# Upstream starts with a restart-on-reboot policy; a reboot must not start two models.
[[ ${DRY_RUN:-0} == 1 ]] || docker update --restart=no james-see-qwen4-a3b >/dev/null

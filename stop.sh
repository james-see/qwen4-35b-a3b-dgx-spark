#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/scripts/common.sh"
check_recipe
copy_env
protect_route
exec "$RECIPE_DIR/stop.sh" "$@"

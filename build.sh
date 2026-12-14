#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/scripts/common.sh"
if [[ ! -e "$RECIPE_DIR" ]]; then
  tmp=$(mktemp -d "${RECIPE_DIR}.XXXXXX")
  trap 'rm -rf -- "$tmp"' EXIT
  git -C "$tmp" init -q
  git -C "$tmp" fetch -q --depth=1 "$RECIPE_URL" "$RECIPE_REV"
  git -C "$tmp" checkout -q --detach FETCH_HEAD
  mv "$tmp" "$RECIPE_DIR"
fi
check_recipe
copy_env
[[ ${1:-} != --checkout-only ]] || exit 0
protect_route
cd "$RECIPE_DIR"
exec ./scripts/prepare.sh "$@"

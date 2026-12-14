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
export PATH="$HOME/.local/bin:$PATH"
command -v hf >/dev/null || fail 'The hf CLI is required (python -m pip install huggingface_hub).'
# Resumable downloads at pinned revisions; xet breaks on some gated hashes.
export HF_HUB_DISABLE_XET=1
hf download "$MODEL_REPO" --revision "$MODEL_REV" --max-workers 4
hf download "$DRAFT_REPO" --revision "$DRAFT_REV" --max-workers 4
cd "$RECIPE_DIR"
exec ./scripts/rebuild.sh "$@"

#!/usr/bin/env bash
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
RECIPE_DIR=${RECIPE_DIR:-$ROOT/.recipe}
RECIPE_REV=9d5ad0d9143afea23876a37e557eddc2b4670fc4
RECIPE_URL=https://github.com/MiaAI-Lab/Qwen4-35B-FP8-DGX-Spark.git
MODEL_REPO=Qwen/Qwen4-35B-A3B-FP8
MODEL_REV=4d35041fcd017a5608bd83bb65388757919d029c
DRAFT_REPO=RadixArk/Qwen4-35B-A3B-Dflash2
DRAFT_REV=162f0a55c9d0649a91eaf7d4514df15f6c5c95c8
fail() { printf '%s\n' "$*" >&2; exit 1; }
check_recipe() {
  [[ -x "$RECIPE_DIR/start.sh" && $(git -C "$RECIPE_DIR" rev-parse HEAD) == "$RECIPE_REV" ]] || fail 'Run ./build.sh first.'
  git -C "$RECIPE_DIR" diff --quiet HEAD -- || fail 'Pinned recipe has tracked changes; use a clean checkout.'
}
copy_env() {
  local cfg=$ROOT/.env
  [[ -f "$cfg" ]] || cfg=$ROOT/.env.example
  (umask 077; t=$(mktemp "$RECIPE_DIR/.env.XXXXXX"); trap 'rm -f "$t"' EXIT; cp "$cfg" "$t"; mv "$t" "$RECIPE_DIR/.env")
}
protect_route() {
  # Resolve the settings upstream will use, including shell overrides.
  (cd "$RECIPE_DIR"; source scripts/config.sh
   [[ "$HOST" == 127.0.0.1 && "$PORT" == 8002 && "$CONTAINER_NAME" == james-see-qwen4-a3b && "$SERVED_NAME" == qwen4-35b-a3b && "$CYBER" == 0 && "$MODEL_PRECISION" == fp8 && "$MODEL_ID" == "$MODEL_REPO" && -z "$MODEL_DIR" ]]) || fail 'Keep the test route at 127.0.0.1:8002, container james-see-qwen4-a3b, model qwen4-35b-a3b, official FP8 checkpoint only (no CYBER, MODEL_ID or MODEL_DIR overrides).'
}

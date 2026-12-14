#!/usr/bin/env bash
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
RECIPE_DIR=${RECIPE_DIR:-$ROOT/.recipe}
RECIPE_REV=76bb567c8d7904be8ec5d5f2b7d0bad676ad0a9e
RECIPE_URL=https://github.com/robbert229/Qwen4-35B-A3B-Single-DGX-Spark-TensorFold.git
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
   [[ "$HOST" == 127.0.0.1 && "$PORT" == 8002 && "$CONTAINER_NAME" == james-see-qwen4-a3b && "$SERVED_NAME" == qwen4-35b-a3b && "$CHECKPOINT" == fp8 ]]) || fail 'Keep the test route at 127.0.0.1:8002, container james-see-qwen4-a3b, model qwen4-35b-a3b, official FP8 checkpoint only.'
}

# Qwen4-35B-A3B on one DGX Spark

A launcher for Qwen's official `Qwen/Qwen4-35B-A3B-FP8` (35B total, 3B active, 1M-token window) on a single DGX Spark with TensorFold. The build, patches, checkpoint pinning, and readiness logic come from [robbert229's recipe](https://github.com/robbert229/Qwen4-35B-A3B-Single-DGX-Spark-TensorFold), itself a fork of [MiaAI-Lab's Qwen3.8 Flash Next recipe](https://github.com/MiaAI-Lab/Qwen3.8-Flash-Next-Single-DGX-Spark-TensorFold), at the revision pinned in `scripts/common.sh`. Its checkout carries its own LICENSE, NOTICE, and CREDITS. This repo changes none of its code.

```bash
cp .env.example .env
./build.sh --checkout-only
DRY_RUN=1 ./start.sh
./build.sh                 # builds the engine from source, downloads and verifies the checkpoint
./start.sh                 # ./start.sh restart restarts only this container
python3 scripts/smoke.py
./stop.sh
```

Same workflow as the Inkling and ornith recipes: `start.sh` copies `.env` (or `.env.example`) into `.recipe` and hands off to upstream. Shell overrides still work, e.g. `CONTEXT=131072 DRY_RUN=1 ./start.sh`.

The test route is fixed at `127.0.0.1:8002/v1`, model `qwen4-35b-a3b`. Defaults mirror ornith: four streams, 262,144-token window, FP8 KV, 32,768-token replies, thinking off, temperature 0, top-p 0.8, top-k 20, vision on (PDF and video off). Qwen's own benchmarks use thinking on, so set `THINKING=1` to reproduce them. `PULL=0` builds the engine locally instead of pulling a third-party prebuilt image. Loading needs about 41 GiB and the launcher requires 66 GiB `MemAvailable`, so stop any other model first; this recipe is not meant to run beside one.

See the [benchmark protocol](benchmarks/README.md) before making performance claims or changing the active model.

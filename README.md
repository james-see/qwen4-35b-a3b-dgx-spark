# Qwen4-35B-A3B on one DGX Spark

A launcher for Qwen's official `Qwen/Qwen4-35B-A3B-FP8` (35B total, 3B active, 1M-token window) on a single DGX Spark with TensorFold. The engine source, kernels, and serving logic come from [MiaAI-Lab's Qwen4-35B-FP8-DGX-Spark recipe](https://github.com/MiaAI-Lab/Qwen4-35B-FP8-DGX-Spark) at the revision pinned in `scripts/common.sh`; its checkout carries its own LICENSE and NOTICE. This repo changes none of its code. `build.sh` downloads the checkpoint and DFlash2 drafter at pinned revisions, then builds the engine image from the vendored TensorFold source.

```bash
cp .env.example .env
./build.sh --checkout-only
DRY_RUN=1 ./start.sh
./build.sh                 # downloads the pinned checkpoint and drafter, builds the engine image
./start.sh                 # ./start.sh restart restarts only this container
python3 scripts/smoke.py
./stop.sh
```

Same workflow as the Inkling and ornith recipes: `start.sh` copies `.env` (or `.env.example`) into `.recipe` and hands off to upstream, then clears upstream's restart-on-reboot policy so a reboot never starts two models. Unlike the other recipes, the upstream here reads `.env` after the shell environment, so tune settings in `.env` or with serve flags (`./start.sh restart --context 131072`); `DRY_RUN=1` works as usual.

The test route is fixed at `127.0.0.1:8002/v1`, model `qwen4-35b-a3b`. Defaults mirror ornith except the window: four streams, 524,288-token window (the model goes to 1,048,576), FP8 KV, 32,768-token replies, thinking off, temperature 0, top-p 0.8, top-k 20, vision on (PDF and video off). Qwen's own benchmarks use thinking on, so set `THINKING=1` to reproduce them. Loading needs about 41 GiB plus the KV pool and the launcher requires 62 GiB `MemAvailable`, so stop any other model first; this recipe is not meant to run beside one.

See the [benchmark protocol](benchmarks/README.md) before making performance claims or changing the active model.

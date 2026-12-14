# Benchmark protocol

Published numbers are not head-to-head. Qwen's own chart has Qwen4-35B-A3B ahead on DeepSWE v1.1 (61.8 vs 58.7) and NL2Repo, while Artificial Analysis has Flash-Next ahead on Terminal-Bench 4.1 (24.2 vs 21.2) and FrontierCode-AA 2.0 (27.1 vs 16.1).

On the same Spark, use one sparkDash version, loopback, the same prompts, thinking mode, sampling, token cap and context. Warm each lane, then alternate model order across three runs of 400 output tokens at 1, 2 and 4 streams. Report median and range for decode, cold and warm time to first token separately, and whether the token cap was reached. For quality, score every model on the same held-out coding tasks (pass tests) and tool requests (exact tool and parsed arguments). Save actual settings with results.

No local result yet.

# Two R9700s running Qwen4‑35B‑A3B IQ4R‑V4 on Radiance

[简体中文](README.zh-CN.md) · [Deployment recipe](deploy/README.md) · [Configuration](configuration.json) · [Test data](data/README.md)

On 7 December 2026, one Radiance 2.6.0 instance served the StillDeadcode Qwen4‑35B‑A3B IQ4R‑V4 + DFlash2 weights across two AMD Radeon AI PRO R9700 cards. The test used TP2 with exact wire, direct peer access, a 262,144-token per-request context limit, eight scheduler slots, INT8 KV and DFlash2 depth 3. Routed experts stayed in VRAM and the n-gram table in host RAM. The cards used their default 300 W caps. [Hardware profile](../../hardware/r9700-2gpu-epyc7452.json)

## Generation results

| Actual input | Clients | Successful requests | TTFT p50 | Per-stream decode | Total output |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 123 tokens | 1 | 2/2 | 49 ms | **237.8 tok/s** | 235.2 tok/s |
| 123 tokens | 8 | 16/16 | 99 ms | 122.9 tok/s | **954.5 tok/s** |
| 16,408 tokens | 1 | 1/1 | 1.26 s | 226.7 tok/s | 177.3 tok/s |
| 16,408 tokens | 8 | 8/8 | 11.93 s | 122.8 tok/s | 397.5 tok/s |
| 260,120 tokens | 1 | 1/1 | 21.56 s | **221.6 tok/s** | 39.0 tok/s |
| 260,120 tokens | 8 | 8/8 | 175.53 s | 99.7 tok/s | 44.0 tok/s |

All 36 generation requests streamed 1,024 completion tokens with zero prefix-cache hits. The single near-256K request achieved **12,102.8 tok/s** in engine prefill timing. The eight-client run at that input length finished in **186.36 s**. Its sampled KV occupancy peaked at 2,087,316 of 2,097,264 tokens, with eight active requests and zero reported preemptions. Those measurements cover a single near-256K batch. [Per-request data](data/requests.csv) · [Batch data](data/bursts.csv)

With the same weights, 19 saved prompts and decoding conditions matched the [single-R9700 deployment run](https://github.com/Dylan997S/benchmarks-strata/tree/codex/r9700-radiance-tp1/reports/2026-12-07-r9700-radiance-tp1). Compared with that run, this TP2 configuration improved short-input single-stream decode by **31.9%** and short-input eight-client throughput by **45.5%**. The two deployments have different GPU memory headroom and KV pool sizes.

## Agent and retrieval checks

| Client limit | Tasks passed | Hidden assertions | Model turns | Tool calls | Full batch wall time |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 12/12 | 52/52 | 51 | 39 | 24.14 s |
| 8 | 12/12 | 52/52 | 49 | 37 | 8.30 s |

Each synthetic Python maintenance task required reading and editing a fixture, running tests in a network-isolated sandbox, and returning an answer. A separate single-request retrieval check recovered **4/4** records from a 260,121-token input. These checks cover the tested tasks and one retrieval sample. [Task data](data/agent-tasks.csv) · [Retrieval summary](data/summary.json)

## Measurement notes

- The generation runs used deterministic synthetic writing prompts, temperature zero, reasoning disabled and an output budget of 1,024 tokens. The short-input groups each ran twice. Each 16K and near-256K group ran once.
- TTFT is client wall time until the first nonempty answer delta. Per-stream decode divides all but the first output token by the first-to-last content time. Total output throughput divides the sum of generated tokens by full burst wall time, including prompt processing and scheduling.
- Engine prefill is Radiance's reported prompt rate. Its per-request numbers are distinct from aggregate throughput across overlapping requests.

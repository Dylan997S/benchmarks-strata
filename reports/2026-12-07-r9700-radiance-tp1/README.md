# One R9700 running Qwen4-35B-A3B on Radiance

[简体中文](README.zh-CN.md) · [Deployment](deploy/README.md) · [Configuration](configuration.json) · [Test data](data/README.md)

A single AMD Radeon AI PRO R9700 (32 GB) served Qwen4‑35B‑A3B IQ4R‑V4 with Radiance 2.6.0 on 7 December 2026. The deployed recipe uses TP1, a 262,144-token context limit per request, eight scheduler slots and INT8 KV. Routed experts stay in VRAM and the n-gram table stays in host RAM. The host was an [EPYC 7452 system](../../hardware/r9700-1gpu-epyc7452.json) with approximately 252 GiB of RAM. The GPU used its default 300 W power cap.

## Deployment measurements

| Actual input | Clients | Successful requests | TTFT | Decode per stream | Total output |
| --- | ---: | ---: | ---: | ---: | ---: |
| 123 tokens | 1 | 2/2 | 40 ms | **180.4 tok/s** | 179.2 tok/s |
| 123 tokens | 8 | 16/16 | 131 ms | 84.6 tok/s | **656.0 tok/s** |
| 260,120 tokens | 1 | 1/1 | 29.12 s | **162.4 tok/s** | 28.8 tok/s |

The near-256K request recorded **8,949.7 tok/s** in the engine’s prompt-processing timing. All 19 speed requests emitted 1,024 completion tokens and had zero prefix-cache hits. The three reasoning settings returned answer text, and a function-call round trip accepted the expected arguments and returned the expected result. These are smoke checks. [Request data](data/requests.csv) · [Functional checks](data/smoke.json)

The engine reported a shared KV pool of 919,740 tokens. The eight slots were tested with short input, and near-256K context was tested with one client. The full context limit and available KV capacity are separate limits.

## Why the community result was faster

A separate one-GPU comparison used the same local weight file, 256K context and eight slots. The DFlash2 window was the configuration variable. The first two writing columns below use the same synthetic prompts across profiles. BetterBench uses a separate, public mix of eight categories.

| DFlash2 | BetterBench Quick single-stream mean | Writing, one client | Writing, eight-client total |
| --- | ---: | ---: | ---: |
| Fixed 3 (deployment) | 244.67 tok/s | **180.80 tok/s** | 650.25 tok/s |
| Fixed 7 | 259.83 tok/s | 149.77 tok/s | 510.21 tok/s |
| Adaptive, max 7 | **261.33 tok/s** | 173.02 tok/s | **687.54 tok/s** |

At fixed 7, the two single-client writing runs produced 6,888 draft tokens versus 3,003 at fixed 3. Accepted drafts barely rose, from 1,048 to 1,066. More draft verification work coincided with slower writing and a **21.5%** drop in eight-client output throughput. Adaptive beat fixed 3 by **5.7%** in that eight-client test while writing decode with one client fell **4.3%**.

The published community result of 272 tok/s used BetterBench Quick, an adaptive window, a different IQ4R‑V4 build with an INT8 drafter, and Radiance 2.5.0. The community run’s prose median was 191 tok/s. Our fixed-7 mean fell within the community’s same-setting range of 255–260 tok/s. Our adaptive mean was 3.9% lower than the published 272. Weight builds, engine versions and serving settings were not independently controlled across machines. [Community model card](https://huggingface.co/davetha/Qwen4-35B-A3B-Radiance-IQ4R-V4-DFlash2)

## Measurement notes

- The writing workload uses fixed synthetic engineering prompts, temperature zero, reasoning off and up to 1,024 output tokens. The benchmark intentionally runs to the output cap. Short-input profiles have two rounds per client count.
- Writing decode uses the first-to-last content delta interval and API token count. TTFT is wall time to first nonempty content. Total output divides all completion tokens by burst wall time, including prefill and scheduling.
- BetterBench 0.6.1 Quick uses one warmup and five measured runs per category. The mean includes reasoning tokens when present. Some runs reached their output cap while still reasoning. The speed measurements establish no model quality ranking. [BetterBench source](https://github.com/GGZ14/BetterBench/tree/f72bb90)
- Driver power samples were taken during the comparison. The median under high load was 299 W for all three profiles. All experts were resident, with zero reported expert/KV streaming or SSD reads. [Telemetry](data/telemetry-summary.csv)

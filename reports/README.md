# Reports / 测试报告

[Repository home / 首页](../README.md)

| Date | Hardware ID | Model | Engines | Data | Report |
|---|---|---|---|---|---|
| 2026-12-07 | [r9700-2gpu-epyc7452](../hardware/r9700-2gpu-epyc7452.json) | Qwen4‑35B‑A3B IQ4R‑V4 | Radiance 2.6.0 (TP2) | 8 bursts, 36 generation requests, 24 agent task runs | [English](2026-12-07-r9700-qwen4-35b-a3b-iq4r-v4-tp2/README.md) · [中文](2026-12-07-r9700-qwen4-35b-a3b-iq4r-v4-tp2/README.zh-CN.md) |
| 2026-11-14 | [rtx5090-9800x3d-128gb](../hardware/rtx5090-9800x3d-128gb.json) | Edge0-145B-NVFP4 / Qwen3.8 Flash Next IQ4_XS-v31 | edge0-infer + edge0-strata / Strata 0.1.59 | 98 speed/gate requests, 80 quality attempts / 160 API requests | [English](2026-11-14-rtx5090-edge0-vs-strata-iq4/README.md) · [中文](2026-11-14-rtx5090-edge0-vs-strata-iq4/README.zh-CN.md) |
| 2026-11-08 | [r9700-4gpu-epyc7452](../hardware/r9700-4gpu-epyc7452.json) | Qwen3.8-Flash-Next | Radiance 1.15.1 / Strata 0.1.58 | 48 bursts, 370 requests | [English](2026-11-08-r9700-radiance-vs-strata/README.md) · [中文](2026-11-08-r9700-radiance-vs-strata/README.zh-CN.md) |

Use `YYYY-MM-DD-hardware-experiment` for experiment directories. Each report owns its data and charts; each configuration is a snapshot of that run. Input-length and concurrency coverage must be stated explicitly.

# 双 R9700 部署 Radiance + Qwen4‑35B‑A3B IQ4R‑V4

[English](README.md) · [部署配方（英文）](deploy/README.md) · [配置快照](configuration.json) · [测速数据](data/README.md)

2026 年 12 月 7 日，两张 32 GB 的 AMD Radeon AI PRO R9700 共同运行一个 Radiance 2.6.0 实例。权重为 StillDeadcode Qwen4‑35B‑A3B IQ4R‑V4 + DFlash2，使用 TP2 exact、GPU 直连 P2P、256K 单请求上限、8 个请求槽和 INT8 KV。专家驻留显存，n-gram 放主机内存，DFlash2 固定 3。两张卡均使用默认 300 W 功率上限。[硬件档案](../../hardware/r9700-2gpu-epyc7452.json)

## 生成实测

| 实际输入 | 客户端数 | 请求通过 | 首字中位数 | 每路 decode | 总输出吞吐 |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 123 token | 1 | 2/2 | 49 ms | **237.8 tok/s** | 235.2 tok/s |
| 123 token | 8 | 16/16 | 99 ms | 122.9 tok/s | **954.5 tok/s** |
| 16,408 token | 1 | 1/1 | 1.26 秒 | 226.7 tok/s | 177.3 tok/s |
| 16,408 token | 8 | 8/8 | 11.93 秒 | 122.8 tok/s | 397.5 tok/s |
| 260,120 token | 1 | 1/1 | 21.56 秒 | **221.6 tok/s** | 39.0 tok/s |
| 260,120 token | 8 | 8/8 | 175.53 秒 | 99.7 tok/s | 44.0 tok/s |

36 次生成请求全部成功，每次输出 1,024 token，零前缀缓存命中。近 256K 单路引擎 prefill 为 **12,102.8 tok/s**。同长度八路实测一批，整批耗时 **186.36 秒**，KV 峰值 2,087,316／2,097,264 token，观察到八路同时运行，报告抢占数为零。[逐条请求](data/requests.csv) · [批次数据](data/bursts.csv)

与[单卡报告](https://github.com/Dylan997S/benchmarks-strata/tree/codex/r9700-radiance-tp1/reports/2026-12-07-r9700-radiance-tp1)对照，19 条重叠请求的权重、保存的输入和采样条件一致。双卡短输入单路 decode 提高 **31.9%**，八路总吞吐提高 **45.5%**。两套部署的显存预留和 KV 池容量有差异。

## Agent 和长文检索

12 道合成 Python 维护题在单路与八路均为 **12/12 通过**，隐藏断言各 **52/52**。八路整批耗时 **8.30 秒**，单路 **24.14 秒**。通过要求实际读取、修改文件、执行测试并返回结果。另测一条 260,121 token 的长文检索，找回 **4/4** 条记录。[Agent 数据](data/agent-tasks.csv) · [检索回执](data/summary.json)

生成测试关闭思考并固定 1,024 token 输出上限。总吞吐包含 prefill 和调度开销，每路 decode 用正文首末块之间的时间计算。[测量口径](README.md#measurement-notes)

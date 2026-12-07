# 单张 R9700 部署 Radiance + Qwen4‑35B‑A3B

[English](README.md) · [部署配方（英文）](deploy/README.md) · [配置快照](configuration.json) · [测速数据](data/README.md)

2026 年 12 月 7 日，使用一张 32 GB 的 AMD Radeon AI PRO R9700，以 Radiance 2.6.0 部署 Qwen4‑35B‑A3B IQ4R‑V4。单请求上下文上限为 262,144 token，8 个请求槽，INT8 KV。专家驻留显存，n-gram 表驻留主机内存，DFlash2 固定 3。GPU 使用默认 300 W 功率上限。[硬件档案](../../hardware/r9700-1gpu-epyc7452.json)

## 正式部署实测

| 实际输入 | 客户端数 | 请求通过 | 首字延迟 | 每路 decode | 总输出吞吐 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 123 token | 1 | 2/2 | 40 ms | **180.4 tok/s** | 179.2 tok/s |
| 123 token | 8 | 16/16 | 131 ms | 84.6 tok/s | **656.0 tok/s** |
| 260,120 token | 1 | 1/1 | 29.12 秒 | **162.4 tok/s** | 28.8 tok/s |

近 256K 单路的引擎 prefill 计时为 **8,949.7 tok/s**。19 次请求各输出 1,024 token，前缀缓存命中均为零。三档思考和一次工具调用回传也通过了功能验收。[逐条测速](data/requests.csv) · [功能回执](data/smoke.json)

8 路测试使用短输入，近 256K 只实测单路。引擎报告共享 KV 池为 919,740 token，所有活动请求共用这部分容量。

## DFlash2 对照

三档均使用同一份权重和单卡 256K／8 槽配置。BetterBench 的混合题型与写作压测速率分别统计。

| DFlash2 | BetterBench 单路平均 | 写作单路 | 写作 8 路总吞吐 |
| --- | ---: | ---: | ---: |
| 固定 3（正式部署） | 244.67 tok/s | **180.80 tok/s** | 650.25 tok/s |
| 固定 7 | 259.83 tok/s | 149.77 tok/s | 510.21 tok/s |
| 自适应，上限 7 | **261.33 tok/s** | 173.02 tok/s | **687.54 tok/s** |

固定 7 在两轮单路写作中提出 6,888 个草稿 token，固定 3 为 3,003 个，实际验收通过仅从 1,048 增至 1,066 个。固定 7 的八路总吞吐降低 21.5%。自适应比固定 3 提高八路吞吐 5.7%，单路写作下降 4.3%。

社区公布的 272 tok/s 是 BetterBench 混合负载，自适应档的纯写作中位数为 191 tok/s。本机固定 7 的 259.83 tok/s 进入社区同档的 255–260 区间。自适应还差 3.9%，两边使用不同的权重构建、Radiance 版本和服务参数，剩余差距未分别归因。[社区结果](https://huggingface.co/davetha/Qwen4-35B-A3B-Radiance-IQ4R-V4-DFlash2)

写作题固定输出预算并关闭思考，BetterBench 默认采样可包含思考 token，部分题目到限时仍在思考。八路总吞吐包含 prefill 和调度开销，单路 decode 按正文首末块之间的时间计算。[测量方法与口径](README.md#measurement-notes)

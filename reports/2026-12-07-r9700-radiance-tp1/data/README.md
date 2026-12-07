# Test data

| File | Coverage |
| --- | --- |
| [bursts.csv](bursts.csv) | 17 simultaneous-start batches, 5 deployment batches and 12 DFlash2 comparison batches |
| [requests.csv](requests.csv) | 73 speed requests with HTTP status, output count, first-token and decode timings, engine prefill and draft statistics |
| [betterbench.csv](betterbench.csv) | 120 measured Quick runs across eight categories and three DFlash2 profiles |
| [telemetry-summary.csv](telemetry-summary.csv) | Three summaries of GPU samples at 80% utilization or above |
| [smoke.json](smoke.json) | Three reasoning settings and a tool-call round trip |

The join key between burst and request rows is `run_id`. `c` in that key is the client count, and `r` is the round. A target of zero denotes the short prompt, with 123 actual tokens after templating. `engine_prefill_tok_s` is the engine's prompt timing. TTFT and total output rate use client-side wall time. Blank cells are missing measurements. Prompt IDs in BetterBench refer to its public corpus. Exported records contain numerical measurements, public prompt IDs, and statuses.

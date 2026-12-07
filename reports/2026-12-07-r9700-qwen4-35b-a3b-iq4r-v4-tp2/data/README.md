# Test data

| File | Contents |
| --- | --- |
| [bursts.csv](bursts.csv) | Eight generation bursts, including sampled scheduler and KV-pool figures |
| [requests.csv](requests.csv) | 36 generation requests with API usage, timings, status, and DFlash2 statistics |
| [agent-summary.csv](agent-summary.csv) | Agent pass counts and the full batch time for each client limit |
| [agent-tasks.csv](agent-tasks.csv) | 24 task executions, covering the same 12 synthetic tasks twice |
| [summary.json](summary.json) | Six generation conditions, one long retrieval result, and the cross-check of 19 paired single-GPU prompts |

Join burst and request rows on `run_id`. Zero in `target_prompt_tokens` identifies the short prompt. The actual prompt token count includes the API chat template. Output throughput includes prompt processing. KV occupancy and active counts are sampled; sampled peaks can miss shorter spikes.

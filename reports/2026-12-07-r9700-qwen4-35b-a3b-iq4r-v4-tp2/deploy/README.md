# Reproduce the two-GPU Radiance run

This recipe uses two 32 GB R9700s in one tensor-parallel Radiance process. It reproduces the tested launch method using the official amd64 image's extracted runtime. The copied YAML binds to loopback.

1. Download [the measured model revision](https://huggingface.co/StillDeadcode/qwen4-35b-a3b-iqr-v4/tree/0eb178de4c0a6861f9889d183778761b321fdac6). Verify the file size and SHA-256 in [the configuration snapshot](../configuration.json).
2. On Linux, confirm both cards are available to ROCr and collect their UUIDs with `rocminfo`. Use two cards with working GPU peer access. Install `numactl` and prepare enough free host RAM for the n-gram table, pinned embeddings and host headroom.
3. Copy [radiance.yaml](radiance.yaml), then set its `model` to the verified file's absolute path. The measured config uses `tp: 2`, `tp-wire: exact`, `p2p: on`, INT8 KV and DFlash2 depth 3.

## Extract the runtime

```bash
image='stilldeadcode/radiance@sha256:faa9d6fdc7cccf7dd180270893461c48e81061db1df3e2df60a49045daaf8f6a'
rootfs="$HOME/.local/share/radiance-tp2/rootfs"
mkdir -p "$rootfs"
docker pull --platform linux/amd64 "$image"
container_id=$(docker create --platform linux/amd64 "$image")
docker export "$container_id" | tar --no-same-owner -xf - -C "$rootfs"
docker rm "$container_id"
```

Run the following in the directory with the edited YAML, using the two chosen UUIDs. Confirm that the selected GPUs and loopback port 18986 are available. Run once with `--check` for configuration validation, then run without `--check` to start serving.

```bash
export ROCR_VISIBLE_DEVICES='GPU-REPLACE_FIRST,GPU-REPLACE_SECOND'
unset HIP_VISIBLE_DEVICES
export GPU_MAX_ALLOC_PERCENT=100 GPU_MAX_HEAP_SIZE=100
export RADIANCE_HOME="$rootfs/opt/radiance/share/radiance"

numactl --interleave=all "$rootfs/lib64/ld-linux-x86-64.so.2" \
  --library-path "$rootfs/usr/lib/x86_64-linux-gnu" \
  "$rootfs/opt/radiance/bin/radiance" --config "$PWD/radiance.yaml"
```

The startup log should report two devices with direct peer access. Once the server is ready, verify model metadata and a short response from another terminal.

```bash
curl -fsS http://127.0.0.1:18986/v1/models
curl -fsS http://127.0.0.1:18986/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen4-iq4","messages":[{"role":"user","content":"Reply with only READY."}],"reasoning_effort":"none","max_tokens":16,"temperature":0}'
```

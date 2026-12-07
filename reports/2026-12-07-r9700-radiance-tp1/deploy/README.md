# Reproduce the one-GPU deployment

The measured setup ran the Radiance 2.6.0 Linux binary from the official amd64 image's extracted root filesystem. The example user service and launcher adapt that setup for another host. The API binds to loopback. Use the same kernel, AMD driver and GPU clock policy when comparing measurements.

## Prepare the runtime and weights

Use a Linux host with the AMD kernel driver, ROCr access to the R9700, `numactl`, `flock` and a systemd user session. The example image extraction uses Docker. Keep enough disk space for the roughly 40.5 GiB model and the runtime. The n-gram table and token embedding occupy host memory. The example retains the measured 32 GiB host headroom setting.

1. Get [the measured weight revision](https://huggingface.co/StillDeadcode/qwen4-35b-a3b-iqr-v4/tree/0eb178de4c0a6861f9889d183778761b321fdac6) and obtain `qwen4-35b-a3b-iq4r-v4-df2.rad`. Check the file size (43,512,446,976 bytes) and SHA-256 against [the configuration snapshot](../configuration.json).
2. Extract the pinned runtime under your home directory. Set `RADIANCE_ROOTFS` to that absolute directory in the next step.

```bash
image='stilldeadcode/radiance@sha256:faa9d6fdc7cccf7dd180270893461c48e81061db1df3e2df60a49045daaf8f6a'
rootfs="$HOME/.local/share/radiance-tp1/rootfs"
mkdir -p "$rootfs"
docker pull --platform linux/amd64 "$image"
container_id=$(docker create --platform linux/amd64 "$image")
docker export "$container_id" | tar --no-same-owner -xf - -C "$rootfs"
docker rm "$container_id"
```

## Install the local service

Run the following from this `deploy/` directory. The setup expects a fresh service directory. Edit the two copied configuration files before starting.

```bash
install -d "$HOME/.config/radiance-tp1" "$HOME/.config/systemd/user"
install -m 755 serve.sh "$HOME/.config/radiance-tp1/"
install -m 644 radiance.yaml "$HOME/.config/radiance-tp1/"
install -m 600 runtime.env.example "$HOME/.config/radiance-tp1/runtime.env"
install -m 644 radiance-tp1.service "$HOME/.config/systemd/user/"
```

In `radiance.yaml`, set `model` to the verified weight file's absolute path. In `runtime.env`, set the extracted runtime path, the GPU's PCI BDF from `lspci -D`, and its ROCr GPU UUID from `rocminfo`. To confirm both identify the same card, scope `rocminfo` to the selected UUID and match its decimal BDFID to the PCI address. Repeat for any host with more than one GPU. Confirm that loopback port 18976 is available.

```bash
systemctl --user daemon-reload
systemctl --user start radiance-tp1.service
journalctl --user -u radiance-tp1.service -n 30 --no-pager
```

When the startup log reports the listener is ready, verify the model metadata and run one short chat request. The expected context field is 262144 and the response should contain answer text.

```bash
curl -fsS http://127.0.0.1:18976/v1/models
curl -fsS http://127.0.0.1:18976/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen4-35b-a3b","messages":[{"role":"user","content":"Reply with only READY."}],"reasoning_effort":"low","max_tokens":16,"temperature":0}'
systemctl --user enable radiance-tp1.service
```

For the DFlash2 comparison, the fixed-3 profile uses the supplied YAML. Change `num-speculative-tokens` to `7` for fixed 7. Set `draft-window: adaptive` as well for the adaptive profile. Run comparisons on a dedicated test instance when the service is in use.

#!/usr/bin/env bash
set -euo pipefail

: "${RADIANCE_ROOTFS:?Set the absolute path to the extracted image}"
: "${RADIANCE_GPU_BDF:?Set the selected GPU PCI address}"
: "${RADIANCE_GPU_UUID:?Set the selected ROCr GPU UUID}"

cd "$(dirname "$0")"
export ROCR_VISIBLE_DEVICES="$RADIANCE_GPU_UUID"
unset HIP_VISIBLE_DEVICES
export GPU_MAX_ALLOC_PERCENT=100 GPU_MAX_HEAP_SIZE=100
export RADIANCE_HOME="$RADIANCE_ROOTFS/opt/radiance/share/radiance"

if [[ "${1:-}" != --check ]]; then
    exec 9>"${XDG_RUNTIME_DIR:?Run under your systemd user session}/radiance-$RADIANCE_GPU_BDF.lock"
    flock -n 9 || exit 75
    read -r used <"/sys/bus/pci/devices/$RADIANCE_GPU_BDF/mem_info_vram_used"
    if (( used >= 512 * 1024 * 1024 )); then
        printf 'GPU %s is already in use\n' "$RADIANCE_GPU_BDF" >&2
        exit 75
    fi
fi

exec numactl --interleave=all "$RADIANCE_ROOTFS/lib64/ld-linux-x86-64.so.2" \
    --library-path "$RADIANCE_ROOTFS/usr/lib/x86_64-linux-gnu" \
    "$RADIANCE_ROOTFS/opt/radiance/bin/radiance" --config "$PWD/radiance.yaml" "$@"

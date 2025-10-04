#!/usr/bin/env bash
# Wrapper to run a disk image in QEMU (Linux / WSL)
# Usage: ./scripts/qemu_run.sh [options] [image]
# Options:
#   --ovmf PATH    Path to OVMF firmware file
#   --mem SIZE      Memory, e.g. 512M (default 512M)
#   --dry-run       Print the qemu command instead of running it

set -euo pipefail

IMAGE=${1:-test.hdd}
OVMF=""
MEM="512M"
DRY_RUN=0

# parse args
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --ovmf)
      shift; OVMF="$1"; shift;;
    --mem)
      shift; MEM="$1"; shift;;
    --dry-run)
      DRY_RUN=1; shift;;
    -* )
      echo "Unknown option: $1" >&2; exit 1;;
    *)
      IMAGE="$1"; shift;;
  esac
done

# Try to auto-locate common OVMF paths if not provided
if [[ -z "$OVMF" ]]; then
  for candidate in "/usr/share/OVMF/OVMF_CODE.fd" "/usr/share/ovmf/OVMF_CODE.fd" "/usr/share/OVMF/OVMF.fd" "/usr/share/qemu/ovmf-x86_64.bin"; do
    if [[ -e "$candidate" ]]; then
      OVMF="$candidate"
      break
    fi
  done
fi

# Build QEMU command
QEMU_CMD=(qemu-system-x86_64 -drive "file=$IMAGE,format=raw,if=virtio" -m "$MEM" -net none)
if [[ -n "$OVMF" ]]; then
  QEMU_CMD+=( -bios "$OVMF" )
fi

if [[ $DRY_RUN -eq 1 ]]; then
  echo "Dry run: ${QEMU_CMD[*]}"
  exit 0
fi

# Execute
exec "${QEMU_CMD[@]}"

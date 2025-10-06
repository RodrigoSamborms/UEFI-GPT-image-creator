#!/usr/bin/env bash
# qemu_run.sh - lanzar QEMU con OVMF para probar la imagen hello
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

# Defaults
IMG=uefi-hello.img
EFI_FILE=hello.efi
OVMF_PATHS=(/usr/share/OVMF/OVMF_CODE.fd /usr/share/ovmf/OVMF_CODE.fd /usr/share/OVMF/OVMF_CODE.secboot.fd)

OVMF=""
for p in "${OVMF_PATHS[@]}"; do
  if [ -f "$p" ]; then
    OVMF="$p"
    break
  fi
done

if [ -z "$OVMF" ]; then
  echo "OVMF not found in common paths. Set OVMF variable to the path of OVMF_CODE.fd" >&2
  exit 1
fi

if [ -f "$IMG" ]; then
  DRIVE_ARG="-drive file=${IMG},format=raw,if=virtio"
elif [ -f "$EFI_FILE" ]; then
  echo "No image found but hello.efi exists. Create a FAT image or copy $EFI_FILE to a FAT32 medium and use --efi-file option." >&2
  echo "Example to create image: ./build.sh" >&2
  exit 1
else
  echo "No image or EFI file found. Run ./build.sh first." >&2
  exit 1
fi

QEMU_CMD=(qemu-system-x86_64 -bios "$OVMF" $DRIVE_ARG -m 512M -net none)

echo "Running QEMU (dry-run):"
printf '%s ' "${QEMU_CMD[@]}"
echo

exec "${QEMU_CMD[@]}"

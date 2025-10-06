#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT_DIR"

if ! command -v fasm >/dev/null 2>&1; then
  echo "fasm not found in PATH. Install flat assembler and try again." >&2
  exit 1
fi

echo "Assembling hello.asm -> hello.dll (PE64)"
fasm hello.asm hello.dll

echo "Converting hello.dll -> hello.efi (rename)"
cp hello.dll hello.efi

# Optional: create a FAT image and put BOOTX64.EFI inside
IMG=uefi-hello.img
SIZE_MB=16
if command -v mkfs.vfat >/dev/null 2>&1 && command -v mcopy >/dev/null 2>&1; then
  echo "Creating ${IMG} (${SIZE_MB}MiB) and copying BOOTX64.EFI"
  dd if=/dev/zero of=$IMG bs=1M count=$SIZE_MB >/dev/null 2>&1 || true
  mkfs.vfat -F 32 $IMG >/dev/null 2>&1
  # use mtools to copy without root
  # Try with mtools first (creates dirs then copies file). If it fails, fallback to mounting the image.
  if command -v mmd >/dev/null 2>&1 && command -v mcopy >/dev/null 2>&1; then
    echo "Attempting to use mtools to populate FAT image"
    mmd -i $IMG ::/EFI || true
    mmd -i $IMG ::/EFI/BOOT || true
    if mcopy -i $IMG hello.efi ::/EFI/BOOT/BOOTX64.EFI; then
      echo "Copied BOOTX64.EFI into $IMG via mtools"
    else
      echo "mtools failed to write into image; falling back to loop mount method" >&2
      USE_LOOP=1
    fi
  else
    USE_LOOP=1
  fi

  if [ "${USE_LOOP:-0}" -eq 1 ]; then
    echo "Mounting image and copying files (requires sudo)"
    TMPDIR=$(mktemp -d)
    sudo mount -o loop "$IMG" "$TMPDIR"
    sudo mkdir -p "$TMPDIR/EFI/BOOT"
    sudo cp hello.efi "$TMPDIR/EFI/BOOT/BOOTX64.EFI"
    sync
    sudo umount "$TMPDIR"
    rmdir "$TMPDIR"
    echo "Copied BOOTX64.EFI into $IMG via loop-mount"
  fi
  echo "Created $IMG"
else
  echo "mkfs.vfat or mtools not found; skipping image creation. hello.efi is available." >&2
fi

echo "Done. Files: hello.efi"

#!/bin/bash
set -e
# Build a hybrid ISO: UEFI CD boot via El Torito and UEFI USB boot via an
# appended FAT EFI partition (MBR type 0xEF), like Debian's arm64 ISO layout.
xorriso -as mkisofs \
    -R -J -T -c boot.catalog -hide boot.catalog \
    -V "GXDE" \
    -isohybrid-mbr isohdpfx.bin \
    -append_partition 2 0xef arm64/boot/grub/efi.img \
    -iso_mbr_part_type 0x83 \
    -e boot/grub/efi.img -no-emul-boot \
    -o gxde.iso arm64/

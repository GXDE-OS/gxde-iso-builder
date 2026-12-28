#!/bin/bash
set -e
# Hybrid ISO for BIOS and UEFI: MBR ISO partition (0x83) plus an appended FAT
# EFI partition (0xEF), like Debian's amd64 ISO layout.
xorriso -as mkisofs \
    -R -J -T -l -joliet-long \
    -V "GXDE" \
    -isohybrid-mbr isohdpfx.bin \
    -append_partition 2 0xef amd64/boot/grub/efi.img \
    -iso_mbr_part_type 0x83 \
    -b isolinux/isolinux.bin -c isolinux/boot.cat \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -eltorito-alt-boot -e boot/grub/efi.img -no-emul-boot \
    -o gxde.iso amd64/

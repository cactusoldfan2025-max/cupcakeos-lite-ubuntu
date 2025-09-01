#!/bin/bash
set -e

# CupcakeOS Lite Ubuntu ISO Builder
# Based on Ubuntu minimal + Cinnamon + Midori browser

# 1. Update system
sudo apt update
sudo apt install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools

# 2. Create working directories
WORKDIR=$PWD/cupcakeos-build
mkdir -p $WORKDIR/{chroot,iso}

# 3. Bootstrap a minimal Ubuntu system (22.04 LTS base)
sudo debootstrap --arch=amd64 jammy $WORKDIR/chroot http://archive.ubuntu.com/ubuntu/

# 4. Chroot into system and install packages
sudo chroot $WORKDIR/chroot /bin/bash <<EOF
apt update
apt install -y cinnamon-core midori lightdm xorg network-manager
apt clean
exit
EOF

# 5. Create filesystem.squashfs
sudo mksquashfs $WORKDIR/chroot $WORKDIR/iso/filesystem.squashfs -e boot

# 6. Copy kernel + initrd
sudo cp $WORKDIR/chroot/boot/vmlinuz-* $WORKDIR/iso/vmlinuz
sudo cp $WORKDIR/chroot/boot/initrd.img-* $WORKDIR/iso/initrd

# 7. Add grub bootloader
mkdir -p $WORKDIR/iso/boot/grub
cat <<EOF | sudo tee $WORKDIR/iso/boot/grub/grub.cfg
set default=0
set timeout=5

menuentry "CupcakeOS Lite Ubuntu" {
    linux /vmlinuz boot=live quiet splash
    initrd /initrd
}
EOF

# 8. Build ISO
ISO_NAME="cupcakeos-lite-ubuntu.iso"
grub-mkrescue -o $ISO_NAME $WORKDIR/iso

echo "✅ Done! Your ISO is ready: $ISO_NAME"

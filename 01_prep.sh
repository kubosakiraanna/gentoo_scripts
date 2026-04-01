#!/bin/bash
# Gentoo Installation - Script 01: Preparation (Formatting & Stage 3)
set -e

# Arguments: $1 = Target Disk (e.g. /dev/sda)
DISK=$1
if [ -z "$DISK" ]; then
    echo "Usage: $0 /dev/target_disk"
    exit 1
fi

# Determine partition names (handle nvme vs sda)
if [[ $DISK == *"nvme"* ]]; then
    P1="${DISK}p1"
    P2="${DISK}p2"
    P3="${DISK}p3"
else
    P1="${DISK}1"
    P2="${DISK}2"
    P3="${DISK}3"
fi

echo "Formatting partitions..."
mkfs.vfat -F 32 "$P1"
mkswap "$P2"
swapon "$P2"
mkfs.ext4 "$P3"

echo "Mounting..."
mount "$P3" /mnt/gentoo
mkdir -p /mnt/gentoo/boot/efi
mount "$P1" /mnt/gentoo/boot/efi

cd /mnt/gentoo

echo "Downloading Stage 3 (OpenRC)..."
# Get the latest stage3 openrc tarball
STAGE3_URL=$(curl -s https://www.gentoo.org/downloads/ | grep -oP 'https://[a-zA-Z0-9./_-]+stage3-amd64-openrc-[0-9TZ]+.tar.xz' | head -n 1)

if [ -z "$STAGE3_URL" ]; then
    echo "Could not find stage3 URL automatically. Using fallback."
    STAGE3_URL="https://distfiles.gentoo.org/releases/amd64/autobuilds/current-stage3-amd64-openrc/stage3-amd64-openrc-20240331T170423Z.tar.xz"
fi

wget "$STAGE3_URL"
echo "Extracting Stage 3..."
tar xpvf stage3-*.tar.xz --xattrs-include='*.*' --numeric-owner
rm stage3-*.tar.xz

echo "Stage 3 setup complete."

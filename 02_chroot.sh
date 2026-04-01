#!/bin/bash
# Gentoo Installation - Script 02: Chroot & System configuration
set -e

# Ivy Bridge-EP (Xeon E5-2667v2) settings
# MAKEOPTS=-j(threads+1)
# GT 1030 uses Nouveau

cat <<EOF > /etc/portage/make.conf
# These settings were set by the Gentoo installation script
# Optimization for Xeon E5-2667v2 (Ivy Bridge-EP)
COMMON_FLAGS="-O2 -pipe -march=ivybridge"
CFLAGS="\${COMMON_FLAGS}"
CXXFLAGS="\${COMMON_FLAGS}"
FCFLAGS="\${COMMON_FLAGS}"
FFLAGS="\${COMMON_FLAGS}"

# Parallel compilation (16 threads + 1)
MAKEOPTS="-j17"

# Video cards (GT 1030)
VIDEO_CARDS="nouveau"

# Basic USE flags
USE="X xinerama alsa pulseaudio dbus networkmanager nouveau vaapi -nvidia"

# ACCEPT_LICENSE for linux-firmware
ACCEPT_LICENSE="*"

# Language components
LC_MESSAGES=C.utf8
EOF

echo "Copying DNS..."
cp -L /etc/resolv.conf /mnt/gentoo/etc/

echo "Mounting necessary filesystems..."
mount --types proc /proc /mnt/gentoo/proc
mount --rbind /sys /mnt/gentoo/sys
mount --make-rslave /mnt/gentoo/sys
mount --rbind /dev /mnt/gentoo/dev
mount --make-rslave /mnt/gentoo/dev
mount --bind /run /mnt/gentoo/run
mount --make-slave /mnt/gentoo/run

echo "Ready for chroot. Please run inside chroot: emerge --sync && emerge -auvDN @world"

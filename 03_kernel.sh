#!/bin/bash
# Gentoo Installation - Script 03: Run INSIDE chroot
set -e

source /etc/profile
export PS1="(chroot) $PS1"

echo "Syncing Portage..."
emerge-webrsync

echo "Installing CPU flags helper..."
emerge --ask --oneshot app-portage/cpuid2cpuflags
CPU_FLAGS=$(cpuid2cpuflags | cut -d: -f2 | xargs)
echo "Setting CPU_FLAGS_X86 in make.conf: $CPU_FLAGS"
sed -i "/COMMON_FLAGS/a CPU_FLAGS_X86=\"$CPU_FLAGS\"" /etc/portage/make.conf

echo "Selecting Desktop profile (OpenRC)..."
eselect profile set default/linux/amd64/23.0/desktop/gnome/openrc || eselect profile set default/linux/amd64/23.0/desktop/openrc

echo "Updating world (This may take a LONG time)..."
emerge --ask --verbose --update --deep --newuse @world

echo "Installing Binary Kernel (Faster & Safer for initial install)..."
emerge --ask sys-kernel/gentoo-kernel-bin
emerge --ask sys-kernel/linux-firmware

echo "Installing essential tools..."
emerge --ask net-misc/networkmanager net-misc/dhcpcd sys-process/cronie app-admin/sysklogd
rc-update add NetworkManager default
rc-update add cronie default
rc-update add sysklogd default

echo "Installing Nouveau drivers (since user requested)..."
emerge --ask x11-drivers/xf86-video-nouveau media-libs/mesa

echo "Ready for final configuration."

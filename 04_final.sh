#!/bin/bash
# Gentoo Installation - Script 04: Final Boot configuration (Run in Chroot)
set -e

# Arguments: $1 = DISK (e.g. /dev/sda)
DISK=$1
if [ -z "$DISK" ]; then
    echo "Usage: $0 /dev/target_disk"
    exit 1
fi

echo "Setting Local Time..."
ln -sf /usr/share/zoneinfo/Asia/Ho_Chi_Minh /etc/localtime

echo "Generating fstab..."
# Determine partition names
if [[ $DISK == *"nvme"* ]]; then
    P1="${DISK}p1"
    P2="${DISK}p2"
    P3="${DISK}p3"
else
    P1="${DISK}1"
    P2="${DISK}2"
    P3="${DISK}3"
fi

UUID_EFI=$(blkid -s UUID -o value "$P1")
UUID_ROOT=$(blkid -s UUID -o value "$P3")
UUID_SWAP=$(blkid -s UUID -o value "$P2")

cat <<EOF > /etc/fstab
UUID=$UUID_EFI		/boot/efi	vfat		umask=0077,shortname=winnt	0 2
UUID=$UUID_ROOT		/		ext4		noatime				0 1
UUID=$UUID_SWAP		none		swap		sw				0 0
EOF

echo "Setting Hostname..."
echo 'gentoo-x79' > /etc/hostname

echo "Installing GRUB (UEFI)..."
emerge --ask sys-boot/grub:2
grub-install --target=x86_64-efi --efi-directory=/boot/efi

echo "Configuring GRUB for Nouveau..."
sed -i 's/GRUB_CMDLINE_LINUX="/GRUB_CMDLINE_LINUX="nouveau.modeset=1 /' /etc/default/grub
grub-mkconfig -o /boot/grub/grub.cfg

echo "Setting ROOT Password..."
echo "Please enter the password for the root user:"
passwd

echo "Cleanup..."
exit

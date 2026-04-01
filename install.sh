#!/bin/bash
# Gentoo Installation - MAIN SCRIPT (X79 Xeon E5-2667v2)
set -e

# Clear screen
clear
cat << "EOF"
  ____            _               ___           _        _ _ 
 / ___| ___ _ __ | |_ ___   ___  |_ _|_ __  ___| |_ __ _| | |
| |  _ / _ \ '_ \| __/ _ \ / _ \  | || '_ \/ __| __/ _` | | |
| |_| |  __/ | | | || (_) | (_) | | || | | \__ \ |_| (_| | | |
 \____|\___|_| |_|\__\___/ \___/ |___|_| |_|___/\__\__,_|_|_|
                                                             
  Xeon E5-2667v2 (Ivy Bridge-EP) | GT 1030 (Nouveau) | OpenRC
EOF

# Check for internet
if ! ping -c 1 google.com > /dev/null 2>&1; then
    echo "ERROR: No internet connection. Please set up your network first."
    exit 1
fi

echo "--- SCANNING FOR DISKS ---"
lsblk -d -o NAME,SIZE,MODEL,TYPE | grep disk
echo ""
read -p "Enter the device name to install Gentoo on (e.g. sda, nvme0n1): " TARGET_DEV
DISK="/dev/$TARGET_DEV"

if [ ! -b "$DISK" ]; then
    echo "ERROR: Device $DISK not found."
    exit 1
fi

echo "WARNING: All data on $DISK will be DESTROYED."
read -p "Are you sure you want to continue? (y/N): " CONFIRM
if [[ $CONFIRM != "y" ]]; then
    echo "Aborting."
    exit 1
fi

echo "--- Partitioning $DISK ---"
# Automated GPT partitioning
# 1: EFI (512M)
# 2: SWAP (4G)
# 3: ROOT (Remainder)
parted -s "$DISK" mklabel gpt
parted -s "$DISK" mkpart primary fat32 1MiB 512MiB
parted -s "$DISK" set 1 esp on
parted -s "$DISK" mkpart primary linux-swap 512MiB 4.5GiB
parted -s "$DISK" mkpart primary ext4 4.5GiB 100%

echo "--- Running Script 01: Preparation ---"
./01_prep.sh "$DISK"

echo "--- Running Script 02: Chroot setup ---"
./02_chroot.sh

# Copying scripts to the new system so they are available after chroot
cp 03_kernel.sh 04_final.sh /mnt/gentoo/root/
chmod +x /mnt/gentoo/root/03_kernel.sh /mnt/gentoo/root/04_final.sh

echo ""
echo "--- PREPARATION COMPLETE ---"
echo "To finish the installation, you MUST run these commands manually:"
echo ""
echo "1. Enter chroot:  chroot /mnt/gentoo /bin/bash"
echo "2. Load profile:  source /etc/profile"
echo "3. Run Step 3:    /root/03_kernel.sh"
echo "4. Run Step 4:    /root/04_final.sh $DISK"
echo "5. Reboot!"
echo ""
echo "Note: Step 3 will take a very long time because it compiles the base system."

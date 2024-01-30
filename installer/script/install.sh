#! /usr/bin/bash
set -e


# config
USERNAME="user"
USER_PASSWORD="arch"
ROOT_PASSWORD="arch"
HOSTNAME="arch"
TIMEZONE="Europe/Moscow"
LOCALE="en_US.UTF-8"
DISK="/dev/nvme0n1"
PARTITIONS=(
  # TYPE FILESYSTEM START END
  # Types: root, home, boot, swap
  "boot fat32 1MiB 512MiB"
  "root btrfs 513MiB 100%"
)
PACKAGES=""


base() {
  PART_NUM=1
  if [[ "$DISK" == *"nvme"* ]]; then
    PART_PREFIX="${DISK}p"
  else
    PART_PREFIX="${DISK}"
  fi


  wipefs -af "$DISK"

  parted -s "$DISK" mklabel gpt


  for PART in "${PARTITIONS[@]}"; do
    TYPE=$(echo $PART | awk '{print $1}')
    FS=$(echo $PART | awk '{print $2}')
    START=$(echo $PART | awk '{print $3}')
    END=$(echo $PART | awk '{print $4}')

    case $TYPE in
      boot)
        parted -s "$DISK" mkpart "$TYPE" "$FS" "$START" "$END"
        parted -s "$DISK" set $PART_NUM esp on
        ;;
      root)
        parted -s "$DISK" mkpart "$TYPE" "$FS" "$START" "$END"
        ;;
      home)
        parted -s "$DISK" mkpart "$TYPE" "$FS" "$START" "$END"
        ;;
      swap)
        parted -s "$DISK" mkpart "$TYPE" "$FS" "$START" "$END"
        parted -s "$DISK" set $PART_NUM swap on
        ;;
    esac

    PART_NUM=$((PART_NUM + 1))
  done


  PART_NUM=1
  ROOT_DEV=""
  HOME_DEV=""

  for PART in "${PARTITIONS[@]}"; do
    TYPE=$(echo $PART | awk '{print $1}')
    FS=$(echo $PART | awk '{print $2}')
    DEV="${PART_PREFIX}${PART_NUM}"

    case $TYPE in
      boot) mkfs.fat -F 32 "$DEV" ;;
      swap) mkswap "$DEV" && swapon "$DEV" ;;
      root) mkfs.$FS "$DEV"; ROOT_DEV="$DEV" ;;
      home) mkfs.$FS "$DEV"; HOME_DEV="$DEV" ;;
    esac

    PART_NUM=$((PART_NUM + 1))
  done


  mount "$ROOT_DEV" /mnt
  mkdir -p /mnt/boot
  mount "${PART_PREFIX}1" /mnt/boot
  [ -n "$HOME_DEV" ] && mkdir -p /mnt/home && mount "$HOME_DEV" /mnt/home


  pacstrap -K /mnt base base-devel linux linux-firmware networkmanager $PACKAGES


  genfstab -U /mnt >> /mnt/etc/fstab


  cp ./install.sh /mnt/root


  arch-chroot /mnt bash /root/install.sh --chroot
}


schroot() {
  ln -sf /usr/share/zoneinfo/$TIMEZONE /etc/localtime
  hwclock --systohc

  sed -i "s/#$LOCALE/$LOCALE/" /etc/locale.gen
  locale-gen
  echo "LANG=$LOCALE" > /etc/locale.conf

  echo "$HOSTNAME" > /etc/hostname

  echo "root:$ROOT_PASSWORD" | chpasswd
  useradd -m -G wheel,video,audio,input -s /bin/bash "$USERNAME"
  echo "$USERNAME:$USER_PASSWORD" | chpasswd

  sed -i 's/# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

  grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=arch
  grub-mkconfig -o /boot/grub/grub.cfg

  systemctl enable NetworkManager

  echo "Installiation complete."
}


case "$1" in
  "--chroot")
    schroot
    ;;
  "--base")
    base
    ;;
  *)
    echo "Usage: bash ./install.sh --base"
    ;;
esac

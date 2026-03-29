source ../config.sh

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


cp ../config.sh /mnt/root
cp ./chroot.sh /mnt/root


arch-chroot /mnt bash /root/chroot.sh

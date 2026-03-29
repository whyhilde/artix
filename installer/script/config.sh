USERNAME="user"
USER_PASSWORD="<your_user_password>"
ROOT_PASSWORD="<your_root_password>"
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

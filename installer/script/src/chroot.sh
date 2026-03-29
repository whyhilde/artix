# source /root/config.sh
source ../config.sh


ln -sf /usr/share/zoneinfo/$TIMEZONE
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

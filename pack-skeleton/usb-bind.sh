#!/system/bin/sh
# BilluHunter: bind host /dev/bus/usb into the Kali chroot for lsusb.
# Guarded: if the bind already exists, do nothing (never stack binds).
CHROOT=/data/local/nhsystem/kali-arm64
[ -d "$CHROOT/dev" ] || CHROOT=/data/local/nhsystem
if grep -q " $CHROOT/dev/bus/usb " /proc/mounts 2>/dev/null; then
  echo "usb bind already present - nothing to do"
  exit 0
fi
mkdir -p "$CHROOT/dev/bus/usb" 2>/dev/null
if mount --bind /dev/bus/usb "$CHROOT/dev/bus/usb" 2>/dev/null; then
  echo "usb bind done: /dev/bus/usb -> $CHROOT/dev/bus/usb"
else
  echo "usb bind failed (chroot dev mount ready? run as root)"
  exit 1
fi

# AnyKernel3 Ramdisk Mod Script
# BilluHunter NetHunter Kernel for OnePlus 7T Pro (hotdog), crDroid Android 16
# Author: Billumia

properties() { '
kernel.string=BilluHunter NetHunter Kernel (KernelSU-Next + SuSFS) for OnePlus 7T Pro (hotdog) crDroid Android 16
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=hotdog
device.name2=OnePlus7TPro
device.name3=HD1910
device.name4=HD1911
device.name5=HD1913
supported.versions=16
supported.patchlevels=
supported.vendorpatchlevels=
'; }

block=/dev/block/by-name/boot
is_slot_device=1
ramdisk_compression=auto
patch_vbmeta_flag=auto

. tools/ak3-core.sh

dump_boot
write_boot

# --- Replace matching kernel modules on vendor_dlkm (required: stock wlan.ko CRCs do not match this kernel) ---
ui_print " "
ui_print "Updating vendor_dlkm modules..."
SLOT=$(getprop ro.boot.slot_suffix)
VDLKM=""
for p in /dev/block/by-name/vendor_dlkm$SLOT /dev/block/by-name/vendor_dlkm /dev/block/bootdevice/by-name/vendor_dlkm$SLOT; do
  [ -e "$p" ] && VDLKM=$p && break
done
if [ -n "$VDLKM" ]; then
  mkdir -p /tmp/vdlkm
  if mount -o rw $VDLKM /tmp/vdlkm 2>/dev/null || mount $VDLKM /tmp/vdlkm 2>/dev/null; then
    cp -f $AKHOME/vdlkm/qca_cld3_wlan.ko /tmp/vdlkm/lib/modules/qca_cld3_wlan.ko
    cp -f $AKHOME/vdlkm/gspca_main.ko /tmp/vdlkm/lib/modules/gspca_main.ko
    chmod 644 /tmp/vdlkm/lib/modules/qca_cld3_wlan.ko /tmp/vdlkm/lib/modules/gspca_main.ko
    sync
    umount /tmp/vdlkm
    ui_print "Modules updated OK."
  else
    ui_print "WARNING: could not mount vendor_dlkm - WiFi module NOT updated!"
    ui_print "Flash vendor_dlkm.img via fastboot instead."
  fi
else
  ui_print "WARNING: vendor_dlkm partition not found - modules NOT updated!"
fi
## end install

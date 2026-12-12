# BilluHunter NetHunter Auto-Build — OnePlus 7T Pro (hotdog) + crDroid Android 16

One ready-made script that builds the full BilluHunter NetHunter kernel from
scratch on any Linux/Kali machine: kernel zip (AnyKernel3) + module zip
(Magisk/KernelSU) + boot image, with KernelSU-Next 3.4.2, SUSFS 2.4.0,
patched QCACLD-3.0 (monitor mode + packet injection), all external drivers
and 417 firmware files.

Author: Billumia

## Run it (one command)

```bash
bash build-all.sh
```

Progress is shown live on screen for every long step (clones, downloads,
compiles, links, packaging), and the full log is saved in the background to
a timestamped file under `~/nethunter-auto-build/logs/` (the latest run is
also linked as `~/nethunter-auto-build/build-all.log`). Old logs are never
overwritten.

## What is bundled (no clone, no download for these)

- `firmware-bundle.tar.xz` — all 417 proven firmware files, compressed.
  There is no linux-firmware clone at build time.
- `vendor-drivers.tar.xz` — patched QCACLD-3.0 driver with all of its
  requirements and dependencies (qca-wifi-host-cmn, fw-api), plus the
  rtl8188eus, mt76 and rtw88 driver sources. Credit: V0lk3n (see
  VENDOR-CREDIT.txt inside the bundle). There is no full-tree clone at
  build time.
- `ext-drivers.tar.xz` — all external driver sources (rtl8812au, rtl8192eu,
  rtl8188fu, usb-can-2-module, can-isotp, i2c-ch341-usb, spi-ch341-usb),
  pinned proven versions with credits in EXT-CREDIT.txt. Stage 8 builds
  them from the bundle; nothing is cloned or downloaded there.
- `assets/` — extra driver sources compiled into the build.
- `patches/` — 43 patches, applied in proven order.

The script still downloads the kernel source itself, with visible
progress.

## Pinned toolchain (exact, no system compiler)

The build only ever uses the exact proven compiler set: clang 18.1.3,
LLD 18.1.3, aarch64 gcc 13.3.0 (Ubuntu 24.04 packages). If that exact set
is not present, the script downloads those exact packages itself and sets
them up. The system compiler is never used; if the exact versions cannot
be obtained, the script stops with a clear [FATAL] message instead of
building with the wrong compiler.

## Boot image

The script builds a ready boot image (`dist/boot-nethunter-hotdog.img`) by
swapping the new kernel Image into a base boot image. By default it looks
for a `boot*.img` in the work directory. Supply your own ROM's stock boot
image, or set the BOOT_BASE variable to its path before running:

```bash
BOOT_BASE=/path/to/your/boot.img bash build-all.sh
```

If no base image is found, the script notes it and skips the boot-image
step; the kernel zip and module zip are still built.

## Resume

Re-running the script resumes from checkpoint: already-downloaded source is
reused and already-applied patches are skipped. After a completed Stage 6,
a later run with unchanged config and source skips the long kernel compile
and continues from Stage 7. If the config or the patched source changed,
Stage 6 rebuilds, as it must. Old build records are never deleted.

## Outputs (`~/nethunter-auto-build/dist/`)

- `BilluHunter-NetHunter-Kernel-hotdog.zip` — AnyKernel3 kernel zip,
  flashes from recovery. Install shows "BilluHunter NetHunter Kernel".
- `BilluHunter-NetHunter-Modules-hotdog.zip` — Magisk/KernelSU module zip,
  flashes from the KernelSU/Magisk app, with verbose line-by-line install
  logs and a summary count at the end.
- `boot-nethunter-hotdog.img` — ready boot image (needs a base boot image).
- `build-report.txt` — module count, firmware count, sizes and MD5s.

Flash order: kernel zip first, module zip second, as a pair.

## Notes

- Target is only OnePlus 7T Pro (hotdog) running crDroid Android 16.
- The patched QCACLD-3 wlan.ko ships inside the module zip and is also
  written to vendor_dlkm by the kernel zip installer.
- The KernelSU app showing 3.4.2 is confirmed only after flashing on the
  phone.
- Do not edit `build-all.sh` while it is running.
- Everything in this package is English-only.

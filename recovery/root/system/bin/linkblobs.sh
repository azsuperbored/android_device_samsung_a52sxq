#!/sbin/sh

BOOTLOADER="$(getprop ro.boot.bootloader)"
REV_CHAR="${BOOTLOADER:9:1}"
OS_VERSION="$(echo "$REV_CHAR" | tr 'ABCDEFGHI' '123456789')"

case "$OS_VERSION" in
  [1-3])
    TAG="12"
    ;;
  [4-5])
    TAG="13"
    ;;
  *)
    # Android 14+ vendor (ro.vendor.build.security_patch=2024-11-01) and any rev >= F/J+
    TAG="14"
    ;;
esac

echo "I:linkblobs: Bootloader=$BOOTLOADER rev=$REV_CHAR -> using Android $TAG blobs" >> /tmp/recovery.log
ln -sf "/vendor/lib64/hw/sgk-$TAG" /vendor/lib64/hw/gatekeeper.mdfpp.so
ln -sf "/vendor/lib64/skm-$TAG"    /vendor/lib64/libskeymaster4device.so
ln -sf "/vendor/lib64/skm_h-$TAG"  /vendor/lib64/libkeymaster_helper.so

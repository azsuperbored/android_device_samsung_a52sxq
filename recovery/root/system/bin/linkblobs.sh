#!/sbin/sh
echo "I:linkblobs: Bootloader=$(getprop ro.boot.bootloader) -> using Android 14 blobs" >> /tmp/recovery.log
ln -sf /vendor/lib64/hw/sgk-14 /vendor/lib64/hw/gatekeeper.mdfpp.so
ln -sf /vendor/lib64/skm-14    /vendor/lib64/libskeymaster4device.so
ln -sf /vendor/lib64/skm_h-14  /vendor/lib64/libkeymaster_helper.so

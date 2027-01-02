#!/sbin/sh
ln -sf /vendor/lib64/hw/sgk-14 /vendor/lib64/hw/gatekeeper.mdfpp.so
echo "I:linkblobs: linked gatekeeper.mdfpp.so -> sgk-14 (km4+libcrypto-v33 built in)" >> /tmp/recovery.log

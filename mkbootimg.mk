#
# Copyright (C) 2022 The Android Open Source Project
# Copyright (C) 2022 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) --kernel $(call bootimage-to-kernel,$(1)) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)
	@echo "Made boot image: $@"

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(MKBOOTFS) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(AVBTOOL)
	@echo "----- Making recovery image ------"
	# Replace 5.0M CJK font with symlink to avoid ENOENT in GUI2 & drop 2.1M fastbootd
	$(hide) if [ -f "$(TARGET_RECOVERY_ROOT_OUT)/res/fonts/wqy-microhei.ttf" ]; then \
	  ln -sf RobotoCondensed-Regular.ttf "$(TARGET_RECOVERY_ROOT_OUT)/res/fonts/wqy-microhei.ttf"; \
	fi
	$(hide) rm -f "$(TARGET_RECOVERY_ROOT_OUT)/system/bin/fastbootd" \
	              "$(TARGET_RECOVERY_ROOT_OUT)/system/etc/init/fastbootd.rc"
	# Ensure gatekeeper@1.0-impl.so is visible under both vendor/lib64/hw and vendor/lib64
	$(hide) ln -sf hw/android.hardware.gatekeeper@1.0-impl.so \
	               "$(TARGET_RECOVERY_ROOT_OUT)/vendor/lib64/android.hardware.gatekeeper@1.0-impl.so"
	$(hide) $(MKBOOTFS) -d $(TARGET_OUT) $(TARGET_RECOVERY_ROOT_OUT) | gzip -9n > $(recovery_ramdisk)
	$(hide) ls -lh $(recovery_kernel) $(recovery_ramdisk) $(DEVICE_PATH)/prebuilt/dtb $(DEVICE_PATH)/prebuilt/dtbo.img
	$(hide) $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
	$(hide) $(AVBTOOL) add_hash_footer --image $@ --partition_size $(BOARD_RECOVERYIMAGE_PARTITION_SIZE) --partition_name recovery --algorithm $(BOARD_AVB_RECOVERY_ALGORITHM) --key $(BOARD_AVB_RECOVERY_KEY_PATH)
	@echo "Made recovery image: $@"

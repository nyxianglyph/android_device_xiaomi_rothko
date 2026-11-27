#
# Copyright (C) 2026 nyxianglyph
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/rothko
KERNEL_PATH := device/xiaomi/rothko-kernel

# Architecture: 64-bit only, like the stock vendor (ro.bionic.2nd_arch is
# empty there); the cores of this SoC have no AArch32.
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a55

# Platform
TARGET_BOARD_PLATFORM := mt6989
TARGET_BOOTLOADER_BOARD_NAME := rothko
TARGET_NO_BOOTLOADER := true
BOARD_HAS_MTK_HARDWARE := true

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    odm \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

# Boot image (header v4: kernel in boot, ramdisk in init_boot, vendor ramdisk in vendor_boot)
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_KERNEL_TAGS_OFFSET := 0x07c88000
BOARD_DTB_OFFSET := 0x07c88000
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_MKBOOTIMG_ARGS += --base $(BOARD_KERNEL_BASE)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
# No BOARD_BOOTCONFIG: stock and the working TWRP have no vendor bootconfig
# section, so keep the vendor_boot layout the same and use the cmdline.

BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true

# Kernel: the GKI image of the Xiaomi 14T tree (prebuilt from
# github.com/nyxianglyph/android_kernel_xiaomi_degas, branch android-6.1.157);
# the stock vendor modules of this phone resolve against it with no CRC
# mismatch. On the 14T lk only boots a compressed kernel ("No magic number of
# compression is found!", a string this phone's lk has too); stock uses
# legacy LZ4 (lz4 -l) on both.
TARGET_PREBUILT_KERNEL := $(KERNEL_PATH)/Image.lz4
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PATH)/dtb
# On the 14T lk refuses a dtbo without the MediaTek cert chain, even unlocked.
# The stock dtbo of this phone carries the same cert header, so ship it as it
# is (Global OS3.0.304.0.WNNMIXM, AVB footer stripped).
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_KERNEL_IMAGE_NAME := Image.lz4

# Kernel modules: vendor_boot and vendor_dlkm are the stock vendor modules, system_dlkm
# are the GKI modules of the same kernel build (signed with its key).
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(KERNEL_PATH)/modules/vendor_boot/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules/vendor_boot.modules.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules/vendor_boot.modules.load.recovery))
BOARD_VENDOR_KERNEL_MODULES := $(wildcard $(KERNEL_PATH)/modules/vendor_dlkm/*.ko)
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules/vendor_dlkm.modules.load))
BOARD_SYSTEM_KERNEL_MODULES := $(wildcard $(KERNEL_PATH)/modules/system_dlkm/*.ko)
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules/system_dlkm.modules.load))

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
# init_boot does not take BOARD_MKBOOTIMG_ARGS; without this it gets a v0
# header, which lk reads as v4 and then asserts on the bogus ramdisk size.
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

BOARD_SUPER_PARTITION_SIZE := 9663676416
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := 9653190656
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    odm \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vendor \
    vendor_dlkm

$(foreach p, $(call to-upper, $(BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST)), \
    $(eval BOARD_$(p)IMAGE_FILE_SYSTEM_TYPE := erofs) \
    $(eval TARGET_COPY_OUT_$(p) := $(call to-lower, $(p))))

BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_EROFS_PCLUSTER_SIZE := 262144
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_USE_EXT4 := true

# Virtual A/B
BOARD_USES_METADATA_PARTITION := true

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt6989
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 102

# Display
TARGET_SCREEN_DENSITY := 480

# Verified boot
BOARD_AVB_ENABLE := true
# On the 14T lk accepts only 2048-bit vbmeta keys ("[AVB] invalid pubk size"
# with RSA4096; this phone's lk has the same string), and MiTEE KeyMint takes
# its root of trust from that verification, so sign like stock: RSA2048,
# verification on, vbmeta_vendor at rollback location 4.
BOARD_AVB_ALGORITHM := SHA256_RSA2048
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM := product system system_ext
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
BOARD_AVB_VBMETA_VENDOR := odm vendor
BOARD_AVB_VBMETA_VENDOR_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_VENDOR_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX_LOCATION := 4

# The boot images carry the stock HyperOS AVB props (as avbtool info_image
# shows them on the stock boot, init_boot and vendor_boot); without them
# MiTEE KeyMint rejected the metadata encryption key on the 14T.
BOARD_AVB_BOOT_ADD_HASH_FOOTER_ARGS += \
    --prop com.android.build.boot.os_version:14 \
    --prop com.android.build.boot.security_patch:2026-10-01 \
    --prop com.android.build.boot.fingerprint:Xiaomi/hal_mgvi_64_armv82_mt6989_global/mgvi_64_armv82:14/UP1A.231005.007/OS3.0.304.0.WNNMIXM:user/release-keys
BOARD_AVB_INIT_BOOT_ADD_HASH_FOOTER_ARGS += \
    --prop com.android.build.init_boot.os_version:14 \
    --prop com.android.build.init_boot.security_patch:2026-10-01 \
    --prop com.android.build.init_boot.fingerprint:Xiaomi/hal_mgvi_64_armv82_mt6989_global/mgvi_64_armv82:14/UP1A.231005.007/OS3.0.304.0.WNNMIXM:user/release-keys

BOARD_AVB_VENDOR_BOOT_ADD_HASH_FOOTER_ARGS += \
    --prop com.android.build.vendor_boot.fingerprint:Xiaomi/hal_mgvi_64_armv82_mt6989_global/mgvi_64_armv82:14/UP1A.231005.007/OS3.0.304.0.WNNMIXM:user/release-keys

# Stock vbmeta also carries the hash descriptor of pvmfw, a partition this
# build neither makes nor writes. prebuilt/pvmfw.avbmeta is the vbmeta block
# of the stock pvmfw image (Global OS3.0.304.0.WNNMIXM); its descriptor goes
# into vbmeta as it is. Not verified on a device.
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += \
    --include_descriptors_from_image $(DEVICE_PATH)/prebuilt/pvmfw.avbmeta

# VINTF
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/vintf/manifest.xml
# Stock VINTF fragments named like a source module cannot be packaged or
# copied (see tools/gen-proprietary-files.py); merge them into the manifest.
# The clearkey DRM HAL is built from source (device.mk) with its own fragment.
DEVICE_MANIFEST_FILE += $(addprefix vendor/xiaomi/rothko/proprietary/, \
    $(filter-out vendor/etc/vintf/manifest/android.hardware.drm-service.clearkey.xml, \
    $(shell sed -n 's|^\(vendor/etc/vintf/[^;]*\);EXTRACT_ONLY$$|\1|p' $(DEVICE_PATH)/proprietary-files.txt)))
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/vintf/compatibility_matrix.xml
# Stock vendor HALs the HyperOS framework declared, see tools/gen-framework-matrix.py
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/vintf/framework_compatibility_matrix.xml

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/props/vendor.prop
TARGET_ODM_PROP += $(DEVICE_PATH)/props/odm.prop

# SELinux
include device/mediatek/sepolicy_vndr/SEPolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
# The policy of the stock vendor services the source policy does not have,
# generated by tools/gen-sepolicy.py.
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/stock
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/private

# VNDK / vendor API
BOARD_SHIPPING_API_LEVEL := 34

# Proprietary
include vendor/xiaomi/rothko/BoardConfigVendor.mk

# Init: opcust carrier props and RSC props (see init/init_rothko.cpp)
$(call soong_config_set,libinit,vendor_init_lib,//$(DEVICE_PATH):libinit_rothko)

# Mount point of the factory opcust partition (see rootdir/etc/fstab.mt6989)
BOARD_ROOT_EXTRA_FOLDERS := opcust

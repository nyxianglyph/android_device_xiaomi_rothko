#
# Copyright (C) 2026 nyxianglyph
#
# SPDX-License-Identifier: Apache-2.0
#

# 64-bit only, like stock: no 32-bit zygote, no 32-bit apps.
# The inheritance has to come before the chain that leads to core_minimal.mk.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/vabc_features.mk)
# First-stage tools: snapuserd for VABC merges in the generic ramdisk
# (init_boot), and linker/e2fsck/fsck.f2fs in the vendor ramdisk, like stock.
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# Cross-window blur makes SurfaceFlinger compose with the GPU, which did not
# fit the 144 Hz frame time on the Xiaomi 14T. Stock turns it on for this
# phone; it stays off (see tools/gen-props.py) until it is measured here.
TARGET_SUPPORTS_BLUR := false

# crDroid's camera face unlock, which the ROM no longer ships unless asked.
TARGET_FACE_UNLOCK_SUPPORTED := true

$(call inherit-product, device/xiaomi/rothko/device.mk)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_rothko
PRODUCT_DEVICE := rothko
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := 2407FPN8EG

PRODUCT_PRODUCT_PROPERTIES += ro.product.marketname=Xiaomi 14T Pro

PRODUCT_SYSTEM_NAME := rothko_global
PRODUCT_SYSTEM_DEVICE := rothko

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="rothko_global-user 16 BP2A.250605.031.A3 OS3.0.304.0.WNNMIXM release-keys" \
    DeviceName=$(PRODUCT_SYSTEM_DEVICE) \
    DeviceProduct=$(PRODUCT_SYSTEM_NAME)

BUILD_FINGERPRINT := Xiaomi/rothko_global/rothko:16/BP2A.250605.031.A3/OS3.0.304.0.WNNMIXM:user/release-keys

# crDroid
TARGET_BOOT_ANIMATION_RES := 1080
TARGET_HAS_UDFPS := true

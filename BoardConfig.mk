#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/m10lte

# Audio: the M10 has a COD3026 codec and a TFA9896 speaker amplifier.
# The vendor/samsung/universal7870-common/audio/sec_tfa blobs are the ones of
# the SM-M105M firmware (see README.md).
TARGET_BOARD_HAS_TFA_SEC_AUDIO_HAL := true
TARGET_BOARD_HAS_SEC_AUDIO_HAL := false
TARGET_BOARD_HAS_TFA_AMP := true
# TARGET_AUDIOHAL_VARIANT stays unset: samsung-exynos7870 also builds the open
# source audio.primary.exynos7870, with the same name as the stock one.
BOARD_USE_SPKAMP := false

# Bluetooth
BOARD_HAVE_BLUETOOTH := true

# Build
BUILD_BROKEN_CLANG_ASFLAGS := true
BUILD_BROKEN_CLANG_CFLAGS := true
BUILD_BROKEN_CLANG_PROPERTY := true
BUILD_BROKEN_VINTF_PRODUCT_COPY_FILES := true

# Camera: hardware/samsung_slsi-linaro/exynos7870 has no support for the S5K5E9
# ultrawide and front sensors, so do not build it and use the HAL of the stock firmware.
BOARD_CAMERA_SKIP_HAL1_SOURCE := true
BOARD_CAMERA_SKIP_HAL3_SOURCE := true
TARGET_BOARD_CAMERA_DEVICE_VER := Q

# Display
TARGET_SCREEN_DENSITY := 320

# HIDL
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/configs/manifest.xml

# Init
$(call soong_config_set,libinit,vendor_init_lib,//$(DEVICE_PATH):libinit_m10lte)

# Kernel. Needs patches/kernel_samsung_exynos7870 (see README.md).
# The bootloader picks the DTB by board revision only, and the SM-M105F uses the
# same revisions as the SM-M105M/G for a different board. It needs its own kernel.
ifeq ($(TARGET_PRODUCT),lineage_m10ltedd)
TARGET_KERNEL_CONFIG := exynos7870-m10ltedd_defconfig
else
TARGET_KERNEL_CONFIG := exynos7870-m10lte_defconfig
endif

# OTA
AB_OTA_UPDATER := false
TARGET_OTA_ASSERT_DEVICE := m10lte,m10lteub,m10ltedd,m10ltedx,m10lteser

# Refuse to install the build of another model
TARGET_RELEASETOOLS_EXTENSIONS := $(DEVICE_PATH)

# RIL
SIM_COUNT := 2
TARGET_SECRIL_VARIANT := samsung-exynos7870

# USB
$(call soong_config_set,samsungUsbGadgetVars,gadget_name,13600000.dwc3)

# SELinux
BOARD_SEPOLICY_DIRS := $(DEVICE_PATH)/sepolicy

# Wi-Fi: BCM43436L, 2.4 GHz only. The driver turns nvram_net.txt into
# nvram.txt and appends _36 to the firmware and NVRAM names.
BOARD_WLAN_DEVICE                := bcmdhd
WPA_SUPPLICANT_VERSION           := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER      := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_HOSTAPD_DRIVER             := NL80211
BOARD_HOSTAPD_PRIVATE_LIB        := lib_driver_cmd_bcmdhd
WIFI_DRIVER_FW_PATH_PARAM        := "/sys/module/dhd/parameters/firmware_path"
WIFI_DRIVER_NVRAM_PATH_PARAM     := "/sys/module/dhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH           := "/vendor/etc/wifi/nvram_net.txt"
WIFI_DRIVER_FW_PATH_STA          := "/vendor/etc/wifi/bcmdhd_sta.bin"
WIFI_DRIVER_FW_PATH_AP           := "/vendor/etc/wifi/bcmdhd_apsta.bin"
WIFI_AVOID_IFACE_RESET_MAC_CHANGE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true

# Inherit from the common tree. The values below override it, keep them last.
include device/samsung/universal7870-common/BoardConfigCommon.mk

# Partitions: the PITs of the SM-M105M, SM-M105F and SM-M105G only differ in ODM,
# HIDDEN and what follows them, none of which are built here. The sizes in the common
# tree are larger than the partitions of this device.
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 39845888
BOARD_CACHEIMAGE_PARTITION_SIZE := 92274688
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2566914048
BOARD_VENDORIMAGE_PARTITION_SIZE := 251658240
# The vendor image only fits without the copy of the recovery that LineageOS
# puts in it. Needs patches/build_make. Install the recovery separately.
BOARD_EXCLUDE_RECOVERY_FROM_VENDOR := true
# USERDATA takes what is left of the eMMC, so its size is not in the PIT. This is
# only a lower bound that fits the 16 GB model; userdata.img is never flashed.
BOARD_USERDATAIMAGE_PARTITION_SIZE := 8589934592

# Inherit from the proprietary version
include vendor/samsung/m10lte/BoardConfigVendor.mk

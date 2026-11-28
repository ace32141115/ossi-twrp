#
# TWRP BoardConfig —— OnePlus PLF110 (代号 ossi / MT6989)
#
# 这里的数值全部来自实机 OTA（payload.bin）里解出的
# boot.img / init_boot.img / vendor_boot.img 头字段和 vendor 的 fstab.mt6989，
# 不是套模板猜的。带 “!待确认” 的才是需要你在机器上补的。
#

DEVICE_PATH := device/oneplus/ossi

# ------------------------------------------------------------------ 平台 / 架构
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a55
TARGET_CPU_VARIANT_RUNTIME := cortex-a55
TARGET_SUPPORTS_64_BIT_APPS := true
TARGET_USES_64_BIT_BINDER := true

TARGET_BOARD_PLATFORM := mt6989
TARGET_BOOTLOADER_BOARD_NAME := mt6989
TARGET_OTA_ASSERT_DEVICE := ossi,PLF110,OP60F9L1

# 页大小：原厂 linker64 / libc.so 是 4K 对齐（16K 内核加载不了这种 ELF），
# 所以内核按 4K 页运行，这里保持 false。
# 若你在机器上 `adb shell getconf PAGE_SIZE` 得到 16384，改成 true，
# 并把 TWRP 基线换成 android-16 及以上分支（14.1 不支持 16K 构建）。
TARGET_USES_16K_PAGES := false

# ------------------------------------------------------------------ 内核
# 直接用原厂 boot.img 里的 Image（GKI 6.1.157-android14-11，clang 17）
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
# v4 头里这些地址已经废弃，填了也不进镜像，仅为兼容旧 mkbootimg
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x26f00000
BOARD_TAGS_OFFSET := 0x07c80000

BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
# 与原厂一致：os_version 14.0.0 + 补丁 2026-09（原厂 boot 头里就是 0x1C0001A9）
BOARD_MKBOOTIMG_ARGS += --os_version 14.0.0 --os_patch_level 2026-09

# ------------------------------------------------------------------ 分区
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_DTBOIMG_PARTITION_SIZE := 1155072

# A/B：本机没有 recovery 分区。
# 已实证：原厂 recovery 根文件系统是 vendor_boot 里的 RECOVERY 分片
#   （vendor_boot 分片表 entry[1] type=2 name='recovery'，压缩 12.27 MB）。
# 所以不能用 BOARD_USES_RECOVERY_AS_BOOT（那会把 ramdisk 塞进 boot，boot 原厂 ramdisk 是 0 字节），
# 必须用 MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT，让 mkbootimg 生成带 RECOVERY 分片的 vendor_boot。
AB_OTA_UPDATER := true
# core/Makefile:6135 强制要求：开了 AB_OTA_UPDATER 就必须给分区清单，
# 否则 ckati 直接 error。这里只影响 OTA 包生成，编译 boot 镜像用不到，
# 但清单不能为空，按本机实际 by-name 条目填。
AB_OTA_PARTITIONS := boot init_boot vendor_boot dtbo vbmeta vbmeta_system vbmeta_vendor
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_USES_METADATA_PARTITION := true

# vendor_boot 里的设备树：直接把原厂 vendor_boot 的 dtb 段（462,480 B）当作 dtb.img 预置，
# 保证 VNDRBOOT v4 镜像里的 dtb 与原厂逐字节一致（否则屏幕/触摸节点都对不上）。
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# !待确认：super 总大小只在需要打包 super 时才用得上，
# 取 `adb shell blockdev --getsize64 /dev/block/by-name/super`
# BOARD_SUPER_PARTITION_SIZE := 0

# ------------------------------------------------------------------ 文件系统
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true

# ------------------------------------------------------------------ Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := "BGRA_8888"
# 不要写 TARGET_RECOVERY_DEVICE_MODULES：14.1 的 minimal manifest 里没有 oplus 的
# recovery updater 模块，写了必然 No rule to make target。

# ------------------------------------------------------------------ TWRP 功能开关
TW_THEME := portrait_hdpi
TW_DEVICE_VERSION := ossi-20261127
TW_DEFAULT_LANGUAGE := zh_CN
TW_EXTRA_LANGUAGES := true
TW_SCREEN_BLANK_ON_BOOT := true
TW_HAS_NO_RECOVERY_PARTITION := true
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_FUSE_EXFAT := true
TW_INCLUDE_FUSE_NTFS := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
TW_USE_TOOLBOX := true
TW_EXCLUDE_TWRPAPP := true
TW_MAX_BRIGHTNESS := 4095
TW_DEFAULT_BRIGHTNESS := 1023
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_CUSTOM_BATTERY_PATH := "/sys/class/power_supply/battery"
# GKI 设备的 vendor 模块随 vendor_boot 一起加载，打开这个开关 TWRP 会自动 modprobe
TW_LOAD_VENDOR_BOOT_MODULES := true
# !待确认：触摸节点如果不是 event0/1/2，用 `adb shell getevent -pl` 查出来填这里
# TW_INPUT_BLACKLIST := "hbtp_vm"

# 加密：原厂 /data 是 f2fs + FBE(v2) + metadata 加密 + Trustonic TEE keymaster。
# 打开 FBE 会让 TWRP 的 libtar 去链 android.security.apc / keystore2 / fscrypt 一整批
# AIDL NDK 库（bootable/recovery/libtar/Android.mk 里 TW_INCLUDE_CRYPTO_FBE 分支），
# minimal manifest 里这些 stub 生成不出来，必然 FAILED: missing ... .so.toc。
# 本机 TEE 是 Trustonic 闭源实现，就算编进去也解不开 /data，所以先关掉，
# 优先级是“能亮屏、能读分区、能刷 boot/super”，而不是解密。
TW_INCLUDE_CRYPTO := false
# TW_INCLUDE_CRYPTO_FBE := true
# TW_CRYPTO_USE_SYSTEM_VOLD := true

# ------------------------------------------------------------------ 编译环境
ALLOW_MISSING_DEPENDENCIES := true
# 原厂 vendor 是 VNDK 34，写 current 反而会报版本不匹配，先留注释
# BOARD_VNDK_VERSION := current

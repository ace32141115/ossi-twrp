#
# TWRP product 配置 —— OnePlus PLF110 / ossi
#

# 64 位 only：本机没有 32 位运行时（vendor abilist32 实际为空）
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

$(call inherit-product, device/oneplus/ossi/device.mk)

# TWRP 公共配置（minimal manifest 里由 build/make 之外的 vendor/twrp 提供）
$(call inherit-product-if-exists, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := ossi
PRODUCT_NAME := twrp_ossi
PRODUCT_BRAND := OnePlus
PRODUCT_MODEL := PLF110
PRODUCT_MANUFACTURER := OnePlus
PRODUCT_RELEASE_NAME := PLF110

# 编译基线是 AOSP 14（SDK 34），这里必须跟基线一致；
# 写 37（设备真实 API）会被 soong 判为高于平台版本而报错
PRODUCT_SHIPPING_API_LEVEL := 34

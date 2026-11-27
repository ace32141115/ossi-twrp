PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/twrp_ossi.mk

# AOSP 14.0.0_r67 起 lunch 强制三段式 <product>-<release>-<variant>
COMMON_LUNCH_CHOICES := \
    twrp_ossi-trunk_staging-eng \
    twrp_ossi-trunk_staging-userdebug

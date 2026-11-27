LOCAL_PATH := device/oneplus/ossi

# recovery 里要用的 fstab 和 init 脚本
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery.fstab:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/recovery.fstab \
    $(LOCAL_PATH)/init.recovery.mt6989.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6989.rc

# TWRP 需要的工具属性（不要照抄原厂 ro.product.*，留着会让 Play 认证/机型判断错乱）
PRODUCT_PROPERTY_OVERRIDES += \
    ro.twrp.target.devices=ossi,PLF110,OP60F9L1 \
    ro.hardware=mt6989

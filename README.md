# PLF110（一加 Ace 5 竞速版）TWRP / YARP 构建仓库（ColorOS 17.0.0.101）

本仓库由 `ace32141115/ossi-twrp` 改写为已验证的 **vendor_boot recovery 分片**方案：

- 构建基线：YARP（TWRP-Test `twrp-16.0`）
- 设备树与打包脚本来自 [muli-521/android_device_oneplus_op60f9l1](https://github.com/muli-521/android_device_oneplus_op60f9l1)
- 构建流程参考 [muli-521/yarp_device_oneplus_op60f9l1](https://github.com/muli-521/yarp_device_oneplus_op60f9l1)
- 本机：PLF110 / Android 17 / ColorOS `PLF110_17.0.0.101(CN01)` / 内核 `6.1.157-android14-11`
- 当前槽 `b`，Bootloader 已解锁

**本机没有 recovery 分区**，恢复 ramdisk 在 `vendor_boot` 的 RECOVERY 分片里。
不要执行 `fastboot flash recovery`，也不要刷 `boot`、`init_boot`、`dtbo`。

## 构建

Actions → `Build YARP for OnePlus Ace 5 Racing (PLF110 / op60f9l1)` → **Run workflow**。
约 40–100 分钟。产物（Artifacts / Pre-release）：

- `vendor_boot_yarp_6.1.157.img`：**刷这个**
- `vendor_boot_yarp_aosp_6.1.157.img`：仅排查用，不刷

## 刷机

先解压 vbmeta：

```bash
xz -d stock/vbmeta.img.xz   # 得到 vbmeta.img（8MB，用本机原厂备份压的）
adb reboot bootloader
fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img
fastboot flash vendor_boot vendor_boot_yarp_6.1.157.img
fastboot reboot recovery
```

## 回滚

原厂备份在手机 `/sdcard/Download/DSH-Go/PLF110_backup/`：

```bash
fastboot flash vbmeta vbmeta_b.img
fastboot flash vendor_boot vendor_boot_b.img
```

也可以解压 `stock/vendor_boot-17.0.0.101.img.xz` 后刷入。
`boot`、`init_boot`、`dtbo` 全程不要动。

## 注意

- `stock/vendor_boot-17.0.0.101.img.xz` 和 `stock/vbmeta.img.xz` 来自本机 ColorOS 17.0.0.101 的原厂分区备份
- 这是预发布测试镜像；打包流程与 AVB 参数已验证，但**尚未在这台 ColorOS 17 上真机实测**
- 解密 /data 依赖 Trustonic TEE，不保证一定成功
- 若进不去 recovery：关机后按住 **音量下 + 电源** 进 fastboot，刷回原厂 vendor_boot；仍不行就用 MTK SP Flash Tool 按同版本全量固件刷回

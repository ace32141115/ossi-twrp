# TWRP 设备树 —— OnePlus PLF110（ossi / 天玑 9300）· GitHub Actions 编译

这套东西是照着**你手机上那份 OTA 的真实内容**搭的，不是套别人的模板：

| 项目 | 实测值 | 来源 |
|---|---|---|
| 机型 | OnePlus PLF110，`OP60F9L1`，代号 ossi，CN01 | OTA `META-INF/com/android/metadata` |
| 系统 | Android 17 / ColorOS 17.0.0.101，补丁 2026-09-01 | 同上 |
| 平台 | MT6989（天玑 9300），board `k6989v2_64` | `/vendor/build.prop` |
| 内核 | GKI `6.1.157-android14-11-o-ga05da223fb30`，clang 17 | 从 `boot.img` 拆出的 `Image`，35.7 MB |
| boot 头 | v4，pagesize 4096，**ramdisk 长度 0** | `boot.img` 头 |
| 分区 | boot 64 MB / init_boot 8 MB / vendor_boot 64 MB / dtbo 1.15 MB | payload 清单 |
| 模块 | vendor_boot 里 277 个 .ko（触摸 focal/ft3683g/S3910/synaptics，面板 20+ 个） | `vendor_ramdisk/lib/modules` |
| /data | f2fs + FBE `aes-256-xts:aes-256-cts:v2` + metadata 加密（keydir 在 /metadata） | `fstab.mt6989` |

关键结论：**本机没有 recovery 分区**，原厂 `boot.img` 里 ramdisk 是空的，通用 ramdisk 在 `init_boot`。
所以 TWRP = 原厂 kernel + TWRP 的 ramdisk 打进 `boot.img`（recovery-as-boot），`init_boot` 保持原样不动。
正常开机照旧走 init_boot，只有进 recovery 时才用 boot 里的 ramdisk —— 这个设计让刷 TWRP 不会影响日常开机。

## 目录

```
twrp-ossi/
├─ device/oneplus/ossi/
│  ├─ BoardConfig.mk           # 内核/分区/fstab/页大小，全部按实测填好
│  ├─ device.mk                # 拷贝 fstab 和 recovery init
│  ├─ twrp_ossi.mk             # product 配置
│  ├─ AndroidProducts.mk       # lunch 项
│  ├─ recovery.fstab           # 从原厂 fstab.mt6989 改写的 TWRP 版
│  ├─ init.recovery.mt6989.rc  # insmod 面板/触摸/充电模块
│  └─ prebuilt/kernel          # 原厂 Image（已解压，35.7 MB）
├─ stock/                      # 回滚用：boot.img / init_boot.img / vbmeta.img
└─ .github/workflows/build-twrp.yml
```

## 三步上线

1. 在 GitHub 建一个**公开**仓库（私有库每月只有 2000 分钟，编一次 Android 14.1 要 2~3 小时，烧不了几次）。
2. 把 `twrp-ossi/` 里的东西**全部**推到仓库根目录（`.github/` 要一起推，不然 Actions 里看不到 workflow）。
3. 仓库 → Actions → `build-twrp-ossi` → Run workflow。跑完在 Artifacts 里下 `boot-twrp-ossi.img`。

workflow 里已经处理了免费 runner 的两个硬伤：磁盘只有 ~70 GB（先删 dotnet/Android SDK 腾空间）、6 小时单 job 上限（超时会直接失败，看日志判断卡在 sync 还是编译）。

## 刷机

```bash
adb reboot bootloader
fastboot devices

# 解锁后一般直接刷就行；如果校验报错再加这两条
# fastboot --disable-verity --disable-verification flash vbmeta stock/vbmeta.img

fastboot flash boot boot-twrp-ossi.img
fastboot reboot
```

关机后同时按住 **音量下 + 电源** 进 recovery（`fastboot reboot recovery` 在 MTK 上不一定认）。

## 回滚

```bash
fastboot flash boot stock/boot.img
```

`init_boot` 全程不用碰，所以即使 TWRP 起不来，正常系统也是好的。真出事就 `fastboot flash boot stock/boot.img`。

## 上机前必须知道的四件事

1. **解锁**。CN 版 ColorOS 17 要申请解锁权限（深度测试），没解锁一切免谈。
2. **解密大概率不行**。`/data` 是 FBE v2 + metadata 加密，密钥在 Trustonic TEE（`ro.hardware.gatekeeper=trustonic`）里。TWRP 第一次能挂载分区、能刷机，但输入密码解 data 基本失败 —— 这是 MTK + Trustonic 的通病，不是配置写错。
3. **屏幕可能黑**。MTK 是纯 DRM 显示，没有 fb0；TWRP 的 minui 走 DRM 这条路本来就脆。面板 ko 有 20 多个，先在 `init.recovery.mt6989.rc` 里只留**实机对应的那一个**（`adb shell dmesg | grep -i lcm` 能看到型号），黑屏就先怀疑这个。
4. **16K 页**。原厂 `linker64`/`libc.so` 是 4K 对齐，说明内核按 4K 页跑，所以设备树里 `TARGET_USES_16K_PAGES := false`。如果 `adb shell getconf PAGE_SIZE` 返回 16384，就必须换 android-16 以上基线重来，14.1 编不出 16K 兼容的二进制。

## 第一次跑大概率会撞的报错

| 报错 | 改法 |
|---|---|
| `core_64_bit_only.mk: No such file` | `twrp_ossi.mk` 里换成 `core_64_bit.mk` |
| `librecovery_updater_oplus` 找不到 | 删掉 `BoardConfig.mk` 里的 `TARGET_RECOVERY_DEVICE_MODULES` |
| `bootimage` 编完没有产物 / `BOARD_USES_RECOVERY_AS_BOOT` 无效 | workflow 已内置兜底：编 `recoveryimage`，取 ramdisk 用 `mkbootimg` 重新打包成 `boot-twrp-ossi.img` |
| `TW_LOAD_VENDOR_BOOT_MODULES` 未定义 | 无害，14.1 里部分分支没这个开关，模块改由 rc 里 insmod |
| repo sync 卡死 / 爆盘 | 把 `--depth=1` 保留、去掉 cache、或分两次跑 |

出包之后优先验证顺序：**能亮屏 → 触摸能用 → 能识别 super 里的分区 → 能刷 zip → 再谈解密**。哪一步卡住，把 `adb shell dmesg | tail -50` 和 TWRP 的 `/tmp/recovery.log` 发我，按现象改。

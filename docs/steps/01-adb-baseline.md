# 01 · 连接 K50，确认原厂系统

2026-12-15　·　**已验证**

首次连接时，在 MIUI 的“设置 → 我的设备 → 全部参数与信息”中连续点击 MIUI 版本，直到提示已进入开发者模式。进入“设置 → 更多设置 → 开发者选项”，打开 USB 调试，连接电脑后在手机上确认授权。

## 在 Windows 上复查

以下命令使用 USB 连接的设备。第一次采集使用了工程上级目录的 `K50-Check.cmd`，也可以用 PowerShell 逐项读取。

```powershell
adb -d get-state
adb -d shell getprop ro.product.device
adb -d shell getprop ro.board.platform
adb -d shell getprop ro.build.version.release
adb -d shell getprop ro.build.version.incremental
adb -d shell uname -r
adb -d shell getprop ro.boot.flash.locked
adb -d shell getprop ro.boot.verifiedbootstate
adb -d shell getprop ro.boot.slot_suffix
```

## 实测结果

| 检查项 | 结果 |
| --- | --- |
| USB 连接 | `device`，ADB 已获授权 |
| 设备代号、平台 | `rubens`、`mt6895` |
| 系统 | Android 13 · `V14.0.10.0.TLNCNXM` |
| 内核 | `5.10.168-android12-9-00001-g81e7418c6466-ab10486262` |
| 启动锁、验证状态、活动槽 | `1`、`green`、`_b` |

依据为 `K50-report-19088.txt` 和后续 USB 复查。完整的分区记录见[实机基线](../baseline.md)。活动槽记录只代表采集时的状态。

**开发决定**　保留原厂 MIUI 和锁定状态。Windows 端早期曾下载小米解锁工具，没有执行解锁。读取系统信息、分析源码和离线编译均可继续。

---

[开发记录](../README.md)　|　[下一步 · 检查相机模块并尝试导出](02-camera-export.md)

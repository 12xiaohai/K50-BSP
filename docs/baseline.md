# Redmi K50 实机基线

记录日期为 2026-12-15。下表来自已有的 ADB 采集文件，只代表采集时的状态。参见[采集操作](steps/01-adb-baseline.md)和[开发记录](README.md)。

| 项目 | 记录值 |
| --- | --- |
| 设备代号 / 平台 | `rubens` / `mt6895` |
| 系统版本 | Android 13，MIUI `V14.0.10.0.TLNCNXM` |
| 内核 release | `5.10.168-android12-9-00001-g81e7418c6466-ab10486262` |
| 启动状态 | `ro.boot.flash.locked=1`，`ro.boot.verifiedbootstate=green` |
| 采集时活动槽 | `_b` |
| 已观察到的分区名 | `boot_a/b`、`dtbo_a/b`、`vendor_boot_a/b`、`super` |
| 模块路径 | `/vendor/lib/modules` 指向 `/vendor_dlkm/lib/modules` |
| 挂载文件系统 | `vendor_dlkm` 和 `odm_dlkm` 均为 EROFS |

## 相机模块

从导出的 `/proc/modules` 前四列可得到以下使用关系。箭头由使用方指向被引用模块，不能据此推断完整的相机调用顺序。

```text
mtk_cam_isp -> imgsensor -> imgsensor_glue
mtk_cam_isp -> v4l2_fwnode
imgsensor   -> v4l2_fwnode
```

还观察到 `mtk_cam_plat_mt6895`、`mtk_cam_plat_util`、`camera_eeprom` 和 `mtk_ccu` 已加载。相机服务报告 5 个设备。[公开源码](steps/09-camera-kbuild.md)中已找到 V4L2 子驱动配置。实机固件中的具体实现、物理传感器数量与型号、HAL 类型仍待验证。

## 证据边界

ADB 列表显示 `imgsensor.ko` 和 `imgsensor-glue.ko`。导出这两个文件及 `modules.dep`、`modules.load` 时都返回 `Permission denied`。现有资料不能证明已取得模块二进制，也不能证明参考练习中的 HI1634Q 用于 K50。

原始资料在仓库外的上级目录，文件名为 `K50-report-19088.txt` 及 `K50-Camera-20029-16633/` 中的 `build.txt`、`modules.txt`、`camera-summary.txt` 和 `pull.log`。克隆仓库不会复制这些原始资料。

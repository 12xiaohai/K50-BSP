# 02 · 检查相机模块并尝试导出

2026-12-15　·　**部分完成**

目标是确认系统从哪里装载相机模块，以及能否取得二进制文件。Windows 端执行过 `K50-Camera-Export.cmd`，原始输出保存在仓库外的 `K50-Camera-20029-16633/`。

## 1. 查目录和已加载模块

```powershell
adb -d shell "ls -ld /vendor/lib/modules /vendor_dlkm/lib/modules"
adb -d shell "ls /vendor/lib/modules | grep -E 'imgsensor|mtk-cam'"
adb -d shell "cat /proc/modules | cut -d ' ' -f 1-4 | grep -E '^(imgsensor|mtk_cam_isp|v4l2_fwnode) '"
adb -d shell "cat /proc/modules | cut -d ' ' -f 1-4 | grep '^imgsensor_glue '"
```

`/vendor/lib/modules` 指向 `/vendor_dlkm/lib/modules`。`modules.txt` 中有以下行。

```text
imgsensor 299008 5 mtk_cam_isp,
imgsensor_glue 16384 1 imgsensor,
v4l2_fwnode 24576 2 mtk_cam_isp,imgsensor,
```

第四列列出引用本模块的模块名。因此 `mtk_cam_isp` 引用了 `imgsensor`，后者引用了 `imgsensor_glue`。这个列表不描述函数调用顺序。

## 2. 尝试复制模块

原脚本逐个执行 `adb pull`。下面是从工程根目录复查单个文件的命令。

```powershell
adb -d pull /vendor_dlkm/lib/modules/imgsensor.ko modules/vendor_dlkm/
```

`pull.log` 显示 `imgsensor.ko`、`imgsensor-glue.ko`、`modules.dep` 和 `modules.load` 均返回 `Permission denied`。ADB 能列出文件名，未获得文件内容。导出包里没有可分析的原厂模块。

`camera-summary.txt` 报告 `Number of camera devices: 5`。这不能直接换算成五颗物理传感器，也不能据此判断模组型号。

## 3. 后续处理

先从公开源码分析驱动的组织方式。后续按[原厂固件分析计划](../firmware.md)提取相同 MIUI 版本的模块，再对比二进制依赖。

---

[开发记录](../README.md)　|　[上一步](01-adb-baseline.md)　|　[下一步 · 创建独立工程和本地 Git 仓库](03-workspace.md)

# 09 · 从 defconfig 追到 imgsensor.ko

2026-12-15　·　**源码已核对**

**问题**　配置里有 `CONFIG_MTK_IMGSENSOR=n`，为什么还可以看到 `imgsensor.ko`？

本次阅读的 [MiCode 源码](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/270b84910b941bf75490fccdb5fb2b3021dd7cbf) 同时提供传统和 V4L2 两条构建路径。以下行号均以这次提交为准。

## 1. 从板级配置找到入口

```bash
cd ~/Desktop/K50-BSP/kernel/rubens-s-oss
cfg=arch/arm64/configs/mikrn_rubens_defconfig
mtk=drivers/misc/mediatek
cam=$mtk/imgsensor/src-v4l2
grep -nE '^CONFIG_(CUSTOM_KERNEL_IMGSENSOR|MTK_IMGSENSOR|MTK_V4L2_IMGSENSOR)=' "$cfg"
grep -n 'imgsensor/' "$mtk/Makefile"
grep -A4 '^config MTK_V4L2_IMGSENSOR' "$mtk/imgsensor/Kconfig"
```

| 配置行 | 配置值 | 在上层 Makefile 中的作用 |
| --- | --- | --- |
| 198 | `CONFIG_CUSTOM_KERNEL_IMGSENSOR` | 给驱动 Makefile 提供候选名称列表 |
| 199 | `CONFIG_MTK_IMGSENSOR=n` | 第 47 行对应的 `imgsensor/src/` 路径关闭 |
| 524 | `CONFIG_MTK_V4L2_IMGSENSOR=m` | 第 48 行选择 `imgsensor/src-v4l2/`，构建为模块 |

因此只查老选项会漏掉 V4L2 驱动。编译前还需在最终生成的 `.config` 中核对这些选项。

## 2. 查候选列表与对象文件

继续在上一个终端执行。

```bash
grep -nE 'FILTER_DRV|subdrv.mk|IMGSENSOR_SUBDRVS|CONFIG_MTK_V4L2_IMGSENSOR' "$cam/Makefile"
ls -d "$cam"/common/rubens*/
cat "$cam/common/rubensimx582_mipi_raw/subdrv.mk"
```

本次归档里，以下四个目录均含 `subdrv.mk` 和对应的 `*_Sensor.c`。

| 配置中的子驱动名 | 传感器 |
| --- | --- |
| `rubensimx582_mipi_raw` | IMX582 |
| `rubenss5k4h7_mipi_raw` | S5K4H7 |
| `rubensgc02m1_mipi_raw` | GC02M1 |
| `rubensimx596_mipi_raw` | IMX596 |

## 3. 对照 Makefile 阅读

| 位置 | 实际作用 |
| --- | --- |
| `src-v4l2/Makefile:20–52` | 先列出适配层对象，再按配置中的名字查找项目和公共驱动目录 |
| `Makefile:68–79` | 对公共目录命中的条目，包含对应的 `subdrv.mk` |
| `common/rubensimx582_mipi_raw/subdrv.mk:4–5` | 将 `rubensimx582mipiraw_Sensor.o` 追加到 `imgsensor-objs` |
| `Makefile:101–103` | 用选中的子驱动生成 `IMGSENSOR_SUBDRVS` 宏，供适配层建立候选表 |
| `Makefile:109–110` | 声明 `imgsensor-glue/` 与 `imgsensor.o` 的构建目标 |

**结论**　如果最终配置保留上述选项并选中该子驱动，IMX582 的对象代码会随其他对象一起链接到 `imgsensor.ko`。这解释了为什么通常找不到单独的 `imx582.ko`。当前没有本地编译产物，实机加载的模块内容仍待离线比对。

---

[开发记录](../README.md)　|　[上一步](08-kernel-import.md)　|　[下一步 · 跟踪 IMX582 的识别过程](10-imx582-probe.md)

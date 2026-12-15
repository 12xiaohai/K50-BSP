# 14 · 构建 K50 的 V4L2 相机模块 imgsensor.ko

## 目标和输入

在 Ubuntu 22.04 x86_64 的 `~/Desktop/K50-BSP` 中，从第 13 步的单个 IMX582 目标文件继续，检查最终相机模块包含哪些传感器，以及它调用的符号由谁提供。日期以 Ubuntu 本机为准。

- MiCode `270b84910b941bf75490fccdb5fb2b3021dd7cbf`，内核 5.10.66。Android Clang r416183b，ThinLTO 和 CFI 开启。
- 第 13 步的内核目录为 `out/kernel/rubens.xLiuLvdY`。启动前核对 Image 的 SHA-256，结果为 `a617b87fa84853a7d9e167296f9fbacedf80000e6edb52133ba6c98795181204`。
- 复用 `.config` 和 `vmlinux.symvers`，用原内核的 release 生成模块版本字符串，并比较配置与 `include/generated/utsrelease.h`。每次都创建单独的模块目录，避免覆盖内核输出。

## 从源文件到模块

1. `drivers/misc/mediatek/imgsensor/src-v4l2/Makefile` 根据 `CONFIG_CUSTOM_KERNEL_IMGSENSOR` 选择各目录的 `subdrv.mk`。传感器对象、适配层和帧同步代码合入 imgsensor。胶水层 imgsensor-glue 是单独的模块。
2. 用 `make modules_prepare` 准备生成头文件和工具。单独准备头文件不能代替原内核的导出符号表。
3. 将相机和依赖模块的 `.ko` 目标一起交给 Kbuild。由 `scripts/Makefile.modpost` 校验导入符号、生成依赖信息，再由模块链接阶段生成 ELF 文件。没有开启允许缺失符号的选项。
4. 最终的 `imgsensor.ko` 应当是 AArch64 ELF64 可重定位文件。用 `llvm-nm` 查找四个入口，再把强未定义符号与这次的 `Module.symvers` 对照。模块引用内核导出函数时会有 U 类型的符号，关键是能找到提供者。

## 复现

```bash
cd ~/Desktop/K50-BSP
JOBS=4 bash scripts/build-imgsensor.sh out/kernel/rubens.xLiuLvdY
```

换用其他输出目录时，传入对应内核的构建目录。查看[构建脚本](../../scripts/build-imgsensor.sh)了解具体 Kbuild 目标和检查项。

## 验证边界

本步骤只做离线编译和静态核对。真机运行的是 5.10.168，未验证 ABI、签名、实际传感器型号、相机出图或模块加载。不要把学习产物安装到原厂系统。

[开发记录](../README.md)　|　[上一步](13-rubens-build.md)

## 2026-12-16 · 已验证

imgsensor.ko 通过架构、版本、依赖和四个子驱动入口检查。脚本退出码 `0`，完整日志 `out/modules/step14-20261215191501.log`。

- `.config` SHA-256 为 `f0d34ad5f6a3adc78daedd3aeece068208bd8d9270b11b318e419b9c167f3800`。
- `vmlinux.symvers` SHA-256 为 `b125b7bf023c0ae1c8b880be3ae4319692481b2ba2456d5e3ad5ed6f4b7ead9e`。

```text
Output: out/modules/imgsensor.gq4ZP0vQ
Kernel release: 5.10.66-g71038d6d2df3-dirty
Target: drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor.ko
Target: drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor-glue/imgsensor-glue.ko
Target: drivers/media/v4l2-core/v4l2-fwnode.ko
Target: drivers/remoteproc/mtk_ccu.ko
Target: drivers/memory/mtk-smi.ko
Target: drivers/misc/mediatek/mtk-interconnect/mtk-icc-core.ko
Target: drivers/misc/mediatek/aee/aed/aee_aed.ko
Target: drivers/misc/mediatek/aee/mrdump/mrdump.ko
common_drv : rubensimx582_mipi_raw rubenss5k4h7_mipi_raw rubensgc02m1_mipi_raw rubensimx596_mipi_raw
  MODPOST modules-only.symvers
  LD [M]  drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor.ko
  Class:                             ELF64
  Type:                              REL (Relocatable file)
  Machine:                           AArch64
[    3d] license=GPL v2
[    4c] vermagic=5.10.66-g71038d6d2df3-dirty SMP preempt mod_unload modversions aarch64
[    9c] name=imgsensor
[    b4] depends=imgsensor-glue,mtk_ccu,v4l2-fwnode
0000000000008a68 R rubensimx582_mipi_raw_entry
000000000000a350 R rubenss5k4h7_mipi_raw_entry
000000000000a8e8 R rubensgc02m1_mipi_raw_entry
000000000000ad80 R rubensimx596_mipi_raw_entry
0000000000000000 T init_module
000000000001d5f8 T init_module.cfi_jt
Resolved imports: 86
      1 drivers/media/v4l2-core/v4l2-fwnode
      1 drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor-glue/imgsensor-glue
      1 drivers/remoteproc/mtk_ccu
     83 vmlinux
Module bytes: 4171192
3e1ba2c4e65dee204c3d87ec643f2c4a4cfee97f08cac1c957d921b5b0fc35c4  drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor.ko
PASS imgsensor.ko
```

### 手工复查

```bash
cd ~/Desktop/K50-BSP
export PATH="$PWD/toolchain/clang-r416183b/bin:$PATH"
cd out/modules/imgsensor.gq4ZP0vQ
ko=drivers/misc/mediatek/imgsensor/src-v4l2/imgsensor.ko
sha256sum -c imgsensor.sha256
llvm-readelf -h "$ko"
llvm-readelf -p .modinfo "$ko"
llvm-nm --defined-only "$ko" | grep -E 'rubens.*_entry| init_module'
grep -E 'v4l2_fwnode_endpoint_parse|mtk_ccu_rproc_ipc_send|query_external_subdrv_entry' providers.txt
```

`providers.txt` 每行给出一个符号及其提供者。`vmlinux` 表示内核内置实现，其他路径表示参与本次构建的模块。这里的符号表仅覆盖这组目标。下一步可以从传感器入口表跟踪到注册和探测路径。

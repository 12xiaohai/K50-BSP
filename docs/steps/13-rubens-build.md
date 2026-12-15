# 13 · 合并 K50 板级配置并试编译 ARM64 内核

## 目标与输入

在 Ubuntu 22.04 的 `~/Desktop/K50-BSP` 中验证内核启动代码、IMX582 子驱动与 ARM64 Image 能否构建。使用第 8 步导入的小米 `270b8491` 内核快照（5.10.66）。实机版本为 5.10.168，编译结果只用于学习。

## MTK 的构建入口

1. `Android.mk` 调用 `scripts/gen_build_config.py` 生成构建参数，再调用 Android 内核工作区的 `build/build.sh`。本次只有公开内核树，使用树内 Kbuild 复现配置和编译阶段。
2. `build.config.common` 指向 Android 12 的 Clang r416183b。`build.config.mtk.aarch64` 指定 ARM64、LLVM、集成汇编器和两个交叉工具前缀。
3. 两份 rubens 板级文件都有相机配置。沿用第 9 步的 `mikrn_rubens_defconfig`，它还设定了产品名。参考生成脚本的 user 模式，用 `gki_defconfig` 打底，后叠加板级片段。不附加 eng、userdebug、factory 或未提供的厂商覆盖文件。
4. `merge_config.sh -m` 只合并文本。`make olddefconfig` 会按 Kconfig 依赖重新求值。最终检查的是输出目录中的 `.config`，包括 MTK V4L2 模块、四个传感器名称和传统路径的状态。

## 复现

从 [AOSP Android 12 预编译目录](https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+/refs/heads/android12-release/clang-r416183b/) 取得 [工具链压缩包](https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/heads/android12-release/clang-r416183b.tar.gz)。本次在 Windows 计算内容对应的 Git 树，得到 `0371af7084838ed58c742cbe37dcbbf83a7167b2`，与 AOSP 一致。以下 SHA-256 对应这次保存的归档，重新打包时压缩字节可能不同。

```bash
cd ~/Desktop/K50-BSP
archive=/mnt/hgfs/share/k50-clang-r416183b-0371af70.tar.gz
digest=f4ab24f2051ea82e8d82f7636a41f9ac7d5e42d8fa0b7869b7caaff680d2d28a
# 首次解压时使用空目录。已安装可直接从下面的构建命令开始。
printf '%s  %s\n' "$digest" "$archive" | sha256sum -c - &&
  mkdir toolchain/clang-r416183b &&
  tar -xzf "$archive" --no-same-owner -C toolchain/clang-r416183b
```

[构建脚本](../../scripts/build-rubens.sh) 使用独立输出目录。先检查配置，再编译启动代码和驱动对象，最后构建 Image。只需前两阶段时，把最后一个参数改成 `config` 或 `objects`。

```bash
cd ~/Desktop/K50-BSP
JOBS=4 bash scripts/build-rubens.sh image
```

每次查看脚本打印的 `Output`。可对比其中的 `requested.config`、`.config` 和 `selected.txt`。用 `llvm-readelf` 检查启动汇编对象架构，用 `llvm-nm` 检查 C 对象符号。开启完整 LTO 时 C 对象可能是 LLVM 位码。

## 验证范围

单个传感器对象通过，只能证明该源文件能参与编译。完整 `imgsensor.ko`、外置模块、ABI、Android 启动镜像和真机启动均待验证。未对手机执行操作。

[开发记录](../README.md)　|　[上一步](12-ubuntu-primary.md)

## 2026-12-16 · 部分完成

内核与 IMX582 对象通过，Image 未完成。本次脚本退出码为 `2`。

```text
Android (7284624, based on r416183b) clang version 12.0.5 (https://android.googlesource.com/toolchain/llvm-project c935d99d7cf2016289302412d708641d52d2f7ee)
LLD 12.0.5 (/buildbot/src/android/llvm-toolchain/out/llvm-project/lld c935d99d7cf2016289302412d708641d52d2f7ee) (compatible with GNU linkers)
Output: out/kernel/rubens.Vmuzwtue
Kbuild: olddefconfig
CONFIG_CC_VERSION_TEXT="Android (7284624, based on r416183b) clang version 12.0.5 (https://android.googlesource.com/toolchain/llvm-project c935d99d7cf2016289302412d708641d52d2f7ee)"
CONFIG_ARM64=y
CONFIG_ARCH_MEDIATEK=y
CONFIG_TARGET_PRODUCT_RUBENS=y
CONFIG_LTO_CLANG_FULL=y
CONFIG_CFI_CLANG=y
CONFIG_MODULES=y
# CONFIG_MTK_IMGSENSOR is not set
CONFIG_CUSTOM_KERNEL_IMGSENSOR="rubensimx582_mipi_raw rubenss5k4h7_mipi_raw rubensgc02m1_mipi_raw rubensimx596_mipi_raw"
CONFIG_MTK_V4L2_IMGSENSOR=m
CONFIG_BUILD_PRODUCT_NAME="rubens"
PASS config
Kbuild: prepare
Kbuild: arch/arm64/kernel/head.o init/main.o
arch/arm64/kernel/head.o: ELF 64-bit LSB relocatable, ARM aarch64, version 1 (SYSV), not stripped
init/main.o:              LLVM IR bitcode
  Machine:                           AArch64
---------------- T start_kernel
PASS core
Kbuild: drivers/misc/mediatek/imgsensor/src-v4l2/common/rubensimx582_mipi_raw/rubensimx582mipiraw_Sensor.o
drivers/misc/mediatek/imgsensor/src-v4l2/common/rubensimx582_mipi_raw/rubensimx582mipiraw_Sensor.o: LLVM IR bitcode
---------------- D rubensimx582_mipi_raw_entry
PASS imx582
Kbuild: Image
make[1]: *** [~/Desktop/K50-BSP/kernel/rubens-s-oss/Makefile:1276: vmlinux] Error 143
make: *** [Makefile:185: __sub-make] Error 2
```

下一步检查最后一个 Kbuild 目标对应的日志，先处理第一处失败，再在独立输出目录复试。

### SSH 会话中断后的复查

首次会话在 `LTO vmlinux.o` 阶段停止回传，未获得退出码。原日志为 `out/kernel/step13-20261215175420.log`。重新检查 Git 和编译进程后，在原来的输出目录中增量执行 `make Image`。保留原配置及工具链，复查日志为 `out/kernel/step13-retry-20261215184001.log`。

```bash
cd ~/Desktop/K50-BSP
export PATH="$PWD/toolchain/clang-r416183b/bin:$PATH"
make -C kernel/rubens-s-oss O="$PWD/out/kernel/rubens.Vmuzwtue" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi- -j4 Image
```

## 2026-12-16 · ThinLTO 复试 · 已验证

Full LTO 链接时，ld.lld 驻留内存约 12.6 GiB，虚拟机可用内存降到约 100 MiB，Swap 剩余为 0。复查进程、输出目录和内存后，主动停止本次 Full LTO 链接。保留原目录和日志，使用相同工具链和板级片段，在新目录中改用 ThinLTO，检查 CFI 仍然开启。原构建选项保留为默认值。日期按虚拟机本地时间记录。

```bash
cd ~/Desktop/K50-BSP
RUBENS_LTO=thin JOBS=5 bash scripts/build-rubens.sh image
```

ThinLTO 生成 ARM64 Image，Full LTO 未完成。退出码 0，日志为 `out/kernel/step13-thin-20261215185419.log`。

```text
Output: out/kernel/rubens.xLiuLvdY
CONFIG_TARGET_PRODUCT_RUBENS=y
CONFIG_LTO_CLANG_THIN=y
CONFIG_CFI_CLANG=y
CONFIG_MTK_V4L2_IMGSENSOR=m
PASS config
  Machine:                           AArch64
PASS core
PASS imx582
  Machine:                           AArch64
Image bytes 47120124 magic 41524d64
a617b87fa84853a7d9e167296f9fbacedf80000e6edb52133ba6c98795181204  arch/arm64/boot/Image
PASS Image
```

对比两次实际生成的 .config，变化如下。

```text
LTO_CLANG_FULL y -> n
 LTO_CLANG_THIN n -> y
```

已复核 vmlinux 的 AArch64 架构、Image 头部偏移 56 的标识和 SHA-256。此次只验证学习用内核镜像，未打包 boot.img 或进行实机验证。

[下一步 · 构建相机模块](14-imgsensor-module.md)

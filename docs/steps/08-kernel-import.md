# 08 · 把源码导入 Ubuntu 工程

2026-12-15　·　**已验证**

在 Ubuntu 工程根目录执行。此步骤已完成，重新阅读源码时直接跳到“复查”。

```bash
cd ~/Desktop/K50-BSP
bash /mnt/hgfs/share/prepare-rubens-270b8491.sh
```

## 导入过程

1. 脚本检查当前工程位置和 Git 忽略规则。
2. 首次导入时，脚本用内置 SHA-256 检查同目录的源码包，在 `kernel/` 下创建临时目录并解压。
3. 找到板级配置后写入 `.micode-source-revision`，将临时目录改名为 `kernel/rubens-s-oss/`。
4. 脚本读取版本和相机配置，检查四个子驱动的源文件，最后检查主机工具。它不会安装软件包或操作手机。

## Ubuntu 终端实测摘录

```text
/mnt/hgfs/share/rubens-270b8491.tar.gz: OK
VERSION = 5
PATCHLEVEL = 10
SUBLEVEL = 66
BRANCH=android12-5.10
CLANG_PREBUILT_BIN=prebuilts-master/clang/host/linux-x86/clang-r416183b/bin
CONFIG_MTK_V4L2_IMGSENSOR=m
OK: 4 rubens sensor drivers found. Source inspection only.
Missing host tool: clang
Missing host tool: ld.lld
Missing host tool: llvm-ar
Missing host tool: dtc
No packages installed. No device operations performed.
```

## 复查

```bash
cd ~/Desktop/K50-BSP/kernel/rubens-s-oss
cat .micode-source-revision
head -n 5 Makefile
grep -E '^(BRANCH|CLANG_PREBUILT_BIN)=' build.config.common
ls -d drivers/misc/mediatek/imgsensor/src-v4l2/common/rubens*/
```

再次运行导入脚本时，若提交标记匹配，脚本复用现有目录并保留本地修改。标记只记录导入来源，无法证明解压后每个文件都没有改动。

## 版本对照

| 运行或研究对象 | 版本 | 用途 |
| --- | --- | --- |
| Ubuntu 虚拟机 | 6.8.0-138-generic | 运行编译工具 |
| MiCode 源码 | 5.10.66，android12-5.10 | 学习 ARM64 内核和 MTK 驱动 |
| K50 原厂系统 | 5.10.168，Android 13 | 对照实机状态 |

导入通过，四项缺失工具单独跟进。尚无证据证明这个源码版本的产物可以替换原厂驱动。

---

[开发记录](../README.md)　|　[上一步](07-kernel-archive.md)　|　[下一步 · 从 defconfig 追到 imgsensor.ko](09-camera-kbuild.md)

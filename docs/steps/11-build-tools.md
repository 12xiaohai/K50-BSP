# 11 · 安装并验证编译工具

2026-12-15　·　**待执行**

**起点**　[源码导入](08-kernel-import.md)已通过，Ubuntu 终端报告缺少以下四条命令。下列安装和测试尚无执行记录。

| 缺少命令 | Ubuntu 软件包 | 用途 |
| --- | --- | --- |
| `clang` | `clang` | 编译 C 源码 |
| `ld.lld` | `lld` | 链接目标文件 |
| `llvm-ar` | `llvm` | 归档目标文件 |
| `dtc` | `device-tree-compiler` | 编译设备树 |

## 1. 补齐 Ubuntu 22.04 工具

在 Ubuntu 终端中先执行 `sudo apt update`。确认软件源更新成功后再安装。

```bash
sudo apt update
sudo apt install clang lld llvm device-tree-compiler \
  libssl-dev libelf-dev libncurses-dev dwarves \
  gcc-aarch64-linux-gnu gcc-arm-linux-gnueabi cpio rsync
```

若 APT 下载失败，记录报错的软件源、包名和第一条错误。之前的 GitHub TLS 报错不能直接证明 Ubuntu 软件源也不可用。

## 2. 检查安装结果

```bash
cd ~/Desktop/K50-BSP
clang --version
ld.lld --version
llvm-ar --version
dtc --version
aarch64-linux-gnu-gcc --version
arm-linux-gnueabi-gcc --version
bash /mnt/hgfs/share/prepare-rubens-270b8491.sh
```

通过条件是各工具可打印版本，上次缺失的四条命令不再出现在 `Missing host tool` 中。已有导入标记时，脚本复用本地源码。

## 3. 试编译一个 ARM64 目标文件

这是一次工具检查，输出只写到 Git 忽略的 `out/`。下面的命令不编译内核，也不连接手机。

```bash
cd ~/Desktop/K50-BSP
mkdir -p out/toolcheck
printf 'int rubens_test(void) { return 0; }\n' |
  clang --target=aarch64-linux-gnu -ffreestanding -c -x c - \
  -o out/toolcheck/rubens-test.o &&
  LC_ALL=C llvm-readelf -h out/toolcheck/rubens-test.o | grep -E 'Class:|Machine:'
```

预期看到 `ELF64` 和 `AArch64`。这说明 Clang 能生成 ARM64 目标文件。小米的 `build.config.common` 指向 `clang-r416183b`，还需要核对正式内核构建所需的 Android 工具链和脚本。

## 4. 执行后补记

| 日期 | 软件版本与关键输出 | 首个错误及处理 | 结论 |
| --- | --- | --- | --- |
| 待填 | 待填 | 待填 | 待验收 |

下一个开发步骤是确认构建入口和所需的基础配置，再生成并检查最终 `.config`。

---

[开发记录](../README.md)　|　[上一步](10-imx582-probe.md)

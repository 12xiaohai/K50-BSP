# 11 · 安装并验证编译工具

2026-12-15　·　**已验证**

**结果**　Ubuntu 报告 `PASS step=11`。ARM64 目标文件编译、归档、链接和设备树转换均通过。此次未编译内核或刷写手机。

**起点**　[源码导入](08-kernel-import.md)已通过，Ubuntu 终端报告缺少以下四条命令。本次使用[环境配置脚本](../../scripts/setup-ubuntu.sh)检查已安装包并补齐依赖。下文保留手工复查方法。

| 缺少命令 | Ubuntu 软件包 | 用途 |
| --- | --- | --- |
| `clang` | `clang` | 编译 C 源码 |
| `ld.lld` | `lld` | 链接目标文件 |
| `llvm-ar` | `llvm` | 归档目标文件 |
| `dtc` | `device-tree-compiler` | 编译设备树 |

## 1. 补齐 Ubuntu 22.04 工具

### 使用脚本

在 Ubuntu 终端用普通用户执行下列命令。脚本按需使用 sudo 安装软件包，不操作手机。结果和测试文件保存在本机的 `out/toolcheck/`。

```bash
cd ~/Desktop/K50-BSP
bash scripts/setup-ubuntu.sh
```

### 手工操作

也可以在 Ubuntu 终端中先执行 `sudo apt update`。确认软件源更新成功后再安装。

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

通过条件是各工具可打印版本，上次缺失的四条命令不再出现在 `Missing host tool` 中。已有导入标记时，导入脚本复用本地源码。如果共享目录未挂载，可跳过最后一行，改用配置脚本进行检查。

## 3. 试编译一个 ARM64 目标文件

这是一次工具检查，输出只写到 Git 忽略的 `out/`。下面给出手工复现的最小命令。配置脚本还会创建静态库、用 LLD 重定位链接，并将一个最小的 DTS 编译为 DTB 后再还原为 DTS。整个过程不连接手机。

```bash
cd ~/Desktop/K50-BSP
mkdir -p out/toolcheck
printf 'int rubens_test(void) { return 0; }\n' |
  clang --target=aarch64-linux-gnu -ffreestanding -c -x c - \
  -o out/toolcheck/rubens-test.o &&
  LC_ALL=C llvm-readelf -h out/toolcheck/rubens-test.o | grep -E 'Class:|Machine:'
```

预期看到 `ELF64` 和 `AArch64`。这说明 Clang 能生成 ARM64 目标文件。小米的 `build.config.common` 指向 `clang-r416183b`，还需要核对正式内核构建所需的 Android 工具链和脚本。

## 4. 连接与复试记录

### 2026-12-15 · 登录和预检

Windows 端用 VMware Tools 核对正在运行的虚拟机地址，然后用 OpenSSH 连接。非交互式登录返回 `Permission denied (publickey,password)`。改为在本机交互式窗口完成认证，未修改 SSH 配置。

Ubuntu 返回 `ubuntu 22.04 x86_64 6.8.0-138-generic`。当时虚拟机里的工程是 `474bcbe`，目录检查通过，MiCode 源码标记和板级配置均存在。检查软件包时还发现几个开发依赖缺失，共需补齐以下八项。

```text
clang lld llvm device-tree-compiler libelf-dev dwarves
gcc-aarch64-linux-gnu gcc-arm-linux-gnueabi
```

### 2026-12-15 · APT 下载失败

首次 SSH 任务在安装阶段返回 100。加入错误摘要后复试，发现虚拟机访问清华镜像的 HTTP 和 HTTPS 请求均失败。APT 提示 `Failed to fetch`，即使更新索引的退出码为 0，安装仍可能失败。判断是否解决时要看实际安装与编译测试结果。

### 2026-12-15 · 检查多架构依赖

切换临时源后，Ubuntu 官方索引更新完成。第一版临时源只指定了 `amd64`，APT 随后报错。

```text
libcrypt1:i386 : Depends: libc6:i386 (>= 2.25) but it is not installable
E: Error, pkgProblemResolver::Resolve generated breaks, this may be caused by held packages.
```

这个错误本身不能证明有软件包被锁定。先核对虚拟机的本机与外来架构，以及两个版本的候选包。

```bash
dpkg --print-architecture
dpkg --print-foreign-architectures
apt-cache policy libc6:amd64 libc6:i386 libcrypt1:i386
```

修订后的临时源不再限定 `amd64`，让 APT 使用已配置的架构。安装命令保留 `--no-remove`，不以卸载现有 32 位库解决冲突。临时源通过 Ubuntu 存档密钥环验证签名，不覆盖系统的软件源文件。

### 2026-12-15 · 使用会话内代理

Windows 已能通过本机代理访问 Ubuntu 官方源和阿里云镜像。经确认后，通过 SSH 给虚拟机提供临时的本机回环端口，配置脚本仅为本次 APT 调用传入代理地址。Ubuntu 使用独立索引目录，SSH 退出时端口转发结束。这个选项不改变 Git 的联网方式。

Ubuntu 中的工程还在 `474bcbe`。本次通过 VMware 共享目录传递脚本，Windows 和 Ubuntu 两端用 SHA-256 校验同一份内容，再用普通用户执行。安装和测试过程可在 `out/toolcheck/` 中复查，APT 输出保留在 Ubuntu，传回的报告只包含阶段、工具版本、测试结果和错误摘要。

临时代理连通后，虚拟机长时间停留在索引下载阶段。Windows 对同一个 Jammy 软件包索引的抽样测速结果为阿里云约 26 KiB/s、Ubuntu 官方源约 550 KiB/s。结束仍在更新索引的这次连接后，改用现有 APT 索引离线安装。

### 2026-12-15 · 借用 Windows 下载，回到 Ubuntu 安装

1. 在虚拟机用 `apt-get --print-uris --download-only --no-install-recommends --no-remove` 解析前述八个目标包。从 `apt-cache show` 取对应版本的文件名、大小和 SHA-256。共需 56 个包，约 112.7 MiB。
2. 仅将下载清单传入共享目录 `k50-debs-11/`。Windows 并行下载，先取得 52 个包，再通过快照和备用镜像补齐当前镜像缺少的 `libc6-i386`、两套交叉 binutils 和 `libelf-dev`。所有文件均需匹配虚拟机原先记录的大小和 SHA-256。
3. Ubuntu 将包复制到独立的本地 APT 缓存，再次对照内存中的原始索引摘要。实际输出为 `Verified 56/56 packages`。
4. 安装时显式指定这份缓存，使用 `--no-download` 禁止 APT 重新下载，保留 `--no-remove`。随后运行工具检查、ARM64 试编译和设备树转换测试。

## 5. Ubuntu 验收结果

| 工具 | 安装后实测版本 |
| --- | --- |
| Clang、LLD、llvm-ar、llvm-readelf | 14.0.0 |
| DTC | 1.6.1 |
| aarch64-linux-gnu-gcc、arm-linux-gnueabi-gcc | 11.4.0 |
| GNU Make、Flex、Bison | 4.3、2.6.4、3.8.2 |
| bc、pahole | 1.07.1、1.25 |

本次测试产物位于虚拟机工程的 `out/toolcheck/arm64.asfVZ0fJ/`。每次运行会新建输出目录，具体以当次的 `Outputs` 行为准。

```text
Offline install completed
All requested packages already present
rubens-test.o: ELF64 AArch64
linked.o: ELF64 AArch64
DTC round trip: OK
Outputs: out/toolcheck/arm64.asfVZ0fJ
PASS step=11
```

可在 Ubuntu 直接复查这次的产物。

```bash
cd ~/Desktop/K50-BSP/out/toolcheck/arm64.asfVZ0fJ
llvm-readelf -h rubens-test.o linked.o | grep -E 'File:|Class:|Machine:'
llvm-ar t librubens.a
cat test.dts
```

下一步是核对小米构建配置指定的 Android Clang `r416183b` 和内核构建入口，再生成并检查最终 `.config`。本次通过的是 Ubuntu 通用工具链测试，未验证 Android 内核构建或真机兼容性。

---

[开发记录](../README.md)　|　[上一步](10-imx582-probe.md)

[下一步 · 切换到 Ubuntu 主工作区](12-ubuntu-primary.md)

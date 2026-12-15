# K50 BSP 开发记录

**2026-12-16 · 当前进度**　[第 14 步](steps/14-imgsensor-module.md) imgsensor.ko 通过架构、版本、依赖和四个子驱动入口检查。

目标是在保留原厂 MIUI 的条件下学习 MT6895 内核和 Camera 驱动。实机内核为 **5.10.168**，本次公开源码为 **5.10.66**。目前已完成实机只读采集、源码分析和基础工具链验证，模块进度见第 14 步，未解锁或刷机。

## 按开发顺序阅读

| 步骤 | 操作 | 状态 | 结果 |
| --- | --- | --- | --- |
| 01 | [连接 K50，确认原厂系统](steps/01-adb-baseline.md) | 已验证 | 确认 rubens、MT6895、MIUI 版本和启动状态 |
| 02 | [检查相机模块并尝试导出](steps/02-camera-export.md) | 部分完成 | 确认模块已加载，读取四个文件时权限不足 |
| 03 | [创建独立工程和本地 Git 仓库](steps/03-workspace.md) | 已验证 | 工作区检查通过，首次提交为 `7acfcbb` |
| 04 | [合并远端许可证并首次推送](steps/04-github.md) | 已验证 | 推送时两端的 `main` 均指向 `474bcbe` |
| 05 | [在 Ubuntu 离线克隆工程](steps/05-ubuntu-clone.md) | 已验证 | 从共享目录导入 Git 历史，保留 GitHub 远端 |
| 06 | [检查 Ubuntu 环境与 GitHub 连接](steps/06-ubuntu-check.md) | 部分完成 | 33 个目录通过检查，GitHub TLS 连接仍失败 |
| 07 | [取得并校验小米内核源码包](steps/07-kernel-archive.md) | 已验证 | 锁定 MiCode 提交 `270b8491`，校验共享副本 |
| 08 | [把源码导入 Ubuntu 工程](steps/08-kernel-import.md) | 已验证 | 源码为 5.10.66，已找到四组传感器源文件 |
| 09 | [从 defconfig 追到 imgsensor.ko](steps/09-camera-kbuild.md) | 源码已核对 | 查明 V4L2 配置和子驱动对象的组合方式 |
| 10 | [跟踪 IMX582 的识别过程](steps/10-imx582-probe.md) | 源码已核对 | 定位 `get_id` 回调和预期 ID `0x0582` |
| 11 | [安装并验证编译工具](steps/11-build-tools.md) | 已验证 | 56 个包校验通过，Clang 14 输出 ARM64 ELF，DTC 1.6.1 往返转换通过 |
| 12 | [切换到 Ubuntu 主工作区](steps/12-ubuntu-primary.md) | 已验证 | 已合入第 11 步，重新验证源码、工具链和 AArch64 链接产物 |
| 13 | [K50 内核试编译](steps/13-rubens-build.md) | 已验证 | ThinLTO 生成 ARM64 Image，Full LTO 未完成 |
| 14 | [构建 V4L2 相机模块](steps/14-imgsensor-module.md) | 已验证 | imgsensor.ko 通过架构、版本、依赖和四个子驱动入口检查 |

## 怎么看这些记录

- **已验证**有本地文件、命令输出或用户在 Ubuntu 终端的实测结果。文中的复查命令可用于重复验证。
- **部分完成**保留了失败原因和可继续做的工作。离线克隆成功后，Ubuntu 到 GitHub 的连接仍需单独验证。
- **源码已核对**只说明固定版本中的代码逻辑。判断手机是否装有某颗传感器，还需要运行时证据。
- **待执行**只列计划和通过条件，执行后再填入结果。

## 环境与资料

| 位置 | 内容 |
| --- | --- |
| Windows 桌面 `K50/K50-BSP/` | 迁移时的 Windows 副本，原始 ADB 报告留在上级目录 |
| Ubuntu `~/Desktop/K50-BSP/` | 主工作区，编辑、编译、验证和 Git 提交均在这里进行 |
| Windows 桌面 `share/` ↔ Ubuntu `/mnt/hgfs/share/` | Git 离线包、内核源码压缩包、导入脚本 |
| [实机基线](baseline.md) · [上游版本](../manifests/README.md) | 对照运行中的系统与公开源码 |
| [原厂固件分析计划](firmware.md) | 待取得同版本固件后，离线查找原厂模块 |

## 继续记录

一个可验证的开发步骤对应一篇 Markdown。复制[记录模板](experiments/template.md)，以 `步骤号-主题.md` 命名，放在 `steps/` 并更新上表。复试时保留原报错，补上日期、改动和新结果。日志只摘录能支持结论的行，移除账号、序列号和令牌。

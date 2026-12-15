# K50 BSP 开发工作区

在保留原厂 MIUI 的前提下，研究 Redmi K50（`rubens`、MT6895）的 Linux 内核、设备树和相机驱动。现阶段无需解锁手机。

**[开发记录与当前进度](docs/README.md)**　每一步单独一篇 Markdown，包含命令、结果、问题和复查方法。

## 从这里开始

1. 对照[实机基线](docs/baseline.md)和[上游版本](manifests/README.md)，区分原厂运行内核与公开源码。
2. 查看 [Ubuntu 源码导入](docs/steps/08-kernel-import.md)和[编译工具检查](docs/steps/11-build-tools.md)。
3. 从 [Camera 构建配置](docs/steps/09-camera-kbuild.md)读到 [IMX582 探测流程](docs/steps/10-imx582-probe.md)。
4. 有对应固件后，按[固件分析计划](docs/firmware.md)核对原厂模块。用[记录模板](docs/experiments/template.md)保存结果。

Git 仓库提供目录、开发记录、模板和检查脚本。Ubuntu 工作区中另行导入的内核源码不会随本仓库一起克隆。仓库也不包含固件、工具链或可刷写镜像。

## 目录约定

| 路径 | 用途 |
| --- | --- |
| `docs/`、`manifests/` | 保存脱敏后的实验记录、源码版本和构建依据 |
| `configs/kernel/`、`patches/kernel/` | 保存内核配置片段及相对上游的补丁 |
| `drivers/` | 编写 hello、platform、GPIO、I²C、Camera 和 Sensor 实验驱动 |
| `camera/` | 按 imgsensor、EEPROM、V4L2、HAL 整理分析笔记和用户态实验 |
| `device-tree/dts/`、`device-tree/overlays/` | 保存手写设备树和覆盖文件 |
| `scripts/`、`tools/` | 管理自动化脚本和自研工具源码 |
| `kernel/`、`toolchain/`、`tools/bin/` | 本地上游仓库、编译器和第三方工具 |
| `firmware/`、`modules/`、`device-tree/extracted/` | 本地固件、原厂模块及提取的设备树 |
| `logs/`、`out/`、`backups/` | 本地日志、构建输出和开发资料备份 |

## 工作区检查

在项目根目录用 Windows 的 Git Bash 或 Ubuntu 终端执行以下命令。检查只读取本地 Git 状态和目录，不需要连接手机。

```bash
bash scripts/check-workspace.sh
git status --short --branch
```

提交前用 `git diff --cached` 检查待提交内容。原始日志可能含设备标识和应用信息。个人备份请另存到独立的加密存储，Git 忽略规则不提供加密或灾备保护。

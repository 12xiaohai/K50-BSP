# K50 BSP 开发工作区

在保留原厂 MIUI 的前提下，研究 Redmi K50（`rubens`、MT6895）的 Linux 内核、设备树和相机驱动。第一项实验是在电脑上找到与实机版本对应的 `imgsensor.ko`，核对它的依赖和版本信息。这个阶段不用解锁手机。

## 从这里开始

1. 阅读[实机基线](docs/baseline.md)，核对机型、固件版本和已有证据。
2. 按[固件分析步骤](docs/firmware.md)准备原厂包。原始数据只放在本地，分析结果写进 [docs/experiments](docs/experiments/template.md)。
3. 阅读[内核工作区说明](kernel/README.md)，在 Linux 环境中准备独立的上游源码树。确认构建环境后再写第一个外部模块。

当前仓库提供目录、记录模板和检查脚本。原厂固件、内核源码、工具链和可刷写镜像均需另行准备。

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

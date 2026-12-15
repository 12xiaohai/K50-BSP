# 内核源码工作区

建议将独立的上游 Git 仓库放到 `kernel/rubens-s-oss/` 或 `kernel/mt6895-community/`。这些目录由各自的 Git 仓库管理。主仓库只保留本说明、上游版本记录、自研驱动、配置和补丁。

先阅读 [MiCode 的 rubens-s-oss](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/rubens-s-oss)，再对照[社区 MT6895 内核](https://github.com/AviumUI-Rubens/android_kernel_xiaomi_mt6895)。两个来源都需要与[实机基线](../docs/baseline.md)逐项核对。

- 检查内核版本、目标 defconfig、编译器、构建入口和外置模块依赖。
- 查找 `imgsensor` 相关 Kconfig、Makefile 和实际源文件，确认哪些内容随公开源码发布。
- 将确定使用的提交写入 [manifests](../manifests/README.md)，将构建结果放入 `out/kernel/` 或 `out/modules/`。

建议在 Linux 原生文件系统中检出和构建完整内核，避免 Windows 文件名大小写和符号链接差异。当前项目尚未验证任何候选内核能在原厂 MIUI 上运行。
